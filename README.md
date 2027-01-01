# Meridian 0.2 — The Silent Array

Open index.html locally in a WebGL-enabled desktop browser. No server, npm install or external assets are needed. Run python build.py in this folder to package a standalone HTML copy. Three.js r160 is vendored under the MIT license in LICENSE-three.

## Playing

Scan the array to begin. Approach and issue an override at 20 km, or engage the drones. They automatically return fire inside 16 km. Once clear, move within 12 km and beam up the 42 researchers. Hold position for eight seconds. Engineering's medical profile doubles transport speed and increases range to 22 km. Tactical power disables transport until rerouted.

Use 1, 2, 3 and 4 to switch stations. Walk aft from the bridge with S to reach engineering. Drag to turn, WASD to walk. Space pauses. The ? button opens the field guide. A fresh mission resets the simulation.

In Fleet, drag to orbit and scroll to zoom. Click a ship or its label, then click open space to move on its current plane. Use the altitude buttons to move vertically. Giving an escort a waypoint breaks formation. Select a drone then Engage to concentrate fire. Orders continue while walking the ship.

## Development

game.js contains procedural geometry, rendering, mission state, UI and simulation. The tick function advances movement, weapon cooldowns, repairs and transport. test.py uses Python Playwright and Chromium. Install with python -m pip install -r requirements-test.txt and python -m playwright install chromium. Set CHROMIUM to override the executable. Run python test.py Meridian-0.2.html to exercise the built copy. Tests accelerate the simulation via tick and write temporary screenshots to screenshots/.

This is a one-mission prototype. Damage persists between views during play only. Crew dialogue is scripted, the sky is a fixed backdrop behind live ship geometry. There are no saved campaigns, ground missions or multiplayer.

## 0.2 features

On the bridge, Captain’s chair pauses play for scripted staff advice. The display tracks the array or a selected drone. Helm (4) follows Meridian from behind. W/S move forward and backward, A/D turn, Q/E lower and raise the ship. Release to stop. Manual input cancels Meridian’s waypoint. Weapons fire automatically during engagements. F and A show forward and aft shields. Turn to present a fresh shield bank. Engineering restores both banks.

Cycle Target before engaging. Guns removes the ability to fire without damaging the hull. Drive stops pursuit, after which additional fire can hit the hull. Fleet labels mark disarmed ships SAFE and immobilised ones DRIFT. Disarm all three to unlock transport without destroying a drone.

Missions restarts the simulation in the selected episode. In Echo Sounding, choose a friendly ship, click a gold marker, then assign another ship to the next marker. Alternatively, use the Course button repeatedly after each reading. All three ships can record samples. Sort the readings by marker, then tune the receiver to the interval between consecutive pulses. Each incorrect guess costs 20 seconds.

Keyboard and mouse are recommended. Touch supports basic operations, but manual vertical flight uses the keyboard. Ships do not collide. Subsystem damage applies to drones and directional shielding to Meridian. The chair is accessed through the bridge command bar. There is no campaign persistence.

## Continuous integration

[GitHub Actions](https://github.com/patha325/Meridian/actions/workflows/test.yml) builds the standalone game on pushes and pull requests. The browser suite opens that file in Chromium, drives both missions and fails on uncaught page errors. Passing runs provide a Meridian-0.2 artifact containing the HTML file. Extract it and open it locally. A separate artifact contains screenshots for visual review.
