# Asset register
| Resource | Origin | Use and obligations |
| --- | --- | --- |
| District, vehicles, uniforms, body profiles, signs, props | Original procedural meshes and Godot labels in src/models.gd, src/district.gd, src/cruiser.gd and src/night.gd | Pre-production models created for this project. |
| art/faces.jpg and art/shops.jpg | Original AI-generated fictional facial and shop texture sheets created for this game with OpenAI image generation. Compressed locally for offline use. | Four face regions projected on the CC0 head mesh and four shop regions used behind geometry. Review likeness, texture artifacts and commercial clearance before release. |
| Street trees, clouds, fabric and shop trim | Original GDScript and shader work in src/canopy.gd, district.gd, leaves.gdshader, sky.gdshader and fabric.gdshader | The leaf texture is generated once per district from a fixed local seed. |
| Launcher icon | Original fictional shield and magnifying glass in icon.svg | Drawn for this project. |
| Head and hand anatomy | [MakeHuman base.obj](https://github.com/makehumancommunity/makehuman/blob/master/makehuman/data/3dobjs/base.obj), source blob d26635e9326e3cca30778fd7b9c00062b03cce09. The header records the September 2020 CC0 release by Data Collection AB, Joel Palmius and Jonas Hauquier. | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Extracted, reoriented, triangulated geometry stored in data/anatomy.json. Vertex colouring, fingers, eyes, hair and uniforms are adapted in code. |
| Character motions and signals | Original hierarchy, two-bone foot solver, procedural jumps, NPCs and traffic signals in src/locomotion.gd | Combined with the following tracks on the officer. |
| data/officer_motion.json | [Universal Animation Library by Quaternius](https://quaternius.com/packs/universalanimationlibrary.html) | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Six clips retargeted to the officer. NOTICE.txt carries the credit. |
| Officer trousers and hand grip | Original garment, deformation and grip shapes in models.gd and trousers.gdshader | Hand shape derived from the CC0 base geometry above. |
| Whistle, steps, radio chirp, button, engine and horn waveforms | Generated offline by src/sound.gd | Original synthesized effects. The engine loop changes pitch with speed, no full traffic soundscape yet. |
| Case files, names, script, localized text and radio scenarios | Original fictional writing in data and src | No real person records or database connections. |
| Browser stills | Godot renders made with tools/stills.gd | Same provenance as scene assets. Browser UI uses system fonts. |
| Barlow Condensed Bold | Barlow Project Authors, bundled from installed Barlow font package | SIL OFL 1.1. Include fonts/OFL.txt. |
| Noto Sans Regular and Noto Sans Devanagari Regular | Google, bundled from Debian fonts-noto-core | SIL OFL 1.1. Include fonts/Noto-notice.txt. |
| Engine | Godot 4.8, external runtime | MIT. See NOTICE.txt. Include engine and bundled dependency notices when shipping binaries. |

No voice performances, proprietary logos, stock music, paid asset packs or external AI services are bundled. Review branding, fonts, dependencies and future assets again before commercial distribution.

## 0.5 additions

The in-engine rail shed, lockers, impound details, sealed cargo, hearing room, wardrobe and face variants use original geometry in src/shed.gd, src/hearing.gd and src/models.gd with the recorded CC0 anatomy source above. Operations, closing scenes and translations are original fiction. The music in src/score.gd and the bell motifs in src/chimes.gd are original synthesized waveforms. The edited preview uses local engine footage and the original score. No external audio, images or new model downloads.

The waiting hall, transit signs, travel bags, face blend, gestures and contact shadows are original procedural additions. The blend uses the CC0 head geometry credited above. The bilingual passenger accounts in data/travellers.json are fictional.

## Officer motion source

The input is a [resampled GLB](https://github.com/Seyamalam/blood-league-kickoff/blob/main/public/assets/vendor/quaternius/universal-animation-library.glb) containing Quaternius clips. The [accompanying license](https://github.com/Seyamalam/blood-league-kickoff/blob/main/public/assets/vendor/quaternius/LICENSE-ANIMATIONS.txt) identifies the creator and CC0 dedication. Git blob 4fccf561b9b2ef73f611efe21981ef8739080065. SHA-256 4c748767741a3e495d89667b9a218b690ba9810b9517a12e960780e3ca72c4e9.

The offline conversion uses A_TPose as the reference and extracts Idle_Loop, Walk_Loop, Jog_Fwd_Loop, Sprint_Loop, Crouch_Fwd_Loop and Crouch_Idle_Loop. It changes coordinate axes, rescales spine and limb motion, aligns the right foot contact, filters and quantizes 32 samples per loop. Only the derived tracks ship. The source mannequin and unrelated animations are excluded.

With NumPy and SciPy installed, run `python3 tools/bake_officer.py /path/to/universal-animation-library.glb /tmp/officer_motion.json` and compare the output with data/officer_motion.json. The converter requires the matching file because it uses that rig's joint indices.

## Sector 17 apartments, field test 0.12

`art/sector.jpg` is a new AI-generated four-tile elevation atlas created for this project with OpenAI image generation on 25 December 2026. JPEG conversion, mipmaps and the depth profiles in `src/balconies.gd` are project-specific. The shutters, signs and balcony contents are decorative. Review incidental text and texture reuse before any public release. The vest, boots and touch symbols are procedural project geometry and vector strokes.

## Patrol stride • 0.13

The travel tracks in `src/patrol_stride.gd` and gather step in `src/last_step.gd` are authored in the project. Standing, crouched idle and crouched travel still sample the credited Quaternius tracks. The original six-track archive remains intact for the conversion tests and reference. No additional external animation assets were imported.
