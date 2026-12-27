# Los Santos Offline Sandbox

An original, offline-first open-world sandbox prototype built with Godot 4. Free roaming is the default; optional contracts never block exploration. It is an independent project and uses no Rockstar game assets.

Traffic vehicles choose the next waypoint from their spawn position, steer smoothly, pause briefly at route corners, and brake when a physics ray detects an obstacle ahead. Each horizontal traffic route has a timed two-direction signal at its central crossing, including green, yellow, and all-red clearance phases. Cars brake in an approach zone and wait for their direction's green phase. Routes remain predefined loops; lane changes and turning route choices are not implemented yet.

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

## Aircraft and boat boarding

The player can approach and enter the original procedural helicopter, jet,
propeller plane, and motorboat. Each type selects its own boarding and exit
animation clip and boarding point; aircraft use a longer climb-in transition,
while the boat uses a low-side step-in. The airfield and marina are placed
outside the initial street grid. Aircraft support forward movement, steering,
and vertical lift; on mobile, hold Run to climb and push the movement stick
back to descend. The boat has separate surface-style arcade handling. These
are first playable vehicle prototypes: cockpit interiors, advanced flight
physics, water collision, vehicle audio, and authored character motion capture
remain future work.

## First playable mission and progression

The mission manager now adds a repeatable offline gameplay loop. The player
starts with the objective to enter the starter vehicle, then follows a
visible world waypoint to one of three street destinations. Completing the
drive awards in-game cash, updates the objective, and advances to the next
contract. Cash and the unlocked mission index are stored locally in
`user://sandbox_progress.json`. This is the first progression foundation;
shops, purchases, branching story missions, and richer rewards are still to
come.

## Current prototype

- Runtime-generated city district with a road grid, sidewalks, lane markings, block buildings, simple facade windows and collision.
- Original procedural protagonist rig with AnimationPlayer clips for idle, walk, run, jump, vehicle entry, vehicle exit, and seated driving pose.
- Third-person camera with first-person toggle (V on keyboard; touch button on mobile).
- Keyboard movement and jump, mouse-look on desktop.
- Mobile HUD with virtual joystick, jump, run, camera, save, vehicle interaction, optional activity buttons, a live top-down minimap, vehicle speedometer and persistent wallet display.
- Right-side touch swipes rotate the camera; E / touch interaction enters or exits the nearby starter car.
- Five original arcade land-vehicle classes with different silhouettes, colors and handling, plus a starter sedan and six additional parked vehicles. Original procedural helicopter, jet, propeller plane and motorboat prototypes are also available at the airfield and marina.
- Vehicle entry/exit transitions: character moves to the driver-side door, the door opens/closes, and the character switches to the seated/driver state.
- Basic arcade vehicle controller and a six-stage wanted meter with on-screen stars and passive cooldown.
- City-wide ambient population prototype: the adaptive profile spawns 18–64 wandering pedestrians, 8–24 autonomous traffic cars distributed across twelve road loops, and 2–6 police pursuit units depending on the device profile. Distance-based activation hides and disables far actors to reduce active processing; actors remain instantiated, so this is not full memory-level streaming.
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

This is still an early playable greybox, not a finished game. The city is an expanded procedural district, not the complete Los Santos map. The protagonist currently uses a lightweight procedural pivot rig, not a production skeletal character or motion-capture asset. Its animation set is a first pass and does not reproduce GTA's full animation library. The current pedestrian, traffic and police systems are first-pass prototypes: pedestrians wander locally with varied clothing colors, smooth steering and simple ray-based obstacle avoidance; traffic follows twelve fixed loops with timed signals; and police chase while the wanted level is active. Traffic does not yet change lanes or choose routes dynamically. The current population is not yet a GTA-scale simulated city; all 64 pedestrians and 24 traffic vehicles remain instantiated, while distance-based activation only reduces their active processing and visibility. Only selected buildings have simple prototype interiors; most buildings remain solid exterior shells. The vehicle has no wheel/suspension simulation. There is no complete Los Santos map, branching story campaign, full vehicle cockpit interiors, advanced flight/water physics, audio system, production character animation set, or tested Android APK export pipeline. The economy and shop interactions are still prototype systems.

## Development priorities

1. Expand the world with distinct neighborhoods, landmarks, parks and enterable interiors.
2. Improve vehicle handling, collisions, damage feedback and aircraft/water physics.
3. Deepen pedestrian, traffic and police behavior.
4. Replace placeholder geometry with original or properly licensed character, vehicle, environment and animation assets.
5. Add original audio, more sandbox activities and a polished save/load experience.
6. Configure Android export, signing, device testing and store compliance after the game is stable.

## Run locally

Open `project.godot` in Godot 4.3 or a compatible Godot 4 release and run the main scene. The project currently uses only built-in Godot nodes and scripts.

## Rights and publishing

Use only original or properly licensed models, textures, sounds, maps, names and other assets. Do not distribute extracted GTA V assets, maps, sounds or models without permission. A store release also requires device testing, performance work, privacy disclosures if applicable, and compliance with the store's current policies.


## Interactive city businesses and sandbox economy

The district now includes multiple original storefront locations: Los Santos Customs garages, clothing boutiques, a barber, a fictional equipment shop, supermarkets, and banks. Walk up to a storefront and press E (or the mobile interact button). Customs applies a paid paint finish to a nearby car; clothing and barber visits track style changes; the equipment shop sells a fictional visual loadout style. Supermarket and bank activities use a deliberately abstract, timer-based arcade interaction that awards in-game cash and raises the wanted meter. These are fictional game systems and do not model real-world procedures. Cash is saved locally in `user://city_economy.json`.

Missions are intended as optional side content; unrestricted free roaming, exploring, driving, flying, boating, and visiting businesses remain the core sandbox activities.


## Gyms, muscle progression and vehicle tuning

Two gyms are available in the city. Training at a gym improves separate chest, arm and leg muscle levels (five stages each), which visibly changes the protagonist's procedural model and is saved locally. Cardio sessions improve stamina capacity recovery; sprinting consumes stamina and walking/resting restores it. Gym sessions cost in-game cash.

Los Santos Customs now offers more than paint: sport wheels, rear spoiler, sport bumper, tinted glass, lowered suspension, engine tuning, turbo and racing brakes. Visual parts change the vehicle model, while performance upgrades alter acceleration, top speed or braking response. These are currently runtime upgrades for the nearby compatible land vehicle; persistent per-vehicle garage storage and upgrades for aircraft/boats are future work.


### Physical gym floor and equipment

Both gyms now have visible, original 3D equipment arranged in a small training floor: a bench-press station with bar and plates, a dumbbell rack, a squat rack, and a treadmill with console. Walk up close to a labeled station and use the game's interact control to train directly there. Each station charges in-game cash, plays its matching looping exercise pose, briefly holds the protagonist at the equipment, and advances the corresponding saved muscle or cardio level. Training attributes cap at level five; maxed stations do not charge.

## Expanded city districts and interiors

- Added an original downtown civic plaza with a fountain and surrounding trees.
- Added Liberty Park with walking paths, seating and a small playground.
- Added Los Santos Stadium with field, stands and floodlight towers.
- Added a coastal promenade and Vespucci Beach, plus a container port and industrial yard.
- Added an outer ring road connecting the outskirts and landmarks.
- Added three skyline towers to give downtown a more recognizable silhouette.
- Added enterable interiors for city businesses, with distinct room palettes and simple counters, seating and service fixtures.
- Added Sunset Diner for health-restoring meals and drinks, and City Auto for purchasing new sedan, sports and SUV vehicles.
- These are original procedural prototype environments and meshes; a final art pass, audio, detailed interiors and device playtesting are still required.


## Android APK builds

Pushing to `main` triggers the Android debug export workflow. The installable ARM64 APK is published as the `LosSantos-Android-APK` GitHub Actions artifact.
