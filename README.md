# Redmine Fast Close

One-click issue closing for Redmine. Adds a **"Zamknij"** / **"Close"** button to the issue view, in the Previous/Next box inside the issue details.

## Why?

Closing an issue in Redmine requires: Edit → change status → Save. This plugin reduces that to a single click.

## Features

- One-click close button on the issue detail view
- Respects Redmine permissions and workflow — button only appears when the user may edit the issue and is allowed to transition it to the target closed status
- Proper journal entry is created for the status change
- Localized in English and Polish (falls back to English for other languages)

## Requirements

- Redmine 5.0+
- Ruby as required by your Redmine version

## Installation

```bash
cd /path/to/redmine
git clone https://github.com/mensfeld/redmine-fast-close.git plugins/redmine_fast_close
# Restart Redmine
```

No migrations required — this plugin only adds a UI feature.

## Configuration

In **Administration → Plugins**, click **Configure** next to Redmine Fast Close. The **Target closed status** setting picks the closed status that the button sets. Its list shows only closed statuses.

When **Target closed status** is left at **First closed status (default)**, the button uses the first closed status by position. It does the same when the selected status no longer exists or is no longer closed.

## License

MIT License. See [LICENSE](LICENSE) for details.
