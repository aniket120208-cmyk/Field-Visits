# Field Visits

An offline-first visit log for field agents. Write down a shop visit in seconds, see today's visits at a glance, and let syncing catch up when there is signal. The visit is always saved on the device first.

**Live app:** [https://aniket120208-cmyk.github.io/Field-Visits/](https://aniket120208-cmyk.github.io/Field-Visits/)

![Field Visits running in a desktop browser](docs/screenshots/desktop.png)

<p align="center">
  <img src="docs/screenshots/today.png" width="250" alt="Today's visits with sync badges">
  <img src="docs/screenshots/log-visit.png" width="250" alt="Log a visit form with a shop-front photo">
  <img src="docs/screenshots/offline-retry.png" width="250" alt="Offline visit marked Not synced with a Retry button">
</p>

<p align="center"><a href="docs/demo.webm">Watch the 27-second demo</a> (WebM, 1.3 MB): log a visit offline, watch it fail, reconnect, sync, reload, and find it still there.</p>

## Run it

You need Flutter 3.47 or newer (Dart 3.13+). From the repository root:

```sh
flutter run -d chrome
```

That single command fetches packages, builds the app, and opens it in Chrome. Use `flutter run` instead to target a connected Android or iOS device or emulator.

At phone widths the app uses the full screen. On a wide window it sits inside a phone-style frame. The app adapts at any width, including a compact layout for short screens such as 320 x 640.

The web build is also hosted on GitHub Pages at [https://aniket120208-cmyk.github.io/Field-Visits/](https://aniket120208-cmyk.github.io/Field-Visits/), served from the `gh-pages` branch. To refresh it after code changes, run `flutter build web --release --base-href /Field-Visits/` and publish `build/web` to `gh-pages`.

## Try the flow

1. Tap **Log a visit**, enter a shop name, pick an outcome, add a note if you like, and tap **Save visit**. The visit appears in today's log and syncs against the local stub.
2. Tap **Go offline** in the network banner, then log another visit. It saves immediately, then turns **Not synced** with `No signal` while automatic retries keep running in the background.
3. Wait for the automatic retries (2s, 4s, 8s, 16s, then every 30s), or tap **Retry** on the card to attempt right away. Manual retry stays available while offline and fails again with `No signal`.
4. Tap **Reconnect**. Pending visits sync immediately, in the order they were logged.
5. Reload the page (or restart the app). Visits, notes, photos, sync badges, and the simulated network state all survive.
6. Tap **Shop front** on the form to attach a camera or gallery photo. It is resized to fit 1280px, saved locally, shown on the card, and can be replaced or removed.

The network banner is a demo control for the stub endpoint. It is not real connectivity detection.

## What was done

- **Today's visits** screen: newest first, outcome colour and icon, time, note preview, optional photo, per-visit sync badge, summary count (`All 2 synced` or `2 synced · 1 waiting`), pull-to-refresh, empty state, and a note when older visits from previous days are stored on the device.
- **Log a visit** form: shop name, five outcomes (Interested, Follow-up, Order placed, Not interested, Shop closed), optional note, and optional shop-front photo. Inline validation; a failed local save keeps the form intact and shows a message.
- **Local persistence**: visits are written to `SharedPreferences` as JSON before any sync is attempted, and the simulated network state is persisted too. Local save failures roll back the optimistic add so the UI never claims a visit is saved when it is not.
- **Per-visit sync state**: `Waiting`, `Syncing`, `Synced`, and `Not synced` with the stored error message and a `Retry` action.
- **Local sync stub**: `StubVisitSyncApi` pretends to be a server. It takes 850ms online and 350ms offline, throws `No signal` when offline, rejects a blank shop name, and records a `stub-<visit id>` receipt for every accepted push. No network requests or secrets are involved.
- **Retry behaviour**: automatic retries wait 2s, 4s, 8s, 16s, then 30s between rounds. `Reconnect` retries immediately. Manual retry clears the backoff timer. A visit interrupted mid-sync (app closed while `Syncing`) comes back as `Waiting` and is queued again on launch, oldest first.
- **Shop-front photo** (stretch): `image_picker` camera or gallery sheet, preview, replace, remove, 2 MB limit, stored as base64 on the visit.
- **Sync and retry tests** (stretch): mocked-clock unit tests for backoff, manual retry, persistence across restart, reconnect, and interrupted-sync recovery, plus an end-to-end widget test of the offline logging flow.
- **Short screen recording** (stretch): [`docs/demo.webm`](docs/demo.webm), recorded from the release web build.
- **Finish and polish**: warm paper and forest visual language, bundled Manrope and Instrument Serif fonts (OFL licensed, licences in `assets/fonts/`), animated list entries, an in-app "How syncing works" sheet, snackbars, and platform naming on Android, iOS, web, Windows, Linux, and macOS. iOS has camera and photo-library usage strings. All authored Dart, tests, and configuration are intentionally comment-free.

## How sync and retry work

| State | What it means |
| --- | --- |
| Waiting | Saved on the device, not tried yet. |
| Syncing | A push to the stub is in flight. |
| Synced | The stub returned a receipt. The badge is green. |
| Not synced | The last attempt failed. The error is shown and **Retry** is available. |

- `VisitsController` is the single source of truth. Visits are pushed oldest first and one at a time, and local writes are serialised through a queue so an older snapshot can never overwrite a newer one.
- Every state change is saved locally before or right after it becomes visible, so a refresh shows the same badge and error you just saw.
- When a round of attempts finishes with anything still unsynced, one retry timer is scheduled using the backoff sequence. A new visit, a reconnect, or a manual retry cancels the timer and starts the next round immediately; the sequence only resets after a successful sync or a fresh user action.
- While offline, the queue stops after the first failed attempt in a round so every pending visit is not hammered against a dead connection. Reconnecting kicks the whole queue.
- The stub is deliberately simple and local. Replacing `VisitSyncApi` with a real HTTP client is the intended seam.

## Tests

```sh
flutter analyze
flutter test
```

- `test/sync_retry_test.dart` drives the controller with `fakeAsync` and a scripted API: backoff schedule then success, manual retry skipping the remaining timer, offline save then reconnecting to sync after a simulated restart, and an interrupted sync resuming oldest first.
- `test/widget_test.dart` runs the real UI: starts on the empty state, validates the blank form, goes offline, logs a visit with name, outcome, and note, waits for `Not synced` / `No signal`, reconnects, sees `Synced`, then rebuilds the app against the same store to prove the visit is still there.

The suite passes (5 tests) and `flutter analyze` reports no issues.

## Project map

```text
lib/
  main.dart                    wires the store, stub API, and controller
  app.dart                     MaterialApp and the wide-screen phone frame
  models/visit.dart            Visit, VisitOutcome, SyncStatus, JSON
  data/visit_store.dart        VisitStore, SharedPreferences and in-memory stores
  services/visit_sync_api.dart VisitSyncApi, SyncException, StubVisitSyncApi
  state/visits_controller.dart local-first queue, sync, retry, reconnect
  screens/                     Today and Log a visit screens
  widgets/                     visit card, sync badge, network banner, storefront art
  theme/                       colours, typography, outcome styles
  utils/                       date formatting
test/
  sync_retry_test.dart         retry, persistence, and reconnect behaviour
  widget_test.dart             end-to-end offline logging flow
docs/
  demo.webm                    27-second walkthrough
  screenshots/                 README screenshots (captured from the release web build)
```

## What I would change next

Replace `SharedPreferences` and base64 photos with SQLite (for example `drift` or `sqflite`) plus image files in the app documents directory, and put a real HTTP client behind `VisitSyncApi` with an idempotency key per visit and server acknowledgements. Today every status change rewrites one JSON blob and every photo rides inside it as base64, which is fine for a demo but does not scale to hundreds of visits or large photos; a real client also needs durable server-side deduplication so retrying a timed-out request can never create a duplicate.

Smaller follow-ups: real connectivity detection instead of the demo banner, editing and deleting visits, a browsable history of earlier days, and native builds verified on Android and iOS.

## Verified here

- `flutter analyze`: no issues.
- `flutter test`: 5 tests passing.
- `flutter build web --release`: succeeds.
- Scripted Chrome runs against the release web build at 430 x 900, 320 x 640, and 1280 x 800 cover logging (with and without a photo), offline failure, manual and automatic retry paths, reconnect, reload persistence, and the wide-screen frame.
- Android, iOS, Windows, Linux, and macOS runners are configured but were not built or run on this machine. Chrome is the reference target for review.
