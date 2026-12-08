#!/bin/zsh
# Deploys the committed state of this repository over SSH, using your own SSH key.
# Run from your Mac: ./deploy.sh
#
# Frontend assets are built locally and committed (npm run build). The server's .env, storage,
# caches and the SQLite database are never overwritten or deleted; migrations run on the server
# after the upload. public/.htaccess comes from the repository, but the lines a host's control
# panel puts above its own marker (Hostpoint: `Use php-fpm …` above `#@__HCP_END__@#`) are kept.
set -euo pipefail
cd "$(dirname "$0")"

# Production (Metanet, Plesk; document root valtoris.ch/public; SSH on port 2121). Staging: set DEPLOY_HOST / DEPLOY_PATH / DEPLOY_PORT=22.
HOST=${DEPLOY_HOST:-valtorisch@80.74.156.66}
PORT=${DEPLOY_PORT:-2121}
DEST=${DEPLOY_PATH:-/home/httpd/vhosts/valtoris.ch/valtoris.ch}
# PHP binary on the server. Default `php` over SSH is 7.4 and the chrooted SSH has no plain Plesk 8.5 CLI; tuxcare-php-8.5 matches the site's 8.5. Staging: DEPLOY_PHP=php.
REMOTE_PHP=${DEPLOY_PHP:-/opt/plesk/php/tuxcare-php-8.5/bin/php}

if [[ -z $HOST || -z $DEST ]]; then
	echo "Set HOST and DEST in deploy.sh (or DEPLOY_HOST / DEPLOY_PATH) first."
	exit 1
fi
if [[ -n $(git status --porcelain) ]]; then
	echo "You have uncommitted changes. Commit them first; only committed code is deployed."
	exit 1
fi
if [[ ! -f public/build/manifest.json ]]; then
	echo "public/build is missing. Run 'npm run build' and commit the result."
	exit 1
fi

echo "Running tests…"
php artisan test

STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
# mktemp creates the folder as 700; rsync would copy that onto the site folder and lock out the web server.
chmod 755 "$STAGE"

echo "Preparing $(git rev-parse --short HEAD)…"
git archive HEAD | tar -x -C "$STAGE"
composer install --working-dir="$STAGE" --no-interaction --no-progress --no-dev --optimize-autoloader --quiet

# Hostpoint picks the PHP version with a `Use php-fpm …` line at the top of .htaccess; save it before the upload replaces the file.
HOSTER_LINES=$(ssh -p "$PORT" "$HOST" "[ -f '$DEST/public/.htaccess' ] && sed -n '/^#@__HCP_END__@#/q;/^Use /p' '$DEST/public/.htaccess'" || true)

echo "Uploading…"
rsync -az --delete -e "ssh -p $PORT" \
	--exclude '/.github' --exclude '/node_modules' --exclude '/tests' --exclude '/artwork' --exclude '/scripts' \
	--exclude '/.env' --exclude '/public/hot' --exclude '/deploy.sh' \
	--filter 'protect /storage/**' \
	--filter 'protect /bootstrap/cache/*.php' \
	--filter 'protect /database/database.sqlite' \
	--filter 'protect /public/.well-known/' \
	"$STAGE/" "$HOST:$DEST/"

if [[ -n $HOSTER_LINES ]]; then
	echo "Restoring the host's .htaccess lines…"
	printf '%s\n#@__HCP_END__@#\n# Anything after the comment above is left alone\n\n' "$HOSTER_LINES" \
		| ssh -p "$PORT" "$HOST" "cd '$DEST/public' && cat - .htaccess > .htaccess.new && mv .htaccess.new .htaccess"
fi

echo "Migrating and refreshing caches…"
ssh -p "$PORT" "$HOST" "cd '$DEST' && touch database/database.sqlite && $REMOTE_PHP artisan migrate --force >/dev/null && $REMOTE_PHP artisan optimize:clear >/dev/null && $REMOTE_PHP artisan optimize >/dev/null"

echo "Deployed $(git rev-parse --short HEAD) to $HOST:$DEST"
