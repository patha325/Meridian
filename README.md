# Meridian · First Light

**0.6.1 development preview** · [Godot project](godot/) · [Five-mission browser demo](tech%20demo/) · [Builds](https://github.com/patha325/Meridian/actions/workflows/test.yml)

The new Godot project explores one question. When the signal changes every time you transmit, what would it mean to answer by staying silent?

## Take command

Import [project.godot](godot/project.godot) in Godot 4.5 or later and press F5. Alternatively, download the Windows preview from a passing workflow, extract the archive and keep Meridian.exe and Meridian.pck together.

Walk with WASD. Click to capture the mouse and look around. Press E near the central chair or the forward starboard science station. Pick numbered dialogue options with the keyboard or mouse. Escape closes a panel or releases the mouse. Back away from the chair with S. R restarts after a decision. Q quits from the bridge.

Sen remembers whether you asked for her interpretation. Compare the three log entries by replaying the encounter. The story is scripted and trust lasts for the encounter. The Godot preview has a walkable bridge and a conversation scene. Fleet combat, away missions, audio and campaign saves remain in the browser demo.

## Following the signal

First Light picks up the rhythm detected in the Nacre vents during Far Tide. Press J for verified events, hypotheses and the current outcome. The mission stands alone without an imported browser save. The recording unlocks the silence response. Only explicit dialogue choices can change trust or conclude the encounter.

From Sen’s briefing choose **Advanced · Open conversation** for optional free-form dialogue using [Ollama or Ollaborate](dialogue/README.md). Nothing is sent until you press Send. All three paths remain playable offline.

## Art direction

These are concept images. The procedural bridge uses stylised crew and simplified materials. The conversation panel uses the left side of the illustrated science officer portrait. Press V to inspect the new 3D cruiser. Move the mouse to orbit, scroll to zoom, and press V again to return. This is an exterior inspection view. Flight controls remain in the tech demo.

![Bridge design](concepts/bridge.png)
![Science officer conversation](concepts/sen.png)
The [starship design discussion](https://www.reddit.com/r/StarTrekStarships/comments/1ae4o9g/starship_design_rules/) informed the geometry. Two raised engines share an open sightline, both collectors face forward, and the dorsal bridge crowns an oval primary hull. The separate lower engineering hull tapers into a concave keel.

![Meridian exterior design](concepts/meridian.png)

## Browser archive

The source from commit d5cdab9 is preserved under [tech demo](tech%20demo/), including its own README, dependency license and browser tests. Download the [standalone HTML](tech%20demo/Meridian-0.5.html) using GitHub’s download button and open it locally. Keep a copy at the same browser origin if you need to access existing local saves.

## Checks

From the godot directory run `godot --headless --import` followed by `godot --headless -- --test`. To render bridge, conversation and exterior frames from a graphics session, run `godot -- --capture`. The four PNG files appear one directory above the project. CI also rebuilds and tests the archived game independently.
