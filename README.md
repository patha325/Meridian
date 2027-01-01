# Meridian · First Light

**0.6 development preview** · [Godot project](godot/) · [Five-mission browser demo](tech%20demo/) · [Builds](https://github.com/patha325/Meridian/actions/workflows/test.yml)

The new Godot project explores one question. When the signal changes every time you transmit, what would it mean to answer by staying silent?

## Take command

Import [project.godot](godot/project.godot) in Godot 4.5 or later and press F5. Alternatively, download the Windows preview from a passing workflow, extract the archive and keep Meridian.exe and Meridian.pck together.

Walk with WASD. Click to capture the mouse and look around. Press E near the central chair or the forward starboard science station. Pick numbered dialogue options with the keyboard or mouse. Escape closes a panel or releases the mouse. Back away from the chair with S. R restarts after a decision. Q quits from the bridge.

Sen remembers whether you asked for her interpretation. Compare the three log entries by replaying the encounter. The story is scripted and trust lasts for the encounter. The Godot preview has a walkable bridge and a conversation scene. Fleet combat, away missions, audio and campaign saves remain in the browser demo.

## Art direction

These are concept images. The procedural bridge uses stylised crew and simplified materials. The conversation panel uses the left side of the illustrated science officer portrait. The exterior is a design study for future flight work.

![Bridge design](concepts/bridge.png)
![Science officer conversation](concepts/sen.png)
![Meridian exterior design](concepts/meridian.png)

## Browser archive

The source from commit d5cdab9 is preserved under [tech demo](tech%20demo/), including its own README, dependency license and browser tests. Download the [standalone HTML](tech%20demo/Meridian-0.5.html) using GitHub’s download button and open it locally. Keep a copy at the same browser origin if you need to access existing local saves.

## Checks

From the godot directory run `godot --headless --import` followed by `godot --headless -- --test`. To render bridge and conversation frames from a graphics session, run `godot -- --capture`. The two PNG files appear one directory above the project. CI also rebuilds and tests the archived game independently.
