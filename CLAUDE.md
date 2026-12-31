# Somefreq

Setting it up, the commands, hosting and the settings: `README.md`. How a site is built on the
platform: Sitefreq's [sites doc](https://github.com/fallenfreq/sitefreq/blob/main/docs/sites.md)
and [site reference](https://github.com/fallenfreq/sitefreq/blob/main/docs/site-reference.md);
signing in: its [auth doc](https://github.com/fallenfreq/sitefreq/blob/main/docs/auth.md); the
database and migrations: its
[database doc](https://github.com/fallenfreq/sitefreq/blob/main/docs/database.md).

- Production changes only with the owner's go-ahead in chat: a push to `main`, which deploys
  (README.md, "The Worker"), and anything that writes to live (a command ending in `:live`).
  Before each one, show what it will change or delete (with the go-ahead, auto mode runs the
  read-only checks and `pnpm migrate:push:live`). Renovate's Sitefreq update merges itself once its
  checks pass, and its deploy applies the migrations: the owner's choice (README.md, "Updating
  Sitefreq").
- Never open `.dev.vars`: it holds the secrets.
- Checks Claude runs: `pnpm type-check`, `pnpm lint`, `pnpm exec prettier --check .`, `pnpm test`
  and, after a change to what a page shows, `pnpm test:ui`.
