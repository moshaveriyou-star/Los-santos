# Los Santos Offline Sandbox

An original, offline-first open-world sandbox prototype built with Godot 4. It is an independent project, not a GTA V port or a recreation using Rockstar assets.

## Current prototype

- Runtime-generated city district with a road grid, sidewalks, lane markings, block buildings, simple facade windows and collision.
- Original procedural protagonist rig with AnimationPlayer clips for idle, walk, run, jump, vehicle entry, vehicle exit, and seated driving pose.
- Third-person camera with first-person toggle (V on keyboard; touch button on mobile).
- Keyboard movement and jump, mouse-look on desktop.
- Mobile HUD with virtual joystick, jump, run, camera, save and vehicle interaction buttons.
- Right-side touch swipes rotate the camera; E / touch interaction enters or exits the nearby starter car.
- One simple arcade-style drivable car with mobile steering/throttle input, a hinged driver door animation, and a follow camera.
- Vehicle entry/exit transitions: character moves to the driver-side door, the door opens/closes, and the character switches to the seated/driver state.
- Basic arcade vehicle controller and a six-stage wanted meter with on-screen stars and passive cooldown.
- Twelve lightweight wandering pedestrian NPCs and four autonomous waypoint traffic cars in the starter district.
- Two simple police pursuit units that follow the player while the wanted level is active.
- In-game settings overlay with a shadow toggle and UI scale options.
- GL Compatibility renderer selected for broad mobile device support.

## Controls

### Mobile
- Left virtual joystick: move.
- Run: hold to move faster.
- Jump: tap.
- Camera: switch first-person / third-person.

### Keyboard
- WASD: move.
- Shift: run.
- Space: jump.
- V: switch camera.
- Mouse: look around while captured.

## Current limitations

This is still an early playable greybox, not a finished game. The city is a small procedural district, not the complete Los Santos map. The protagonist currently uses a lightweight procedural pivot rig, not a production skeletal character or motion-capture asset. Its animation set is a first pass and does not reproduce GTA's full animation library. The current pedestrian, traffic and police systems are first-pass prototypes: traffic follows a fixed loop, pedestrians wander locally, and police chase only while the wanted level is set by game logic. Buildings are still solid exterior shells with no enterable interiors. The vehicle has no wheel/suspension simulation. There is no complete Los Santos map, mission system, polished save/load menu, audio system, authored character animation set, or tested Android APK export pipeline.

## Development priorities

1. Validate and profile the mobile build on real Android devices.
2. Replace placeholder geometry with optimized, original or properly licensed assets.
3. Replace the procedural rig with a properly licensed, skinned character and authored animation clips; refine vehicle entry/exit and driving poses.
4. Build enterable interiors and expand traffic/pedestrian/police AI in performance-tested stages.
5. Add local save data, settings and accessibility options.
6. Configure Android export, signing and store compliance after the project is stable.

## Run locally

Open `project.godot` in Godot 4.3 or a compatible Godot 4 release and run the main scene. The project currently uses only built-in Godot nodes and scripts.

## Rights and publishing

Use only original or properly licensed models, textures, sounds, maps, names and other assets. Do not distribute extracted GTA V assets, maps, sounds or models without permission. A store release also requires device testing, performance work, privacy disclosures if applicable, and compliance with the store's current policies.
