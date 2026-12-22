# Tehran NFS 3D

A separate Godot 4 mobile/desktop 3D arcade-racing prototype set in a Tehran-inspired urban environment.

## Open
1. Install Godot 4.3 or newer.
2. Import `NFS3D/project.godot` in Godot.
3. Press F6/F5 to run the main scene.

## Current prototype contents
- Procedurally generated 3D city blocks and an Azadi-inspired landmark.
- Closed rectangular test circuit, asphalt, lane markings and red roadside curbs.
- Red arcade car with custom CharacterBody3D driving model.
- Chase camera, speed/time/checkpoint HUD.
- Touch controls for steering, throttle, brake, handbrake and nitro.
- Keyboard controls: WASD or arrows, Space for handbrake, Shift for nitro.

## Scope and status
This is an early playable-foundation milestone, not a finished NFS game. Models are procedural placeholders; there are no licensed vehicle assets, audio, opponents, menus, save system or Android export package yet. The project has not been run in the Godot editor or on a physical Android device in this environment. Do not treat it as verified until those tests are completed.

## Next engineering milestones
1. Import/run validation in Godot and fix parser/runtime errors.
2. Replace primitive vehicle with a properly proportioned optimized 3D car model.
3. Improve circuit geometry, collision barriers, traffic props and Tehran visual identity.
4. Tune handling, drift grip, turbo duration/cooldown and camera response.
5. Profile on a real Android device; configure signed Android export only after validation.
6. Add race start/finish, lap timing, opponents and audio.

No workflow is required or included for this milestone.
