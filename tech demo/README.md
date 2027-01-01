# Meridian 0.5 · Glass Passage

A single-player, offline starship command prototype. Open index.html with the adjacent files in a desktop WebGL browser or run `python build.py` and open Meridian-0.5.html on its own. No external servers are needed. Keep the same filename and browser profile for local saves. Some browsers restrict storage for file URLs. A stable local address via `python -m http.server 8000 --bind 127.0.0.1` is an alternative.

## Command guide

- **Bridge (1)** — Walk with WASD, drag to look. Click the amber and blue consoles for helm and fleet. Turn around and click the chair or press F for senior staff. Walk aft to engineering or use Turbolift.
- **Fleet (2)** — Drag to orbit and scroll to zoom. Click a ship or label, then click open space to move. Altitude buttons offset the destination. Commanding an escort separately breaks formation. Select a drone then Engage to concentrate fire. Automated weapons operate within 34 km. Guns targeting disarms a drone, Drive stops pursuit and Hull destroys it.
- **Engineering (3)** — Click the core or use Power. Medical doubles transport speed and increases range to 22 km while disabling flagship guns. Tactical doubles firing rate and locks out transport. Balanced restores standard operation. Hull damage exposes a damaged panel beside the reactor until repaired. F and A show forward and aft shields.
- **Helm (4)** — W/S thrust forward/backward, arrows or drag steer, A/D yaw, Z/X roll, J/L strafe, E/Q rise/dive on ship axes. R resets attitude. Thrust stops on release. The simulation volume extends 60 km along each direction from the origin. No collision model.
- **Alerts** — Normal uses baseline damage and no passive recharge. Yellow restores 2 points per second to each 25-point shield bank. Red restores 1 per bank and boosts flagship shots from 15 to 21. Alert level is independent of permission to fire and engineering configuration.
- **Audio** — Click or press a key to unlock the original score and effects. Toggle music, effects or impact shake separately. Reduced motion defaults to shake off. Space pauses.
- **Save / load** — One manual checkpoint stores the current mission, ships, location, power, crew assignment and objectives. Campaign completion and trust are saved separately on first victory. Replay does not farm trust. New episodes start with a fresh ship. Conversations are scripted. Attitude and camera shake are visual only when taking hits.

## Missions

1. **The Silent Array**. Scan to start the four-minute window. Approach and send the medical override within 20 km or fight. The drones defend the inner 16 km. Recover 42 researchers within 12 km for eight seconds or use Medical.
2. **Echo Sounding**. Assign ships to three gold markers or use Course after each reading. Compare successive sample times in A/B/C order and tune the receiver. An incorrect attempt costs 20 seconds.
3. **Nightfall**. Approach within 12 km, use the turbolift to Deck 3, walk forward to the transporter and press F. Sen saves the archive without delay, Vale opens the hatch and Orr bypasses the relay. Approach each glowing terminal within 2.3 m. Press F, decide whether to recover the archive and return to the extraction beacon.

4. **Far Tide**. Open Missions and start episode 04. Plot a jump from Port Iris to Cygnus Relay via Sector map. Approach within 12 km and scan to unlock Nacre. Warp there and launch the shuttle. Use W or Gate autopilot to reach the green landing gate, then Land within 4 km. Walk to each illuminated instrument and press F within 2.5 m. Decide whether to remove a sample. Your choice changes crew trust. The survey is limited to one basin and three instruments.

5. **Glass Passage**. A five-ship task force must clear seven patrol craft from the hospital ship Haven. Go to Missions → 05 · Glass Passage. Approach Haven, inspect the manifest within 20 km, then hail the patrol and transmit the evidence before firing. Alternatively, engage and neutralise at least three ships or capture a vessel to demand surrender. Hold within 12 km for eight seconds after selecting Escort Haven. Active boarders pause the escort clock.

## Fleet combat

- Helm **C** cycles Chase, Track and Orbit cameras. Track follows a selected enemy, the nearest armed opponent or the station. Fleet formation cycles Screen, Wedge and Stack. Wedge and Stack rotate with the flagship. A manual escort waypoint breaks formation.
- Beams fire automatically during combat. **T** authorises combat and launches one of six guided torpedoes in combat missions. The four-second reload and 55 km range apply to the flagship. The projectile retains its launch-time subsystem selection. Medical power disables weapons. Hull scars clear as the ship recovers.
- In Glass Passage, red raiders rush Meridian, purple hunters pursue damaged ships and amber guards try to hold range. When a raider closes within 18 km, open Security. Dispatch a team before sabotage. Sealing bulkheads buys ten seconds.
- Security can also send a boarding team to an enemy without shields and with disabled guns or drive. Stay within 26 km for six seconds. Use the captured vessel to negotiate. Boarding is handled through the Security menu.
- Saves include fleet formation, ammunition, projectiles in flight, security timers and the escort objective. Current mission saves use browser storage. Serve the sources at the same local address to carry browser storage across versions.

## Shipyard and engineering

The Explorer is the baseline. The Interceptor gains 24% speed and 20% weapon damage. Research vessels have 50% faster passive shield recharge at the cost of 12% speed. Refit before starting the mission clock. First mission completion unlocks a choice of one persistent upgrade for propulsion (+30%), passive shield recharge (+50%) or weapons (+20%). Loadouts persist in the existing campaign profile. Old manual saves remain readable with defaults for missing fields.

Each warp jump costs 20 drive integrity. Incoming hull damage cycles through drive, shield and gun banks. A damaged drive slows the ship. Shield damage slows passive recharge. Guns below 50% lose firepower and stop firing at zero. Open Shipyard to assign one repair team to one subsystem at a time. Teams restore ten points per second and can be reassigned. The animated watchkeepers patrol the ship and one moves toward engineering during repairs.

## Optional local briefings

Select Captain’s chair → Local AI briefing, enter the name of a model installed in your local Ollama instance and press Ask first officer. This sends the mission title, alert level and hull percentage to the loopback generate endpoint only on request. The model cannot issue orders or change the simulation. Browser origin policies or an unavailable model may prevent a response. Built-in officer dialogue remains available offline. Automated tests use a mocked response.

## Development

game.js runs the simulation, voyage.js adds deck interactions, command systems and persistence, sector.js implements Far Tide, ship systems and crew movement, combat.js handles weapons and encounter logic, and audio.js contains the original embedded MP3 assets and Web Audio cues. Three.js r160 is vendored under the MIT license in LICENSE-three.

Install Python 3.12 and run `python -m pip install -r requirements-test.txt`, then `python -m playwright install chromium`. Run `python test.py Meridian-0.5.html` after building. Set CHROMIUM to override the browser executable. The tests use accelerated simulation and browser controls. GitHub Actions checks every push and pull request. Successful runs include a playable HTML artifact and browser screenshots.
