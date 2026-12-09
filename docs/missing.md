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

- [x] **Live on production since 2026-12-08** (Metanet, Plesk): `./deploy.sh` → `valtorisch@80.74.156.66` port 2121, `/home/httpd/vhosts/valtoris.ch/valtoris.ch`, document root `valtoris.ch/public`, site on PHP 8.5. Server `.env` with `APP_ENV=production`, `APP_DEBUG=false`, `LOG_LEVEL=error`, own `APP_KEY`, Turnstile keys. Let's Encrypt certificate (valtoris.ch + *.valtoris.ch, until 8.3.2027), http → https. Nameservers moved to Metanet the same morning.
- [x] **Mail on production**: Office 365 domain, so `MAIL_MAILER=sendmail` (Plesk: mail service «Für eingehende E-Mails deaktiviert», so info@valtoris.ch still goes to Office 365 via MX). SPF extended with `ip4:80.74.156.66`. Needs `MAIL_SENDMAIL_PATH="/usr/sbin/sendmail -t -i"` (CageFS wrapper, `-bs` fails); set 2026-12-09.
- [x] **Mails landed in spam** (2026-12-09): the server sends from `80.74.156.154` (hercules2.metanet.ch), not the web IP; SPF failed, so DMARC failed. SPF now has `ip4:80.74.156.154` too.
- [ ] **DKIM for server mail** (optional): no signature yet, so DMARC hangs on SPF alone; if Metanet changes the outgoing IP, mails fail again. Turn on DKIM in Plesk for valtoris.ch, or ask Metanet whether `.154` is fixed.
- [x] **www → valtoris.ch**: 301 in `public/.htaccess` (any `www.` host, straight to https, `/.well-known` excepted).
- [ ] **Go-live check**: one message through the form arrives at info@valtoris.ch (after SMTP); share preview shows the OG image. Checked 2026-12-08: home, Impressum, Datenschutz, sitemap, favicon, open robots.txt, canonical and OG tags.
