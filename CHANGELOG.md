# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

*

### Changed

* Titles in the steps of the CI workflows
* Line endings of the files normalized to LF

### Fixed

*

## [0.9.0] - 2026-12-17

### Added

* Option to load a request without the alert of its error, so that a request made by the app on its own can fail quietly - [#53](https://github.com/hivesolutions/omni-dashboard/issues/53)

### Changed

*

### Fixed

*

## [0.8.1] - 2026-12-17

### Added

* Cancelling of a request in loading, with no data nor error told for it, released by the proxy that made it - [#53](https://github.com/hivesolutions/omni-dashboard/issues/53)

### Changed

* Publishing of a new version to CocoaPods made optional and disabled by default, as CocoaPods no longer accepts new versions

### Fixed

* Default text used when the resources of the framework are missing, instead of none, as an error alert could not be shown without it

## [0.8.0] - 2026-12-14

### Added

* Option to load a request without the loading mask, so that the screen stays usable while it loads - [#37](https://github.com/hivesolutions/omni-dashboard/issues/37)

### Changed

*

### Fixed

*

## [0.7.0] - 2026-11-26

### Added

* Support for Apple TV (tvOS) - [#7](https://github.com/hivesolutions/omni-dashboard/issues/7)
* Apps can finish signing in with a session obtained elsewhere, without a password - [#7](https://github.com/hivesolutions/omni-dashboard/issues/7)

### Changed

*

### Fixed

*

## [0.6.1] - 2026-11-05

### Added

*

### Changed

*

### Fixed

* Release to CocoaPods failing validation because of compiler warnings

## [0.6.0] - 2026-11-05

### Added

* Apps can provide their own login screen

### Changed

* Requires iOS 15 or later
* Error messages use the modern iOS alert style

### Fixed

* Login screen can no longer be swiped away, and the screen behind it reloads after signing in
* Layout no longer sits under the notch or Dynamic Island on recent iPhones
* Passwords containing characters such as & or + now sign in correctly
* Crash when an error message or store name is empty
* Login no longer opens twice when several requests need a session

## [0.5.2] - 2022-02-06

### Fixed

* Issue related with double deployment to CocoaPods

## [0.5.1] - 2022-02-06

### Fixed

* Issues related with CI/CD

## [0.5.0] - 2022-02-05

### Fixed

* Issues related with the `UITextField`
