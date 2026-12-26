extends Node3D
## Procedural original greybox district. All geometry is generated at runtime.

const BLOCK_SPACING := 18.0
const ROAD_WIDTH := 5.0
const CITY_EXTENT := 180.0

func _ready() -> void:
    randomize()
    _make_environment()
    _make_city()
    var player := preload("res://scenes/player.tscn").instantiate()
    player.position = Vector3(0, 0.1, 8)
    add_child(player)

    var wanted := Node.new()
    wanted.name = "WantedSystem"
    wanted.set_script(preload("res://scripts/wanted_system.gd"))
    add_child(wanted)

    var vehicle_script := preload("res://scripts/vehicle_controller.gd")
    var vehicle := CharacterBody3D.new()
    vehicle.set_script(vehicle_script)
    vehicle.position = Vector3(-2.2, 0.05, 4.0)
    add_child(vehicle)

    _spawn_pedestrians()
    _spawn_traffic()
    _spawn_police(player, wanted)
    var settings := CanvasLayer.new()
    settings.set_script(preload("res://scripts/settings_menu.gd"))
    add_child(settings)

func _spawn_pedestrians() -> void:
    for i in range(12):
        var npc := CharacterBody3D.new()
        npc.set_script(preload("res://scripts/pedestrian_ai.gd"))
        npc.position = Vector3(randf_range(-70, 70), 0.15, randf_range(-70, 70))
        add_child(npc)

func _spawn_traffic() -> void:
    for i in range(4):
        var car := CharacterBody3D.new()
        car.set_script(preload("res://scripts/traffic_ai.gd"))
        car.position = Vector3(-70.0 + float(i) * 28.0, 0.1, -8.0)
        add_child(car)
        car.set_route(PackedVector3Array([
            Vector3(-75, 0.1, -8), Vector3(75, 0.1, -8),
            Vector3(75, 0.1, 8), Vector3(-75, 0.1, 8)
        ]))

func _spawn_police(player: Node3D, wanted: Node) -> void:
    for i in range(2):
        var unit := CharacterBody3D.new()
        unit.set_script(preload("res://scripts/police_ai.gd"))
        unit.position = Vector3(45.0 + float(i) * 8.0, 0.1, 45.0)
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
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -30, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    sun.add_to_group("sun_lights")
    add_child(sun)

func _make_city() -> void:
    _box(Vector3(0, -0.18, 0), Vector3(CITY_EXTENT, 0.36, CITY_EXTENT), Color(0.16, 0.17, 0.18))
    for i in range(-5, 6):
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

    for x in range(-5, 5):
        for z in range(-5, 5):
            if abs(x) < 2 and abs(z) < 2:
                continue
            var seed := abs(x * 37 + z * 19)
            var height := 9.0 + float(seed % 7) * 2.8
            var width := 7.0 + float(seed % 3) * 0.65
            var depth := 7.0 + float((seed / 3) % 3) * 0.65
            var center := Vector3(x * BLOCK_SPACING + 8.0, height * 0.5 + 0.2, z * BLOCK_SPACING + 8.0)
            var palette := [Color(0.38, 0.40, 0.43), Color(0.48, 0.43, 0.37), Color(0.34, 0.39, 0.42), Color(0.52, 0.50, 0.44)]
            _building(center, Vector3(width, height, depth), palette[seed % palette.size()], seed)

func _sidewalk(pos: Vector3, size: Vector3) -> void:
    _box(pos, size, Color(0.43, 0.43, 0.41))

func _building(pos: Vector3, size: Vector3, color: Color, seed: int) -> void:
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
