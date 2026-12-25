# Development tracker • 0.13
| Area | Verified in this slice | Next acceptance gate |
| --- | --- | --- |
| M1 foundation | Godot boot, fixed block, exterior and walk-in station, desk, movement, camera view switch, controller logic | Test multitouch on hardware, roofs and corner collisions. Custom appearance, facial animation and further motion capture work. |
| M2 traffic | Straight left-side approaches, queues, all-stop clearance, ambulance, whistle and scoring | Add AI lane turns, realistic vehicle variety, dispatch incidents and independent driver tests. The player can drive the station SUV. |
| M3 investigation | One authored case with ten cards, correction, three CCTV stills, alibi, optional lab comparison, links, permission, custody and review | Deeper questioning and confrontation, suspect pins, player-authored timeline, custody animation, asynchronous forensics and reusable chapter adapter. |
| M4 opening | A short connected path and cliffhanger. Illustrated mobile case companion. | Conduct first-time player sessions. Record where people get lost and time to first valid deduction. Expand only with distinct investigation beats. No 30–45 minute claim. |
| M5 city | One expanded block with chapter lighting, surface shading, short foot patrol loops and five new sites. One seeded side call after review. | Replace temporary scenery, give citizens schedules, build a district transition with a measured streaming budget. Add functional lighting, weather and original ambient audio. |
| M6 campaign | Opening case, 11 shorter dossiers, proof review, four decisions, three endings and six performance ranks | Promotions with assigned duties, a longer story calendar, full relationships, 40–50 missions, 60 side missions, separate modes. |
| M7 release | PCK generation and local checks. Android preset prepared. | Release signing and AAB, physical device benchmarks, controls and safe areas, crash recovery, accessibility, legal and store review. No monetization implemented. |

## Next playtest
Give five new players the mission without explaining the clues. Record their first theory, what made them change it, and any prompt they miss twice. Check that Expert players can explain how they eliminated a false account. A successful run should reflect reasoning. If users guess links by combining everything, redesign the board before adding districts.

## 0.3 update

Implemented in the Android test branch and CPU-tested in Godot: seal rotation and transcription, fragment comparison, three scrub-enabled camera excerpts, evidence-specific interviews, bike inspection and slip recovery, diary, map pins, persistent controls, investigation-only slot, signal heads and a new seeded relief call. Remaining work includes native device profiling, more natural motion transitions, higher-detail face and vehicle art, independent driving, intersection turns, larger districts and longer branching chapter missions.

## 0.4 update

- Implemented a single drivable patrol SUV, 4 linked roads around the block, night assignment 42, evidence review and a separate checkpoint. Tweaked turn anticipation, toe-off and elbow swing. NPCs check space near the patrol car.
- Next up are door and seating animations, believable faces and clothing, AI turns onto the perimeter, better route guidance and higher-detail storefronts. Traffic still loops on two axes. Camera occlusion, foot sliding and collisions need manual review.
- Validate landscape touch layout, backgrounding, frame pacing, GPU load during night lighting and save recovery on Android hardware. Neither a sustained 30 FPS nor full campaign length has been established.

## 0.5 field release

- Implemented a new field task between the initial deduction and proof review for all eleven follow-up chapters. Added independent practice, first-person evidence aisles, audio matching, ledger comparison, four multi-round witness scenes, a clinic transfer and a decision-dependent closing sequence.
- Pre-production limits include a compact single district, generated models, short story chapters, limited facial movement, no character creator, no recorded voices, no passenger or door animation, no streamed districts and no full NPC schedules. The shed is a separate search space. The driving mission tracks passenger state without seating a passenger model.
- Next validation requires physical Android access, fresh player sessions and longer campaign playthroughs. Test handling in traffic, phone interruptions, performance, readability, accessibility and long-session memory. Release signing, AAB and store review remain open. The target of 40–50 main missions and 60 side missions remains open.

## 0.6 gates

- Implemented six parallel career checkpoints, three hints per posting, field time, distinctions and recurring duties. Validate retention and variety with real players. Expand beyond six repeatable mechanics.
- Implemented distance-driven stance and separate sprint movement. Review arm intersections, harsh turns and kerbs on the target phone. Facial acting, animation capture and production-quality environment art remain open.
- Added unsigned bundle export and structural inspection. Pending release identity, protected owner signing, upgrade path, Android installation and real device frame, heat and battery measurements. No distribution approval or 100-hour playtest.

## 0.7 gates

- Added a playable welfare check, three-person comparison, private response choices, career code transfer and motion refinements. The repeated calls still use a small set of templates. A 100-hour campaign remains unverified.
- Verify the clipboard, camera framing, prolonged play, safe areas and save integrity on physical Android devices. Check app restart with an interview in progress. Review facial motion, shadow cost and running turns on low settings. Carry out timed sessions with new players.
- Keep the old test application installed for access to its saves. Future test builds can use SN-C1 for career only. Store release and commercial approval remain pending.

## 0.8 field test
- Verified locally with Godot 4.8 GL Compatibility captures and the headless suite. Compare fixed market views in daylight and at night, station approach, junction and waiting hall interviews. Check atlas regions, lighting reset, face rig and pole clearance in playthrough.gd.
- Remaining visual work includes full-depth retail interiors, close-profile skin and hair, more faces, garment deformation, smoother car bodywork and distant building variety. Test transparent canopy cost and texture memory on Android hardware, with shadows on and off. Desktop captures cannot establish a device frame rate.

## 0.9 movement and evidence review

- Implemented the station workstation and pharmacy export in case 17-A. Covered remote access, saving, weak frames, playback, returning to the investigation and older checkpoints.
- Added a 60 Hz gait trace, contact and cadence limits, simulated touch steering, second-finger sprint, braking, reversal, mirrored layouts and focus-loss checks.
- Pending field tests on Android for pad reach, handoff during quick turns, frame timing and camera clipping near doorways. Compare procedural movement with licensed motion capture. Later camera leads need their own authored scenes. Longer investigations, full-length campaign testing and commercial release gates remain open.

## 0.10 on-foot control

- Added a jog between walking and sprinting, direction-aware steering, pivot steps, jump carry and third-person camera recovery. The station, market and surrounding district use the new controller. The vehicle and separate indoor investigation scenes keep their controls.
- Covered cadence, high-speed direction changes, lateral motion, jump apex, landing, camera recovery and desktop paces in the movement suite.
- Next test the ring distances on physical phones and tablets, assess pivot contacts on sloped terrain and compare with licensed motion capture. Hardware frame times and touch latency remain unmeasured.

## 0.11 officer animation and pursuit camera

- Six retargeted player loops, speed-blended grip, knee deformation and a different pose for takeoff and landing. Third-person view gradually follows a sustained run. Manual look and a stored free-camera preference remain available.
- Regression scope includes wraparound, hand shape, knee uniform, boot contact, direction stability at three tick rates and saving the camera option.
- Pending device playtests for thumb reach, comfort through U-turns, frame pacing and shader compatibility. Check clipping at the belt and extreme knee bends. Indoor scenes and NPCs do not yet use the retargeted motion library.

## 0.12 • Sector 17 on foot

- Built and inspected in desktop Godot. Officer vest and boots, projected balcony strips and roof silhouettes, thumb controls, camera clearance and a ground contact pass. Reuse the market walkway as the comparison route.
- Automated checks cover changing pace on level pavement, mirrored action rectangles, pad return and upward lens clearance. Test on slopes and steps after adding ground probes. Check first-person and chase views in narrow lanes and test Hindi labels at multiple screen densities.
- Open work includes articulated fingers for interactions, facial performance and hair, smoother transitions in tight pivots, varied shop interiors and parked traffic. Profile fill rate and memory on 4 GB hardware. Long campaign and store gates remain open.

## 0.13 • On-foot animation

- Replaced the playable officer's three upright travel cycles and added a last step after release. Regression tests sample the ankle, knee, wrist and torso in the rendered rig hierarchy at 30, 60 and 120 simulated updates per second.
- Next check physical touch response and diagonal reversals in tight spaces. Sample stops on slopes and steps before extending terrain. Review hand contact with the vest and shoulder motion in close views. Pedestrian cycles, crouch, facial performance and the campaign remain separate work.
