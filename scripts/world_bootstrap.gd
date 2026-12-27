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
    add_to_group("world_controller")
    randomize()
    device_profile = Node.new()
    device_profile.name = "DeviceProfile"
    device_profile.set_script(preload("res://scripts/device_profile.gd"))
    add_child(device_profile)
    Engine.max_fps = int(device_profile.target_fps)
    _make_environment()
    _make_city()
    _make_road_hazards()
    _make_rough_road_sections()
    _make_street_furniture()
    _make_parking_areas()
    _make_bus_stops_and_signs()
    _make_city_landmarks()
    _make_vehicle_hubs()
    _make_hospital()
    var player := preload("res://scenes/player.tscn").instantiate()
    player.position = Vector3(0, 0.1, 8)
    add_child(player)

    var weather := Node3D.new()
    weather.name = "WeatherController"
    weather.set_script(preload("res://scripts/weather_controller.gd"))
    weather.player = player
    weather.environment = world_environment
    add_child(weather)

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
        {"style": "suv", "position": Vector3(-16.0, 0.05, 52.0), "rotation": 3.14159},
        {"style": "compact", "position": Vector3(70.0, 0.05, -42.0), "rotation": 1.5708},
        {"style": "hatchback", "position": Vector3(-70.0, 0.05, 42.0), "rotation": -1.5708},
        {"style": "pickup", "position": Vector3(82.0, 0.05, 18.0), "rotation": 3.14159},
        {"style": "wagon", "position": Vector3(-82.0, 0.05, -18.0), "rotation": 0.0},
        {"style": "taxi", "position": Vector3(92.0, 0.05, -62.0), "rotation": 1.5708},
        {"style": "offroad", "position": Vector3(-92.0, 0.05, 62.0), "rotation": -1.5708},
        {"style": "delivery", "position": Vector3(104.0, 0.05, 2.0), "rotation": 3.14159},
        {"style": "van", "position": Vector3(-104.0, 0.05, -2.0), "rotation": 0.0},
        {"style": "bus", "position": Vector3(-54.0, 0.05, 7.0), "rotation": 0.0}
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
    var rain_strength := 0.0
    var weather_nodes := get_tree().get_nodes_in_group("weather_controller")
    if not weather_nodes.is_empty() and is_instance_valid(weather_nodes[0]):
        rain_strength = clampf(float(weather_nodes[0].get("rain_strength")), 0.0, 1.0)
    var overcast_factor := 1.0 - rain_strength * 0.28
    if is_instance_valid(sun_light):
        sun_light.rotation_degrees = Vector3(-90.0 + daylight * 58.0, -30.0, 0.0)
        sun_light.light_energy = (0.08 + daylight * 1.25) * overcast_factor
        sun_light.light_color = Color(1.0, 0.72, 0.48).lerp(Color.WHITE, clampf(daylight * 1.8, 0.0, 1.0)).lerp(Color(0.62, 0.69, 0.78), rain_strength * 0.65)
    if world_environment != null:
        world_environment.ambient_light_energy = (0.22 + daylight * 0.62) * (1.0 - rain_strength * 0.18)
        world_environment.ambient_light_color = Color(0.20, 0.24, 0.38).lerp(Color(0.72, 0.78, 0.88), daylight).lerp(Color(0.43, 0.49, 0.57), rain_strength * 0.55)
    for street_light in street_lights:
        street_light.light_energy = 0.85 if daylight <= 0.34 or rain_strength > 0.28 else 0.0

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
    water.add_to_group("water_surface")
    var water_shader := Shader.new()
    water_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float reflection_strength = 0.32;
uniform float surface_roughness = 0.22;
varying vec3 world_position;
void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
    vec2 ripple_uv = SCREEN_UV + vec2(sin(world_position.x * 0.075 + TIME) * 0.0025, cos(world_position.z * 0.065 + TIME * 0.8) * 0.0025);
    vec3 screen_reflection = texture(screen_texture, ripple_uv).rgb;
    vec3 deep_water = vec3(0.018, 0.105, 0.16);
    float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);
    ALBEDO = mix(deep_water, screen_reflection, reflection_strength * (0.22 + fresnel * 0.78));
    METALLIC = 0.28;
    ROUGHNESS = surface_roughness;
    ALPHA = 0.96;
}
"""
    var water_material := ShaderMaterial.new()
    water_material.shader = water_shader
    water_material.set_shader_parameter("reflection_strength", 0.32)
    water_material.set_shader_parameter("surface_roughness", 0.22)
    water.material_override = water_material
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
            lamp_light.shadow_bias = 0.08
            lamp_light.shadow_normal_bias = 1.0
            lamp_light.add_to_group("street_shadow_lights")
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



func _make_parking_areas() -> void:
    # Three compact surface car parks, with painted bays and wheel stops.
    var lots := [
        {"center": Vector3(72.0, 0.015, 72.0), "count": 6},
        {"center": Vector3(-72.0, 0.015, -72.0), "count": 6},
        {"center": Vector3(112.0, 0.015, -48.0), "count": 5}
    ]
    for lot in lots:
        var center: Vector3 = lot["center"]
        var count: int = lot["count"]
        var asphalt := BoxMesh.new()
        asphalt.size = Vector3(19.0, 0.035, 13.0)
        _visual(asphalt, center, Color(0.13, 0.14, 0.15))
        var divider := BoxMesh.new()
        divider.size = Vector3(0.13, 0.025, 8.0)
        for bay in range(count):
            var x := center.x - float(count - 1) * 1.55 + float(bay) * 3.1
            _visual(divider, Vector3(x, 0.045, center.z - 1.0), Color(0.88, 0.86, 0.75))
            var stop := BoxMesh.new()
            stop.size = Vector3(2.2, 0.12, 0.16)
            _visual(stop, Vector3(x, 0.11, center.z - 5.0), Color(0.68, 0.67, 0.61))
        var end_line := BoxMesh.new()
        end_line.size = Vector3(17.0, 0.025, 0.14)
        _visual(end_line, center + Vector3(0, 0.045, 3.8), Color(0.88, 0.86, 0.75))
        _city_sign(center + Vector3(0, 3.4, 6.7), "PUBLIC PARKING", Color(0.76, 0.91, 0.78))


func _make_bus_stops_and_signs() -> void:
    # Shelters and route poles add recognizable street-level landmarks without physics overhead.
    var stops := [
        Vector3(-54.0, 0.0, 7.0),
        Vector3(54.0, 0.0, -7.0),
        Vector3(-7.0, 0.0, 54.0),
        Vector3(7.0, 0.0, -54.0)
    ]
    for stop_pos in stops:
        var roof := BoxMesh.new()
        roof.size = Vector3(3.8, 0.16, 1.55)
        _visual(roof, stop_pos + Vector3(0, 2.45, 0), Color(0.16, 0.22, 0.27))
        for x_side in [-1.7, 1.7]:
            for z_side in [-0.58, 0.58]:
                var post := BoxMesh.new()
                post.size = Vector3(0.10, 2.35, 0.10)
                _visual(post, stop_pos + Vector3(x_side, 1.2, z_side), Color(0.22, 0.25, 0.27))
        var glass := BoxMesh.new()
        glass.size = Vector3(3.2, 1.45, 0.045)
        var glass_node := MeshInstance3D.new()
        glass_node.mesh = glass
        glass_node.position = stop_pos + Vector3(0, 1.35, -0.56)
        var glass_mat := StandardMaterial3D.new()
        glass_mat.albedo_color = Color(0.28, 0.48, 0.55, 0.42)
        glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        glass_mat.roughness = 0.18
        glass_node.material_override = glass_mat
        add_child(glass_node)
        var seat := BoxMesh.new()
        seat.size = Vector3(2.6, 0.14, 0.48)
        _visual(seat, stop_pos + Vector3(0, 0.62, 0.18), Color(0.30, 0.24, 0.18))
        var pole := BoxMesh.new()
        pole.size = Vector3(0.12, 2.6, 0.12)
        _visual(pole, stop_pos + Vector3(2.35, 1.3, 0.0), Color(0.18, 0.20, 0.22))
        var route_board := BoxMesh.new()
        route_board.size = Vector3(0.72, 0.92, 0.12)
        _visual(route_board, stop_pos + Vector3(2.35, 2.05, 0.0), Color(0.10, 0.36, 0.43))
        var route_label := Label3D.new()
        route_label.text = "BUS\\nSTOP"
        route_label.position = stop_pos + Vector3(2.35, 2.05, 0.09)
        route_label.font_size = 22
        route_label.pixel_size = 0.009
        route_label.modulate = Color(0.94, 0.96, 0.91)
        add_child(route_label)

    # A small set of district direction signs at the outer approaches.
    _direction_sign(Vector3(118, 0.0, 118), "DOWNTOWN", "AIRFIELD")
    _direction_sign(Vector3(-118, 0.0, 118), "LIBERTY PARK", "STADIUM")
    _direction_sign(Vector3(118, 0.0, -118), "PORT", "VESPUCCI BEACH")


func _direction_sign(pos: Vector3, upper_text: String, lower_text: String) -> void:
    var post := CylinderMesh.new()
    post.top_radius = 0.08
    post.bottom_radius = 0.12
    post.height = 3.8
    _visual(post, pos + Vector3(0, 1.9, 0), Color(0.18, 0.20, 0.21))
    var board := BoxMesh.new()
    board.size = Vector3(3.8, 1.35, 0.16)
    _visual(board, pos + Vector3(0, 3.45, 0), Color(0.10, 0.30, 0.23))
    var label := Label3D.new()
    label.text = upper_text + "\\n" + lower_text
    label.position = pos + Vector3(0, 3.45, 0.10)
    label.font_size = 25
    label.pixel_size = 0.012
    label.modulate = Color(0.94, 0.93, 0.80)
    label.outline_size = 5
    add_child(label)

func _make_city_landmarks() -> void:
    # Civic plaza in the open downtown core.
    _box(Vector3(0,0.02,0), Vector3(30,0.16,30), Color(0.34,0.36,0.37))
    _box(Vector3(0,0.12,0), Vector3(8,0.08,8), Color(0.22,0.30,0.33))
    var fountain := CylinderMesh.new()
    fountain.top_radius = 2.8
    fountain.bottom_radius = 3.2
    fountain.height = 0.65
    _visual(fountain, Vector3(0,0.52,0), Color(0.48,0.54,0.58))
    var water := CylinderMesh.new()
    water.top_radius = 2.45
    water.bottom_radius = 2.45
    water.height = 0.08
    _visual(water, Vector3(0,0.9,0), Color(0.12,0.48,0.62))
    _box(Vector3(0,2.1,0), Vector3(0.45,2.4,0.45), Color(0.72,0.73,0.70))
    for angle_index in range(8):
        var angle := TAU * float(angle_index) / 8.0
        var tree_pos := Vector3(cos(angle)*11.0,0,sin(angle)*11.0)
        _make_city_tree(tree_pos, 3.2)
        _box(tree_pos + Vector3(0,0.48,0), Vector3(2.0,0.12,0.7), Color(0.28,0.19,0.12))

    # Public park on the western edge with paths, lawn, benches and a playground.
    _box(Vector3(-148,-0.01,0), Vector3(34,0.18,68), Color(0.18,0.34,0.20))
    _box(Vector3(-148,0.10,0), Vector3(4,0.06,62), Color(0.62,0.57,0.45))
    _box(Vector3(-148,0.11,0), Vector3(29,0.05,3), Color(0.62,0.57,0.45))
    for x in [-160.0,-150.0,-138.0]:
        for z in [-24.0,-12.0,12.0,24.0]:
            _make_city_tree(Vector3(x,0,z), 2.7 + float(int(absf(x+z)) % 3)*0.25)
    for bench_z in [-18.0,0.0,18.0]:
        _box(Vector3(-151,0.62,bench_z), Vector3(2.4,0.16,0.62), Color(0.34,0.22,0.13))
        _box(Vector3(-151,1.0,bench_z+0.25), Vector3(2.4,0.68,0.14), Color(0.34,0.22,0.13))
    _box(Vector3(-139,0.55,-8), Vector3(4.0,0.12,0.35), Color(0.88,0.30,0.14))
    _box(Vector3(-139,1.35,-8), Vector3(0.16,1.6,0.16), Color(0.20,0.22,0.25))
    _box(Vector3(-139,2.1,-8), Vector3(3.2,0.14,0.14), Color(0.20,0.22,0.25))
    _city_sign(Vector3(-148,4.0,34), "LIBERTY PARK", Color(0.78,0.91,0.72))

    # Sports stadium beyond the north-west blocks.
    _box(Vector3(-148,0.0,112), Vector3(54,0.25,36), Color(0.16,0.20,0.18))
    _box(Vector3(-148,0.16,112), Vector3(34,0.12,20), Color(0.12,0.40,0.19))
    for side in [-1.0,1.0]:
        _box(Vector3(-148+side*22.0,3.0,112), Vector3(7,5.8,34), Color(0.42,0.45,0.49))
        for row in range(4):
            _box(Vector3(-148+side*(18.5+float(row)*1.1),0.9+float(row)*0.75,112), Vector3(1.0,0.18,30), Color(0.72,0.30,0.16))
    for z in [94.0,130.0]:
        _box(Vector3(-148,3.0,z), Vector3(40,5.8,6), Color(0.38,0.42,0.46))
    _city_sign(Vector3(-148,7.2,133), "LOS SANTOS STADIUM", Color(0.95,0.84,0.48))
    for lx in [-171.0,-125.0]:
        var pole := CylinderMesh.new()
        pole.top_radius = 0.12
        pole.bottom_radius = 0.18
        pole.height = 11.0
        _visual(pole, Vector3(lx,5.5,112), Color(0.20,0.22,0.24))
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(lx,10.8,112)
        lamp.omni_range = 22.0
        lamp.light_energy = 0.0
        add_child(lamp)
        street_lights.append(lamp)

    # Downtown landmark towers, visible above the low-rise blocks.
    var tower_specs := [
        {"p":Vector3(-8,0,-42),"h":48.0,"c":Color(0.30,0.39,0.46),"w":12.0},
        {"p":Vector3(10,0,-42),"h":36.0,"c":Color(0.42,0.43,0.41),"w":9.0},
        {"p":Vector3(-8,0,42),"h":31.0,"c":Color(0.38,0.42,0.45),"w":10.0}
    ]
    for spec in tower_specs:
        var tower_pos: Vector3 = spec["p"]
        var tower_h: float = spec["h"]
        var tower_w: float = spec["w"]
        var tower_color: Color = spec["c"]
        _box(tower_pos + Vector3(0,tower_h*0.5,0), Vector3(tower_w,tower_h,tower_w), tower_color)
        _box(tower_pos + Vector3(0,tower_h+0.25,0), Vector3(tower_w+0.7,0.5,tower_w+0.7), tower_color.darkened(0.28))
        for floor_index in range(2,int(tower_h/3.0)):
            for side in [-1.0,1.0]:
                _box(tower_pos + Vector3(side*(tower_w*0.5+0.045),float(floor_index)*3.0,0), Vector3(0.08,1.35,tower_w*0.58), Color(0.12,0.29,0.37))
        _city_sign(tower_pos + Vector3(0,tower_h+1.4,0), "LS", Color(0.92,0.75,0.32))

    # Coastal promenade, sandy beach and a simple pier extension.
    _box(Vector3(0,-0.12,-183), Vector3(190,0.24,34), Color(0.72,0.62,0.43))
    _box(Vector3(0,0.02,-165), Vector3(190,0.18,3.0), Color(0.43,0.39,0.32))
    _box(Vector3(0,0.12,-177), Vector3(130,0.16,2.0), Color(0.34,0.25,0.17))
    for x in range(-60,61,20):
        _make_city_tree(Vector3(float(x),0,-172), 2.8)
        _box(Vector3(float(x),0.65,-165), Vector3(2.4,0.14,0.6), Color(0.34,0.22,0.13))
    _city_sign(Vector3(0,3.2,-195), "VESPUCCI BEACH", Color(0.92,0.86,0.68))

    # Industrial docks and container yard on the eastern outskirts.
    _box(Vector3(145,-0.04,-85), Vector3(52,0.22,52), Color(0.27,0.29,0.30))
    for i in range(6):
        var container_color: Color = [Color(0.62,0.20,0.14),Color(0.12,0.34,0.48),Color(0.68,0.52,0.18)][i%3]
        _box(Vector3(128+float(i%3)*12.0,1.5,-100+float(i/3)*14.0), Vector3(10,3.0,11), container_color)
        for rib in range(5):
            _box(Vector3(123.5+float(i%3)*12.0+float(rib)*2.0,1.5,-94.5+float(i/3)*14.0), Vector3(0.08,2.7,0.08), container_color.lightened(0.22))
    _city_sign(Vector3(145,5.0,-112), "PORT OF LOS SANTOS", Color(0.92,0.84,0.58))

    # Outer ring road connects the city edge to the airport, park and port.
    for road_z in [-145.0,145.0]:
        _box(Vector3(0,0.015,road_z), Vector3(330,0.12,7), Color(0.18,0.19,0.20))
        for mark_x in range(-150,151,12):
            _box(Vector3(float(mark_x),0.09,road_z), Vector3(4.0,0.025,0.12), Color(0.86,0.82,0.68))
    for road_x in [-145.0,145.0]:
        _box(Vector3(road_x,0.015,0), Vector3(7,0.12,290), Color(0.18,0.19,0.20))
        for mark_z in range(-132,133,12):
            _box(Vector3(road_x,0.09,float(mark_z)), Vector3(0.12,0.025,4.0), Color(0.86,0.82,0.68))

func _make_city_tree(pos: Vector3, height: float) -> void:
    var trunk := CylinderMesh.new()
    trunk.top_radius = 0.12
    trunk.bottom_radius = 0.22
    trunk.height = height
    _visual(trunk, pos + Vector3(0,height*0.5,0), Color(0.34,0.23,0.14))
    var crown := SphereMesh.new()
    crown.radius = height*0.42
    crown.height = height*0.9
    _visual(crown, pos + Vector3(0,height*0.95,0), Color(0.12,0.34,0.17))

func _city_sign(pos: Vector3, text_value: String, color: Color) -> void:
    var post := BoxMesh.new()
    post.size = Vector3(0.16,2.8,0.16)
    _visual(post,pos+Vector3(0,-1.0,0),Color(0.16,0.18,0.20))
    var sign := Label3D.new()
    sign.text = text_value
    sign.position = pos
    sign.font_size = 38
    sign.pixel_size = 0.012
    sign.modulate = color
    sign.outline_size = 9
    add_child(sign)

func _spawn_pedestrians() -> void:
    for i in range(int(device_profile.pedestrian_count)):
        var npc := CharacterBody3D.new()
        npc.set_script(preload("res://scripts/pedestrian_ai.gd"))
        var lane := float(randi_range(-6, 6)) * BLOCK_SPACING
        var side := -3.2 if randf() < 0.5 else 3.2
        var along_vertical_sidewalk := randf() < 0.5
        if along_vertical_sidewalk:
            npc.position = Vector3(lane + side, 0.18, randf_range(-112.0, 112.0))
            npc.walk_axis = Vector3.FORWARD
        else:
            npc.position = Vector3(randf_range(-112.0, 112.0), 0.18, lane + side)
            npc.walk_axis = Vector3.RIGHT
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

        # Signalized crossing pedestrians wait for the all-red walk phase.
        for crossing_side in [-1.0, 1.0]:
            var crossing_npc := CharacterBody3D.new()
            crossing_npc.set_script(preload("res://scripts/pedestrian_ai.gd"))
            crossing_npc.position = Vector3(0.0, 0.18, road_z + crossing_side * 3.2)
            crossing_npc.walk_axis = Vector3(0.0, 0.0, -1.0)
            add_child(crossing_npc)
            crossing_npc.crossing_signal = signal_controller
            crossing_npc.crossing_target = Vector3(0.0, 0.18, road_z - crossing_side * 3.2)
            crossing_npc.crossing_mode = true

        for car_index in range(int(device_profile.traffic_per_route)):
            var car := CharacterBody3D.new()
            car.set_script(preload("res://scripts/traffic_ai.gd"))
            car.position = route[0] + Vector3(float(car_index) * 48.0, 0, 0)
            add_child(car)
            car.signal_controller = signal_controller
            car.set_route(route)

    # Dedicated city-line buses follow a shared loop and serve two marked shelters.
    var bus_route := PackedVector3Array([
        Vector3(-120.0, 0.1, 4.5),
        Vector3(120.0, 0.1, 4.5),
        Vector3(120.0, 0.1, -4.5),
        Vector3(-120.0, 0.1, -4.5)
    ])
    var bus_stops: Array[Vector3] = [Vector3(-54.0, 0.1, 4.5), Vector3(54.0, 0.1, -4.5)]
    for bus_index in range(2):
        var city_bus := CharacterBody3D.new()
        city_bus.set_script(preload("res://scripts/traffic_ai.gd"))
        city_bus.vehicle_style_override = "bus"
        city_bus.position = Vector3(-120.0 + float(bus_index) * 112.0, 0.1, 4.5)
        add_child(city_bus)
        city_bus.set_route(bus_route)
        city_bus.set_bus_stops(bus_stops)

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
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.12, 0.27, 0.48)
    sky_material.sky_horizon_color = Color(0.62, 0.70, 0.78)
    sky_material.ground_bottom_color = Color(0.075, 0.085, 0.10)
    sky_material.ground_horizon_color = Color(0.38, 0.42, 0.46)
    sky_material.sun_angle_max = 18.0
    sky.sky_material = sky_material
    e.sky = sky
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.72, 0.78, 0.88)
    e.ambient_light_energy = 0.7
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    e.tonemap_exposure = 1.0
    e.tonemap_white = 6.0
    e.glow_enabled = true
    e.glow_intensity = 0.28
    e.glow_strength = 0.65
    e.glow_bloom = 0.08
    e.glow_hdr_threshold = 1.15
    e.fog_enabled = true
    e.fog_light_color = Color(0.58, 0.66, 0.75)
    e.fog_light_energy = 0.42
    e.fog_density = 0.0018
    e.fog_sky_affect = 0.18
    e.adjustment_enabled = true
    e.adjustment_contrast = 1.08
    e.adjustment_saturation = 1.06
    env.environment = e
    world_environment = e
    add_child(env)

    sun_light = DirectionalLight3D.new()
    sun_light.rotation_degrees = Vector3(-48, -30, 0)
    sun_light.light_energy = 1.15
    sun_light.shadow_enabled = bool(device_profile.shadows_enabled)
    sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    sun_light.directional_shadow_max_distance = 92.0 if device_profile.tier == "medium" else 115.0
    sun_light.shadow_bias = 0.035
    sun_light.shadow_normal_bias = 1.2
    sun_light.shadow_blur = 1.4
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
        # Broken center-line markings and subtle lane-edge paint.
        for mark in range(-4, 5):
            _box(Vector3(lane, 0.04, mark * 19.0), Vector3(0.12, 0.025, 2.2), Color(0.82, 0.79, 0.65))
            _box(Vector3(mark * 19.0, 0.04, lane), Vector3(2.2, 0.025, 0.12), Color(0.82, 0.79, 0.65))
        _box(Vector3(lane - 2.28, 0.035, 0), Vector3(0.055, 0.018, CITY_EXTENT), Color(0.48, 0.49, 0.47))
        _box(Vector3(lane + 2.28, 0.035, 0), Vector3(0.055, 0.018, CITY_EXTENT), Color(0.48, 0.49, 0.47))
        _box(Vector3(0, 0.035, lane - 2.28), Vector3(CITY_EXTENT, 0.018, 0.055), Color(0.48, 0.49, 0.47))
        _box(Vector3(0, 0.035, lane + 2.28), Vector3(CITY_EXTENT, 0.018, 0.055), Color(0.48, 0.49, 0.47))

    _make_road_details()

    for x in range(-7, 7):
        for z in range(-7, 7):
            if abs(x) < 2 and abs(z) < 2:
                continue
            var seed: int = absi(x * 37 + z * 19)
            var height: float = 9.0 + float(seed % 7) * 2.8
            var width: float = 7.0 + float(seed % 3) * 0.65
            var depth: float = 7.0 + float(int(seed / 3) % 3) * 0.65
            var center := Vector3(x * BLOCK_SPACING + 8.0, height * 0.5 + 0.2, z * BLOCK_SPACING + 8.0)
            var palette := [Color(0.38, 0.40, 0.43), Color(0.48, 0.43, 0.37), Color(0.34, 0.39, 0.42), Color(0.52, 0.50, 0.44)]
            _building(center, Vector3(width, height, depth), palette[seed % palette.size()], seed)

    _make_neighborhood_props()


func _make_neighborhood_props() -> void:
    # Small, non-colliding street furniture gives each block a lived-in identity.
    for block_x in range(-6, 7, 2):
        for block_z in range(-6, 7, 2):
            var seed: int = absi(block_x * 31 + block_z * 17)
            var street_x := float(block_x) * BLOCK_SPACING
            var street_z := float(block_z) * BLOCK_SPACING
            var side := -1.0 if seed % 2 == 0 else 1.0
            var prop_pos := Vector3(street_x + side * 3.28, 0.18, street_z + 5.2)

            # Landscaped curb beds soften the block edges without narrowing sidewalks.
            if seed % 3 != 1:
                var planter_pos := Vector3(
                    float(block_x) * BLOCK_SPACING + 13.0,
                    0.12,
                    float(block_z) * BLOCK_SPACING + 8.0
                )
                var planter := _flat_box(Vector3(1.65, 0.24, 2.25))
                _visual(planter, planter_pos, Color(0.31, 0.29, 0.25))
                var soil := _flat_box(Vector3(1.48, 0.07, 2.08))
                _visual(soil, planter_pos + Vector3(0, 0.15, 0), Color(0.20, 0.16, 0.11))
                if seed % 2 == 0:
                    _make_city_tree(planter_pos + Vector3(0, 0.2, 0), 2.35)
                else:
                    for shrub_index in range(3):
                        var shrub := SphereMesh.new()
                        shrub.radius = 0.42
                        shrub.height = 0.62
                        _visual(shrub,
                            planter_pos + Vector3(-0.48 + float(shrub_index) * 0.48, 0.52, 0),
                            Color(0.14, 0.30 + float(shrub_index % 2) * 0.06, 0.16))

            # A few small public seating pockets in quieter blocks.
            if seed % 7 == 0:
                var seat_pos := Vector3(
                    float(block_x) * BLOCK_SPACING + 12.2,
                    0.48,
                    float(block_z) * BLOCK_SPACING + 4.0
                )
                _visual(_flat_box(Vector3(1.55, 0.14, 0.48)),
                    seat_pos, Color(0.34, 0.23, 0.15))
                _visual(_flat_box(Vector3(1.55, 0.62, 0.13)),
                    seat_pos + Vector3(0, 0.34, -0.18), Color(0.30, 0.20, 0.13))
                for leg_x in [-0.62, 0.62]:
                    _visual(_flat_box(Vector3(0.10, 0.42, 0.12)),
                        seat_pos + Vector3(leg_x, -0.27, 0), Color(0.18, 0.19, 0.19))

            # Waste bin: dark body, lid and a small front opening.
            if seed % 4 != 0:
                _visual(_flat_box(Vector3(0.52, 0.72, 0.48)),
                    prop_pos + Vector3(0, 0.18, 0), Color(0.18, 0.23, 0.22))
                _visual(_flat_box(Vector3(0.58, 0.09, 0.54)),
                    prop_pos + Vector3(0, 0.57, 0), Color(0.12, 0.16, 0.16))
                _visual(_flat_box(Vector3(0.26, 0.10, 0.035)),
                    prop_pos + Vector3(0, 0.35, 0.25), Color(0.07, 0.09, 0.09))

            # Utility cabinet with subtle warning stripe.
            if seed % 3 == 0:
                var cabinet_pos := prop_pos + Vector3(side * 0.65, 0.0, -2.0)
                _visual(_flat_box(Vector3(0.72, 1.05, 0.52)),
                    cabinet_pos + Vector3(0, 0.53, 0), Color(0.31, 0.36, 0.35))
                _visual(_flat_box(Vector3(0.74, 0.08, 0.54)),
                    cabinet_pos + Vector3(0, 0.95, 0), Color(0.82, 0.62, 0.19))
                _visual(_flat_box(Vector3(0.035, 0.56, 0.025)),
                    cabinet_pos + Vector3(-0.22, 0.52, 0.27), Color(0.13, 0.16, 0.16))

            # Fire hydrants at selected corners.
            if seed % 5 == 0:
                var hydrant_pos := prop_pos + Vector3(-side * 0.9, 0.0, -3.4)
                var hydrant_body := CylinderMesh.new()
                hydrant_body.top_radius = 0.16
                hydrant_body.bottom_radius = 0.22
                hydrant_body.height = 0.62
                _visual(hydrant_body, hydrant_pos + Vector3(0, 0.31, 0), Color(0.72, 0.16, 0.10))
                var hydrant_cap := CylinderMesh.new()
                hydrant_cap.top_radius = 0.19
                hydrant_cap.bottom_radius = 0.19
                hydrant_cap.height = 0.12
                _visual(hydrant_cap, hydrant_pos + Vector3(0, 0.68, 0), Color(0.82, 0.22, 0.13))
                for cap_side in [-1.0, 1.0]:
                    _visual(_flat_box(Vector3(0.22, 0.14, 0.14)),
                        hydrant_pos + Vector3(cap_side * 0.19, 0.34, 0), Color(0.78, 0.20, 0.12))

            # Short protective bollards near shopfront corners.
            if seed % 4 == 1:
                for bollard_index in range(3):
                    var bollard := CylinderMesh.new()
                    bollard.top_radius = 0.075
                    bollard.bottom_radius = 0.09
                    bollard.height = 0.62
                    _visual(bollard,
                        prop_pos + Vector3(side * 0.8, 0.31, -1.0 + float(bollard_index) * 0.72),
                        Color(0.72, 0.68, 0.54))


func _make_road_details() -> void:
    # Compact zebra crossings at selected intersections keep the city readable
    # without creating thousands of expensive collision objects.
    for ix in range(-6, 7, 3):
        for iz in range(-6, 7, 3):
            var px := float(ix) * BLOCK_SPACING
            var pz := float(iz) * BLOCK_SPACING
            for side in [-1.0, 1.0]:
                for stripe in range(3):
                    var offset := (float(stripe) - 1.0) * 0.72
                    _visual(_flat_box(Vector3(0.72, 0.025, 0.34)),
                        Vector3(px + offset, 0.052, pz + side * 4.05),
                        Color(0.82, 0.83, 0.79))
                    _visual(_flat_box(Vector3(0.34, 0.025, 0.72)),
                        Vector3(px + side * 4.05, 0.052, pz + offset),
                        Color(0.82, 0.83, 0.79))
                # Stop bars before the crossing.
                _visual(_flat_box(Vector3(4.5, 0.025, 0.10)),
                    Vector3(px, 0.052, pz + side * 3.48), Color(0.86, 0.82, 0.69))
                _visual(_flat_box(Vector3(0.10, 0.025, 4.5)),
                    Vector3(px + side * 3.48, 0.052, pz), Color(0.86, 0.82, 0.69))

    # Manhole covers and storm drains are sparse, deterministic roadside details.
    for index in range(-6, 7, 2):
        var road_pos := float(index) * BLOCK_SPACING
        var cover := CylinderMesh.new()
        cover.top_radius = 0.34
        cover.bottom_radius = 0.34
        cover.height = 0.035
        _visual(cover, Vector3(road_pos + 1.35, 0.052, road_pos * 0.55), Color(0.28, 0.30, 0.31))
        var inner := CylinderMesh.new()
        inner.top_radius = 0.23
        inner.bottom_radius = 0.23
        inner.height = 0.012
        _visual(inner, Vector3(road_pos + 1.35, 0.076, road_pos * 0.55), Color(0.18, 0.20, 0.21))
        var drain := _flat_box(Vector3(0.85, 0.035, 0.16))
        _visual(drain, Vector3(road_pos - 2.45, 0.055, road_pos * 0.55 + 2.2), Color(0.16, 0.18, 0.19))
        for slot in range(4):
            _visual(_flat_box(Vector3(0.035, 0.012, 0.11)),
                Vector3(road_pos - 2.72 + float(slot) * 0.18, 0.079, road_pos * 0.55 + 2.2),
                Color(0.43, 0.45, 0.44))

    # Small asphalt repair patches break up the otherwise uniform road surface.
    for patch_index in range(24):
        var px := float((patch_index * 37) % 230 - 115)
        var pz := float((patch_index * 61) % 230 - 115)
        var patch_size := Vector3(1.1 + float(patch_index % 3) * 0.45, 0.012, 0.55 + float(patch_index % 4) * 0.18)
        _visual(_flat_box(patch_size), Vector3(px, 0.039, pz), Color(0.19, 0.20, 0.21))


func _flat_box(size: Vector3) -> BoxMesh:
    var mesh := BoxMesh.new()
    mesh.size = size
    return mesh


func _make_road_hazards() -> void:
    # Low-profile raised crossings on selected streets. Convex ramps avoid a harsh vertical curb.
    var bump_specs := [
        {"position": Vector3(0, 0.03, -54), "rotation": 0.0},
        {"position": Vector3(0, 0.03, 54), "rotation": 0.0},
        {"position": Vector3(0, 0.03, 108), "rotation": 0.0},
        {"position": Vector3(-54, 0.03, 0), "rotation": PI * 0.5},
        {"position": Vector3(54, 0.03, 0), "rotation": PI * 0.5},
        {"position": Vector3(108, 0.03, 0), "rotation": PI * 0.5}
    ]
    for spec in bump_specs:
        var bump := StaticBody3D.new()
        bump.name = "RaisedRoadCrossing"
        bump.position = spec["position"]
        bump.rotation.y = float(spec["rotation"])
        var ramp_shape := ConvexPolygonShape3D.new()
        ramp_shape.points = PackedVector3Array([
            Vector3(-2.35, 0.0, -0.48), Vector3(2.35, 0.0, -0.48),
            Vector3(-2.35, 0.0, 0.48), Vector3(2.35, 0.0, 0.48),
            Vector3(-2.35, 0.14, -0.20), Vector3(2.35, 0.14, -0.20),
            Vector3(-2.35, 0.14, 0.20), Vector3(2.35, 0.14, 0.20)
        ])
        var collision := CollisionShape3D.new()
        collision.shape = ramp_shape
        bump.add_child(collision)
        # Alternating painted strips make the crossing visible from a distance.
        for stripe_index in range(10):
            var stripe := MeshInstance3D.new()
            var stripe_mesh := BoxMesh.new()
            stripe_mesh.size = Vector3(0.46, 0.018, 0.36)
            stripe.mesh = stripe_mesh
            stripe.position = Vector3(-2.12 + float(stripe_index) * 0.47, 0.151, 0.0)
            var stripe_mat := StandardMaterial3D.new()
            stripe_mat.albedo_color = Color(0.92, 0.72, 0.12) if stripe_index % 2 == 0 else Color(0.12, 0.13, 0.14)
            stripe_mat.roughness = 0.86
            stripe.material_override = stripe_mat
            bump.add_child(stripe)
        add_child(bump)


func _make_rough_road_sections() -> void:
    # Shallow, irregular asphalt repairs. Their low collision ridges and trigger volume
    # create a brief wheel/suspension reaction without behaving like solid obstacles.
    var sections := [
        {"position": Vector3(-36, 0.0, -36), "rotation": 0.0},
        {"position": Vector3(36, 0.0, 36), "rotation": 0.0},
        {"position": Vector3(-90, 0.0, 18), "rotation": 0.0},
        {"position": Vector3(90, 0.0, -18), "rotation": 0.0},
        {"position": Vector3(18, 0.0, -90), "rotation": PI * 0.5},
        {"position": Vector3(-18, 0.0, 90), "rotation": PI * 0.5},
        {"position": Vector3(72, 0.0, 72), "rotation": PI * 0.5},
        {"position": Vector3(-72, 0.0, -72), "rotation": 0.0}
    ]
    for spec in sections:
        var patch := StaticBody3D.new()
        patch.name = "UnevenAsphaltPatch"
        patch.position = spec["position"]
        patch.rotation.y = float(spec["rotation"])
        var asphalt := MeshInstance3D.new()
        var asphalt_mesh := BoxMesh.new()
        asphalt_mesh.size = Vector3(3.9, 0.012, 1.65)
        asphalt.mesh = asphalt_mesh
        asphalt.position.y = 0.034
        var asphalt_mat := StandardMaterial3D.new()
        asphalt_mat.albedo_color = Color(0.105, 0.112, 0.116)
        asphalt_mat.roughness = 1.0
        asphalt.material_override = asphalt_mat
        patch.add_child(asphalt)
        # Three staggered, low ridges simulate broken/settled pavement.
        for ridge_index in range(3):
            var ridge := CollisionShape3D.new()
            var ridge_shape := BoxShape3D.new()
            ridge_shape.size = Vector3(3.45, 0.045, 0.16)
            ridge.shape = ridge_shape
            ridge.position = Vector3(0.0, 0.052 + float(ridge_index % 2) * 0.012, -0.48 + float(ridge_index) * 0.48)
            patch.add_child(ridge)
            var ridge_visual := MeshInstance3D.new()
            var ridge_mesh := BoxMesh.new()
            ridge_mesh.size = ridge_shape.size
            ridge_visual.mesh = ridge_mesh
            ridge_visual.position = ridge.position
            var ridge_mat := StandardMaterial3D.new()
            ridge_mat.albedo_color = Color(0.16, 0.165, 0.16)
            ridge_mat.roughness = 1.0
            ridge_visual.material_override = ridge_mat
            patch.add_child(ridge_visual)
        add_child(patch)

        var sensor := Area3D.new()
        sensor.name = "RoughRoadVehicleSensor"
        sensor.position = spec["position"] + Vector3(0.0, 0.24, 0.0)
        sensor.rotation.y = float(spec["rotation"])
        sensor.collision_layer = 0
        sensor.collision_mask = 1
        var sensor_shape := CollisionShape3D.new()
        var sensor_box := BoxShape3D.new()
        sensor_box.size = Vector3(4.2, 1.4, 2.0)
        sensor_shape.shape = sensor_box
        sensor.add_child(sensor_shape)
        sensor.body_entered.connect(_on_rough_road_body_entered.bind(sensor.global_position))
        add_child(sensor)

func _on_rough_road_body_entered(body: Node3D, hit_position: Vector3) -> void:
    if body.is_in_group("drivable_vehicle") and body.has_method("apply_road_roughness"):
        body.apply_road_roughness(hit_position)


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

    # Add windows on the two side elevations so buildings read as complete
    # structures from intersections, not just from the main street.
    for floor_index in range(1, floors + 1):
        for side in [-1, 1]:
            for column in range(2):
                var side_window := BoxMesh.new()
                side_window.size = Vector3(0.08, 1.05, 0.72)
                var wz_side := pos.z + (float(column) - 0.5) * (size.z * 0.48)
                var wx_side := pos.x + float(side) * (size.x * 0.5 + 0.045)
                var wy_side := pos.y - size.y * 0.5 + float(floor_index) * 2.6
                var glass_tint := Color(0.13, 0.23, 0.30) if (seed + floor_index + column + side) % 4 == 0 else Color(0.25, 0.34, 0.38)
                _visual(side_window, Vector3(wx_side, wy_side, wz_side), glass_tint)

    # Recessed-looking vertical facade piers and floor ledges add scale and depth.
    var pier_mat := color.darkened(0.18)
    for side in [-1, 1]:
        for column in range(3):
            var pier := BoxMesh.new()
            pier.size = Vector3(0.12, size.y * 0.92, 0.16)
            var pier_x := pos.x + (float(column) - 1.0) * (size.x * 0.43)
            _visual(pier, Vector3(pier_x, pos.y, pos.z + float(side) * (size.z * 0.5 + 0.10)), pier_mat)
    for floor_index in range(1, floors + 1):
        var ledge := BoxMesh.new()
        ledge.size = Vector3(size.x + 0.18, 0.075, 0.18)
        _visual(ledge, Vector3(pos.x, pos.y - size.y * 0.5 + float(floor_index) * 2.6 - 0.68, pos.z + size.z * 0.5 + 0.09), color.darkened(0.12))

    # A small rooftop service unit gives taller blocks a recognizable skyline silhouette.
    if seed % 3 == 0 and size.y > 14.0:
        var rooftop_unit := BoxMesh.new()
        rooftop_unit.size = Vector3(1.45, 0.72, 1.1)
        _visual(rooftop_unit, pos + Vector3(size.x * 0.22, size.y * 0.5 + 0.58, -size.z * 0.16), Color(0.27, 0.29, 0.30))
        var vent := BoxMesh.new()
        vent.size = Vector3(1.12, 0.16, 0.82)
        _visual(vent, pos + Vector3(size.x * 0.22, size.y * 0.5 + 1.02, -size.z * 0.16), Color(0.13, 0.15, 0.16))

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
    var mesh := BoxMesh.new()
    mesh.size = size
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.9
    visual.material_override = mat

    # Tiny decoration boxes do not need physics bodies. Keeping thousands of
    # decorative collision shapes was a major mobile CPU/physics bottleneck.
    var needs_collision := size.x >= CITY_EXTENT * 0.5 or size.z >= CITY_EXTENT * 0.5 or (size.x * size.z > 5.0 and size.y > 1.0)
    if needs_collision:
        var body := StaticBody3D.new()
        body.position = pos
        body.add_child(visual)
        var shape := CollisionShape3D.new()
        var box_shape := BoxShape3D.new()
        box_shape.size = size
        shape.shape = box_shape
        body.add_child(shape)
        add_child(body)
    else:
        visual.position = pos
        add_child(visual)
