extends Node3D
## Procedural original district with city-wide ambient population and accessible prototype interiors. All geometry is generated at runtime.

const BLOCK_SPACING := 18.0
const ROAD_WIDTH := 5.0
const CITY_EXTENT := 252.0

var device_profile: Node
var day_cycle := 0.22
var sun_light: DirectionalLight3D
var world_environment: Environment
var street_lights: Array[OmniLight3D] = []

func _ready() -> void:
    randomize()
    device_profile = Node.new()
    device_profile.name = "DeviceProfile"
    device_profile.set_script(preload("res://scripts/device_profile.gd"))
    add_child(device_profile)
    Engine.max_fps = int(device_profile.target_fps)
    _make_environment()
    _make_city()
    _make_street_furniture()
    _make_vehicle_hubs()
    _make_hospital()
    var player := preload("res://scenes/player.tscn").instantiate()
    player.position = Vector3(0, 0.1, 8)
    add_child(player)

    var wanted := Node.new()
    wanted.name = "WantedSystem"
    wanted.set_script(preload("res://scripts/wanted_system.gd"))
    add_child(wanted)
    player.wanted_system = wanted

    var businesses := Node3D.new()
    businesses.name = "CityBusinesses"
    businesses.set_script(preload("res://scripts/city_businesses.gd"))
    businesses.wanted = wanted
    add_child(businesses)

    var vehicle_script := preload("res://scripts/vehicle_controller.gd")
    var vehicle := CharacterBody3D.new()
    vehicle.set_script(vehicle_script)
    vehicle.position = Vector3(-2.2, 0.05, 4.0)
    vehicle.vehicle_style = "sedan"
    add_child(vehicle)

    # Distinct parked personal vehicles around downtown.
    var parked_specs := [
        {"style": "sports", "position": Vector3(-34.0, 0.05, 14.0), "rotation": 1.5708},
        {"style": "suv", "position": Vector3(34.0, 0.05, -14.0), "rotation": -1.5708},
        {"style": "van", "position": Vector3(-52.0, 0.05, -34.0), "rotation": 0.0},
        {"style": "muscle", "position": Vector3(52.0, 0.05, 34.0), "rotation": 3.14159},
        {"style": "sports", "position": Vector3(16.0, 0.05, -52.0), "rotation": 0.0},
        {"style": "suv", "position": Vector3(-16.0, 0.05, 52.0), "rotation": 3.14159}
    ]
    for spec in parked_specs:
        var parked := CharacterBody3D.new()
        parked.set_script(vehicle_script)
        parked.vehicle_style = String(spec["style"])
        parked.position = spec["position"]
        parked.rotation.y = float(spec["rotation"])
        add_child(parked)

    var helicopter := CharacterBody3D.new()
    helicopter.set_script(preload("res://scripts/air_vehicle_controller.gd"))
    helicopter.vehicle_kind = "helicopter"
    helicopter.position = Vector3(58.0, 0.1, 108.0)
    add_child(helicopter)

    var jet := CharacterBody3D.new()
    jet.set_script(preload("res://scripts/air_vehicle_controller.gd"))
    jet.vehicle_kind = "jet"
    jet.position = Vector3(-42.0, 0.1, 124.0)
    add_child(jet)

    var plane := CharacterBody3D.new()
    plane.set_script(preload("res://scripts/air_vehicle_controller.gd"))
    plane.vehicle_kind = "plane"
    plane.position = Vector3(8.0, 0.1, 124.0)
    add_child(plane)

    var boat := CharacterBody3D.new()
    boat.set_script(preload("res://scripts/boat_controller.gd"))
    boat.position = Vector3(0.0, 0.0, -130.0)
    add_child(boat)

    var missions := Node3D.new()
    missions.name = "MissionManager"
    missions.set_script(preload("res://scripts/mission_manager.gd"))
    missions.player = player
    add_child(missions)

    _spawn_pedestrians()
    _spawn_traffic()
    _spawn_police(player, wanted)

    var streaming := Node.new()
    streaming.name = "WorldStreaming"
    streaming.set_script(preload("res://scripts/world_streaming.gd"))
    streaming.player = player
    streaming.pedestrian_active_distance = float(device_profile.pedestrian_distance)
    streaming.traffic_active_distance = float(device_profile.traffic_distance)
    streaming.police_active_distance = float(device_profile.police_distance)
    add_child(streaming)

    var settings := CanvasLayer.new()
    settings.set_script(preload("res://scripts/settings_menu.gd"))
    add_child(settings)

func _process(delta: float) -> void:
    day_cycle = fposmod(day_cycle + delta / 900.0, 1.0)
    var daylight := maxf(0.06, sin(day_cycle * TAU))
    if is_instance_valid(sun_light):
        sun_light.rotation_degrees = Vector3(-90.0 + daylight * 58.0, -30.0, 0.0)
        sun_light.light_energy = 0.08 + daylight * 1.25
        sun_light.light_color = Color(1.0, 0.72, 0.48).lerp(Color.WHITE, clampf(daylight * 1.8, 0.0, 1.0))
    if world_environment != null:
        world_environment.ambient_light_energy = 0.22 + daylight * 0.62
        world_environment.ambient_light_color = Color(0.20, 0.24, 0.38).lerp(Color(0.72, 0.78, 0.88), daylight)
    for street_light in street_lights:
        street_light.light_energy = 0.0 if daylight > 0.34 else 0.85

func _make_hospital() -> void:
    var center := Vector3(140.0, 0.0, 0.0)
    _box(center + Vector3(0, 5.5, 0), Vector3(30, 11, 24), Color(0.76, 0.79, 0.81))
    _box(center + Vector3(0, 11.1, 0), Vector3(31, 0.35, 25), Color(0.22, 0.28, 0.34))
    _box(center + Vector3(0, 2.1, 12.2), Vector3(7.5, 4.2, 0.35), Color(0.20, 0.57, 0.68))
    _box(center + Vector3(0, 8.3, 12.25), Vector3(5.2, 1.1, 0.18), Color(0.88, 0.93, 0.95))
    var sign := Label3D.new()
    sign.text = "CITY MEDICAL CENTER"
    sign.position = center + Vector3(0, 8.35, 12.45)
    sign.font_size = 44
    sign.modulate = Color(0.08, 0.32, 0.42)
    add_child(sign)
    _box(center + Vector3(0, 0.08, 17.0), Vector3(18, 0.12, 9.0), Color(0.28, 0.30, 0.32))
    _box(center + Vector3(0, 6.1, 12.45), Vector3(2.2, 0.55, 0.18), Color(0.78, 0.12, 0.15))
    _box(center + Vector3(0, 6.1, 12.45), Vector3(0.55, 2.2, 0.18), Color(0.78, 0.12, 0.15))
    var marker := Marker3D.new()
    marker.name = "HospitalRespawn"
    marker.position = center + Vector3(0, 0.15, 20.0)
    marker.add_to_group("hospital_spawn")
    add_child(marker)

func _make_vehicle_hubs() -> void:
    # A small original airfield beyond the city edge.
    _box(Vector3(0, -0.02, 123), Vector3(112, 0.18, 30), Color(0.19, 0.20, 0.21))
    for stripe_x in range(-5, 6):
        _box(Vector3(float(stripe_x) * 9.0, 0.09, 123), Vector3(0.22, 0.025, 2.2), Color(0.92, 0.91, 0.82))
    _box(Vector3(58, 0.06, 108), Vector3(19, 0.12, 19), Color(0.24, 0.25, 0.26))
    _box(Vector3(58, 0.14, 108), Vector3(12, 0.04, 12), Color(0.9, 0.85, 0.2))
    # Original marina water and wooden access pier, outside the street grid.
    var water := MeshInstance3D.new()
    var water_mesh := PlaneMesh.new()
    water_mesh.size = Vector2(110, 72)
    water.mesh = water_mesh
    water.position = Vector3(0, -0.08, -130)
    var water_mat := StandardMaterial3D.new()
    water_mat.albedo_color = Color(0.035, 0.24, 0.34)
    water_mat.metallic = 0.22
    water_mat.roughness = 0.2
    water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    water_mat.albedo_color.a = 0.92
    water.material_override = water_mat
    add_child(water)
    _box(Vector3(0, 0.12, -123), Vector3(15, 0.35, 18), Color(0.35, 0.25, 0.15))
    for pier_x in [-6.5, 6.5]:
        for pier_z in [-130, -124, -118]:
            _box(Vector3(pier_x, -0.35, pier_z), Vector3(0.35, 1.2, 0.35), Color(0.24, 0.17, 0.11))


func _make_street_furniture() -> void:
    # Street lamps, palms and benches make the free-roam district feel less like a test grid.
    for road_index in range(-4, 5, 2):
        for side in [-1, 1]:
            var lamp_x := float(road_index) * BLOCK_SPACING + float(side) * 4.4
            var lamp_z := float(road_index) * BLOCK_SPACING + float(side) * 4.4
            var pole := CylinderMesh.new()
            pole.top_radius = 0.075
            pole.bottom_radius = 0.12
            pole.height = 5.2
            _visual(pole, Vector3(lamp_x, 2.7, lamp_z), Color(0.16, 0.18, 0.20))
            var arm := BoxMesh.new()
            arm.size = Vector3(1.0, 0.09, 0.09)
            _visual(arm, Vector3(lamp_x + 0.42, 5.15, lamp_z), Color(0.16, 0.18, 0.20))
            var head := BoxMesh.new()
            head.size = Vector3(0.48, 0.16, 0.28)
            var light := MeshInstance3D.new()
            light.mesh = head
            light.position = Vector3(lamp_x + 0.82, 5.08, lamp_z)
            var light_mat := StandardMaterial3D.new()
            light_mat.albedo_color = Color(1.0, 0.82, 0.48)
            light_mat.emission_enabled = true
            light_mat.emission = Color(1.0, 0.62, 0.22)
            light.material_override = light_mat
            add_child(light)
            var lamp_light := OmniLight3D.new()
            lamp_light.position = Vector3(lamp_x + 0.82, 4.95, lamp_z)
            lamp_light.omni_range = 9.0
            lamp_light.light_energy = 0.0
            lamp_light.shadow_enabled = false
            add_child(lamp_light)
            street_lights.append(lamp_light)

    for palm_pos in [Vector3(-86, 0, -86), Vector3(86, 0, -86), Vector3(-86, 0, 86), Vector3(86, 0, 86), Vector3(-68, 0, 68), Vector3(68, 0, -68)]:
        var trunk := CylinderMesh.new()
        trunk.top_radius = 0.22
        trunk.bottom_radius = 0.34
        trunk.height = 4.2
        _visual(trunk, palm_pos + Vector3(0, 2.1, 0), Color(0.38, 0.25, 0.15))
        for leaf_index in range(6):
            var leaf := BoxMesh.new()
            leaf.size = Vector3(0.22, 0.12, 3.2)
            var leaf_node := MeshInstance3D.new()
            leaf_node.mesh = leaf
            leaf_node.position = palm_pos + Vector3(0, 4.2, 0)
            leaf_node.rotation.y = TAU * float(leaf_index) / 6.0
            leaf_node.rotation.x = -0.22
            var leaf_mat := StandardMaterial3D.new()
            leaf_mat.albedo_color = Color(0.12, 0.34, 0.18)
            leaf_node.material_override = leaf_mat
            add_child(leaf_node)

    for bench_pos in [Vector3(-8, 0.55, 8), Vector3(8, 0.55, -8), Vector3(-8, 0.55, -8), Vector3(8, 0.55, 8)]:
        var seat := BoxMesh.new()
        seat.size = Vector3(2.2, 0.16, 0.62)
        _visual(seat, bench_pos, Color(0.34, 0.22, 0.13))
        var back := BoxMesh.new()
        back.size = Vector3(2.2, 0.72, 0.14)
        _visual(back, bench_pos + Vector3(0, 0.42, 0.24), Color(0.34, 0.22, 0.13))

func _spawn_pedestrians() -> void:
    for i in range(int(device_profile.pedestrian_count)):
        var npc := CharacterBody3D.new()
        npc.set_script(preload("res://scripts/pedestrian_ai.gd"))
        npc.position = Vector3(randf_range(-120, 120), 0.15, randf_range(-84, 84))
        add_child(npc)

func _spawn_traffic() -> void:
    # Three cars on each of eight district-wide loops: 24 active traffic vehicles.
    for route_index in range(12):
        var road_z := -110.0 + float(route_index) * 20.0
        var route := PackedVector3Array([
            Vector3(-120, 0.1, road_z - 2.5),
            Vector3(120, 0.1, road_z - 2.5),
            Vector3(120, 0.1, road_z + 2.5),
            Vector3(-120, 0.1, road_z + 2.5)
        ])
        var signal_controller := Node3D.new()
        signal_controller.name = "TrafficSignal_%d" % route_index
        signal_controller.set_script(preload("res://scripts/traffic_signal.gd"))
        signal_controller.position = Vector3(0.0, 0.0, road_z)
        add_child(signal_controller)

        for car_index in range(int(device_profile.traffic_per_route)):
            var car := CharacterBody3D.new()
            car.set_script(preload("res://scripts/traffic_ai.gd"))
            car.position = route[0] + Vector3(float(car_index) * 48.0, 0, 0)
            add_child(car)
            car.signal_controller = signal_controller
            car.set_route(route)

func _spawn_police(player: Node3D, wanted: Node) -> void:
    for i in range(int(device_profile.police_count)):
        var unit := CharacterBody3D.new()
        unit.set_script(preload("res://scripts/police_ai.gd"))
        unit.position = Vector3(45.0 + float(i % 3) * 8.0, 0.1, 45.0 + float(i / 3) * 9.0)
        add_child(unit)
        unit.target = player
        unit.wanted = wanted

func _make_environment() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.72, 0.78, 0.88)
    e.ambient_light_energy = 0.7
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = e
    world_environment = e
    add_child(env)

    sun_light = DirectionalLight3D.new()
    sun_light.rotation_degrees = Vector3(-48, -30, 0)
    sun_light.light_energy = 1.15
    sun_light.shadow_enabled = bool(device_profile.shadows_enabled)
    sun_light.add_to_group("sun_lights")
    add_child(sun_light)

func _make_city() -> void:
    _box(Vector3(0, -0.18, 0), Vector3(CITY_EXTENT, 0.36, CITY_EXTENT), Color(0.16, 0.17, 0.18))
    for i in range(-7, 8):
        var lane := float(i) * BLOCK_SPACING
        _box(Vector3(lane, 0.015, 0), Vector3(ROAD_WIDTH, 0.03, CITY_EXTENT), Color(0.22, 0.23, 0.24))
        _box(Vector3(0, 0.016, lane), Vector3(CITY_EXTENT, 0.03, ROAD_WIDTH), Color(0.22, 0.23, 0.24))
        _sidewalk(Vector3(lane - 3.2, 0.09, 0), Vector3(1.0, 0.18, CITY_EXTENT))
        _sidewalk(Vector3(lane + 3.2, 0.09, 0), Vector3(1.0, 0.18, CITY_EXTENT))
        _sidewalk(Vector3(0, 0.09, lane - 3.2), Vector3(CITY_EXTENT, 0.18, 1.0))
        _sidewalk(Vector3(0, 0.09, lane + 3.2), Vector3(CITY_EXTENT, 0.18, 1.0))
        for mark in range(-4, 5):
            _box(Vector3(lane, 0.04, mark * 19.0), Vector3(0.12, 0.025, 2.2), Color(0.82, 0.79, 0.65))
            _box(Vector3(mark * 19.0, 0.04, lane), Vector3(2.2, 0.025, 0.12), Color(0.82, 0.79, 0.65))

    for x in range(-7, 7):
        for z in range(-7, 7):
            if abs(x) < 2 and abs(z) < 2:
                continue
            var seed := abs(x * 37 + z * 19)
            var height := 9.0 + float(seed % 7) * 2.8
            var width := 7.0 + float(seed % 3) * 0.65
            var depth := 7.0 + float((seed / 3) % 3) * 0.65
            var center := Vector3(x * BLOCK_SPACING + 8.0, height * 0.5 + 0.2, z * BLOCK_SPACING + 8.0)
            var palette := [Color(0.38, 0.40, 0.43), Color(0.48, 0.43, 0.37), Color(0.34, 0.39, 0.42), Color(0.52, 0.50, 0.44)]
            _building(center, Vector3(width, height, depth), palette[seed % palette.size()], seed)

func _create_interior(building_pos: Vector3, building_size: Vector3, seed: int) -> void:
    var room_index := int(seed % 9)
    var room_origin := Vector3(250.0 + float(room_index) * 12.0, -28.0, 0)
    var room_size := Vector3(8.0, 3.4, 8.0)
    var floor_color := Color(0.34, 0.31, 0.27)
    _box(room_origin + Vector3(0, -0.18, 0), Vector3(room_size.x, 0.36, room_size.z), floor_color)
    _box(room_origin + Vector3(0, room_size.y * 0.5, -room_size.z * 0.5), Vector3(room_size.x, room_size.y, 0.25), Color(0.48, 0.45, 0.40))
    _box(room_origin + Vector3(-room_size.x * 0.5, room_size.y * 0.5, 0), Vector3(0.25, room_size.y, room_size.z), Color(0.48, 0.45, 0.40))
    _box(room_origin + Vector3(room_size.x * 0.5, room_size.y * 0.5, 0), Vector3(0.25, room_size.y, room_size.z), Color(0.48, 0.45, 0.40))
    _box(room_origin + Vector3(0, room_size.y * 0.5, room_size.z * 0.5), Vector3(room_size.x, room_size.y, 0.25), Color(0.48, 0.45, 0.40))
    _box(room_origin + Vector3(0, room_size.y + 0.12, 0), Vector3(room_size.x, 0.24, room_size.z), Color(0.39, 0.38, 0.35))
    # Simple original furniture gives each accessible space a readable purpose.
    _box(room_origin + Vector3(-1.6, 0.55, -1.2), Vector3(2.2, 1.1, 1.0), Color(0.28, 0.22, 0.18))
    _box(room_origin + Vector3(1.5, 0.45, 1.2), Vector3(1.5, 0.9, 0.8), Color(0.18, 0.27, 0.30))
    _make_portal(building_pos + Vector3(0, 0.9, building_size.z * 0.5 + 0.8), room_origin + Vector3(0, 0.1, 2.4), "Enter")
    _make_portal(room_origin + Vector3(0, 0.9, -3.2), building_pos + Vector3(0, 0.1, building_size.z * 0.5 + 4.0), "Exit")

func _make_portal(portal_position: Vector3, destination: Vector3, label_text: String) -> void:
    var portal := Area3D.new()
    portal.position = portal_position
    portal.collision_layer = 0
    portal.collision_mask = 1
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.8, 2.0, 1.8)
    shape_node.shape = shape
    portal.add_child(shape_node)
    portal.body_entered.connect(_on_portal_body_entered.bind(destination, label_text))
    add_child(portal)

func _on_portal_body_entered(body: Node3D, destination: Vector3, label_text: String) -> void:
    if body.is_in_group("player"):
        body.global_position = destination
        if body is CharacterBody3D:
            body.velocity = Vector3.ZERO

func _sidewalk(pos: Vector3, size: Vector3) -> void:
    _box(pos, size, Color(0.43, 0.43, 0.41))

func _building(pos: Vector3, size: Vector3, color: Color, seed: int) -> void:
    var has_interior := seed % 9 == 0
    if has_interior:
        # Leave a ground-floor doorway gap in the front wall of selected buildings.
        var wall_z := size.z * 0.5
        var side_width := (size.x - 1.5) * 0.5
        _box(pos + Vector3(-size.x * 0.25 - 0.375, 0, 0), Vector3(side_width, size.y, size.z), color)
        _box(pos + Vector3(size.x * 0.25 + 0.375, 0, 0), Vector3(side_width, size.y, size.z), color)
        _box(pos + Vector3(0, size.y * 0.5 - 1.25, 0), Vector3(1.5, 2.5, size.z), color)
        _create_interior(pos, size, seed)
    else:
        _box(pos, size, color)
    var roof := BoxMesh.new()
    roof.size = Vector3(size.x + 0.25, 0.22, size.z + 0.25)
    _visual(roof, pos + Vector3(0, size.y * 0.5 + 0.12, 0), color.darkened(0.22))
    var floors := int(size.y / 3.0)
    for floor_index in range(1, floors + 1):
        for side in [-1, 1]:
            for column in range(2):
                var window := BoxMesh.new()
                window.size = Vector3(0.72, 1.05, 0.08)
                var wx := pos.x + (float(column) - 0.5) * (size.x * 0.48)
                var wz := pos.z + float(side) * (size.z * 0.5 + 0.045)
                var wy := pos.y - size.y * 0.5 + float(floor_index) * 2.6
                _visual(window, Vector3(wx, wy, wz), Color(0.16, 0.29, 0.36) if (seed + floor_index + column) % 4 == 0 else Color(0.22, 0.31, 0.35))

func _visual(mesh: Mesh, pos: Vector3, color: Color) -> void:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.78
    instance.material_override = mat
    add_child(instance)

func _box(pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := BoxMesh.new()
    mesh.size = size
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.9
    visual.material_override = mat
    body.add_child(visual)
    var shape := CollisionShape3D.new()
    var box_shape := BoxShape3D.new()
    box_shape.size = size
    shape.shape = box_shape
    body.add_child(shape)
    add_child(body)
