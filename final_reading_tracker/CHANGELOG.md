# Changelog

All notable changes. Format: [Keep a Changelog](https://keepachangelog.com).

## [Final 1.1.0] (4)

### Changed
- The "On your shelf" mark is shown on the tablet grid too (book cards, 600 px and wider), not only in the phone list.

## [Final 1.0.0] (3)

### Added
- Statistics screen: books per status, pages read, average progress; one column on a phone, three from 600 px.
- "On your shelf" mark in the catalogue for books already on the shelf.
- AuthGate widget: no token → login, a token → the app; with a widget test.
- docs/decisions.md with the rejected alternatives.

## [1.0.1] (2)

### Changed
- The shelf shows pages read under the progress bar ("150 / 600 pages").

## [1.0.0] (1)

### Added
- Search Open Library (debounced, API query), book detail with links.
- My shelf on MockAPI: create, edit, delete; filter by status.
- Offline: last search from the file cache with a stale banner.
- Login (fake) with the token in secure storage; settings; profile photo; About.
- Signed release APK, `--obfuscate`, symbols archived.
