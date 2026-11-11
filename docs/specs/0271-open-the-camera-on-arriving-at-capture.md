# SPEC: feat(capture): open the camera on arriving at capture

## Problem

"Analisar solo" on Home opens the capture screen, and capture waits there with a "Nova análise" placeholder that cannot be tapped and a separate "Câmera" button. The shutter is three taps away on the app's core task, and the screen in between does nothing for the user before a photograph exists.

The "Como fotografar" help is also drawn with two icons. Capture's app bar and Settings use `circleHelp` ("?"), and the guided camera uses `info` ("i").

The UX audit of 2026-11-10 proved both in finding UX-07 (`23_capture.png`, `24_after_camera.png`). The Developer approved the fix the same day: the Home CTA opens the guided camera directly.

## Design Decision

**Capture opens the camera as soon as it arrives, unless it arrives with a recovered photograph.** The camera is still launched by capture, so the permission check, the first-use guide, the guided camera and its system-camera fallback stay exactly as they are. The photograph still comes back to capture, which saves it and hands the record to details. `/capture` keeps its route and remains the preview and result step.

### The flag

- `CaptureScreen` gains `openCameraOnStart`, false by default.
- When it is true and `initialImagePath` is null, capture runs its camera launch (`_pickImage`) in the first post-frame callback, as it handles `initialImagePath` today.
- `initialImagePath` wins: a recovered photograph opens no camera, whatever the flag says.
- The router sets the flag. `/capture` builds `CaptureScreen(initialImagePath: path, openCameraOnStart: extra is! String)`. Recovery after a restart (SPEC 0096) is the one caller with a `String` extra, so it alone keeps today's behaviour.
- Every other caller pushes `/capture` with no extra and gets the camera at once: Home's CTA, the two "Fotografar de novo" on details, and the history's empty state. Each of those buttons means "take a photograph now", so the shorter path serves them all, and none of them changes.

### What the launch on arrival comes to

`_pickImage` reports what the launch came to, so the launch on arrival can act on it:

- **A photograph** is used as today: saved, classified, handed to details.
- **Nothing came back** — the guide's back button (SPEC 0142), the guided camera's close or back, or the system camera cancelled. **Capture leaves** with `Navigator.maybePop`, back to the screen that opened it. The user backed out of taking a photograph, and a placeholder they never asked for would be one more back to press. If capture cannot pop, it stays and shows the placeholder.
- **The permission is refused.** The denied view shows, as today.
- **The camera fails to open.** The snackbar "Não foi possível abrir a câmera." shows over capture with its "Câmera" button, as today, so the user can try again.

A launch the user starts with "Câmera" or "Tirar outra foto" behaves as today in every case. In particular, backing out of the camera from there leaves capture where it was.

### While the camera opens

- Until the launch on arrival resolves, capture draws a black screen with no app bar and no actions. The guide, the permission dialog and the camera then open over black, which is the camera's own background, instead of over a placeholder that flashes for one frame and cannot be used.
- The black screen ends when a photograph arrives, when the denied view or the snackbar shows, or when capture stays because it cannot pop.

### One help icon

The guided camera's "Como fotografar" control changes from `LucideIcons.info` to `LucideIcons.circleHelp`, the icon capture's app bar and Settings already use. Only the glyph changes. The control keeps its label, place and size. This departs from PNG 10, which draws an "i" (SPEC 0211), for the consistency the audit asked for.

## Alternatives Considered

- **Push `/camera` from Home and route its result to capture.** Rejected. The permission check, the first-use guide and the system-camera fallback live in capture. Moving them, or copying them into every caller, would duplicate the camera launch for no gain to the user.
- **Change only Home's CTA, with an extra the other callers do not pass.** Rejected. "Fotografar de novo" and the history's empty state mean the same thing as the CTA, and leaving them on the longer path would make the same intent behave two ways.
- **Stay on capture's placeholder when the camera is backed out of.** Rejected. That brings back the screen this change removes, one back later.
- **Use `info` as the one help icon.** Rejected. `info` already means "Versão" in Settings, while "?" says help.

## Scope

- Includes:
  - `CaptureScreen.openCameraOnStart` and the launch on arrival;
  - `_pickImage` reporting what the launch came to;
  - the black screen while the launch on arrival runs;
  - the router setting the flag;
  - the guided camera's help icon;
  - tests for all of them, and the mock test that pins the camera's help icon.
- Does NOT include:
  - the capture guide, the guided camera's flow, the permission views, saving, classification or details;
  - the callers of `/capture`, which keep pushing it as they do;
  - the rest of the audit's Phase 2 (UX-05 onward);
  - schema, sync or the corpus.

## Acceptance Criteria

Each test opens capture from another screen, unless it says otherwise.

- `arrival_opens_the_camera`: capture with the flag picks a photograph without "Câmera" being tapped, saves it, and hands record 1 to details.
- `nothing_shows_while_the_camera_opens`: while the picker has not answered, neither "Câmera" nor "Nova análise" is on screen.
- `a_cancelled_arrival_returns_to_the_opener`: when the picker returns nothing, capture is gone, the opener shows, and no record is created.
- `back_from_the_guide_returns_to_the_opener`: with the guide unseen, the guide shows on arrival; its back button returns to the opener, opens no camera and leaves the guide unseen.
- `a_refused_arrival_shows_the_denied_view`: when the permission is refused, the denied view shows.
- `a_camera_that_fails_on_arrival_stays_on_capture`: when the picker throws, the snackbar "Não foi possível abrir a câmera." shows and "Câmera" is on screen.
- `a_recovered_photograph_opens_no_camera`: with the flag and an `initialImagePath`, the picker is never called and the photograph is saved.
- `back_from_the_guided_camera_returns_to_the_opener`: through the production `/camera` route, back from the guided camera returns to the opener with no record created.
- `capture_route_opens_the_camera_unless_a_photograph_is_recovered`: the production `/capture` builder sets `openCameraOnStart` with no extra, and clears it and passes the path when the extra is a `String`.
- `camera_top_bar_matches_the_mock`: the guided camera's help control is drawn with `circleHelp`, in its old place.
- Every existing capture test passes unchanged.
- `flutter analyze` reports nothing new, `flutter test` has no failures beyond those this machine has on `main`, and `mf check` passes.

## Reproducibility

Flutter 3.44.1 / Dart 3.12.1 in CI. Run `flutter test test/features/capture test/routes`, then `flutter analyze`, `flutter test` and `mf check`.

## Risks and Assumptions

- **Two route transitions overlap on arrival:** capture's push and, one frame later, the camera's or the guide's. Over black, this should read as the camera opening. It has not been seen on a device: none is connected today, and the change is to be checked on one before release.
- **A user who wanted to read capture's "Como fotografar" before the first photograph no longer passes through capture.** Accepted. The guide still opens before the first camera (SPEC 0142), and the camera carries the same help.
- **Assumption:** every caller of `/capture` without an extra means "take a photograph now". The five callers above are all there are today.
