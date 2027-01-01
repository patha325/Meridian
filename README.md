# Meridian 0.3 · Nightfall

A single-player, offline starship command prototype. Open index.html with the adjacent files in a desktop WebGL browser or run `python build.py` and open Meridian-0.3.html on its own. No external servers are needed. Keep the same filename and browser profile for local saves. Some browsers restrict storage for file URLs. A stable local address via `python -m http.server 8000 --bind 127.0.0.1` is an alternative.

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

## Development

game.js runs the simulation, voyage.js adds deck interactions, command systems and persistence, and audio.js contains the original embedded MP3 assets and Web Audio cues. Three.js r160 is vendored under the MIT license in LICENSE-three.

Install Python 3.12 and run `python -m pip install -r requirements-test.txt`, then `python -m playwright install chromium`. Run `python test.py Meridian-0.3.html` after building. Set CHROMIUM to override the browser executable. The tests use accelerated simulation and browser controls. GitHub Actions checks every push and pull request. Successful runs include a playable HTML artifact and browser screenshots.
