# Driver Navigation App (V1)

Offline-first Flutter Android app that guides drivers along a predefined route
and raises local notifications about 1 km before each predefined stop. No
backend, no login, no Firebase.

Architecture and feasibility: see the Phase 1 document shared in the project
thread.

## Status

| Phase | Scope | State |
| --- | --- | --- |
| 1 | Architecture and feasibility | Done |
| 2 | Project setup, local route configuration, Drift schema, dashboard and route details | Done |
| 3 | MapLibre map: route line, endpoints, stops, full-screen map | Done |
| 4 | Offline map download along the route corridor (resume, cancel, delete, storage check) | Done |
| 5 | GPS check, route following screen: position on the route, next stop and remaining distance by road, off-route and weak-GPS warnings | Done |
| 6 | Stop alerts: 1 km approach and arrival by road distance, two-fix confirmation, auto-skip of passed optional stops, local notifications deduplicated in SQLite, complete/skip stop, end or pause journey | Done |
| 7 | Journey records: resume an open journey, position log (pruned after 30 days), journey history with stop timeline and alert log | Done |
| 8 | Screen-off tracking: location foreground service with an ongoing notification, battery-optimisation warning and fix | Done |
| 9–10 | Device testing on the real route, release | Waiting for route geometry and verified stops |

Navigation is **route following** on the company-supplied geometry (no
turn-by-turn voice). Map stack: MapLibre + OpenFreeMap, no paid services.

## Requirements

- Flutter 3.50+ (Dart 3.14+)
- Android SDK for device builds

## Commands

```sh
flutter pub get
dart run build_runner build        # regenerate Drift code after schema changes
flutter analyze
flutter test
dart run tool/validate_route_data.dart            # check assets/data without building the app
dart run tool/route_geometry_to_geojson.dart route.gpx assets/data/routes/baner_khed_shivapur.geojson
flutter run                                        # on a connected Android device
```

Release signing, building and on-device testing: [docs/ANDROID_RELEASE.md](docs/ANDROID_RELEASE.md).

## Route and stop data

All route data is static JSON under `assets/data/`, editable without code
changes:

```
assets/data/
  routes/index.json                      list of route files
  routes/baner_khed_shivapur.json        route definition and metadata
  routes/baner_khed_shivapur.geojson     approved route geometry (NOT YET SUPPLIED)
  stops/baner_khed_shivapur_stops.json   candidate stops
  map_packages/baner_khed_shivapur_map.json  offline map package
```

**Test data (current state).** The route is in `test_mode`: its line comes
from the OSRM demo router and five stops have coordinates from public data
(OpenStreetMap, the IndianOil and HPCL pump locators), each with its source
in `description` and `"verification_status": "map_sourced"`. Two of them are
test-only fuel stations added so alerts can be tested early in the drive.
Shivray Food Mall and Maharashtra Food Flavours were not found in public data
and still have no coordinates. The app shows a red TEST DATA banner. Turn
`test_mode` off and replace this data with the approved route and
field-verified stops before release.

No coordinates in this repository are invented. Every stop currently has
`null` coordinates and `"verification_status": "unverified"`, and the route
has `"approved": false`. The app keeps **Start journey** locked until:

1. the geometry file exists and parses as one GeoJSON LineString,
2. the route is marked `"approved": true`,
3. every mandatory stop is verified, located, and within the route corridor,
4. at least one verified stop can raise an alert.

### Offline map package

`map_packages/*.json` says what to download for offline use: an overview of
the whole route (zoom 6–10) and a corridor along it (zoom 11–14, the
OpenFreeMap vector maximum; the map over-zooms above that). The app splits
the corridor into areas of at most `max_tiles_per_region` tiles, downloads
them one at a time with at most 4 parallel requests (OpenFreeMap's limit),
and resumes after an interruption. Bump `package_version` after changing the
package or style so phones download it again. Offline download needs the
route geometry, because the corridor follows the line.

### Supplying the route geometry

Convert whatever you have (GPX, GeoJSON, or an encoded polyline) to the
GeoJSON the app reads:

```sh
dart run tool/route_geometry_to_geojson.dart path/to/route.gpx \
  assets/data/routes/baner_khed_shivapur.geojson
```

Review the line on a map, then set `"approved": true`, `"approved_by"` and
`"approved_at"` in `routes/baner_khed_shivapur.json`.

### Verifying a stop

For each stop set `latitude`/`longitude`, preferably the vehicle entrance in
`access_point` with `side_of_road` (`left`/`right` relative to travel
direction), `sequence`, `address`, then `"verification_status": "verified"`
with `verified_by`/`verified_at`. Run `dart run tool/validate_route_data.dart`
to see each stop's distance along the route and distance from the route line.

Radius limits: notification 200–5,000 m (default 1,000), arrival 20–500 m
(default 100), and arrival must be smaller than notification.

## Driver-created routes

Drivers can make their own routes on the phone (Dashboard → Change →
New route):

1. Tap the map for the start and the destination, and optionally for points
   the route must pass through.
2. The road route is calculated once with OSRM. This needs internet, and the
   app uses the public demo server at `MapConfig.routingUrl`. Use your own
   OSRM server for a fleet. The line is saved on the phone, so journeys,
   stop alerts and the offline map work without internet afterwards.
3. Tap the map to add stops: set the name, type, whether the stop is
   mandatory, and the alert distance. A stop more than 150 m from the line
   cannot alert. The form shows the distance and offers "Move onto the route".

These routes are stored in the local database (`custom_routes`). The app
serves them as the same JSON files that bundled routes use, so the same
parser, validator and readiness checks apply. A driver route is marked
`created_by_driver`, and its stops are marked `driver_placed`. Driver-placed
stops alert only on the driver's own routes. A route with an open journey
cannot be edited or deleted.

## App icon, splash and alert sounds

- **App icon:** the artwork in `tool/brand/source_icon.png`: a cyan pin, a navigation arrow and a road, on navy.
  - `python3 tool/brand/icon_from_image.py android/app/src/main/res assets/branding` builds every size.
  - Android 8 and later get an adaptive icon. The full artwork is the background layer, extended seamlessly to the edges.
  - Android 7 gets square and round PNGs.
  - The script also builds the in-app logo and a 512 px store icon.
- **Notifications:** the status-bar icon is `ic_stat_notify`.
- **Splash:** the icon on navy (`#00103F`). Android 12 and later use the system splash (`values-v31`); earlier versions use `launch_background.xml`.
- **Alert sounds:** the sounds are synthesised by the project itself, so there are no licensing issues.
  - `res/raw/stop_chime.wav` plays for stop alerts (a rising three-note chime).
  - `res/raw/journey_warning.wav` plays for GPS and off-route warnings.
- **Notification channels:** Android fixes a channel's sound when the channel is first created. The channels are therefore `stop_alerts_v2` and `system_alerts_v2`, and the app deletes the old channels when it starts.
- **Regenerating the sounds:** run `python3 tool/brand/sounds.py android/app/src/main/res/raw`. This needs NumPy; the icon script needs Pillow.

## Project layout

```
lib/
  core/        database (Drift), navigation_engine (geometry, chainage),
               error_handling, router, theme, utils
  features/    dashboard, route_details, route_stops (+ later phases:
               offline_maps, navigation, location_tracking, proximity_alerts,
               journey_management, settings)
test/          unit, database and widget tests (synthetic geometry only)
tool/          data validator and geometry converter
```

## Local database (schema v2)

`journeys`, `journey_stops`, `notification_events` (unique per journey, stop
and type: the duplicate-alert guard), `stop_events`, `position_log`,
`offline_regions`, `custom_routes` (driver-created routes) and `app_settings`
(selected route, battery prompt). Version 1 databases are upgraded in place. At most one journey can be ACTIVE or PAUSED.
