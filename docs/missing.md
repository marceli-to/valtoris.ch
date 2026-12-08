# Missing

What's still needed before go-live. Tick it off here and note it in `docs/progress.md` when done.

## Files

- [x] **Hero video** (2026-11-19): `public/videos/valtoris.webm` + `valtoris.mp4`.
- [x] **Corrected profile PDFs** (2026-11-25): replaced in `public/downloads/`, footer now `info@valtoris.ch`.

## Content

- [x] **UID number** (2026-11-25, from Dennis): `CHE-210.185.669` in `config/valtoris.php` → `company.uid`.
- [ ] **Review of the legal texts** by valtoris. Impressum confirmed by Dennis on 25.11. (both partners represent the company). Still to confirm: hosting at Hostpoint (`config/valtoris.php` → `hosting`, Datenschutz).

## Accessibility

- [ ] **Contrast in «Gesundheitswesen»** (for stoz): white text on the teal gradient is 3.0:1 in the middle and 2.1:1 at the light end (`#6ebfd2`); AA needs 4.5:1 for body text, 3:1 for headings. Options: darker gradient end (e.g. `#2a8499`) or dark text.
- [ ] **Team quotes for keyboard users**: they only show on hover or tap; screen readers read them, but sighted keyboard users don't see them. Fix: make the photo focusable and show the quote on focus.
- [ ] **Hero video** (once it's there): no way to pause it except reduced motion. Consider pausing on hover or a small pause button.

## Deployment

- [ ] **Deploy to staging** (24.11. changes: CTA wording, «Visitenkarte | Beraterprofil», profile PDFs; 25.11.: Impressum with UID, corrected PDFs) and tell Dennis: `DEPLOY_HOST=stozch@stoz.ch DEPLOY_PATH=/home/stozch/www/valtoris.ch DEPLOY_PHP=php DEPLOY_PORT=22 ./deploy.sh` from your own terminal.
- [ ] **Staging (valtoris.stoz.ch)**: SMTP in the server `.env` (mails only go to `storage/logs/laravel.log` now); `valtoris.stoz.ch` in the Turnstile widget's hostnames; one test message through the form.

- [x] **Server details** for `deploy.sh`: `valtorisch@80.74.156.66` (port 2121), `/home/httpd/vhosts/valtoris.ch/valtoris.ch` (Metanet, Plesk), document root `valtoris.ch/public`; now the script's default.
- [ ] **Server check before the first deploy**: nothing in the folder that `rsync --delete` shouldn't remove. (Checked: `rsync` installed; SSH (port 2121, chrooted) `php` is 7.4 and has no plain 8.5 CLI, so `deploy.sh` uses `/opt/plesk/php/tuxcare-php-8.5/bin/php` (same version as the site; also first in the SSH user's PATH via `~/.bashrc`).)
- [ ] **Server `.env`**: `APP_ENV=production` (staging: `APP_ENV=staging`, which keeps robots.txt closed and adds `noindex`), `APP_URL=https://valtoris.ch`, `APP_KEY`, SMTP (`MAIL_*`), `MAIL_FROM_ADDRESS`, `VALTORIS_CONTACT_RECIPIENT` if not info@valtoris.ch.
- [ ] **Own `APP_KEY` on production**: the server `.env` (set up 2026-12-08, `APP_DEBUG=false`, `LOG_LEVEL=error`) still has the local key. After the first deploy, on the server: `/opt/plesk/php/tuxcare-php-8.5/bin/php artisan key:generate --force && /opt/plesk/php/tuxcare-php-8.5/bin/php artisan optimize`.
- [x] **Cloudflare Turnstile widget** created for valtoris.ch (2026-11-18); site and secret key checked against Cloudflare.
- [ ] **Turnstile keys on the server**: `TURNSTILE_SITE_KEY` and `TURNSTILE_SECRET_KEY` in the server's `.env`. Locally the real keys only work if `valtoris.ch.test` is added to the widget's hostnames (otherwise error 110200); leave them empty locally to use Cloudflare's test keys.
- [x] **PHP version** on the server: site set to 8.5 in Plesk (Composer platform pinned to 8.3, no package caps below 8.5).
- [ ] **Go-live check**: contact form sends and arrives, OG image and favicon show, sitemap and robots.txt point to https://valtoris.ch.
