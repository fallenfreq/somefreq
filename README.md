# Somefreq

My personal website, somefreq.com: a site built on Sitefreq
([fallenfreq/sitefreq](https://github.com/fallenfreq/sitefreq)), which it installs from npm as
any site does. This repo holds what's Somefreq's own: its start, menu, footer and pages (the map
demo among them). How a site is built, and what it can use: Sitefreq's
[sites doc](https://github.com/fallenfreq/sitefreq/blob/main/docs/sites.md) and [site reference](https://github.com/fallenfreq/sitefreq/blob/main/docs/site-reference.md).

## Setting it up

1. Node 24 (`.node-version`), and pnpm through Corepack: `corepack enable` (the version is
   `packageManager` in `package.json`).
2. `git clone git@github.com:fallenfreq/somefreq.git ~/somefreq`, then `pnpm install` in it.
3. The settings: `cp .dev.vars.example .dev.vars`, then fill it in. Without them the site loads,
   but signing in and the signed-in API fail. What each one is: "Settings".
4. Signing in goes through the Zitadel dev project ("Zitadel").
5. The local database: `pnpm migrate:push:local` creates it and applies the migrations (the
   platform's and Somefreq's), and `pnpm seed:site:local` adds the collections and the
   Contact page Somefreq's menu links to.
6. `pnpm dev`, then open http://localhost:8788 and sign in as an admin: that sets up the design
   (Sitefreq's [themes doc, "A new site's design"](https://github.com/fallenfreq/sitefreq/blob/main/docs/themes.md#a-new-sites-design)). Until then
   the pages show unstyled. Somefreq's own theme, Lilac (`themes/lilac.json`), is added on the
   themes page.

## Developing

`pnpm dev` builds the site as you edit, and serves the whole site at http://localhost:8788 through
Somefreq's Worker (`wrangler dev`), which reloads when it's rebuilt. For hot reload as well,
`pnpm dev:vite` serves the site at http://localhost:5173 and passes `/trpc`, `/auth/` and
`/styles` to 8788.

The stylesheet is stored in the database, not built for each request. Each build of the site has
its own stamp, so after a new build (updating Sitefreq among them) the next page you open signed
in as an admin rebuilds and stores it.

Changes to Sitefreq itself are tried in Sitefreq's repo, on its test-site; Somefreq installs only
its published versions.

## Checks

Before a push: `pnpm lint`, `pnpm exec prettier --check .` (`pnpm format` fixes it),
`pnpm type-check`, `pnpm build`, `pnpm test` and `pnpm test:ui`. The browser checks run against
the server `pnpm start` starts on 8792, as a deployed site runs: a fresh build, its database
migrated and both seeds put in, and no live reload, whose inline script the pages' security policy
refuses. Its database and build are its own (wrangler's `checks` environment, in `dist-checks/`),
so a run never touches the dev server's design. It reads `.dev.vars` too, so `APP_ORIGINS` lists 8792. GitHub
runs the same on every branch but `main` (`.github/workflows/checks.yml`), on a fresh local
database with throwaway settings, and `main` takes only a commit whose checks have passed on a
branch.

## Commands

| Command                     | What it does                                                                                        |
| --------------------------- | --------------------------------------------------------------------------------------------------- |
| `pnpm dev`                  | Build the site as you edit; serve it at 8788                                                        |
| `pnpm dev:vite`             | Vite at 5173, with hot reload, passing API calls to 8788                                            |
| `pnpm build`                | Build the site, no type check. Cloudflare's build                                                   |
| `pnpm start`                | The checks' server: build, migrate and seed its own local D1, then serve at 8792 as deployed        |
| `pnpm preview`              | Vite's preview of the build                                                                         |
| `pnpm type-check`           | Type-check the site                                                                                 |
| `pnpm lint`                 | ESLint with auto-fix                                                                                |
| `pnpm format`               | Prettier, rewriting every file it covers                                                            |
| `pnpm test`                 | Tests (`test/`)                                                                                     |
| `pnpm test:ui`              | Browser checks (Playwright, `e2e/`) in the installed Chrome, against the server `pnpm start` starts |
| `pnpm migrate`              | Generate the migration for a change to Somefreq's own tables (`server/schemas`)                     |
| `pnpm migrate:gather`       | Gather the platform's and Somefreq's migrations into `gathered/` (`sitefreq-migrations`)            |
| `pnpm migrate:list:local`   | Gather, then list the migrations local D1 hasn't applied                                            |
| `pnpm migrate:list:live`    | The same for production D1                                                                          |
| `pnpm migrate:push:local`   | Gather the platform's and Somefreq's migrations; apply them to local D1                             |
| `pnpm migrate:push:live`    | Gather, then apply them to production D1                                                            |
| `pnpm migrate:list:staging` | The same list for staging's D1 ("Staging")                                                          |
| `pnpm migrate:push:staging` | Gather, then apply them to staging's D1                                                             |
| `pnpm cloudflare:preview`   | Cloudflare's preview command: staging's migrations and preview, on `renovate/sitefreq` only         |
| `pnpm seed:local`           | Replace local D1's design with the platform's seed, and store the stylesheet built from it          |
| `pnpm seed:live`            | The same for production D1: says what it replaces and asks first                                    |
| `pnpm themes:check:local`   | Check what the theme tables store in local D1 (`sitefreq-check-themes`); only reads                 |
| `pnpm themes:check:live`    | The same for production D1                                                                          |
| `pnpm seed:site:local`      | Add Somefreq's own seed (`seed.sql`: title, menu, collections, Contact) to local D1 where missing   |
| `pnpm seed:site:live`       | The same for production D1                                                                          |
| `pnpm logging`              | Follow the live Worker's logs (`wrangler tail`)                                                     |

Sample collections and pages for trying the site locally: `sample-data/collections.sql`
(`pnpm exec wrangler d1 execute DB --local --file sample-data/collections.sql`). The home page, if
missing: `default-pages/home.sql`, the same way (`--remote` for live).

## Hosting

What runs the site in Cloudflare. How any site's Worker, database and settings work is Sitefreq's
[hosting doc](https://github.com/fallenfreq/sitefreq/blob/main/docs/hosting.md); here, Somefreq's own. Wrangler is Somefreq's devDependency, so the `wrangler`
commands here run as `pnpm exec wrangler …`.

### The Worker

- **Somefreq is one Worker**, `somefreq`, its settings in `wrangler.toml`: its server
  (`server/index.ts`, the platform's server with Somefreq's settings) and its built pages
  (`dist/`).
- **From `wrangler.toml`:** the D1 and KV bindings, the variables and the runtime (compatibility
  date and flags). Secrets are kept in Cloudflare ("Settings").
- **Logs:** `pnpm logging` follows the Worker's (`wrangler tail`). Workers Logs keeps them in the
  dashboard (Workers → somefreq → Observability), each request with its CPU time
  (`$workers.cpuTimeMs`). The account is on the free plan: 10 ms of CPU a request; waiting on D1
  doesn't count.
- **Built by Cloudflare** (Workers Builds) from GitHub's `fallenfreq/somefreq` on every push to
  `main`: root directory `/`, build command `pnpm build`, deploy command `pnpm cloudflare:deploy`,
  which is Sitefreq's `sitefreq-deploy`: live's migrations, the code, the stylesheet stored for the
  new build and the failed-build subscription (Sitefreq's [hosting doc, "The Worker"](https://github.com/fallenfreq/sitefreq/blob/main/docs/hosting.md#the-worker)).
  A migration that fails stops the deploy before the code goes up. A failed build of any branch shows on the admin's Logs page, sent by the
  queue `somefreq-deployments` ("Failed deployments" in Sitefreq's [hosting doc](https://github.com/fallenfreq/sitefreq/blob/main/docs/hosting.md#failed-deployments)). Cloudflare's own email, offered on the Email page, is the binding `EMAIL`, live's and staging's ("Email" in Sitefreq's [hosting doc](https://github.com/fallenfreq/sitefreq/blob/main/docs/hosting.md#email)). Node comes from `.node-version`, pnpm
  from `packageManager` in `package.json`. Preview builds are on, for staging ("Staging"): their own
  build settings, the same but for the preview command. Build
  watch paths: include `*`, exclude `*.md` and `.github/*`, so a push of only docs or workflows doesn't deploy. The checks
  run on GitHub, never in Cloudflare's build.
- **Its address:** somefreq.com, from `wrangler.toml`'s `routes` (a custom domain: Cloudflare makes
  its DNS record and certificate). With a route set, the workers.dev address is off; previews and
  versions have workers.dev addresses of their own ("Staging").
- **The route and dev:** `wrangler dev` gives the server the route's address (somefreq.com) in
  place of the one the browser used, unless told `--infer-origin-from-routes=false`, which the
  `dev` and `start` commands pass. Without it, signing in on the dev server comes back to somefreq.com, which
  the provider refuses (Sitefreq's [T-205](https://github.com/fallenfreq/sitefreq/blob/main/tickets/T-205-signing-in-on-the-dev-server-goes-to-somefreq-com.md)).

### D1

`somefreq`, bound as `DB`; its id (`77afa984-126b-48a1-b916-d26b9bc4c4e0`) is in `wrangler.toml`.
Every deployment shares it; staging has its own ("Staging"). Its migrations and how they're
applied: "Applying a migration on live",
and Sitefreq's [database doc, "How we use it", "Migrations"](https://github.com/fallenfreq/sitefreq/blob/main/docs/database.md#how-we-use-it). Time Travel (`wrangler d1 time-travel`) puts it
back to an earlier moment.

Restoring it, and the design's version after a restore: Sitefreq's [hosting doc, "D1"](https://github.com/fallenfreq/sitefreq/blob/main/docs/hosting.md#d1).

### Pictures

The pictures people add are kept in Workers KV, in the namespace `somefreq-pictures`, bound as
`PICTURES`; its id is in `wrangler.toml`. The free plan's room, and what a restore of D1 does to them:
Sitefreq's [hosting doc, "Pictures"](https://github.com/fallenfreq/sitefreq/blob/main/docs/hosting.md#pictures).

### Drawings

Pages drawn ahead of time are kept in Workers KV too, in the namespace `somefreq-drawings`, bound as
`DRAWINGS`; its id is in `wrangler.toml`. The free plan's allowances they share with pictures, and
what to do after a restore of D1: Sitefreq's
[hosting doc, "Drawings"](https://github.com/fallenfreq/sitefreq/blob/main/docs/hosting.md#drawings).

### Staging

Each new Sitefreq version, pre-release or real, is tried here before it goes on somefreq.com, at
`https://staging-somefreq.somefreq.workers.dev`. How it works for any site: Sitefreq's
[sites doc, "A staging copy"](https://github.com/fallenfreq/sitefreq/blob/main/docs/sites.md#a-staging-copy) and [hosting doc, "Staging"](https://github.com/fallenfreq/sitefreq/blob/main/docs/hosting.md#staging). Cloudflare marks it for
search engines to leave out.

- **Kept by Renovate:** its app keeps the branch `renovate/sitefreq` at `main` plus the newest
  Sitefreq (`renovate.json`, which extends Sitefreq's go-live preset, itself built on its staging
  one, and leaves every other package alone).
  Its dependency dashboard is an issue in the repo, with a box to run it now.
- **Built by Cloudflare:** the preview command in the Worker's build settings (Previews Base) is
  `pnpm cloudflare:preview`, which is `sitefreq-deploy staging`. On `renovate/sitefreq` that applies
  staging's migrations and puts the preview named `staging` up; on any other branch it does nothing. The build's key has D1 Edit for the migrations.
- **Going live, by itself:** with Sitefreq's go-live preset, Renovate's
  pull request merges itself (GitHub's auto-merge, allowed in the repo's settings) once the checks
  `main` requires pass, and the deploy takes it live. "Ready for live", one of those checks, fails
  while a Sitefreq package is a pre-release, so a pre-release stays on staging until a real release
  follows it; on Renovate's branch it also waits for staging's build of the same commit ("Workers
  Builds: somefreq"), so a release's migrations have applied on staging first. Only Renovate's
  update needs that: anything else is merged by a person, and a text-only change has no build.
- **Its settings:** `wrangler.toml`'s `previews` block, as a preview takes none of production's
  bindings or variables: its own D1, `somefreq-staging`, pictures and drawings storage,
  `somefreq-staging-pictures` and `somefreq-staging-drawings`, and its own count of browser problem
  reports; signing in through the dev project's Web app ("Zitadel"). Wrangler's
  migrations command doesn't read the `previews` block, so the staging migrate commands name the
  database in a config of their own, `wrangler.preview-migrations.toml`; the pictures storage is
  reached by its id (`--namespace-id`).
- **Its secrets** are the previews' own, set once with
  `pnpm exec wrangler preview base-config secret put <name>`: `OIDC_CLIENT_SECRET` (the dev Web
  app's), `SESSION_SECRET` and `GOOGLE_MAPS_API_KEY`. One set later reaches only new previews; for
  staging's, `pnpm exec wrangler preview secret put <name> --name staging`.
- **Its data:** a copy of live's, taken by hand (how: Sitefreq's [T-313](https://github.com/fallenfreq/sitefreq/blob/main/tickets/T-313-try-a-pre-release-on-a-staging-copy.md)), the sign-in
  sessions left out, so a new version meets real pages and its migrations never touch live's. The
  copy wrote about 89,000 rows, most of the account's daily allowance, which live shares: refill
  it rarely, just after midnight UTC.
- **Version addresses:** `preview_urls` also gives each deployed version an address of its own,
  which runs on live's data. It can't sign anyone in (the provider knows only somefreq.com's), so it
  shows only what somefreq.com shows anyone.

### Settings

Variables are `wrangler.toml`'s `[vars]`. Secrets are set in the dashboard or with
`wrangler secret put NAME`. For development, `.dev.vars` (copied from `.dev.vars.example`) holds
both and overrides the variables.

| Setting                                                                                  | What it is                                                                                                                                                                                                                                                                                                                                          |
| ---------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `OIDC_*`, `APP_ORIGINS`, `SESSION_SECRET*`, `ZITADEL_PROJECT_ID`, `DEV_INSECURE_COOKIES` | Signing in: Sitefreq's [auth doc, "Settings"](https://github.com/fallenfreq/sitefreq/blob/main/docs/auth.md#settings); Somefreq's ids in "Zitadel"                                                                                                                                                                                                  |
| `ZITADEL_CLIENT_ID`, `ZITADEL_CLIENT_SECRET`, `ZITADEL_INTROSPECTION_ENDPOINT`           | The old sign-in's, unused: "Zitadel"                                                                                                                                                                                                                                                                                                                |
| `GOOGLE_MAPS_API_KEY` (secret)                                                           | Somefreq's map's key, given to signed-in users. Without it only the map stops, saying it isn't set up                                                                                                                                                                                                                                               |
| `CLOUDFLARE_*`, `CLOUDFLARE_RUNTIME_TOKEN` (secret)                                      | The site's key to its host, for the Logs page and setting up Cloudflare's email: Sitefreq's [hosting doc, "The site's key to its host"](https://github.com/fallenfreq/sitefreq/blob/main/docs/hosting.md#the-sites-key-to-its-host); the key is the account token "Sitefreq: somefreq", made from the Hosting page's link, set for live and staging |

### Zitadel

- One instance, its address `OIDC_ISSUER` (`https://somefreq-instance-45dyjl.zitadel.cloud`, in
  `wrangler.toml`), with a project per environment (`somefreq-prod`, `somefreq-dev`). A project's
  id is `ZITADEL_PROJECT_ID`, and its Web app's client id and secret are `OIDC_CLIENT_ID` and
  `OIDC_CLIENT_SECRET`: prod's ids in `wrangler.toml` (project `282310388651981429`, Web app
  `393641495095256560`) and its secret in Cloudflare, dev's all in `.dev.vars` (project
  `282874707106082920`, Web app `393640438516458992`). Dev signs in with the same instance unless
  `.dev.vars` sets an `OIDC_ISSUER` of its own.
- Per project (prod, dev): a Web app, code flow, Basic client secret, Authorization Code + Refresh
  Token grants. Redirect: `/auth/callback` (dev: 8788 and 5173, and Sitefreq's test-site dev
  server on 8790, development mode on). Post-logout: `/`.
- The instance's token lifetimes (its OIDC settings): access and ID tokens 12 hours, refresh
  tokens 30 days in all and 30 days idle, as long as a session.
- Sitefreq's test-site dev server signs in through the dev project too (Sitefreq's
  [auth doc, "Zitadel"](https://github.com/fallenfreq/sitefreq/blob/main/docs/auth.md#zitadel-the-current-provider)).
- The old sign-in's, unused, kept so an older version of the app can still run (delete them once
  none will):
    - A User Agent app per project, which the browser signed in with (`@zitadel/vue`): prod
      `282311473735258121`, dev `282876108658061416`. Its redirects are
      `/auth/signinwin/zitadel` and `/auth/signinsilent/zitadel`.
    - An API app per project, which our server asked about each token (introspection): prod
      `282314634059446901`, dev in `.dev.vars`.
    - Their secrets: `ZITADEL_CLIENT_SECRET` in Cloudflare (Production); `ZITADEL_CLIENT_ID`,
      `ZITADEL_CLIENT_SECRET` and `ZITADEL_INTROSPECTION_ENDPOINT` in `.dev.vars`. An older
      version brings its other settings with it (`wrangler.toml`, the client's `.env` files).

### Setting it up again

1. A D1 database (`wrangler d1 create`) and KV namespaces for pictures and drawings
   (`wrangler kv namespace create`); the database's name and id, and the namespaces' ids, go in
   `wrangler.toml`.
2. Zitadel ("Zitadel", and Sitefreq's [auth doc, "Zitadel"](https://github.com/fallenfreq/sitefreq/blob/main/docs/auth.md#zitadel-the-current-provider)); its ids and the site's address go
   in `wrangler.toml`'s `[vars]`.
3. The Worker: `pnpm exec sitefreq-deploy` makes it, with its tables; then in its Settings → Builds, connect the
   GitHub repository with the settings in "The Worker". The domain comes from `routes`.
4. The secrets ("Settings").
5. Somefreq's own seed and its home page: `pnpm seed:site:live`, then
   `pnpm exec wrangler d1 execute DB --remote --file default-pages/home.sql`.
6. The design: open the site and sign in as an admin, which sets it up (Sitefreq's
   [themes doc, "A new site's design"](https://github.com/fallenfreq/sitefreq/blob/main/docs/themes.md#a-new-sites-design)). Until then its pages show unstyled.

## Applying a migration on live

The deploy applies them ("The Worker"); what that means for writing one, and putting the database
back: Sitefreq's
[database doc, "Applying a migration on live"](https://github.com/fallenfreq/sitefreq/blob/main/docs/database.md#applying-a-migration-on-live).
Somefreq's database is `somefreq` (for Time Travel).

**A change to Somefreq's own tables** (`server/schemas`): `pnpm migrate`, then read the SQL against
Sitefreq's [database doc, "How we use it", "Migrations"](https://github.com/fallenfreq/sitefreq/blob/main/docs/database.md#how-we-use-it), and finish it by hand where that says to. When it
rebuilds a table or moves rows, try it on a copy first: copy `.wrangler/state/v3/d1` to
`<copy>/v3/d1` in a scratch folder; `pnpm migrate:list:local --persist-to <copy>` (it gathers
first) must show only the new migration (a wrong path makes an empty database and lists them all).
Apply it there (`pnpm exec wrangler d1 migrations apply DB --local --persist-to <copy>`, gathered
already) and check every row it should keep is kept. Then `pnpm migrate:push:local`, and the
change goes live with the push that carries it.

## Updating Sitefreq

The steps: Sitefreq's [sites doc, "Updating Sitefreq"](https://github.com/fallenfreq/sitefreq/blob/main/docs/sites.md#updating-sitefreq). Somefreq's
part of them:

- **By itself:** a real release goes live with no one's help ("Staging", "Going live, by itself"):
  staging takes it, GitHub's checks pass, Renovate's pull request merges itself, and the deploy
  applies its migrations, puts the code up and stores the stylesheet ("The Worker").
- **What stays by hand:** a newer Root or Dark is taken on the themes page, /admin/themes, not by
  `seed:live`. When a release raises Sitefreq's last change for themes, Somefreq's own theme
  (`themes/`) states it in its `engines`: until then the checks fail, so the update waits for that
  commit, pushed onto Renovate's branch.
- **A deploy that stops** (a migration that fails): the old code keeps running on the database as
  it was. The admin's Logs page shows it, with the address of the build's log in Cloudflare: read it, fix it in a new release, or put the database back by
  Time Travel ("D1").
- **The checks,** to run by hand: `pnpm type-check`, `pnpm lint`, `pnpm test`, `pnpm build` and
  `pnpm test:ui`.

## Decisions

- **The map demo stays**, so its router keeps to the same standard as the platform's
  (Sitefreq's [database doc, "How we use it"](https://github.com/fallenfreq/sitefreq/blob/main/docs/database.md#how-we-use-it)). It's Somefreq's (`server/map`), not the
  platform's.
- **Live's map data may go.** The owner doesn't need the map demo's rows
  (`map_markers`, `tags`, `marker_tags`) kept, so a migration or clean-up of those tables needn't
  go out of its way to keep them; it still says what it deletes before it runs. This doesn't
  reach the design's tables, pages or sessions.
- **Live's drift is left as it is.** Two tables on live differ from what the platform's first
  migration (`0000`) makes, as live once applied migrations that never reached git. `site_pages`
  and `collection_entries` have their columns in another order (harmless: Drizzle names every
  column). `site_pages.content_json` defaults to `'{}'`, not the empty document, and nothing
  relies on it (`pages.create` always writes it). A future rebuild of either table puts it right.

## Known issues

- **The map.** Any signed-in user can change or delete any marker or tag
  (`server/map/markers.ts`): the map is a demo and the owner has the only account. A new marker's
  pin shows its title as typed, the server's trimmed. Live keeps 13 tag names from before tags
  were normalised (`Food` beside `food`), on no marker.
