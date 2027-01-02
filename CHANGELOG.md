# Changelog

## [1.3.0](https://github.com/liara-engine/docs-shared/compare/v1.2.0...v1.3.0) (2027-01-02)


### Features

* build a site from a subdirectory of a repository ([#42](https://github.com/liara-engine/docs-shared/issues/42)) ([31c9a72](https://github.com/liara-engine/docs-shared/commit/31c9a72b0c01b31c7300ad69db8972baca4bf841))


### Bug Fixes

* compute the abi verdicts of the navigation index again ([#40](https://github.com/liara-engine/docs-shared/issues/40)) ([188972b](https://github.com/liara-engine/docs-shared/commit/188972b77a52686c1fdbdd66a6a61a16c383601e))
* name the sidebar groups after their index page ([#43](https://github.com/liara-engine/docs-shared/issues/43)) ([707217f](https://github.com/liara-engine/docs-shared/commit/707217f56d4bb2ed8aa1107091a6ba968cf46fb7))

## [1.2.0](https://github.com/liara-engine/docs-shared/compare/v1.1.0...v1.2.0) (2026-12-30)


### Features

* document one pre-release at a time ([#36](https://github.com/liara-engine/docs-shared/issues/36)) ([6155f30](https://github.com/liara-engine/docs-shared/commit/6155f300f7814e05b859075522b8987f0c41481a))

## [1.1.0](https://github.com/liara-engine/docs-shared/compare/v1.0.0...v1.1.0) (2026-11-20)


### Features

* add assets and audio modules with descriptions and icons to planned cards ([59ebef7](https://github.com/liara-engine/docs-shared/commit/59ebef745562e3547e71b9a997b208e2a34d4c7b))
* add platform module with description and icon to hub modules ([3d70ba8](https://github.com/liara-engine/docs-shared/commit/3d70ba836f917457906d5b0051cdb26ff7564744))
* update version labels in index and clean up modules-registry.json ([3cbcb9b](https://github.com/liara-engine/docs-shared/commit/3cbcb9be6deef76341e522893db0fe14cb92a7dd))


### Bug Fixes

* **deps:** update dependency @astrojs/starlight to ^0.43.0 ([#29](https://github.com/liara-engine/docs-shared/issues/29)) ([0de7bb7](https://github.com/liara-engine/docs-shared/commit/0de7bb75ece17c2d47abea4751522e9dd4b010b5))

## [1.0.0](https://github.com/liara-engine/docs-shared/compare/v0.2.0...v1.0.0) (2026-09-17)


### ⚠ BREAKING CHANGES

* use astro/starlight instead of doxygen and mdbook for html rendering ([#16](https://github.com/liara-engine/docs-shared/issues/16))

### Features

* add "Back to the documentation hub" button and style for enhanced navigation ([031cfc6](https://github.com/liara-engine/docs-shared/commit/031cfc6fdac914d599b70b245b3c342924e49fb8))
* add "Install Liara" button for improved navigation ([c228f4c](https://github.com/liara-engine/docs-shared/commit/c228f4c8e6c43f4056ed8bfbb66dba01ccec584e))
* add API groups definition and grouping functions for improved documentation structure ([3657eb4](https://github.com/liara-engine/docs-shared/commit/3657eb4a00239f49dd6c0c87a2035f1e5bc4a137))
* add CODE_OF_CONDUCT.md to documentation build process ([8d092d2](https://github.com/liara-engine/docs-shared/commit/8d092d2c14cd04bd134d0eea51a05b74644a3187))
* add fingerprinting process for asset relocation and configure assets prefix ([fa59ec4](https://github.com/liara-engine/docs-shared/commit/fa59ec4c3c1e4b1a40d5548a816f3853c6399c95))
* add internal headers and update API styles for improved documentation structure ([ae9c352](https://github.com/liara-engine/docs-shared/commit/ae9c352407c1565c24518a4931e409a2cb328966))
* add LiaraSelect, ModuleSwitchers, and ThemeSelect components for enhanced navigation ([e049475](https://github.com/liara-engine/docs-shared/commit/e04947599d992019980aefcd4134e3b3d800fa71))
* **compatibility:** enhance ABI version comparison and add degraded status handling ([#14](https://github.com/liara-engine/docs-shared/issues/14)) ([9e210ac](https://github.com/liara-engine/docs-shared/commit/9e210acf0969b88e63d2173d5268354c356f92a0))
* enhance documentation for rebuilding versions and improve API reference structure ([f3902b6](https://github.com/liara-engine/docs-shared/commit/f3902b684d3d1445332640a7d55dffc788889932))
* enhance documentation rendering for anonymous aggregates and improve namespace handling ([0ade98a](https://github.com/liara-engine/docs-shared/commit/0ade98acf9a38159ee5d57116419f299e3c52b72))
* enhance rebuild-version.yml to support multiple version rebuilds and improve error handling ([e0026f8](https://github.com/liara-engine/docs-shared/commit/e0026f8b06c2fbdbed9fb695144886d307be6dbf))
* implement breadcrumb navigation and enhance document head for accessibility ([6e8b365](https://github.com/liara-engine/docs-shared/commit/6e8b36547172abdeb13cd00f9c54a94b47035b32))
* implement dyslexia-friendly mode toggle and enhance version banner layout ([e0b892c](https://github.com/liara-engine/docs-shared/commit/e0b892c0093116bfd84fb19b56fa6dbde540df05))
* implement site-wide search component with customizable behavior ([1dce247](https://github.com/liara-engine/docs-shared/commit/1dce247aaefa3952fcf594796a6e732a77512df1))
* use astro/starlight instead of doxygen and mdbook for html rendering ([#16](https://github.com/liara-engine/docs-shared/issues/16)) ([30ab1b4](https://github.com/liara-engine/docs-shared/commit/30ab1b4b1d8e62b83d1bb3c2ac4244a170d4fc70))


### Bug Fixes

* clear deprecated HTML output settings in Doxyfile and update documentation for compatibility ([25ead0c](https://github.com/liara-engine/docs-shared/commit/25ead0cd94717c38689ba999a2a2ecda31c539e2))
* **deploy:** prevent empty commits when no changes are present ([a2de342](https://github.com/liara-engine/docs-shared/commit/a2de34280ab90f984f40e15a720a5b218125e582))
* **deps:** update dependency @astrojs/starlight to ^0.42.0 ([#19](https://github.com/liara-engine/docs-shared/issues/19)) ([5703fce](https://github.com/liara-engine/docs-shared/commit/5703fce3cbfa433843bd10ca87a22c2cb20bb033))
* update documentation links to point to the latest guides ([24697c4](https://github.com/liara-engine/docs-shared/commit/24697c4f397883a4d29150cd1fcb155ceb0de809))

## [0.2.0](https://github.com/liara-engine/docs-shared/compare/v0.1.1...v0.2.0) (2026-08-27)


### Features

* adddd support for v2 manifest ([#12](https://github.com/liara-engine/docs-shared/issues/12)) ([1359029](https://github.com/liara-engine/docs-shared/commit/1359029908b63b3df323fc83f4200240929d6e34))
* **ci:** add commitlint and release-please configuration files ([8d91343](https://github.com/liara-engine/docs-shared/commit/8d913434d49133a368cbeb616171895945229c61))
* **docker:** move all docker related things in docs-shared ([#13](https://github.com/liara-engine/docs-shared/issues/13)) ([9934514](https://github.com/liara-engine/docs-shared/commit/99345140b3e040181e3c2e7a8e66fe660d8c5a8b))
* **version-banner:** expand preview dev and old build messages ([24279a2](https://github.com/liara-engine/docs-shared/commit/24279a26e3d7d139474a6e9a4f5dedc68d87aff9))


### Bug Fixes

* **workflows:** add permissions for read access to contents ([7d92fcb](https://github.com/liara-engine/docs-shared/commit/7d92fcb10b7f36b9d3f7cc8ef94ead7fd5592339))
