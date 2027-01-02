# Meridian · First Light

**0.9.16 development preview** · [Godot project](godot/) · [Five-mission browser demo](tech%20demo/) · [Builds](https://github.com/patha325/Meridian/actions/workflows/test.yml)

The new Godot project explores one question. When the signal changes every time you transmit, what would it mean to answer by staying silent?

Development builds continue as v0.9.1, v0.9.2 and subsequent patch versions. **v1.0 is reserved for the first full release.**

## First playtest

Extract the Windows archive and read [START-HERE.txt](START-HERE.txt). The opening menu offers a new watch, a guide and a checkpoint when available. Press **F1** on the bridge or in flight for controls, **F5** for a manual checkpoint and **Q** during exploration to review exit options. Closing the window does not save. Officers duck and brace when a hit shakes the bridge during Vale’s drill.

The Windows CI job downloads the exported package and runs it headlessly on Windows. The separate Linux renderer captures the opening menu and gameplay scenes. Manual Windows graphics, sound, input and performance checks remain outstanding.

Before v1.0, test a clean extraction with no development tools, complete First Light unaided, compare the live camera and illustrated dialogue on 16:9 and ultrawide displays, switch to all three ships, finish a drill, and save and resume after a full restart. Record the preview version, system details and any blocking steps.

## Briefings at the command chair

On the bridge, press **O**, choose **1–4** (Sen, Vale, Idris or Park) and select **4** to take the chair and summon that officer. The camera follows the walk until you move the mouse. Press **E** when the officer arrives to hear their current report, then **4** to send them back. **Esc** closes the report while the officer waits. Use **F2** during the report for the live close-up.

One officer visits at a time. The procedural rig uses a swivelling seat, two fixed-length leg segments, alternating foot lift and opposing arm swing. Routes use the open bridge aisles. Leaving the chair or bridge or restoring a checkpoint resets the visit. The visit is cosmetic and does not change assignments, mission progress or trust.

## Fleet inspection

Press **V** from the bridge and **F11** to cycle between an elevated aft view, the underside and a plan view. **Tab** changes ship while keeping the same angle and proportional distance. **F10** hides the HUD. Move the mouse or use the wheel to leave the preset, or press **H** for the helm.

Meridian has swept shoulders framing the launch bay. Kestrel carries a short armoured delta wing with twin impulse banks. Tern carries a curved interferometer below its engine pair. They share the saucer fittings, hangar, deflector and propulsion effects. The three engineering hulls are separate GLBs under `godot/art`. Rebuild them from the repository root with `blender -b -t 2 -P tools/build_fleet.py` using Blender 4.3.2.

## At the controls

The four bridge officers reach for keys on their own angled consoles. During a conversation they pause typing, turn their shoulders and settle back to work afterwards. Each arm uses a two-segment solver with an outward elbow bend. The live camera shows the new cheek and eye shading and hair finish. In orbit, look for alternating cabin lights around the saucer and cloud shadows near the day-night boundary.

## Faces of the watch

Press **O** on the bridge, then **1–4** to meet Sen, Vale, Idris and Park. Their illustrated portraits appear in scripted reports and local conversations. Officers switch between reporting and listening poses as scripted lines and local replies arrive. Press **F2** during a bridge conversation to see the officer at their console in real time. Press it again for the illustrated view. The camera preference lasts for this play session. Each officer has an individual head mesh and a jaw blend shape. The live view uses a soft key light. Pupils shift, eyelids close gradually and brows respond to questions. Jaw motion, pauses and lip rounding follow written text. This approximates a speaking rhythm without analysing audio.

To edit the four head models, open their GLBs from `godot/art` in Blender or rebuild with `blender -b -t 2 -P tools/build_heads.py`. Keep the Sculpt node, Jaw shape key and both brow names intact. The eyes and lips are attached at runtime. The three ship classes also have tapered engine supports and illuminated service panels.

From the bridge, press **V**, then **F3** for an orbiting exterior shot. Use the wheel for distance, **F10** for a clean view and the mouse to resume manual control. Try all three classes with **Tab**.

The command seat, flight console, fitted uniform jacket and aft shuttle bay are editable glTF assets in `godot/art`. Rebuild them from the repository root with `blender -b -t 2 -P tools/build_fittings.py` using Blender 4.3.2. The jacket uses a woven fabric shader and department-specific colours.

To see shield effects, press **V**, then **H**, then **T** from the bridge. Incoming fire sends a blue wave across the impacted side. A penetrating hit turns it amber and throws sparks. Disabling a drone produces a brief expanding flash. **F10** hides the instruments. **T** ends training.

## Orbital views

Press **F10** while walking or flying to hide the HUD. Movement, steering, braking and camera controls still work. Press **F10** again to restore the instruments. Other command keys restore them automatically. Time and rescue deadlines continue while the HUD is hidden.

For a scenic flight, start at Nacre, press **I**, select Harbour with the arrow keys and press **Space**. The drive cores brighten as the lens widens, then the view settles over the ring plane. Switch between ships with **Tab**. Use **H** for exterior inspection and move the mouse to orbit the ship.

The sky uses procedural weather and an approximation of atmospheric scattering. Nacre has shallow seas and night lights. Gas giants cast shadows on their rings and the rings shade the cloud tops. The procedural crew models use shaped faces, separate hair and matte uniform materials.

## Open Channel

Press **F8** on the bridge or in flight at Port Iris, Cygnus Relay or Nacre. Choose **Scan local traffic now** for the first incident. Otherwise the first call comes after 35 seconds at the helm in station orbit. The next check follows 100 seconds of station flight after resolution. New calls wait while the timed Linnet rescue is active.

A civilian stops on its current route. Accept within 45 seconds or let the patrol divert. Accepting puts you at the helm facing the amber beacon. Use **W** to approach, hold **Space** to brake to 2 m/s or less and press **F8** within link range. At close range you can restart the drive for one Guild point or fit a recorder during restart for one Institute point. At +2 the Guild extends new calls from 90 to 105 seconds. The Institute extends assistance range by 15%.

Passing or ignoring a call is free. Missing an accepted deadline costs one Guild point. The local patrol physically intercepts the civilian, even after you leave the system. Menus and drills pause deadlines. Travel counts. **F5** saves the incident and faction standings. **F9** restores them. Earlier saves start with a clear channel.

The **I** chart shows up to three extra seconds of cooling on transfers to high-irradiance orbits. This is a fictional handling rule based on local stellar flux.

## Second Watch

From the bridge, press **F4** for the ship lift. Choose **2** for Engineering or **3** for Sickbay. Press **E** on each deck to hear both reports in either order. Then take the lift to **4** for the observation lounge and press **E** to meet Park. **K** returns to the bridge. Use **F5** there to save your reports and any final decision. Existing saves start with the standard repair schedule.

| Campaign roster | System points restored per repair | Cooldown | Officer trust |
|---|---:|---:|---|
| Undecided | 45 | 8 s | Unchanged |
| Split shifts | 35 | 5 s | Park +4 |
| Paired shifts | 65 | 10 s | Idris +4 |

The roster applies to **X** in helm and bridge drills and to the typed repair order. Repairs affect the weakest subsystem. Hull marks from shield penetration disappear when training ends. The lift menu pauses the rescue clock. Walking on decks consumes time.

## Life aboard Meridian

Walk aft from the starting position (hold **S** with the initial view) through the automatic doors into the ready room. Turn with the mouse. Walk back along the same passage or use **K** to switch rooms. Officers blink, operate their consoles and turn toward the captain in conversation. The bridge lighting changes with alert status.

**F6** toggles audio. **F7** enables or disables Vale’s spoken confirmations using an installed English system voice where supported. Use these keys on the bridge before a drill. Voice starts off, and the written responses work without a voice. Ship ambience, hatch movement, alert, transit and command tones are generated locally. No microphone or external sound download is required.

## Senior staff and ready room

Press **O** on the bridge to call Science (Sen), Tactical (Vale), Operations (Idris) or Helm (Park). You can also approach each station and press **E**. All four officers have scripted reports and optional local dialogue. Their reactions draw on the campaign, your formation decision, completed drills and rescues. **K** enters or leaves the walkable ready room. Press **E** inside for a private conference. Backing Vale or Idris sets the patrol formation and changes their trust. The conference choice is made once per campaign. Normal formation orders remain available.

For bridge command training, press **O → 2 → 1**. The simulation pauses while typing. Press **Enter**, type an order and press **Enter** again. The supported orders are `red alert`, `yellow alert`, `focus fire`, `hold fire`, `switch target`, `repair`, `wedge`, `line abreast`, `hold position` and `end drill`. Alternatively use R/Y for alerts, G to fire or hold, B to switch target, X to repair and T to finish. Escape clears the order field. Orders are matched locally. Microphone input is not implemented. Returning from the drill restores patrol state.

The existing 0.9.4 save slot also stores staff decisions, officer standing and bridge drill victories. Older checkpoints start with neutral staff standing. Save and load from the bridge or exterior outside drills, menus and transit.

## The False Heading

Press **B** on the bridge or in free flight to open the optional dispatch. The timer starts only after acceptance. Menus, charts and training pause the countdown. Transit counts against it. At expiry a tug evacuates the crew, closing the investigation.

1. Accept and press **Enter** for each plotted jump to Cygnus Relay. Reopen **G** between legs if needed.
2. At Beacon Nine take Tern’s helm with **3**, face Linnet with **F** and hold **W**. Press **E** within sensor range to rescue twelve people.
3. Press **B** for Sen’s follow-up. Return to Nacre and use **I** to select Skerry. **Space** flies there. Press **E** at the helm to scan.
4. Choose whether to warn the Pilots’ Guild or submit the data to the Research Institute. The first increases interstellar courier speed by 50%. The second increases the squadron’s exploration sensor ranges by 25%. Press **B** again to see the outcome and standing.

Hearth and Northwind run a circuit between the three civilian ports. They unload every 36 simulation seconds per vessel before upgrades. Their arrival adds a lot to local stores up to the six-lot limit.

## Campaign checkpoints

**F5** writes one local checkpoint. **F9** opens a load confirmation. Close panels first and leave transit or combat training. Loading replaces unsaved progress. Choose Continue on launch to load a readable checkpoint. Take command starts fresh. The previous checkpoint is retained as a fallback in case the latest save cannot be read.

The save at `user://meridian-094.save` includes the remaining rescue time, story choices, standing, discoveries, ships, trade and civilian traffic. Bridge saves return you near the chair. Chat transcripts, camera angles and temporary training state are excluded. There is no autosave or offline countdown.

## Stellar navigation

Press **G** outside training to open the rotating 3D map. **Left / Right** select stars, **WASD** rotates, **Up / Down** zooms, and **Home** plots a return to Nacre. The planner minimises total distance over legs of at most 8.5 light-years. **Enter** jumps the entire squadron one leg. Reopen **G** and press **Enter** for each remaining leg. Gold marks the current system and teal marks the course. Sol is a reference point.

For a rescue from a fresh start, press **G → Right → Right** to select Wolf 359. Fly both legs, then press **3** to take Tern’s helm. **F** faces the pod. Hold **W** to accelerate, brake with **Space**, then press **E** within sensor range. **J** records the rescue. **I** gives access to the other four orbits. At each one, **E** names the planet and estimates equilibrium temperature assuming uniform heat redistribution, Earth-like reflectivity (0.30) and no greenhouse warming. **U** returns to the contact orbit in these five systems. Save to keep exploration records across sessions.

The chart uses rounded positions and spectral types for four stars from [OpenStax Astronomy 2e, Appendix I](https://openstax.org/books/astronomy-2e/pages/i-the-nearest-stars-brown-dwarfs-and-white-dwarfs). Right ascension, declination and distance were converted to Cartesian coordinates, with Sol at (-4, 0, 0) in the fictional Nacre frame. Stellar physics parameters are estimates. This offline sample omits proper motion. Wayfarer is fictional. Seeded generation supplies five fictional worlds per new star, independent of observed exoplanet catalogues. Only the original three systems have civilian ports.

## Interplanetary flight

From the bridge or exterior press **I**, choose a different world with **Left / Right** and press **Space**. Use **Home** first if forecasting. Try four right presses in Nacre to visit Harbour, a ringed gas giant. **U** returns the squadron to the local station orbit. The supply circuit, signal buoy and patrol traffic are available in their respective home orbits. **M** lists station routes in the original three systems and opens the stellar map beyond them.

All 40 destinations have a radius, rotation period, a day/night boundary and one illustrative moon in a circular orbit. The outer planet in each system has bands and rings. Iris has a distant companion modelled visually as a wide binary. Its gravitational perturbations and contribution to heating are omitted.

The flight view ray-traces the nearby planet, satellite and rings in the sky shader. The squadron travels between local scenes via a short, distance-dependent transit. This is a compressed travel effect, without a continuous trajectory or planetary landing. Recentring the active ship every 2,048 m keeps flight coordinates small. The analytic orbital clock and the local offset use double-precision scalars.

## Astrometrics

Press **I** on the bridge or in space outside combat training. Use **Left / Right** to select a planet. **Up / Down** shift the forecast by ten days, **Home** returns to the current epoch and **I / Esc** closes the chart. The simulation pauses during chart inspection.

Sen wants the orbit whose stellar irradiance at its semi-major axis is closest to Earth's. Compare the last row across planets and press **Enter** to file your choice. **J** shows the session total. All eight systems can be surveyed independently of First Light. The measurement compares incoming radiation only. Atmospheric conditions and habitability remain unknown.

[stars.gd](godot/stars.gd) uses fictional sector coordinates in light-years, star-relative double-precision coordinates in AU and local flight in metres. The M menu reports three-dimensional stellar separation. Each star has five co-planar, low-eccentricity Kepler orbits evaluated from elapsed simulation seconds. The chart compresses radius logarithmically and enlarges bodies. The same live coordinates determine transfer distance and the local lighting model. Each arrival has a local reference frame with a standard approach angle.

The model uses L/Lsun = (R/Rsun)² (T/5772 K)⁴, flux relative to Earth = (L/Lsun) / r_AU², and two-body periods with negligible planet mass. The solver advances mean anomaly and solves Kepler’s equation. See [NASA’s orbital laws](https://science.nasa.gov/solar-system/orbits-and-keplers-laws/).

## Take command

Import [project.godot](godot/project.godot) in Godot 4.5 or later and press F5. Alternatively, download the Windows preview from a passing workflow, extract the archive and keep Meridian.exe and Meridian.pck together.

Walk with WASD. Click to capture the mouse and look around. Press E near the central chair or the forward starboard science station. Pick numbered dialogue options with the keyboard or mouse. Escape closes a panel or releases the mouse. Back away from the chair with S. R restarts after a decision. Q opens exit options from the bridge.

Sen remembers whether you asked for her interpretation. Compare the three log entries by replaying the encounter. Scripted actions update trust. The Godot preview has a walkable bridge and a conversation scene. Campaign combat, away missions and the musical score remain in the browser demo.

## Life in the Iris sector

Press **M** from the bridge or exterior to move the squadron between systems. In helm view (**V → H** from the bridge), follow the local text traffic feed or press **N** to hail the nearest vessel. Boats continue their rounds in all three systems while you are away. The orange asteroid belt marks Cygnus, violet skies mark Iris, and the original ocean world marks Nacre.

| System | Outbound freight | First delivery received |
| --- | --- | --- |
| Nacre | Cultures for Port Iris | Filter mesh reopens sample intake and speeds up skiffs |
| Port Iris | Coil packs for Cygnus Relay | Cultures reopen the clinic and speed up couriers |
| Cygnus Relay | Filter mesh for Nacre | Coils power the beacon and accelerate patrols |

From Nacre, press **P** at the helm to approach Pelagos Lab automatically. **L** loads one lot within 26 m. Use **M** to warp to Port Iris, then **P** and **L** to deliver. Press **L** again to take the next shipment. Repeat through Cygnus and back to Nacre. Each first delivery lights a station beacon. Local haulers refill outbound stores up to six lots. **J** records progress. Steering, thrust or braking cancels the approach.

Travel is instantaneous. Cargo, upgrades and traffic are included in manual saves. Replaying First Light starts a fresh session. This optional circuit does not change Sen’s trust. Return to Nacre to complete the story.

## Fly the squadron

Press **V** on the bridge to inspect your ship. Orbit with the mouse and zoom with the wheel. Use **Tab** to cycle ships or select one by number. **H** switches between inspection and helm. Each hull retains its position and orientation. With Hold selected, handing off control stops the previous ship. **V** returns you to Meridian’s bridge.

| Key | Ship | Class | Top speed | Passive range |
| --- | --- | --- | --- | --- |
| 1 | Meridian | Cruiser | 16 m/s | 22 m |
| 2 | Kestrel | Escort | 27 m/s | 16 m |
| 3 | Tern | Survey | 13 m/s | 48 m |

For a first flight, press **V → 3 → H → F** to face the gold listening buoy. Hold **W** to accelerate, then press **E** when the recording prompt appears. **S** applies reverse thrust, **Space** brakes, arrow keys pitch and yaw, and **A/D** roll. This preview uses short-range manoeuvring speeds. Ships can pass through one another.

The optional recording appears in **J** and Sen’s briefing. Ask Sen to play back the recording to verify the evidence. The flight is optional and every ending is still available from the bridge alone.

Ship specifications and class fittings live in [ship.gd](godot/ship.gd). The roster and initial deployment are in [bridge.gd](godot/bridge.gd). Run `godot --headless -- --test` from godot/ after importing.

## Squadron orders and combat training

From the bridge press **V → H**. Press **C** to cycle Hold, Wedge and Line abreast. Wingmates follow the current helm at their own speed, so a fast escort can outrun its formation. Movement pauses in inspection and on the bridge.

Press **T** at the helm to start a separate two-drone simulation. It begins at yellow alert with weapons under manual control. Try **R**, **G**, then hold **Enter** for a coordinated attack. The orange ring marks the selected drone. Weapons track in every direction within range.

| Control | Effect |
| --- | --- |
| B / F | Cycle targets / face selected drone |
| G | Toggle autonomous wing fire on the selected target |
| R / Y | Red for stronger, faster fire / yellow for faster shield regeneration |
| X | Restore up to 45 points to the weakest subsystem. The squadron repair team needs eight seconds between repairs. |
| Tab or 1–3 | Take the helm of a surviving ship |
| T / V | Restore patrol / restore patrol and return to the bridge |

Drones pursue the closest ship. Turn a fresh shield toward incoming fire. Penetrating hits damage hull and one subsystem. Bow hits reduce firepower, stern and underside hits reduce speed, and other hits shorten targeting range. The helm transfers automatically when your ship is disabled. Disable both drones to win. Losing all three ships ends the exercise.

Training uses temporary positions, damage and alert settings. Ending the drill restores the original ships and formation. Sen’s trust, the recording and story decisions remain unchanged. The simulation currently uses direct-fire beams, scripted wing pilots and no ship collisions.

## Following the signal

First Light picks up the rhythm detected in the Nacre vents during Far Tide. Press J for verified events, hypotheses and the current outcome. The mission stands alone without an imported browser save. The recording unlocks the silence response. First Light endings remain locked to scripted choices. The rescue assignment can also change trust.

From Sen’s briefing choose **Advanced · Open conversation** for optional free-form dialogue using [Ollama or Ollaborate](dialogue/README.md). Nothing is sent until you press Send. All three paths remain playable offline.

## Art direction

These are concept images. The procedural bridge uses stylised crew and simplified materials. Dialogue uses the officer portrait sheets or a live bridge camera. The three ships share a common design language with different proportions, engine geometry and mission equipment.

![Bridge design](concepts/bridge.png)
![Science officer conversation](concepts/sen.png)
The [starship design discussion](https://www.reddit.com/r/StarTrekStarships/comments/1ae4o9g/starship_design_rules/) informed the geometry. Two raised engines share an open sightline, both collectors face forward, and the dorsal bridge crowns an oval primary hull. The separate lower engineering hull tapers into a concave keel.

![Meridian exterior design](concepts/meridian.png)

## Browser archive

The source from commit d5cdab9 is preserved under [tech demo](tech%20demo/), including its own README, dependency license and browser tests. Download the [standalone HTML](tech%20demo/Meridian-0.5.html) using GitHub’s download button and open it locally. Keep a copy at the same browser origin if you need to access existing local saves.

## Checks

From the godot directory run `godot --headless --import` followed by `godot --headless -- --test`. To render bridge, conversation and exterior frames from a graphics session, run `godot -- --capture`. The PNG files appear one directory above the project. CI also rebuilds and tests the archived game independently.
