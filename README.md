# WordPress FOSSASIA Event Plugin (WPFAevent)

The **FOSSASIA Event Plugin** provides WordPress integrations for [Eventyay](https://eventyay.com)-based events. It lets you display event landing pages, speakers, events, past events, schedules, and code of conduct content using classic page templates, Gutenberg blocks, or shortcodes. Shortcodes and blocks use embedded template rendering so WPFA content can live inside existing theme pages without the standalone template header/footer.

This plugin is maintained by [FOSSASIA](https://fossasia.org) and is compatible with the **eventyay** platform.

## Features

- Display **speakers**, **sessions**, and **event schedules** from Eventyay or other compatible APIs.
- Works with the unified **Eventyay (Django + Vue 3)** architecture.
- Includes an **admin settings page** to configure JSON API endpoints and cache duration.
- Supports WPFA template **shortcodes** for embedding event pages anywhere on your site.
- Provides Gutenberg **blocks** for the landing, speakers, events, past events, schedule, and code of conduct templates.
- Uses embedded template output for shortcodes and blocks so templates work in classic and block themes.
- Built with modern WordPress development practices:
  - Class‑based structure
  - Hooks and actions
  - Internationalization (translation‑ready)
- Includes **placeholder data** for local development and testing.
- Easily extendable with custom templates, endpoints, or additional shortcodes.

---

## Requirements

- WordPress **5.8** or higher
- PHP **7.4** or newer
- HTTPS‑enabled server (for API calls)
- The WordPress REST API and `wp_remote_get()` must be available

> **For contributors only:** Node.js >= 24 is required for the npm-based lint/format toolchain (`npm install`, `npm run lint`, etc.). It is not needed to install or use the plugin.

## Installation

1. **Clone the repository** into your WordPress `wp-content/plugins/` directory:
   ```bash
   git clone https://github.com/fossasia/WPFAevent.git event-plugin
   ```
2. **Install JavaScript dev tooling** *(contributors only — not required to use the plugin)*:
   ```bash
   # If you use nvm:
   nvm install 24 && nvm use 24
   npm install
   ```
3. Activate **Event Plugin** in the WordPress Admin under `Plugins → Installed Plugins → Event Plugin → Activate`.
4. Configure your API endpoints:
   - Go to **Settings → Event Plugin** in the WordPress Admin.
   - Enter the URLs of your Eventyay API endpoints for **Speakers**, **Sessions**, and **Schedule**.
   - Optionally adjust the **cache time (TTL)** in seconds.
5. Add WPFA template shortcodes to your pages or posts, for example:
   ```text
   [wpfaevent_landing]
   [wpfaevent_speakers]
   [wpfaevent_events]
   [wpfaevent_past_events]
   [wpfaevent_schedule]
   [wpfaevent_code_of_conduct]
   ```

   You can also add the matching WPFA blocks in the block editor.

## Development

| Script | Command | Description |
|--------|---------|-------------|
| `npm run lint` | `eslint .` | Lint all JavaScript files using the WordPress ESLint config |
| `npm run lint:fix` | `eslint . --fix` | Auto‑fix lint errors |
| `npm run format` | `prettier --write "**/*.{js,json}"` | Apply Prettier formatting |
| `npm run phpcs` | `composer phpcs` | Run PHP_CodeSniffer on PHP files |
| `npm run phpcbf` | `composer phpcbf` | Auto‑fix PHP coding‑standard violations |
| `npm run phpstan` | `composer phpstan` | Run PHPStan static analysis |
| `npm run check` | `npm run lint && npm run phpcs && npm run phpstan` | One‑command quality check (JS + PHP) |

> **Tip:** Before opening a Pull Request, run `npm run check` locally to ensure both JavaScript and PHP code meet the project’s standards.

## Directory Structure

```
event-plugin/
│
├─ event-plugin.php                 → main plugin file (entry point)
│
├─ includes/
│   ├─ class-event-loader.php       → initializes hooks and shortcodes
│   ├─ class-event-api.php          → handles remote API fetching with caching
│   ├─ class-event-admin.php        → admin settings page (API config, cache)
│   ├─ class-event-speakers.php     → logic for speakers shortcode
│   ├─ class-event-sessions.php     → logic for sessions shortcode
│   └─ class-event-schedule.php     → logic for schedule shortcode
│
├─ public/
│   ├─ partials/
│   │   ├─ event-speakers.php       → speaker display template
│   │   ├─ event-sessions.php       → sessions display template
│   │   └─ event-schedule.php       → schedule display template
│   ├─ css/
│   │   └─ event-public.css         → public-facing styles
│   └─ js/
│       ├─ event-public.js          → public-facing scripts
│       └─ event-admin.js           → admin JS for “Test Connection” buttons
│
├─ assets/
│   └─ img/
│       └─ speaker-placeholder.jpg  → placeholder image (no real data)
│
├─ languages/
│   └─ event-plugin.pot             → base translation template
│
└─ README.md
```


## Shortcodes Overview

| Shortcode                             | Description                                      | Output Source  |
| ------------------------------------- | ------------------------------------------------ | -------------- |
| `[wpfaevent_landing]`                 | Displays the WPFA event landing page.            | WPFA template  |
| `[wpfaevent_speakers]`                | Displays the speaker directory.                  | WPFA template  |
| `[wpfaevent_events]`                  | Displays the upcoming events hub.                | WPFA template  |
| `[wpfaevent_past_events]`             | Displays the past events archive.                | WPFA template  |
| `[wpfaevent_schedule]`                | Displays the event schedule.                     | WPFA template  |
| `[wpfaevent_code_of_conduct]`         | Displays the code of conduct content.            | WPFA template  |
| `[wpfaevent_template template="events"]` | Embeds a selected WPFA template by template key. | WPFA template |

**Note:** All shortcodes now accept an optional `align` attribute (`align="wide"` or `align="full"`). When provided, the shortcode output will be wrapped in a corresponding alignment container, e.g., `[wpfaevent_events align="full"]`. If omitted, the shortcode renders the raw embed without altering the surrounding layout.

The generic `wpfaevent_template` shortcode accepts a `template` attribute. Supported values include `landing`, `speakers`, `events`, `past_events`, `schedule`, and `code_of_conduct`.

## Blocks Overview

| Block Title              | Block Name                         |
| ------------------------ | ---------------------------------- |
| WPFA Landing             | `wpfaevent/landing`                |
| WPFA Speakers            | `wpfaevent/speakers`               |
| WPFA Events              | `wpfaevent/events`                 |
| WPFA Past Events         | `wpfaevent/past-events`            |
| WPFA Schedule            | `wpfaevent/schedule`               |
| WPFA Code of Conduct     | `wpfaevent/code-of-conduct`        |

WPFA blocks render dynamically and share the same embedded template mode as the shortcodes.

Each generic template shortcode can accept optional attributes, for example:

```text
[wpfaevent_template template="speakers"]
```

## Speaker Data Model

Speaker profiles use the `wpfa_speaker` custom post type, registered speaker metadata, and the event-speaker relationship fields `wpfa_event_speakers` and `wpfa_speaker_events`.

See [`docs/speaker-data-model.md`](docs/speaker-data-model.md) for the speaker fields, REST-exposed metadata, relationship sync behavior, and the interim session metadata approach.

## Settings Page

Navigate to **Settings → Event Plugin** to configure:

* **Speakers Endpoint:** `https://example.org/api/v1/events/{id}/speakers`
* **Sessions Endpoint:** `https://example.org/api/v1/events/{id}/sessions`
* **Schedule Endpoint:** `https://example.org/api/v1/events/{id}/schedule`
* **Cache TTL (seconds):** Duration for transient caching of API results
* **Test Buttons:** Verify that endpoints respond with valid JSON data

If the fields are left empty, the plugin falls back to placeholder content for development.

## Calendar Export And Timezones

The schedule page exposes an **Add to calendar** link when an event has a valid start date. The link opens a Google Calendar event template. Individual events can also be downloaded as `.ics` files from `/wp-json/wpfaevent/v1/events/{event_id}/ics`.

Event timezone behavior is deterministic:

* Each event can save an explicit timezone. If it is empty, WPFAevent falls back to the WordPress site timezone.
* All-day events export date-only `DTSTART` and exclusive date-only `DTEND` values.
* Timed events are interpreted in the event timezone and exported as UTC `DTSTART`/`DTEND` values.

## Development Notes

* Core logic resides in `includes/`, presentation templates in `public/partials/`.
* All user-facing text should use translation functions `__()` or `_e()`.
* Load assets using `wp_enqueue_script()` and `wp_enqueue_style()`.
* Use the built-in caching layer via transients in `class-event-api.php`.
* Do **not** commit large demo data or real images — use placeholders only.
* To modify the layout, you can override templates in your theme directory:

  ```
  your-theme/event-plugin/partials/event-speakers.php
  ```

  WordPress will automatically use the theme’s version if it exists.

---

## Local Development

### Option 1: Docker Setup (Recommended)

The only host requirement is [Docker Engine](https://docs.docker.com/engine/install/) 20.10+ with [Docker Compose](https://docs.docker.com/compose/install/) v2. Every service is opt-in, so each command starts only what it needs:

| Service | Started by | Purpose | Needs a database |
|---|---|---|---|
| `tools` | `docker compose run --rm tools …` | Composer and npm checks | No |
| `test` | `docker compose run --rm test …` | PHPUnit (starts `db` automatically) | Yes |
| `wordpress`, `wp-cli` | `docker compose --profile site up -d` | Optional site for manual testing | Yes |

#### Versions

| Component | Docker | GitHub Actions | Plugin requirement |
|---|---|---|---|
| PHP | 8.2 (CLI, Alpine; site: Apache) | 8.2 | 7.4+ |
| PHP extensions | `mysqli`, `zip` + base image (`dom`, `mbstring`, `xml`, `xmlwriter`, …) | `mysqli` | — |
| Composer | 2.x | 2.x | — |
| Node.js / npm | 24 / 11 | 24 | — |
| MySQL | 8.0 | 8.0 | — |
| WordPress test library | `latest` (set `WP_VERSION` to pin) | `latest` | 5.8+ |

The development versions are newer than the plugin's minimum requirements; they match CI so that local results match the pull request checks.

#### First-time setup (optional)

```bash
cp .env.example .env
```

All settings have defaults. On Linux, set `HOST_UID` and `HOST_GID` in `.env` to the output of `id -u` and `id -g` if they are not `1000`, so files the containers write into your checkout belong to you.

#### Checks (no database)

Dependencies are installed from `composer.lock` and `package-lock.json` on the first run, and again whenever a lockfile changes.

| CI check | Docker command |
|---|---|
| ESLint | `docker compose run --rm tools npm run lint` |
| PHPCS | `docker compose run --rm tools composer phpcs` |
| PHPStan | `docker compose run --rm tools composer phpstan` |
| All of the above | `docker compose run --rm tools npm run check` |

```bash
docker compose run --rm tools composer phpcbf   # auto-fix PHPCS violations
docker compose run --rm tools npm run format    # format JS/JSON with Prettier
docker compose run --rm tools                   # shell with php, composer, node and npm
```

#### PHPUnit tests

```bash
docker compose run --rm test                                              # full suite
docker compose run --rm test composer test -- --testsuite Unit
docker compose run --rm test composer test -- --testsuite Integration
WP_VERSION=6.6 docker compose run --rm test                               # another WordPress version
```

The first run downloads WordPress and its test library with `composer setup-tests` (`bin/install-wp-tests.sh`) and creates the `wordpress_test` database, which is separate from the site's database. Later runs reuse them. Changing `WP_VERSION` prepares everything again from scratch.

#### Optional: WordPress site for manual testing

Use this to check admin pages, blocks and templates in a browser. It is not needed for the checks or tests above.

```bash
docker compose --profile site up -d
docker compose --profile site logs -f wp-cli     # wait for "WordPress is ready"
```

- Site: <http://localhost:8080>, admin: <http://localhost:8080/wp-admin> (`admin` / `admin` unless changed in `.env`)
- Plugin settings: **WPFAEvent → Settings** in the admin menu
- Your checkout is mounted as the plugin, so code changes apply on reload.
- WP-CLI: `docker compose --profile site run --rm wp-cli wp plugin list` (or e.g. `wp wpfa import`)
- Set `WORDPRESS_DEBUG_LOG=1` in `.env` to write `wp-content/debug.log`; web access to it is blocked.

#### Performance

Measured on Linux (Docker Engine, Compose v5):

| What | Result |
|---|---|
| `wpfaevent-tools:local` image | 331 MB. The first build downloads the base images and Alpine packages, so its time depends on your connection. |
| Container overhead per `tools` command | About 0.7 s once the image exists; no other services start |
| `npm run check` (ESLint + PHPCS + PHPStan) | About 40 s with dependencies installed |
| Full PHPUnit suite | About 6 minutes, after a one-time download of WordPress and its test library |
| First start of MySQL | Up to about 2 minutes while it initializes a new volume; later starts take seconds |

#### Caches, stopping and cleaning up

- Composer and npm caches and the WordPress test library are kept in the `tools_cache` volume. `vendor/` and `node_modules/` are written into your checkout, as with a host setup.
- Stop everything, keeping data: `docker compose --profile site --profile test stop`
- Reset the site and its database: `docker compose --profile site down -v` (deletes this project's `db_data` and `wp_data` volumes, including the test database)
- Reset everything, including the dependency caches and the WordPress test library: `docker compose --profile site --profile test --profile tools down -v`
- Rebuild the image after `docker/Dockerfile` changes: `docker compose build tools`

#### Troubleshooting

- **`docker compose up` prints "no service selected":** every service is opt-in; use one of the commands above, e.g. `docker compose --profile site up -d` for the site.
- **Port already in use:** change `WORDPRESS_PORT` or `DB_PORT` in `.env`. Both bind to `127.0.0.1` only. The site URL follows `WORDPRESS_PORT`, but WordPress stores it at install time: if the site is already installed, run `docker compose --profile site down -v` and start it again.
- **Root-owned files in the checkout:** they were written by a container running as another user. Set `HOST_UID`/`HOST_GID` in `.env`, then remove the files with `docker compose run --rm --user 0 tools rm -rf vendor node_modules`.
- **First test run is slow, or fails with a download error such as "Latest WordPress version could not be found":** the WordPress downloads show no progress and depend on your connection. Run the same command again; downloads that finished are kept.
- **Database errors after changing `DB_*` settings:** MySQL applies them only when its volume is first created. Run `docker compose --profile site down -v` to recreate it.

---

### Option 2: Manual Setup (Without Docker)

1. Install WordPress locally (e.g., using LocalWP, Docker, or WP-CLI).
2. Place this plugin in `wp-content/plugins/`.
3. Activate it and navigate to **Settings → Event Plugin**.
4. Test with public Eventyay JSON endpoints or your own mock data.
5. Use `wp wpfa import` again whenever you need to refresh imported events and speakers from the configured Eventyay source.

To debug API calls, enable WordPress debug logging in `wp-config.php`:

```php
define( 'WP_DEBUG', true );
define( 'WP_DEBUG_LOG', true );
```

Logs can be found in `/wp-content/debug.log`.

## Translation

* The plugin is fully internationalization-ready (`Text Domain: event-plugin`).
* Translations are located in the `languages/` directory.
* You can generate `.mo` and `.po` files using tools such as **Poedit** or **Loco Translate**.

## Contributing

Contributions are welcome!

* Fork the repository on GitHub
* Create a feature branch:

  ```bash
  git checkout -b feature/my-feature
  ```
* Commit and push your changes, then submit a **Pull Request**
* Follow **WordPress PHP coding standards**

### Development commands

To run these without installing PHP, Composer or Node.js, use the Docker commands in [Local Development](#option-1-docker-setup-recommended).

#### On Host Machine (Direct)

```bash
# Install dev dependencies
composer install

# Run code style checks
composer phpcs

# Auto-fix code style violations
composer phpcbf

# Run static analysis
composer phpstan

# Bootstrap the WordPress test environment
# Requires WP_DB_USER and WP_DB_PASS env vars (defaults: wp_test / test_password)
composer setup-tests

# Run the test suite
composer test

# Run a specific test suite
composer test -- --testsuite Unit
composer test -- --testsuite Integration
```

Before submitting:

* Run `npm run check` to ensure both JS and PHP quality checks pass.
* Run `composer test` to ensure the full PHP test suite passes.
* Avoid committing binary or large files
* Test locally with caching disabled
* Ensure translations are wrapped correctly in `__()` or `_e()`

## License

Licensed under the **Apache License, Version 2.0**
Copyright © 2025 [FOSSASIA](https://fossasia.org)
