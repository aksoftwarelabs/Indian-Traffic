# Indian Cop • City of Secrets
AK Software Labs | Field test 0.13 | Godot 4.8 | English and Hindi

A small offline, third-person investigation set in Suryanagar. Play the first assignment, follow a courier’s missing motorcycle through the market and decide what Malik should authorize. After the review, use Radio to take a lost-property call. The Chapter 2 button starts eleven short investigations with a shared story and three possible endings. This is a compact pre-production campaign. The full-length campaign, city and device targets remain in development. Android 0.13 installs separately. It cannot read the older app's slots.

## On-foot movement • 0.13

Walk at about half of the stick travel. Move to the rim to jog and push beyond it to sprint. Release on a straight stretch to see the last foot gather under the body. Reverse at speed to see the officer look into the pivot while braking.

This field build uses new authored walk, jog and sprint curves for the player. The previous idle and crouching clips remain. NPCs have separate locomotion. The market route and top speeds are unchanged. Keep previous Android builds installed for story and night saves. Only careers support manual transfer through Backup.

## Market patrol • 0.12

Walk east past the cycle shop and tea stall. Start a drag on the movement half of the screen outside the fixed circle to place the stick under your thumb. Use the rim to jog, push beyond it to sprint or tap the runner to toggle sprint. The camera icon switches view. The active control lights up in gold. Use Settings to swap hands. The chase view moves closer at walking pace and widens during a run.

This version adds a fitted patrol vest and taller boots, locks the support foot during changes of pace, updates arm recovery and adds recessed apartment windows and projected balcony edges. Keep earlier Android builds for existing story and night saves. Use Career Mode → Backup to transfer a career to an empty slot.

## Officer animation and follow camera • 0.11

On foot in the district, hold a direction at jog or sprint speed. The camera turns behind Rana while he keeps his course. Drag the look side to override tracking. Release the stick and press again to move relative to the new view. **Menu → Follow camera** switches back to free look and remembers the setting.

Rana uses six adapted Quaternius animation loops, a ground-contact solver, procedural jumps and turns, a continuous trouser mesh and hand grip shapes. The clips are on the player. Other pedestrians and indoor investigation avatars retain the earlier rig. The offline game needs no external animation files.

Keep previous Android field builds installed for story and patrol progress. Career backup and restore instructions are below.

## Movement • 0.10

On foot in the district, push halfway across the stick to walk, to the rim to jog and past it to sprint. Bring the stick back inside to slow down. Tap Sprint to lock the fast pace and Auto to return to stick-controlled speed. On desktop WASD jogs, Ctrl walks and Shift sprints. Crouching limits the pace. The other thumb controls the view independently.

Rana follows a curve through corners, brakes before reversing and carries momentum across a jump. The closer third-person camera eases back after clearing an obstacle. The rig is procedural. Test changes with `godot --headless --fixed-fps 60 --script tests/movement.gd` in a dedicated test profile.

Keep 0.9 installed for earlier story and night saves. For careers, use the backup instructions below. Android field builds install side by side.

## Station CCTV • 0.9

In 17-A, collect the export at the pharmacy, seal it, then enter the police station. Approach the computer beside the duty desk on foot. Select **Use computer → Review CCTV**. Pause, zoom and tag an observation. The board points you back to the desk for replay. Select **Other records** for the alibi and lab. Four later dossiers, the exit scanner and the Missing Persons boarding record use archived observations at the PC. Only 17-A has playable 3D clips.

Keep 0.8 installed for existing story and night saves. Use the career transfer steps below for career slots. The new recording flag is optional in older v2 checkpoints.

## Sector 17 • 0.8

Walk east from the station along the north pavement. The grocery, repair shop, tea stall and chemist use textured backdrops with separate 3D props, awnings and night lights. They are exterior sets. Interviews and the main menu now use textured heads with the existing motion rig. The district uses a shared tree canopy, cloud shader, updated traffic bodywork and camera clearance around lamp poles. This is a visual update. Campaign length and save formats are unchanged.

## A welfare check • 0.7

Open **Career Mode → Missing Persons**. Collect the camera reading, the clock correction and the operator bulletin. In Case file, choose Review. Match a scheduled departure, travel to the destination and check in on foot. In the waiting hall, use the movement pad or WASD to approach people. Talk or E starts an interview. Check the bag, the ticket fragment and the booking counter. Ask what help the person wants before sending an update. An unsupported match or a message outside their wishes costs nine points. No information is sent outside this fictional case.

**Keep your career**. Starting with 0.7, use Career Mode → Backup → Copy career code. Paste the complete SN-C1 text into a private note and check it before removing the app. To restore, copy the text, open an unused career slot, choose Backup → Paste and preview, check rank and destination, then confirm. A transfer includes six postings and recent reports. It excludes campaign saves, night patrol, preferences and exact positions. A 0.6 install has no export button. Keep it installed to keep its private saves.

## Career Mode

Choose a save slot and open **Career Mode**. Tap any branch, read the dispatch and use **Continue duty**. Walk to the marker. Check in on foot. Case file holds the collected notes, three hints and Review. Switch tracks with Career. Your next shift in each track resumes its leads. Loading starts you and the SUV at the station. Junction queues restart.

| Posting | Field work |
| --- | --- |
| Traffic Command | Take the centre, release the requested axis first and clear both quotas. |
| Crime Branch | Collect sightings and check in at the south depot. Review the 3D vehicles, turn to inspect the damage and use Details for text descriptions. A vehicle match leaves the driver unproven. |
| Cyber Crime | Match a posted duplicate to the complaint and account for refunds. |
| Emergency Patrol | Drive the marked route, park within 12 metres of each stop and verify the handover. |
| Forensics | Check the lot and number range. Turn to face a crate in the rail shed and open only authorized seals. |
| Missing Persons | Correct the camera time and any delay, then visit the matched destination for a welfare check. |

Each sixth duty per track is a major assignment. A score of 85 earns a distinction. Service book shows the last twelve reports, promotion gates and time in the field. Rank is shared across the six postings. The first hint is free starting at Head Constable. These are fictional game rules. Duties continue at ACP and past the 100-hour goal. Six repeatable types with 36 titles and variable data do not establish 100 hours of unique content.

## Campaign • 0.5

Choose **New game** to play from First Day on Duty through The Final Duty. **Chapter select** opens any of chapters 2–12 for standalone practice, including plot spoilers. It never writes to a campaign slot. Use **Case file** to get back to the active chapter. In the story, finish the motorcycle report and tap **Chapter 2** to continue.

After the three local leads and first deduction, check the new field assignment. Travel to its site and approach on foot. The fourth source appears after the field task. Present two independent exhibits and resolve the choices. At the end choose **After the review** to see the consequences of your four decisions.

- In the impound and freight shed, use the movement pad and drag the other side to face either row. Torch switches the light. Walk close, face the item, tap Inspect and compare it with your instructions. Keyboard controls include WASD, arrow keys, E and L.
- In the audio room, play the reference and the clips. The bars show the same pattern even with audio off. In the records room, tap a row on each page. In a witness interview, compare the answers with facts you have already collected.
- For a medical transfer, bring the SUV within 12 m of each marked site and exit to make contact. Resume restores progress at the station, including an active passenger transfer. Menu switches the music on or off.

## Night patrol • field test 0.4

Select **Night patrol → New patrol**. Hold Drive and steer with the other thumb. The gold arrow points to the destination, even when the street turns. Follow the asphalt. Hold Brake until stationary before reversing or leaving. Approach each booth on foot. Look for the blue SUV marker to return. Menu → Reset SUV sends it back to the station. Use Case file to reread the three accounts before inspecting the vans. Each new patrol replaces only that slot’s night investigation. Resume starts back at the station with the collected records and decisions.

You can also approach the station SUV during the regular story and tap Enter SUV. On keyboard use F to enter, W to accelerate, A/D to steer, Space or S to brake and R to select reverse while stopped. E exits, V changes the camera, L switches headlights and H toggles the beacon. Esc pauses. Map and Case file use M and B.

## Play

1. Extract the distribution. In Godot 4.8, import the **project.godot** inside IndianCop and press Run Project. The same source can be tried with the Android editor. Allow time for the first font import. No plugins, internet or accounts are required by gameplay.
2. Pick English or हिन्दी on the title screen, select a slot, and start a new game. Select Casual for the fewest evidence links. Starting a new game writes over the active slot. Autosaves restore at the station. An unfinished traffic assignment restarts.
3. Walk straight through the station doorway to the desk. After the briefing turn around, head southeast and stand at the centre of the crossing. Release each road long enough for three vehicles. Check the ambulance indicator. The automatic clearance delay prevents the two streams from starting together.
4. Go northeast and listen to Naina. Walk along the shopfronts, visit dispatch to the south and check the records terminal in the station. Revisit people after collecting new evidence. The map shows landmarks. Important objects have proximity prompts.
5. Open Case file. Tap any card to read it, then another to add or remove a connection. Use the timeline for statements and times. Select only the required number of connections. Ask for authorization, serve it in person, then report to the desk. The final decision is yours. Forensic comparison is optional.
6. After review, call up Radio. Inspect the found item, interview all three claimants and locate the one whose account matches both attributes.

7. Finish the optional call or go directly to Chapter 2. Visit all three leads in any order. Tap the name, ask a question where available and record the statement. Story opens the file again. Review findings unlocks the number pad, evidence sequence or hypothesis menu. Hints adapt to missing records and the current step.
8. Read the new exhibit. Tap two letters that support the review question and file the pair. Reports contains earlier rulings. Four decisions and the quality of the file determine the outcome. The compressed rank track is fictional. No real records or law enforcement databases are used.

Touch uses a floating movement area in the lower left and right-hand drag to look. Menu swaps sides. Sprint and crouch are toggles. View switches perspective. Use the context button near a person or object. On desktop use WASD, mouse drag, Shift, C, Space, V, E, B, M and Escape. Traffic uses 1 east/west, 2 north/south and 0 all stop. In menus, click Back to return.

## Included materials

For a GitHub checkout, open project.godot in the repository root. The sibling Builds and History folders below apply only to the separately packaged ZIP.

- docs/Design.md describes the district and 12-chapter story direction. docs/Technical.md describes system boundaries. docs/Backlog.md and docs/QA.md distinguish current evidence from future work.
- NOTICE.txt and docs/Assets.md cover the assets. Keep the bundled font notices.
- The distribution includes a sibling Builds directory with a Godot resource pack. Use Godot 4.8 with the command below. A PCK requires a compatible runtime. It cannot be installed as an APK.
- The sibling History directory holds a Git bundle. Restore the development history in a fresh directory using the second command. The working source is already included.

~~~sh
godot --main-pack Builds/IndianCop.pck
git clone History/IndianCop.bundle IndianCop-with-history
~~~

## Development

From the project directory, run the following with Godot 4.8 and Python 3. The automated test uses its own slot. Keep actual user saves out of test directories.

~~~sh
bash tools/check.sh
godot --headless --export-debug Android build/IndianCop-debug.apk
~~~

For the second command, install matching Android export templates. Configure JDK 17, Android platform tools, SDK platform 36, build tools 36.1.0 and a local debug keystore in Editor Settings. The Android preset uses prebuilt templates, arm64 and x86_64, landscape and no internet permission. Consult the [official Android export guide](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) and [Android editor guide](https://docs.godotengine.org/en/stable/tutorials/editor/using_the_android_editor.html). The [Field test workflow](https://github.com/aksoftwarelabs/Indian-Traffic/actions/workflows/field-test.yml) builds a debug APK after the tests. Open a successful run and download IndianCop-debug from Artifacts. Extract the ZIP before installation. Use a disposable device or profile and expect changing debug certificates between CI runs. Keep release keys separate.

### Unsigned bundle

For the release packaging check use a clean checkout after running the tests. Install the matching android_source.zip template as well and run `bash tools/bundle.sh`. This exports the Android Bundle preset to build/IndianCop-unsigned.aab and checks the ZIP, game payload, two native architectures, absence of signature and ELF load segment alignment. This provisional package ID needs owner confirmation. Keep the upload key out of the repository. Internal device and upgrade testing, signing, Play checks and release approval remain outstanding.

## Case variants

~~~sh
python3 tools/casepack.py data/shift.json --fork data/auction.json
python3 tools/casepack.py data/auction.json
godot -- --case=auction
~~~

Edit the copy before launching. Use a unique identifier and keep the en|hi string pairs. Each location holds x, z and display name. Each evidence entry holds local time, category with confidence, title and observation. Each action holds question, resulting evidence ID and all prerequisite IDs. The validator checks reachability and localization fields. Keep one Casual pair, two Realistic pairs and two additional Expert pairs. The current district adapter assumes the original site IDs, a motorcycle, a camera clue called film, a complaint called bike and a driver as the eventual subject. New types of case, new locations, cinematics and chapter sequencing require adapter work. The tool supports variants of this structure.

## Offline browser case

The separate HTML build is an illustrated adaptation of the main investigation using stills from this scene. Open the saved file in a JavaScript-capable browser. It has a single independent save if local storage is available, one simplified traffic decision, and two required links. It omits locomotion and the radio side case. To regenerate from the Godot project on a graphical desktop, use the following.

~~~sh
mkdir -p build/stills
STILLS_DIR="$PWD/build/stills" godot --audio-driver Dummy --fixed-fps 30 --script tools/stills.gd
python3 companion/pack.py build/stills build/IndianCop-Case17.html
~~~

The companion source contains placeholders until packed. Browser content is local. It embeds neither third-party scripts nor trackers.

## Field test 0.3

To try the investigation straight away, choose **Investigation only** and **Start inquiry**. This runs 17-A at Realistic difficulty with an independent checkpoint per slot. It skips traffic and does not award traffic XP or launch the season. Choose **New game** for the connected story and junction duty. This Android test package installs separately from 0.2. The two apps have distinct private saves.

- Rotate the tag by dragging or tapping Flip. Check both faces, then log both marks. At the terminal, compare each torn edge with the rail fragment. Use Separate to see the profiles.
- The camera has three short excerpts with time gaps. Play or scrub, pause, then tag the clearest frame. Record only what you can see. Both the witness and the driver can respond to particular cards. Realistic and Expert require a recorded reply from the driver.
- After the order, compare the bikes in dispatch with the warranty, check the frame, try the key and collect the slip. Report to Malik. The case diary tracks the opening case. Reports inside Story tracks the later reviews.
- Open Radio after 17-A to take The Flood List. In story mode use the 17-C button on the lost property screen, after completing any active 17-B call. The packet case pauses the active chapter. Replay uses a new seed and gives no extra XP.
- Select a map pin for a direct bearing, or Follow current case to clear it. Pins do not calculate walkable paths. Settings persist for handedness, camera speed, language, shadows and frame cap.
