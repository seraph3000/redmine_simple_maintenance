# Redmine Simple Maintenance

A small, Deface-free **maintenance mode** plugin for Redmine.
It uses Redmine hooks and a controller `before_action`, avoiding view-patching conflicts.

## Features

- **Access restriction during maintenance**
  - When maintenance is ON, **non-admin** users are shown a dedicated maintenance page (HTTP **503**).
- **Banner notification**
  - A banner is injected at the top of pages while maintenance is ON (including the login screen).
- **Admin bypass**
  - Admin users can keep using Redmine normally during maintenance.
  - The plugin settings page is always allowed so you can turn maintenance OFF even if you enabled it by mistake.
- **Scheduled maintenance window**
  - Maintenance can be enabled manually, or automatically for a specified start/end period.
- **Rich messages (Textile)**
  - Banner and maintenance page messages are rendered via Redmine’s `textilizable`.
  - The settings page provides the wiki toolbar.
- **Login page tweaks (optional)**
  - While maintenance is ON, the plugin adds `maintenance-active` to `<body>`.
  - The bundled CSS dims `#login-form` and disables a SAML button with id `#saml-login` (if present).

## Requirements

- Redmine 6.x (Rails 7.2 / Ruby 3.2+ recommended)

## Installation

1. Copy the plugin directory into Redmine’s `plugins/`:

   ```bash
   cp -r redmine_simple_maintenance /path/to/redmine/plugins/
   ````

2. Restart Redmine.

   * Passenger example:

     ```bash
     touch /path/to/redmine/tmp/restart.txt
     ```

3. Production only: precompile assets.

   ```bash
   RAILS_ENV=production bundle exec rake assets:precompile
   ```

## Configuration

Open:

* **Administration → Plugins → Simple Maintenance → Configure**, or
* **Administration menu → “Maintenance Mode”** (added by this plugin)

Settings:

* **Activate maintenance mode**: immediate ON/OFF.
* **Banner Message (Summary)**: short message shown at the top of pages.
* **Maintenance Page Message (Details)**: shown on the maintenance screen.
* **Schedule enable + Start/End**: automatic ON/OFF window.

### Schedule format

* `YYYY-MM-DD HH:MM` (example: `2026-01-31 22:00`)
* Server-side check uses `Time.zone` (Redmine’s timezone).

## Behavior details

* Maintenance mode is considered ON when:

  * `Activate maintenance mode` is enabled, **or**
  * the current time is within the scheduled window (when schedule is enabled).
* When ON:

  * Non-admin users are rendered `maintenance/index` with status **503**.
  * Account actions `login`, `logout`, and `lost_password` are not blocked.
  * A banner is displayed via `view_layouts_base_body_top`.

## Internationalization

Locale files included: `en`, `ja`, `ko`, `zh`.
(Some schedule labels in the settings view are currently hard-coded in Japanese.)

## Uninstallation

1. Remove the plugin directory:

   ```bash
   rm -rf /path/to/redmine/plugins/redmine_simple_maintenance
   ```

2. Restart Redmine (and re-precompile assets if needed).

## License

MIT License. See `LICENSE`.

