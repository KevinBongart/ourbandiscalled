# Our Band Is Called… — Agent Reference

Read [the Rails engineering playbook](https://github.com/KevinBongart/rails-engineering-playbook) for
the shared guidelines covering architecture, Ruby/Rails conventions, testing,
frontend design, security, dependencies, CI, operations, documentation, and agent
workflows. Clone it as a sibling of this repository and pull before relying on
it:

```sh
git clone git@github.com:KevinBongart/rails-engineering-playbook.git ../rails-engineering-playbook
git -C ../rails-engineering-playbook pull --ff-only
```

This file records this application's current implementation and exceptions. When
work here produces a guideline that would apply to other applications, add it to
the playbook repository rather than to this file. The playbook describes the
preferred direction; it does not mean that everything in it is installed here.

## Product

A Rock 'n' Roll band name generator implementing Bill Harris' algorithm: a random
Wikipedia article title is the band, the last four words of a random quotation
are the album title, and a random Flickr photo is the cover.

- `GET /` generates an album, saves it, and redirects to its page.
- `GET /:slug` shows a saved album and counts the visit.
- There are no accounts, forms, administration pages, or private data. Keep this
  product model when applying the playbook's authentication and ownership
  guidance.

## Current stack

The version files are authoritative.

| Concern | Current implementation |
| --- | --- |
| Runtime | Ruby as pinned in `.ruby-version`; Rails as resolved in `Gemfile.lock` |
| Frameworks | Only Action Pack, Action View, Active Model, Active Record and Railties. The `Gemfile` lists them individually instead of `rails`; using another framework means adding its gem and its railtie in `config/application.rb` |
| Database | PostgreSQL; the CI version is in `.github/workflows/ci.yml`. `ourbandiscalled_development`, `ourbandiscalled_test` |
| UI | Two ERB templates and one plain CSS file, served by Propshaft. No JavaScript, Sass, or CSS framework |
| Node | Development and CI only, for Stylelint. Nothing from npm is served |
| HTTP client | Faraday, through `HttpFetchable` |
| Cache | `Rails.cache`, for the Wikipedia and Flickr batches |
| Jobs, mail, storage | None |
| Monitoring | New Relic, reporting in production only |
| Tests | RSpec, WebMock, VCR; Rack Test by default, Selenium with headless Firefox and axe-core for `js: true` specs |
| CI/deploy | GitHub Actions. A push to `main` deploys to production once every job in the deploy job's `needs` passes |

## Code map

- `RecordsController`: `new` creates a `Record` and redirects to it; `show` finds
  one by slug, answers 404 for an unknown slug, and increments `views`.
- `Record`: one generated album. `before_create` runs the three sources in
  parallel threads, then derives `slug` as `<title>-by-<band>`. `Timed` keeps and
  logs how long each source took.
- `RandomWikipediaPage`: fetches 20 article titles at a time and hands out one
  per record, dropping a trailing parenthetical such as "(element)".
- `RandomFlickrPhoto`: scrapes Flickr's Explore page and picks one photo. The
  list is cached for three minutes.
- `RandomQuote`: turns the next quote in the pool into an album title.
- `Quote` and `FetchQuotes`: the pool of quotations, stored in PostgreSQL.
  `Quote.next!` scrapes more when fewer than 20 are unused, then marks the one it
  returns as used. When a scrape brings nothing new, every quote becomes
  available again.
- `HttpFetchable`: the only outbound HTTP path. It sets the timeouts, the redirect
  limit, and the `User-Agent` Wikimedia asks for, and raises on error responses.
- `Callable`: gives services their `Service.call` entry point.

Use `db/schema.rb` and `config/routes.rb` for exact constraints and paths.

## Rules that are easy to break

- `/:slug` matches any single path segment. Declare other routes, such as `/up`,
  above it.
- Albums are generated inside the visitor's request, so every added timeout or
  retry lengthens the wait. Only 5xx responses are retried, once. Rate limits and
  timeouts are not; the comments in `HttpFetchable` explain why.
- Wikimedia throttles bursts of small requests. Keep fetching articles in batches.
- Specs never reach the network: WebMock blocks it, and
  `spec/support/external_service_stubs.rb` stubs all three sources.
- Reference `url()` assets in CSS by their logical name, so Propshaft can resolve
  them to fingerprinted files.

## External side effects

- Opening `/` in development calls Wikipedia and Flickr, sometimes
  quotationspage.com, and writes to the development database.
- `bin/rails benchmark` creates and deletes ten records through the real sources.
- `bin/rails db:trim` deletes the oldest albums beyond 9,000.

Production deploys, server access, and production data tasks need the owner's
explicit authorization.

## Setup and validation

Use Ruby from `.ruby-version`, Node from `.node-version`, a running local
PostgreSQL server, and Firefox with geckodriver on `PATH`. `FIREFOX_BINARY`
selects a Firefox outside the standard location.

```sh
bin/setup          # install gems and npm packages, prepare the databases
bin/rails server
bin/ci             # everything hosted CI checks
```

Hosted CI runs one job per `bin/ci` group, named after it, so each check reports
separately on a pull request. `bin/ci --group <name>` runs one locally:

| Group | What it runs |
| --- | --- |
| `rubocop` | Rails Omakase and the idiomatic-rails cops |
| `dead-code` | The idiomatic-rails dead-code check |
| `erb-lint` | ERB Lint |
| `stylelint` | `npm ci`, then Stylelint |
| `zeitwerk` | `zeitwerk:check` |
| `assets` | Asset compilation, then removes the output |
| `tests` | RSpec, except the accessibility specs |
| `accessibility` | The axe-core specs in headless Firefox |
| `security` | `bin/security check`: bundler-audit, `npm audit` and Brakeman |

The linters use their upstream rules without a project-specific house style,
except that `.rubocop.yml` caps class and method size: 150 lines for a class or
module, 20 for a method, with no method limit for migrations. Split code that
hits a limit; do not disable the cop, raise the limit, or add a
`.rubocop_todo.yml`.

The `tests` and `accessibility` groups reload the schema into the test database. A
new group also needs a job in `.github/workflows/ci.yml`, listed in the deploy
job's `needs`.

`security` fails only for what a branch adds to `main`. What `main` already has is
listed and never blocks a merge or a deployment. Renovate (`renovate.json`) opens
the updates. Most patch and minor updates merge, and so deploy, on their own once
CI passes. Major updates, a new Ruby or Node, and the lockfile refresh, which also
updates indirect dependencies, wait for a person.

Before opening a pull request, review the change against
[REVIEW.md](REVIEW.md), which covers duplicated code and the size limits.
`/code-review` reads that file from `main` by itself.

Use `bundle exec rspec --tag ~js` for a fast run without a browser. Set
`DATABASE_URL=postgresql:///ourbandiscalled_test_<suffix>` to give parallel
checkouts their own test database.

`/up` answers 200 once Rails has booted. `app.json` makes the deployment wait for
it before a new release receives traffic.
