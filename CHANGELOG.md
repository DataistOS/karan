# Changelog

## [0.2.0] - 2026-12-08

### Added
- Initial cross-platform Flutter project scaffolding (`lib/`, `android/`, `ios/`, `linux/`, `macos/`, `web/`, `windows/`).
- `JobNode` data model and `JobTreeView` widget for exploring taxonomies, regions, and schemas from `AssetManifest`.
- File preview pane for inspecting taxonomy definitions, regional data (`assets/regions/`), and JSON schemas (`assets/schemas/`).

### Changed
- Reorganized taxonomy files (`00_dataist` through `10_Retail_Services`) and schemas under `assets/`.
- Updated `.gitignore` to ignore build artifacts, IDE metadata, and platform-generated files.
- Bumped repository version in `VERSION` to `0.2.0`.

## [0.1.0] - 2026-08-05

### Added
- Initial release of the Karan data repository.
- Structured industry taxonomies and subcategories ranging from `00_dataist` to `10_Retail_Services`.
- Base metadata files (`metadata.json`) and service configuration definitions (`base-services.yaml`) for core sectors.
- JSON schema definitions for taxonomy metadata validation.
