# Field test 0.1 • test record

## Executed

A clean archive of local gameplay commit 15cee42 was extracted into a separate directory on Linux. The editor reported Godot v4.8.stable.official.6b1d9928d. The full tools/check.sh command exited successfully with no errors or warnings in its output. All 188 checks here are automated assertions. They do not represent 188 manual test sessions.

| Check | Observed result | Scope |
| --- | --- | --- |
| Python content validation | 10 reachable clues | All declared prerequisite references, bilingual pairs and proof endpoints checked for this pack |
| GDScript regression | 100 passed, 0 failed | Three difficulties, link requirements, blanket-link rejection, order, custody, score, wrong report, hint cap, corrupted primary recovery, traffic and property generation |
| Junction | 56 east/west and 50 north/south passages in each 120 s run | 30 and 60 simulation steps per second, straight lanes, alternating control, no overlap under test; additional pedestrian stop and restart |
| Property generator | 500 seeds inside one regression check | One exact match per item, mismatch penalty and no duplicate reward |
| Scene playthrough | 88 passed, 0 failed | Controller calls for two fingers and walking to the desk, collision, simulated button signals, traffic progress, interviews, footage, case closure, save and reload, property call and Hindi toggle. Later locations use direct placement to isolate interactions. |
| PCK | Exported under Android preset and booted headlessly for eight frames with desktop Godot | Includes both JSON files and bundled fonts. No APK runtime verification. |
| Render | 1280 × 720 Godot Compatibility on Mesa llvmpipe | Captured title, station, desk, junction, market, camera, board and Hindi screens. Rigid-part merging reduced observed junction draw calls from 1,424 to 426. Software renderer warned that V-Sync mode could not be changed. No mobile FPS claim. |
| Browser case | Desktop WebKit GTK, scripted UI actions at landscape and portrait sizes | Observed language switch, rejected request, board and final review. Repeated the final flow at 390 × 780 with the relevant CCTV frame visible. Chromium executable was unavailable. The optional Playwright script is unverified. |

## Reproduction and open risks

- Use bash tools/check.sh from a clean project directory. For render inspection, run the following from the project root under a graphical desktop. A separate data directory avoids touching live saves.

~~~sh
mkdir -p build/frames build/temp-data
XDG_DATA_HOME="$PWD/build/temp-data" CAPTURE_DIR="$PWD/build/frames" godot --audio-driver Dummy --fixed-fps 30 --script tests/capture.gd
~~~

- The first accelerated scene test quit with a WAV playback warning. Stopping effects and waiting for the dummy audio mixer to drain produced a clean exit. Long-session memory use remains unmeasured.
- A first post-case save test rejected JSON numeric indices after reload. Normalizing bounded integral indices fixed the failure. Resume is in the playthrough suite.
- The Android debug export was attempted and failed at setup. The local machine lacked Godot Android templates, Android platform-tools, configured JDK and debug keystore. The proposed Actions workflow has not been executed. GitHub rejected initial file creation with HTTP 403. No files were pushed.
- No physical phone testing. Check notches, two-finger release, button reach, app suspension during autosave, heat and audio interruption. Perform independent walk-throughs and measure real completion time. Inspect boundary walls, vehicle proximity, clipping around pillars and line-of-sight for prompts. The current collision model is simplified. The custody scene uses a confirmation and a textual handover. The animation, detailed faces, road geometry, living pedestrians and soundscape need production passes.

## 0.2 regression suite

tests/season.gd runs a separate headless Godot session. It checks the opening Expert route through adaptive hints, intermediate saves, all eleven follow-ups, all five incorrect pairs for each hearing, reversed pair entry, every interview checkpoint, recovery after question and citation, report tampering, score gates and three verdicts. It positions the player near each lead to check proximity. It does not pathfind between sites. It samples ankle height against a flat surface for idle, walk, sprint and crouch. The test yields while the dummy audio queue drains before freeing the scene.

tests/showcase.gd captures inspection stills with CAPTURE_DIR set. tests/reel.gd renders a fixed 24 fps rig study followed by a third-person joystick segment. These captures use the desktop Compatibility renderer. They are not Android frame rate measurements. Remaining manual checks include device thermals, safe areas, native touch gestures, daylight transitions, pedestrian intersections, dialogue cropping and playtest difficulty.

## 0.3 checks

The extended playthrough exercises tag rotation, transcription mistakes, interrupted footage, a weak frame, an irrelevant challenge, a verified reply, laboratory comparison, an incorrect bike, an opened seat, sealed evidence, control persistence, independent special-case saves, map pins and light states. tests/relief.gd evaluates 1,000 seeds for uniqueness, rejects premature and duplicate submissions, checks replay scoring and plays a radio call while an existing chapter is suspended. These are simulations, not device sessions. tests/preview.gd captures a scripted selection of actual in-engine views using a fixed time step and setup state between shots. The recording is silent and does not measure mobile performance.

## 0.4 verification

Run bash tools/check.sh. The additional tests/patrol.gd suite simulates touch events, focus loss, a complete loop under steering control without surrounding traffic, separate traffic and road guards, and evidence play using scripted site positions. It covers all three van layouts and both outcomes. Scene automation cannot prove usability, device performance or safe real-world driving behavior.

To inspect the 3D views, create an empty CAPTURE_DIR and use a disposable XDG_DATA_HOME. Run Godot with --audio-driver Dummy --fixed-fps 30 --script tests/patrol_capture.gd for stills or --fixed-fps 16 --script tests/patrol_reel.gd for a staged sequence. The reel sets the car position, simulates input and skips records to show the depot. Rendering speed is unrelated to physical phone performance.

## 0.5 campaign regression

Run bash tools/check.sh using Godot 4.8. The runner rejects engine script errors and missing completion lines. tests/season.gd exercises the opening state through the final hearing, every operation, checkpoint restoration, unsupported exhibits and alternate verdict logic. The test positions the officer, car and camera at selected sites. The alternative outcomes use state fixtures after testing the gameplay route. tests/operations.gd checks the Hindi practice flow, rejected records, mirrored input, room cleanup, beacon penalty, music and save isolation.

For a visual check, set CAPTURE_DIR to an empty folder and XDG_DATA_HOME to a disposable directory. Run godot --resolution 960x540 --audio-driver Dummy --fixed-fps 30 --script tests/ops_capture.gd. The separate tests/ops_reel.gd uses 16 fps and emits numbered JPEGs plus score.wav. It stages the field assignments for a short edited video. These checks do not measure Android frame rate or prove physical device compatibility.

## 0.6 test design

Run bash tools/check.sh. tests/career.gd independently checks generated text and selections across 12,000 dispatches, including matches, clock corrections, financial arithmetic and seal ranges. It simulates progression by advancing the model. Separate scene checks position the officer at sites, simulate real queue ticks and interact with the 3D shed. Checkpoints, error scores, rejected submissions, recovery, background time and a synthetic crossing of the 100-hour counter are covered. Synthetic progression does not measure play duration, fun or physical travel to all destinations.

The movement checks sample steady walk and sprint on a flat plane. They compare local ankle displacement during stance with each frame's travel. The capture scripts use isolated test profiles, set up positions and evidence states, and include a tracked animation shot. Only run with disposable user data and CAPTURE_DIR. Review actual hardware input latency and frame pacing separately.

South depot review renders a rotating inspection bay with three or four vehicles. Compare the six marks in both languages, including a bay-only difference. The same data supplies the accessible text and the mesh selection. Steady walk and run checks now also verify head rotation preserves the neck anchor. Bundle QA looks for the payload in base or the install-time module, then checks the game scripts and architecture libraries separately.

## 0.7 checks

The career suite includes all six postings and a generated sample of 12,000 jobs. It verifies a unique full match with two matches per attribute in every sampled welfare case. It exercises the movement pad, background reset, wrong-person penalty, interview isolation, checkpoint reload, a blocked disclosure and a single final reward. Transfer tests cover malformed, incomplete and wrong-slot input, protected destinations and restoring a second profile. A separate isolated X11 run used simulated touchscreen presses to copy a Crime Branch checkpoint, preview the clipboard in a fresh Hindi slot and resume at clue one. This does not test Android clipboard behaviour.

For the staged video use a new disposable XDG_DATA_HOME and an empty CAPTURE_DIR, then run Godot with --resolution 896x504 --fixed-fps 20 --audio-driver Dummy --script tests/welfare_reel.gd. Some journeys are cut by setting positions. Walking, sprinting, the hall and the interview use the in-game systems. Do not infer real-time performance from a fixed-step render.

## 0.12 market patrol • 25 December 2026

Godot 4.8 stable, desktop Compatibility renderer, Mesa llvmpipe. Testing used isolated user data. Simulated screen events and fixed-step rendering measure game logic and poses. They do not establish Android input latency or frame rate.

- Run `godot --headless --fixed-fps 60 --script tests/movement.gd` after import. At 6.05 m/s the largest sampled knee rotation between 60 Hz updates went from 17.96° to 16.94°. The 3.38 m/s run changed from 15.19° to 12.94°. These are continuity measurements, not a realism score.
- A separate accelerating run measures the ankle node in world space during consecutive planted samples. 43 samples were within 1 mm of their previous horizontal position. The measurement excludes heel lift, unplanted turns, jumps and uneven ground.
- For the side comparison start at (9.85, 0, -7.13), facing east. At 24 fps, set forward stick deflections of 56, 88 and 132 canvas units at frames 4, 31 and 62, jump at 80, turn back at 105 and release at 151. The profile camera is a QA view. In normal play use the chase camera and the view toggle.
- At the traffic junction, keyboard movement shortcuts must do nothing while the hand-signal controls own the screen. The playthrough test exercises the shortcuts after the on-foot buttons have been freed.
- Device verification remains outstanding. Inspect narrow-lane camera edges, touch on wide displays, steady-state FPS, heat, saves, accessibility and shop text on actual Android phones.

## Movement comparison • 0.13

The 0.12 profile route above is the reference. Walk, jog and sprint use identical stick distances in the comparison. Turns now have a different rotation rate. Expect paths to diverge slightly after reversal.

At 60 Hz, local ankle peak in a 6.05 m/s sprint changed from 0.443 m to 0.619 m and the wrist sample rose from approximately 1.14 m to 1.31 m. Minimum knee flexion over the walking cycle changed from about 28.5° to 13.5°. The peak frame change in walking knee angle increased from 9.31° to 11.46°, within the existing 13° test limit. The sprint peak fell from 16.94° to 15.06°. These are internal rig measurements on level ground, not motion capture or a user evaluation.

The motion test measures the final node transforms at three simulation frequencies, including toe and heel contact. It also checks pivot anticipation, interrupted braking, final-step clearance and exactly one final-step sound event. Playback on a physical Android device has not been measured.
