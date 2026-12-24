# Technical design
The public repository returned zero branches, size zero and HTTP 409 for main before development. No inherited engine, assets or license were found. Godot 4.8 and GDScript with the Compatibility renderer give the small team a locally testable 3D project and an offline mobile path. Use native UI and scalable fonts, no external runtime services.

## Boundaries
The scene composes a procedural district, third-person controller, UI, traffic simulation, audio and a pure case state machine. JSON holds localized evidence, dialogue actions, proof conditions, positions and mission text. The case model alone grants authority, commits outcomes and awards scores. Player-created edges are unordered and reversible before approval. Choices must be persisted separately from inferred facts. Checkpoints rotate to a backup. Unknown versions and invalid references must fail closed.

Static repeated scenery is grouped by mesh and material. Movement and intersection occupancy use fixed ticks. Separate approaching and committed vehicles, with an all-red clearance stage. Keep vehicle count bounded. Camera queries shorten the boom at obstacles. The minimap uses the same world coordinates as interactions. Pause the simulation behind case screens. Capture real render frames for inspection. Never extrapolate software-rendered desktop timing to Android.

## Expansion
Move the authored block into addressable cells with shared portals. Load neighbours asynchronously, sleep distant actors and persist incident seeds and entity IDs. Profile geometry, draw calls, physics and save stalls on physical 4 and 6 GB devices before adding crowds. Target 33.3 ms frame time at 30 FPS, optional 16.7 ms at 60. Measure 20 minutes warm with traffic, low battery, interruptions and restore. Compare shadow distance, resolution, ETC2 textures and baked interiors. Require reproducible saves, graph reachability tests and bilingual UI checks for each new story pack.

## Field test 0.2

The game loads data/season.json separately from the first case. Each row has three ordered lead records, a follow-up record, a two-letter citation, an explanation, three hints and optional interview and decision branches. A string answer opens the digit pad. An array with a numeric first element selects an option by zero-based index. An array beginning with letters requires a pair (unordered) or an event sequence (ordered). Keep IDs stable when revising packs. Update the independent solver fixtures and both translations. Do not reorder released episodes without migrating saves.

The first case's final phase remains intact while an episode is active. The season stores the chapter index, found sites, hint count, errors, stage, choices and accepted report citations. Stage 0 collects leads and tests a hypothesis. Stage 3 requires corroboration. Stage 1 waits for an ethical choice. Stage 2 permits advancing. An active property call takes temporary priority. Earlier v1 saves without a season load as an empty season. Android test packages use separate storage. Rank is a fictional compressed score preview. It confers no actual real-world rank.

The character rig shares cached head and hand geometry and merges rigid meshes per joint. The ankle target follows a distance-based cycle and the knee is solved for two equal-length limb sections. Ankle orientation compensates for the thigh and knee. Air, sprint, lean and crouch use blended offsets. NPC gait evaluation is distance-limited. Surface shading is applied after static batching. Three authored light states follow chapter time, without a continuous weather simulation.

## 0.3 investigation update

The app uses checkpoint schema 2. At read time the loader normalizes schema 1, keeps already closed files closed and allows an old custody checkpoint to resume at recovery. This is a data migration for saves in the same application directory. No Android app-private files are read across installations.

The rendered tag and three physical comparison profiles use a common piecewise edge in src/exhibits.gd. Tag and lab checks, frame selection, evidence presentation and driver responses precede receipt of cards. The officer checks one of three original bike meshes in src/yard.gd. Bagging is a separate checkpoint from recovering the frame. The evidence and statement tables live in data/shift.json. Keep the marked number and warranty string consistent when editing the recovery table. The CCTV is a reconstructed sequence with three explicitly separated time windows.

src/relief.gd generates a three-route manifest deterministically from the saved seed. One wrong row shares the emblem, the other shares the minute. The intersection of the two predicates yields a unique delivery desk. Packet labels include close alternatives. Completion resumes the suspended chapter. The generator and site IDs are part of the checkpoint contract. Increment the save version or migrate old seeds before changing them.

## 0.4 driving and patrol

The game owns one Drive controller and one SUV built by Cruiser. Movement integrates a bicycle steering model on fixed ticks. An oriented footprint samples the road mask and checks projected bounds against traffic. Disembarking checks nearby geometry, pedestrians, vans and traffic. The body collider is active when parked. Beacon, engine pitch, suspension tilt and tyres are visual or audio responses to the simulation. No rigid body crash simulation or damage is implemented.

Night patrol loads localized records from data/night.json. Arrange the detachable features from one saved variant. Review tests those same features and the submitted evidence pair. Restore validates ordered milestones and unique record IDs. Version 2 saves accept an absent night dictionary for earlier cases. Night files use night42_<slot>.json. Position and speed intentionally reset on load. Mirrored driving controls reuse the saved hand preference.

## Chapter operations • 0.5

The index in data/operations.json matches the index in data/season.json. Entries supply a site, mode, title, brief and hint. Desk entries use two four-row tables and two zero-based row indices. Witness entries supply the actor palette and rounds in the order line, correct zero-based response index, three prompts and feedback. The strings use English and Hindi separated by a vertical bar. All episode content runs locally.

A successful inference enters stage 4. The steps array stores unique authorized cargo seals, ordered witness progress or passenger and exposure state. Returning from the field clears steps and enters stage 3 for proof review. Older stage 3 checkpoints remain valid. Stage 1 records an ethical decision where applicable and stage 2 closes the report. Practice uses a transient state with no past reports. All checkpoint writes are skipped there.

The shed and interview room are short-lived local scenes outside the district bounds. The shed uses a constrained aisle and camera, with a flashlight and angular inspection selection. Freeing the scene restores street camera behavior. The chime comparison uses the same pulse timing for sound and bars. A separate sixteen-second score runs in selected scenes. The headless runner tests its playback explicitly, with automatic playback reserved for graphical sessions.

## Career and movement • 0.6

Career coordinates the UI and world under src/game.gd. Service generates from profile seed, branch and completed count. Keep the order of random draws and site tables stable within career schema v1. Migrate or preserve old generation before changing it. data/careers.json holds six bilingual briefings, title pools and ordered hint ladders. Keep six entries per title pool. Case v2 accepts missing career fields for older saves. A separate career file stores only counters, checkpoint steps, verified seals, penalties and twelve recent reports. World poses and queues reset on load. Field time excludes sheets, loss of focus and idle time beyond twenty seconds.

Locomotion uses distance travelled in actor space. During stance the intended ankle moves back along local Z by the distance covered. The swing uses shorter contact at running speed. Hip orientation is accounted for before solving the two rigid leg segments. These feet do not sample uneven ground. Acceleration, torso counter-rotation, turning, impact recovery and blinking are procedural.

## 0.7 compatibility

The Missing Persons generator appends draws after determining the route. Career schema v1 permits a six-bit interviews field only at the welfare stop. Each index uses one bit for the ticket and one for the counter. A case remains pending until the approved response. The waiting hall owns a separate visual officer, people and lighting, released on exit. Street physics remain paused. The head mesh now has a small procedural jaw blend for speech gestures, with no voice or lip sync.

SN-C1 carries the career dictionary as JSON plus a truncated SHA-256 checksum to catch accidental copy errors. It is plaintext, unauthenticated and unsuitable for competitive scores or purchases. The transfer reader accepts a maximum of 8192 characters, validates progression, shows a preview and rechecks the destination before saving. Slots containing a primary, temporary or backup file are excluded. Clipboard access is user-initiated. Keep a private copy outside the app.
