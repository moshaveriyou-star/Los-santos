# Los Santos Offline Sandbox

An original, offline-first open-world sandbox prototype built with Godot 4. It is an independent project, not a GTA V port or a recreation using Rockstar assets.

Traffic vehicles choose the next waypoint from their spawn position, steer smoothly, pause briefly at route corners, and brake when a physics ray detects an obstacle ahead. Each of the eight horizontal routes now has a timed two-direction signal at its central crossing, including green, yellow, and all-red clearance phases. Cars brake in an approach zone and wait for their direction's green phase. Routes remain predefined loops; lane changes and turning route choices are not implemented yet.

## Adaptive Android performance profiles

At startup the game selects a conservative low, medium, or high simulation
profile using portable device signals (processor core count and display
resolution). The profile scales pedestrian, traffic, and police population,
actor activation distances, shadow use, and the frame-rate cap. This avoids
assuming that every Android phone has the same CPU/GPU budget.

These are initial heuristics, not a certified benchmark or a guarantee for
every device. GPU-specific detection and real-device profiling are still
needed before a public release. Players should eventually be able to override
the automatic profile in the graphics settings.

## Mobile simulation streaming

Ambient pedestrians, traffic, and police units use distance-based activation.
Nearby actors run their AI and collisions; distant actors are hidden and have
their physics processing and collision disabled. The manager refreshes actor
activation periodically instead of checking every actor every frame. This is
a first performance layer: actors are still instantiated, so it is not yet
full world/chunk streaming or memory-level despawning.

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
- City-wide ambient population prototype: the adaptive profile spawns 18–64 wandering pedestrians, 8–24 autonomous traffic cars distributed across eight road loops, and 2–6 police pursuit units depending on the device profile. Distance-based activation hides and disables far actors to reduce active processing; actors remain instantiated, so this is not full memory-level streaming.
- In-game settings overlay with a shadow toggle and UI scale options.
- Prototype enterable interiors in selected buildings, using doorway triggers and separate furnished interior rooms.
- Vehicle entry currently raises the wanted level by one; the six-star HUD and cooldown are connected to this event.
- GL Compatibility renderer selected for broad mobile device support; adaptive startup profiles scale simulation load and shadow use.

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

This is still an early playable greybox, not a finished game. The city is a small procedural district, not the complete Los Santos map. The protagonist currently uses a lightweight procedural pivot rig, not a production skeletal character or motion-capture asset. Its animation set is a first pass and does not reproduce GTA's full animation library. The current pedestrian, traffic and police systems are first-pass prototypes: pedestrians wander locally with varied clothing colors, smooth steering and simple ray-based obstacle avoidance; traffic follows eight fixed loops with timed central signals; and police chase while the wanted level is active. Traffic does not yet change lanes or choose routes dynamically. The current population is not yet a GTA-scale simulated city; all 64 pedestrians and 24 traffic vehicles remain instantiated, while distance-based activation only reduces their active processing and visibility. Only selected buildings have simple prototype interiors; most buildings remain solid exterior shells. The vehicle has no wheel/suspension simulation. There is no complete Los Santos map, mission system, polished save/load menu, audio system, authored character animation set, or tested Android APK export pipeline.

## Development priorities

1. Benchmark low-, mid-, and high-tier Android devices; refine the startup heuristics using measured CPU/GPU frame times and memory.
2. Replace placeholder geometry with optimized, original or properly licensed assets.
3. Replace the procedural rig with a properly licensed, skinned character and authored animation clips; refine vehicle entry/exit and driving poses.
4. Expand enterable interiors and improve traffic/pedestrian/police AI with distance-based activation, navigation and performance-tested population streaming.
5. Add local save data, settings and accessibility options.
6. Configure Android export, signing and store compliance after the project is stable.

## Run locally

Open `project.godot` in Godot 4.3 or a compatible Godot 4 release and run the main scene. The project currently uses only built-in Godot nodes and scripts.

## Rights and publishing

Use only original or properly licensed models, textures, sounds, maps, names and other assets. Do not distribute extracted GTA V assets, maps, sounds or models without permission. A store release also requires device testing, performance work, privacy disclosures if applicable, and compliance with the store's current policies.
