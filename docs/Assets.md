# Asset register
| Resource | Origin | Use and obligations |
| --- | --- | --- |
| District, vehicles, player, NPCs, signs, props | Original procedural meshes and Godot labels in src/models.gd and src/district.gd | Pre-production models created for this project. No imported game assets. |
| Character motions and signals | Original pivot animation in src/game.gd | Test animation. Replace with authored rig and transitions for production. |
| Whistle, steps, radio chirp, button and horn waveforms | Generated offline by src/sound.gd | Original synthesized effects. Horn generator is available, no full traffic soundscape yet. |
| Case files, names, script, localized text and radio scenarios | Original fictional writing in data and src | No real person records or database connections. |
| Browser stills | Godot renders made with tools/stills.gd | Same provenance as scene assets. Browser UI uses system fonts. |
| Barlow Condensed Bold | Barlow Project Authors, bundled from installed Barlow font package | SIL OFL 1.1. Include fonts/OFL.txt. |
| Noto Sans Regular and Noto Sans Devanagari Regular | Google, bundled from Debian fonts-noto-core | SIL OFL 1.1. Include fonts/Noto-notice.txt. |
| Engine | Godot 4.8, external runtime | MIT. See NOTICE.txt. Include engine and bundled dependency notices when shipping binaries. |

No voice performances, proprietary logos, stock music, paid asset packs or external AI services are bundled. Review branding, fonts, dependencies and future assets again before commercial distribution.
