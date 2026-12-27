extends CharacterBody3D
## Lightweight arcade vehicle controller designed for mobile performance.

@export var acceleration := 19.0
@export var reverse_acceleration := 10.0
@export var max_speed := 25.0
@export var reverse_speed := 9.0
@export var steering_rate := 1.65
@export var drag := 5.5
@export_enum("sedan", "sports", "suv", "van", "muscle", "compact", "hatchback", "pickup", "wagon", "taxi", "offroad", "delivery", "bus") var vehicle_style := "sedan"
var body_color := Color(0.10, 0.31, 0.39)

var driver: CharacterBody3D
var mobile_input := Vector2.ZERO
var mobile_handbrake := false
var speed_value := 0.0
var driver_door: Node3D
var passenger_door: Node3D
var paintable_body: MeshInstance3D
var wheel_nodes: Array[MeshInstance3D] = []
var front_wheel_pivots: Array[Node3D] = []
var brake_lamps: Array[MeshInstance3D] = []
var reverse_lamps: Array[MeshInstance3D] = []
var indicator_lamps: Array[MeshInstance3D] = []
var indicator_clock := 0.0
var base_max_speed := 25.0
var base_acceleration := 19.0
var base_drag := 5.5
var upgrade_parts: Dictionary = {}
var window_mesh: MeshInstance3D
var front_bumper: MeshInstance3D
var rear_bumper: MeshInstance3D
var vehicle_health := 100.0
var collision_cooldown := 0.0
var wheel_home_y: Array[float] = []
var suspension_phase := 0.0
var base_paint_color := Color(0.10, 0.31, 0.39)
var original_bumper_position := Vector3.ZERO
var crash_visual_tilt := Vector3.ZERO
var damage_scars: Array[MeshInstance3D] = []
var _key_was_pressed: Dictionary = {}
var front_panel: MeshInstance3D
var rear_panel: MeshInstance3D
var left_panel: MeshInstance3D
var right_panel: MeshInstance3D
var hood_panel: MeshInstance3D
var headlamp_nodes: Array[MeshInstance3D] = []
var headlight_lights: Array[SpotLight3D] = []
var headlights_enabled := false
var headlights_manual_override := false
var rear_lamp_nodes: Array[MeshInstance3D] = []
var door_visuals: Array[MeshInstance3D] = []
var door_damage := {"left": 0.0, "right": 0.0}
var hood_home := Vector3.ZERO
var hood_hinge: Node3D
var trunk_hinge: Node3D
var trunk_panel: MeshInstance3D
var trunk_home := Vector3.ZERO
var hood_open := false
var trunk_open := false
var trunk_cargo_light: OmniLight3D
var rear_seat_backrest_pivots: Array[Node3D] = []
var rear_seats_folded := false
var front_panel_home := Vector3.ZERO
var rear_panel_home := Vector3.ZERO
var left_panel_home := Vector3.ZERO
var right_panel_home := Vector3.ZERO
var panel_damage := {"front": 0.0, "rear": 0.0, "left": 0.0, "right": 0.0}
var glass_crack_nodes: Array[MeshInstance3D] = []
var glass_is_cracked := false
var front_bumper_detached := false
var rear_bumper_detached := false
var steering_wheel_node: Node3D
var speedometer_needle: Node3D
var tachometer_needle: Node3D
var infotainment_screen: MeshInstance3D
var driver_seat_offset := Vector3(-0.44, 0.02, -0.48)
var style_grip := 11.0
var style_brake_force := 32.0
var suspension_travel := 0.10
var suspension_damping := 9.0
var suspension_offsets: Array[float] = []
var suspension_velocities: Array[float] = []
var suspension_impact: Array[float] = []
var body_motion_tilt := Vector3.ZERO
var previous_planar_velocity := Vector3.ZERO
var drift_smoke_emitters: Array[GPUParticles3D] = []
var engine_smoke_emitter: GPUParticles3D
var wheel_condition: Array[float] = []
var traction_control_strength := 0.62
var offroad_drive_bias := 1.0
var engine_condition := 100.0
var cooling_condition := 100.0
var engine_fan_node: Node3D
var engine_pulley_nodes: Array[Node3D] = []
var engine_belt_node: MeshInstance3D
var exhaust_tip_nodes: Array[MeshInstance3D] = []
var engine_animation_clock := 0.0
var wiper_pivots: Array[Node3D] = []
var wipers_enabled := false
var wiper_clock := 0.0
var mirror_pivots: Array[Node3D] = []
var mirrors_folded := false
var side_window_nodes: Array[MeshInstance3D] = []
var side_windows_open := false
var broken_mirrors := {"left": false, "right": false}
var side_glass_cracked := {"left": false, "right": false}
var accelerator_pedal: Node3D
var brake_pedal: Node3D
var clutch_pedal: Node3D
var sun_visor_pivots: Array[Node3D] = []
var cabin_dome_light: OmniLight3D
var sun_visors_down := false
var gear_lever_node: Node3D
var turn_signal_stalk: Node3D
var wiper_control_stalk: Node3D
var hazard_button_lamp: MeshInstance3D

func _ready() -> void:
    add_to_group("drivable_vehicle")
    floor_snap_length = 0.28
    floor_max_angle = deg_to_rad(48.0)
    floor_stop_on_slope = true
    _configure_style()
    base_max_speed = max_speed
    base_acceleration = acceleration
    base_drag = drag
    _build_vehicle()

func _configure_style() -> void:
    match vehicle_style:
        "sports":
            traction_control_strength = 0.82
            style_grip = 15.0
            style_brake_force = 38.0
            suspension_travel = 0.065
            suspension_damping = 13.0
            body_color = Color(0.78, 0.12, 0.08)
            acceleration = 27.0
            max_speed = 34.0
            steering_rate = 1.9
        "suv":
            traction_control_strength = 0.70
            offroad_drive_bias = 1.12
            style_grip = 10.0
            style_brake_force = 34.0
            suspension_travel = 0.16
            suspension_damping = 7.0
            body_color = Color(0.16, 0.29, 0.20)
            acceleration = 16.0
            max_speed = 23.0
        "van":
            traction_control_strength = 0.48
            style_grip = 8.5
            style_brake_force = 30.0
            suspension_travel = 0.13
            suspension_damping = 8.0
            body_color = Color(0.78, 0.75, 0.66)
            acceleration = 13.0
            max_speed = 20.0
            steering_rate = 1.25
        "muscle":
            traction_control_strength = 0.38
            style_grip = 9.5
            style_brake_force = 34.0
            suspension_travel = 0.09
            suspension_damping = 9.0
            body_color = Color(0.12, 0.16, 0.52)
            acceleration = 24.0
            max_speed = 30.0
            steering_rate = 1.45
        "compact":
            traction_control_strength = 0.72
            style_grip = 12.5
            style_brake_force = 31.0
            suspension_travel = 0.085
            suspension_damping = 10.0
            body_color = Color(0.82, 0.55, 0.12)
            acceleration = 17.0
            max_speed = 21.0
            steering_rate = 2.0
        "hatchback":
            traction_control_strength = 0.74
            style_grip = 12.0
            style_brake_force = 32.0
            suspension_travel = 0.09
            suspension_damping = 10.5
            body_color = Color(0.16, 0.42, 0.58)
            acceleration = 18.0
            max_speed = 23.0
            steering_rate = 1.85
        "pickup":
            traction_control_strength = 0.52
            offroad_drive_bias = 1.08
            style_grip = 9.0
            style_brake_force = 32.0
            suspension_travel = 0.17
            suspension_damping = 7.0
            body_color = Color(0.42, 0.24, 0.12)
            acceleration = 17.0
            max_speed = 24.0
            steering_rate = 1.35
        "wagon":
            traction_control_strength = 0.68
            style_grip = 10.8
            style_brake_force = 33.0
            suspension_travel = 0.11
            suspension_damping = 9.0
            body_color = Color(0.28, 0.34, 0.38)
            acceleration = 18.0
            max_speed = 25.0
        "taxi":
            traction_control_strength = 0.66
            style_grip = 11.2
            style_brake_force = 33.0
            suspension_travel = 0.10
            suspension_damping = 9.5
            body_color = Color(0.88, 0.70, 0.12)
            acceleration = 17.0
            max_speed = 23.0
        "offroad":
            traction_control_strength = 0.30
            offroad_drive_bias = 1.24
            style_grip = 8.0
            style_brake_force = 31.0
            suspension_travel = 0.19
            suspension_damping = 6.5
            body_color = Color(0.30, 0.34, 0.22)
            acceleration = 16.0
            max_speed = 25.0
            steering_rate = 1.3
        "bus":
            traction_control_strength = 0.38
            style_grip = 7.2
            style_brake_force = 27.0
            suspension_travel = 0.18
            suspension_damping = 6.8
            body_color = Color(0.12, 0.38, 0.55)
            acceleration = 8.5
            max_speed = 17.0
            steering_rate = 0.92
        "delivery":
            traction_control_strength = 0.46
            style_grip = 8.0
            style_brake_force = 29.0
            suspension_travel = 0.14
            suspension_damping = 7.0
            body_color = Color(0.78, 0.79, 0.75)
            acceleration = 12.0
            max_speed = 19.0
            steering_rate = 1.2
        _:
            body_color = Color(0.10, 0.31, 0.39)

func _build_vehicle() -> void:
    var body_mesh := BoxMesh.new()
    var width := 2.48 if vehicle_style == "bus" else (2.08 if vehicle_style in ["suv", "van", "offroad", "pickup", "delivery"] else (1.78 if vehicle_style == "compact" else 1.9))
    var length := 8.8 if vehicle_style == "bus" else (4.75 if vehicle_style in ["van", "delivery"] else (4.45 if vehicle_style in ["pickup", "wagon"] else (3.45 if vehicle_style == "compact" else (3.62 if vehicle_style == "hatchback" else (4.0 if vehicle_style in ["suv", "muscle", "offroad"] else 3.8)))))
    var height := 1.38 if vehicle_style == "bus" else (1.02 if vehicle_style in ["van", "delivery"] else (0.98 if vehicle_style in ["suv", "offroad", "pickup"] else (0.68 if vehicle_style in ["sports", "muscle"] else 0.76)))
    body_mesh.size = Vector3(width, height, length)
    driver_seat_offset = Vector3(-width * 0.23, 0.02, -0.48)
    _add_mesh(body_mesh, Vector3(0, 0.78, 0), body_color)
    paintable_body = get_child(get_child_count() - 1) as MeshInstance3D
    var cabin := BoxMesh.new()
    var cabin_height := 1.28 if vehicle_style == "bus" else (1.02 if vehicle_style in ["van", "delivery"] else (0.94 if vehicle_style in ["suv", "offroad", "pickup"] else 0.76))
    var cabin_length := 6.75 if vehicle_style == "bus" else (2.45 if vehicle_style in ["van", "delivery"] else (2.18 if vehicle_style in ["wagon", "pickup"] else (1.55 if vehicle_style in ["compact", "hatchback"] else 1.75)))
    cabin.size = Vector3(width * 0.78, cabin_height, cabin_length)
    var cabin_z := -0.10 if vehicle_style == "bus" else (-0.08 if vehicle_style in ["van", "delivery"] else -0.15)
    var cabin_instance := MeshInstance3D.new()
    cabin_instance.mesh = cabin
    cabin_instance.position = Vector3(0, 1.42 + cabin_height * 0.10, cabin_z)
    var cabin_glass := _mat_vehicle(Color(0.12, 0.19, 0.23, 0.42))
    cabin_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    cabin_glass.roughness = 0.18
    cabin_instance.material_override = cabin_glass
    add_child(cabin_instance)
    _build_vehicle_interior(width, length)
    var windshield := BoxMesh.new()
    windshield.size = Vector3(1.34, 0.56, 0.06)
    _add_mesh(windshield, Vector3(0, 1.5, -1.04), Color(0.23, 0.37, 0.43))
    window_mesh = get_child(get_child_count() - 1) as MeshInstance3D
    # Side and rear glass give the cabin a more complete silhouette.
    for side in [-1.0, 1.0]:
        var side_glass := BoxMesh.new()
        side_glass.size = Vector3(0.055, 0.48, 1.28)
        var side_window := MeshInstance3D.new()
        side_window.mesh = side_glass
        side_window.position = Vector3(side * width * 0.395, 1.52, -0.10)
        side_window.material_override = _mat_vehicle(Color(0.16, 0.29, 0.35, 0.68))
        side_window.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        add_child(side_window)
        side_window_nodes.append(side_window)
        var handle := BoxMesh.new()
        handle.size = Vector3(0.055, 0.055, 0.32)
        _add_mesh(handle, Vector3(side * width * 0.515, 1.08, 0.42), Color(0.66, 0.69, 0.70))
        var skirt := BoxMesh.new()
        skirt.size = Vector3(0.12, 0.16, length * 0.62)
        _add_mesh(skirt, Vector3(side * width * 0.51, 0.43, 0.02), body_color.darkened(0.22))
    var rear_glass := BoxMesh.new()
    rear_glass.size = Vector3(1.30, 0.48, 0.06)
    _add_mesh(rear_glass, Vector3(0, 1.49, 0.79), Color(0.16, 0.29, 0.35))
    for exhaust_side in [-1.0, 1.0]:
        var exhaust := CylinderMesh.new()
        exhaust.top_radius = 0.075
        exhaust.bottom_radius = 0.075
        exhaust.height = 0.22
        var exhaust_node := MeshInstance3D.new()
        exhaust_node.mesh = exhaust
        exhaust_node.position = Vector3(exhaust_side * 0.55, 0.40, length * 0.53)
        exhaust_node.rotation.x = PI * 0.5
        exhaust_node.material_override = _mat_vehicle(Color(0.28,0.30,0.32))
        add_child(exhaust_node)
    # Model-specific silhouettes make the street fleet visibly different at a glance.
    if vehicle_style == "pickup":
        var bed := BoxMesh.new()
        bed.size = Vector3(width * 0.82, 0.34, 1.12)
        _add_mesh(bed, Vector3(0, 1.02, 1.40), body_color.darkened(0.18))
        for side in [-1.0, 1.0]:
            var rail := BoxMesh.new()
            rail.size = Vector3(0.09, 0.38, 1.22)
            _add_mesh(rail, Vector3(side * width * 0.40, 1.19, 1.40), body_color.lightened(0.08))
    elif vehicle_style in ["offroad", "suv"]:
        var roof_rack := BoxMesh.new()
        roof_rack.size = Vector3(width * 0.62, 0.08, 1.22)
        _add_mesh(roof_rack, Vector3(0, 2.02, -0.05), Color(0.07,0.08,0.08))
        for side in [-1.0, 1.0]:
            var flare := BoxMesh.new()
            flare.size = Vector3(0.12,0.20,1.42)
            _add_mesh(flare, Vector3(side * width * 0.53,0.64,0), body_color.darkened(0.25))
    elif vehicle_style == "taxi":
        var sign_mesh := BoxMesh.new()
        sign_mesh.size = Vector3(0.62,0.18,0.28)
        _add_mesh(sign_mesh, Vector3(0,1.98,-0.05), Color(0.96,0.86,0.22))
        var checker := BoxMesh.new()
        checker.size = Vector3(width * 0.82,0.08,0.12)
        _add_mesh(checker, Vector3(0,1.12,0.02), Color(0.08,0.08,0.08))
    elif vehicle_style in ["van", "delivery"]:
        var cargo_roof := BoxMesh.new()
        cargo_roof.size = Vector3(width * 0.76,0.14,1.65)
        _add_mesh(cargo_roof, Vector3(0,2.00,0.05), Color(0.84,0.84,0.80))
        if vehicle_style == "delivery":
            var side_panel := BoxMesh.new()
            side_panel.size = Vector3(0.045,0.42,1.12)
            _add_mesh(side_panel, Vector3(-width * 0.505,1.10,0.35), Color(0.18,0.38,0.52))
    elif vehicle_style == "wagon":
        var rear_extension := BoxMesh.new()
        rear_extension.size = Vector3(width * 0.74,0.34,0.72)
        _add_mesh(rear_extension, Vector3(0,1.72,0.85), Color(0.12,0.19,0.23))
    elif vehicle_style == "compact":
        var rear_spoiler := BoxMesh.new()
        rear_spoiler.size = Vector3(width * 0.72,0.07,0.20)
        _add_mesh(rear_spoiler, Vector3(0,1.32,1.52), Color(0.08,0.09,0.10))


    elif vehicle_style == "bus":
        # Long city-bus silhouette with repeated passenger windows and a front destination board.
        var roof := BoxMesh.new()
        roof.size = Vector3(width * 0.94, 0.16, length * 0.88)
        _add_mesh(roof, Vector3(0, 2.20, 0.05), body_color.darkened(0.12))
        for side in [-1.0, 1.0]:
            for window_index in range(5):
                var passenger_window := BoxMesh.new()
                passenger_window.size = Vector3(0.045, 0.72, 0.92)
                _add_mesh(passenger_window, Vector3(side * width * 0.505, 1.82, -2.65 + float(window_index) * 1.25), Color(0.12, 0.25, 0.31))
            var lower_trim := BoxMesh.new()
            lower_trim.size = Vector3(0.06, 0.22, length * 0.82)
            _add_mesh(lower_trim, Vector3(side * width * 0.51, 0.48, 0.0), Color(0.88, 0.82, 0.58))
        var destination_board := BoxMesh.new()
        destination_board.size = Vector3(1.35, 0.25, 0.06)
        _add_mesh(destination_board, Vector3(0, 2.02, -length * 0.505), Color(0.96, 0.72, 0.12))
        var route_text := Label3D.new()
        route_text.text = "CITY LINE"
        route_text.position = Vector3(0, 2.02, -length * 0.54)
        route_text.font_size = 24
        route_text.pixel_size = 0.008
        route_text.modulate = Color(0.10, 0.12, 0.13)
        add_child(route_text)
        var front_door := BoxMesh.new()
        front_door.size = Vector3(0.055, 1.65, 1.05)
        _add_mesh(front_door, Vector3(width * 0.505, 1.25, -2.35), Color(0.15, 0.28, 0.34))
        var rear_door := BoxMesh.new()
        rear_door.size = Vector3(0.055, 1.65, 1.05)
        _add_mesh(rear_door, Vector3(width * 0.505, 1.25, 1.15), Color(0.15, 0.28, 0.34))

    var wheel_mesh := CylinderMesh.new()
    wheel_mesh.top_radius = 0.38
    wheel_mesh.bottom_radius = 0.38
    wheel_mesh.height = 0.22
    for x in [-width * 0.52, width * 0.52]:
        for z in ([-length * 0.36, 0.0, length * 0.36] if vehicle_style == "bus" else [-length * 0.32, length * 0.32]):
            var wheel_pivot := Node3D.new()
            wheel_pivot.position = Vector3(x, 0.42, z)
            add_child(wheel_pivot)
            var wheel := MeshInstance3D.new()
            wheel.mesh = wheel_mesh
            wheel.rotation.z = PI / 2.0
            var mat := StandardMaterial3D.new()
            mat.albedo_color = Color(0.045, 0.045, 0.05)
            wheel.material_override = mat
            wheel_pivot.add_child(wheel)
            wheel_nodes.append(wheel)
            wheel_condition.append(100.0)
            wheel_home_y.append(wheel_pivot.position.y)
            suspension_offsets.append(0.0)
            suspension_velocities.append(0.0)
            suspension_impact.append(0.0)
            if z < 0.0:
                front_wheel_pivots.append(wheel_pivot)
    front_bumper = MeshInstance3D.new()
    var bumper_mesh := BoxMesh.new()
    bumper_mesh.size = Vector3(width * 0.98, 0.22, 0.28)
    front_bumper.mesh = bumper_mesh
    front_bumper.position = Vector3(0, 0.48, -length * 0.52)
    front_bumper.material_override = _mat_vehicle(Color(0.10,0.11,0.13))
    add_child(front_bumper)
    original_bumper_position = front_bumper.position
    rear_bumper = MeshInstance3D.new()
    var rear_bumper_mesh := BoxMesh.new()
    rear_bumper_mesh.size = Vector3(width * 0.98, 0.20, 0.25)
    rear_bumper.mesh = rear_bumper_mesh
    rear_bumper.position = Vector3(0, 0.49, length * 0.52)
    rear_bumper.material_override = _mat_vehicle(Color(0.10,0.11,0.13))
    add_child(rear_bumper)
    # Separate lightweight body panels let impacts deform individual sections.
    var panel_front_mesh := BoxMesh.new()
    panel_front_mesh.size = Vector3(width * 0.88, 0.30, 0.055)
    _add_mesh(panel_front_mesh, Vector3(0, 0.79, -length * 0.455), body_color.lightened(0.035))
    front_panel = get_child(get_child_count() - 1) as MeshInstance3D
    var panel_rear_mesh := BoxMesh.new()
    panel_rear_mesh.size = Vector3(width * 0.88, 0.30, 0.055)
    _add_mesh(panel_rear_mesh, Vector3(0, 0.79, length * 0.455), body_color.darkened(0.035))
    rear_panel = get_child(get_child_count() - 1) as MeshInstance3D
    var panel_side_mesh := BoxMesh.new()
    panel_side_mesh.size = Vector3(0.055, 0.34, length * 0.58)
    _add_mesh(panel_side_mesh, Vector3(-width * 0.485, 0.79, 0.0), body_color.lightened(0.02))
    left_panel = get_child(get_child_count() - 1) as MeshInstance3D
    var right_panel_mesh := BoxMesh.new()
    right_panel_mesh.size = Vector3(0.055, 0.34, length * 0.58)
    _add_mesh(right_panel_mesh, Vector3(width * 0.485, 0.79, 0.0), body_color.lightened(0.02))
    right_panel = get_child(get_child_count() - 1) as MeshInstance3D
    front_panel_home = front_panel.position
    rear_panel_home = rear_panel.position
    left_panel_home = left_panel.position
    right_panel_home = right_panel.position
    var hood_mesh := BoxMesh.new()
    hood_mesh.size = Vector3(width * 0.74, 0.075, length * 0.25)
    _add_mesh(hood_mesh, Vector3(0.0, 1.31, -length * 0.30), body_color.lightened(0.045))
    hood_panel = get_child(get_child_count() - 1) as MeshInstance3D
    hood_home = hood_panel.position

    # Hinged bonnet: keep damage deformation on the panel while the hinge
    # supplies the independent open/close motion.
    hood_hinge = Node3D.new()
    hood_hinge.name = "BonnetHinge"
    hood_hinge.position = Vector3(0.0, hood_panel.position.y, -length * 0.175)
    add_child(hood_hinge)
    hood_panel.reparent(hood_hinge, true)
    hood_home = hood_panel.position
    # Rear boot lid with a separate hinge and a small raised rear lip.
    var trunk_mesh := BoxMesh.new()
    trunk_mesh.size = Vector3(width * 0.73, 0.07, length * 0.22)
    trunk_panel = MeshInstance3D.new()
    trunk_panel.mesh = trunk_mesh
    trunk_panel.position = Vector3(0.0, 1.30, length * 0.34)
    trunk_panel.material_override = _mat_vehicle(body_color.darkened(0.015))
    trunk_hinge = Node3D.new()
    trunk_hinge.name = "TrunkHinge"
    trunk_hinge.position = Vector3(0.0, 1.30, length * 0.23)
    add_child(trunk_hinge)
    trunk_panel.reparent(trunk_hinge, true)
    trunk_home = trunk_panel.position
    var trunk_lip := BoxMesh.new()
    trunk_lip.size = Vector3(width * 0.58, 0.045, 0.045)
    var lip_node := MeshInstance3D.new()
    lip_node.mesh = trunk_lip
    lip_node.position = Vector3(0.0, 0.035, length * 0.095)
    lip_node.material_override = _mat_vehicle(body_color.darkened(0.12))
    trunk_hinge.add_child(lip_node)
    base_paint_color = body_color
    # Distinctive production details: grille, lamps, mirrors, rear lamps and wheel hubs.
    var grille := BoxMesh.new()
    grille.size = Vector3(width * 0.42, 0.22, 0.055)
    _add_mesh(grille, Vector3(0, 0.78, -length * 0.505), Color(0.035,0.045,0.052))
    for side in [-1.0, 1.0]:
        var headlamp := BoxMesh.new()
        headlamp.size = Vector3(0.42, 0.16, 0.07)
        _add_mesh(headlamp, Vector3(side * width * 0.34, 0.91, -length * 0.505), Color(0.86,0.91,0.82))
        headlamp_nodes.append(get_child(get_child_count() - 1) as MeshInstance3D)
        var headlight := SpotLight3D.new()
        headlight.name = "FunctionalHeadlight"
        headlight.position = Vector3(side * width * 0.34, 0.91, -length * 0.535)
        headlight.rotation = Vector3.ZERO
        headlight.light_color = Color(1.0, 0.91, 0.76)
        headlight.light_energy = 2.8
        headlight.spot_range = 34.0
        headlight.spot_angle = 34.0
        headlight.spot_attenuation = 1.35
        headlight.shadow_enabled = false
        headlight.visible = false
        add_child(headlight)
        headlight_lights.append(headlight)
        var wiper_pivot := Node3D.new()
        wiper_pivot.name = "WiperPivot"
        wiper_pivot.position = Vector3(side * 0.34, 1.22, -1.03)
        add_child(wiper_pivot)
        var front_wiper := BoxMesh.new()
        front_wiper.size = Vector3(0.72, 0.025, 0.045)
        var wiper_node := MeshInstance3D.new()
        wiper_node.mesh = front_wiper
        wiper_node.position = Vector3(0.30 if side < 0.0 else -0.30, 0.0, 0.0)
        wiper_node.rotation.z = -0.10 if side < 0.0 else 0.10
        wiper_node.material_override = _mat_vehicle(Color(0.035, 0.04, 0.045))
        wiper_pivot.add_child(wiper_node)
        var wiper_arm := MeshInstance3D.new()
        var arm_mesh := BoxMesh.new()
        arm_mesh.size = Vector3(0.42, 0.035, 0.055)
        wiper_arm.mesh = arm_mesh
        wiper_arm.position = Vector3(0.02 if side < 0.0 else -0.02, 0.025, 0.0)
        wiper_arm.material_override = _mat_vehicle(Color(0.12, 0.13, 0.14))
        wiper_pivot.add_child(wiper_arm)
        wiper_pivots.append(wiper_pivot)
        var side_marker := BoxMesh.new()
        side_marker.size = Vector3(0.045,0.075,0.16)
        _add_mesh(side_marker,Vector3(side*width*0.505,0.88,-0.72),Color(0.95,0.42,0.08))
        var rear_lamp := BoxMesh.new()
        rear_lamp.size = Vector3(0.38, 0.18, 0.07)
        _add_mesh(rear_lamp, Vector3(side * width * 0.34, 0.88, length * 0.505), Color(0.72,0.055,0.035))
        rear_lamp_nodes.append(get_child(get_child_count() - 1) as MeshInstance3D)
        var front_indicator := MeshInstance3D.new()
        var indicator_mesh := BoxMesh.new()
        indicator_mesh.size = Vector3(0.16,0.11,0.075)
        front_indicator.mesh = indicator_mesh
        front_indicator.position = Vector3(side*width*0.49,0.88,-length*0.505)
        front_indicator.material_override = _mat_vehicle(Color(0.32,0.12,0.015))
        add_child(front_indicator)
        indicator_lamps.append(front_indicator)
        var rear_indicator := MeshInstance3D.new()
        rear_indicator.mesh = indicator_mesh
        rear_indicator.position = Vector3(side*width*0.49,0.88,length*0.505)
        rear_indicator.material_override = _mat_vehicle(Color(0.32,0.12,0.015))
        add_child(rear_indicator)
        indicator_lamps.append(rear_indicator)
        var brake_lamp := MeshInstance3D.new()
        var brake_mesh := BoxMesh.new()
        brake_mesh.size = Vector3(0.30,0.12,0.075)
        brake_lamp.mesh = brake_mesh
        brake_lamp.position = Vector3(side * width * 0.34,0.88,length * 0.51)
        brake_lamp.material_override = _mat_vehicle(Color(0.22,0.012,0.008))
        add_child(brake_lamp)
        brake_lamps.append(brake_lamp)
        var reverse_lamp := MeshInstance3D.new()
        var reverse_mesh := BoxMesh.new()
        reverse_mesh.size = Vector3(0.13,0.09,0.065)
        reverse_lamp.mesh = reverse_mesh
        reverse_lamp.position = Vector3(side * width * 0.34,0.70,length * 0.512)
        reverse_lamp.material_override = _mat_vehicle(Color(0.20,0.21,0.19))
        add_child(reverse_lamp)
        reverse_lamps.append(reverse_lamp)
        var mirror_pivot := Node3D.new()
        mirror_pivot.name = "SideMirrorPivot"
        mirror_pivot.position = Vector3(side * width * 0.57, 1.35, -0.65)
        add_child(mirror_pivot)
        var mirror := BoxMesh.new()
        mirror.size = Vector3(0.18, 0.14, 0.30)
        var mirror_shell := MeshInstance3D.new()
        mirror_shell.mesh = mirror
        mirror_shell.material_override = _mat_vehicle(Color(0.055, 0.065, 0.075))
        mirror_pivot.add_child(mirror_shell)
        var mirror_glass := MeshInstance3D.new()
        var mirror_glass_mesh := BoxMesh.new()
        mirror_glass_mesh.size = Vector3(0.145, 0.095, 0.012)
        mirror_glass.mesh = mirror_glass_mesh
        mirror_glass.position = Vector3(0.0, 0.0, -0.157)
        var mirror_material := StandardMaterial3D.new()
        mirror_material.albedo_color = Color(0.30, 0.39, 0.43)
        mirror_material.metallic = 0.72
        mirror_material.roughness = 0.16
        mirror_glass.material_override = mirror_material
        mirror_pivot.add_child(mirror_glass)
        mirror_pivots.append(mirror_pivot)
    for wheel in wheel_nodes:
        # Alloy rim, six spokes and brake hardware are attached to the rotating wheel.
        var hub := MeshInstance3D.new()
        var hub_mesh := CylinderMesh.new()
        hub_mesh.top_radius = 0.145
        hub_mesh.bottom_radius = 0.145
        hub_mesh.height = 0.238
        hub.mesh = hub_mesh
        hub.position = Vector3.ZERO
        hub.rotation.z = PI * 0.5
        hub.material_override = _mat_vehicle(Color(0.58,0.62,0.66))
        wheel.add_child(hub)
        for spoke_index in range(6):
            var spoke := MeshInstance3D.new()
            var spoke_mesh := BoxMesh.new()
            spoke_mesh.size = Vector3(0.045,0.29,0.055)
            spoke.mesh = spoke_mesh
            var angle := TAU * float(spoke_index) / 6.0
            spoke.position = Vector3(0.0,cos(angle)*0.205,sin(angle)*0.205)
            spoke.rotation.x = -angle
            spoke.material_override = _mat_vehicle(Color(0.70,0.73,0.76))
            wheel.add_child(spoke)
        var brake_disc := MeshInstance3D.new()
        var disc_mesh := CylinderMesh.new()
        disc_mesh.top_radius = 0.235
        disc_mesh.bottom_radius = 0.235
        disc_mesh.height = 0.045
        brake_disc.mesh = disc_mesh
        brake_disc.rotation.z = PI * 0.5
        brake_disc.material_override = _mat_vehicle(Color(0.24,0.26,0.28))
        wheel.add_child(brake_disc)
        var caliper := BoxMesh.new()
        caliper.size = Vector3(0.09,0.22,0.16)
        _add_mesh(caliper, Vector3(0.0,0.17,0.12), Color(0.58,0.12,0.07))
    driver_door = _create_door_hinge("DriverDoorHinge", -1.0, width)
    passenger_door = _create_door_hinge("PassengerDoorHinge", 1.0, width)
    _build_vehicle_smoke(width, length)
    _build_engine_bay(width, length)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(width, 1.35, length)
    collision.shape = shape
    collision.position.y = 0.78
    add_child(collision)


func _build_vehicle_smoke(width: float, length: float) -> void:
    var smoke_mesh := SphereMesh.new()
    smoke_mesh.radius = 0.16
    smoke_mesh.height = 0.32
    var tire_material := ParticleProcessMaterial.new()
    tire_material.direction = Vector3(0.0, 1.0, 0.0)
    tire_material.spread = 32.0
    tire_material.initial_velocity_min = 0.35
    tire_material.initial_velocity_max = 1.8
    tire_material.gravity = Vector3(0.0, 0.35, 0.0)
    tire_material.scale_min = 0.35
    tire_material.scale_max = 1.1
    tire_material.color = Color(0.66, 0.68, 0.70, 0.42)
    for side in [-1.0, 1.0]:
        var emitter := GPUParticles3D.new()
        emitter.name = "RearTireSmoke"
        emitter.amount = 18
        emitter.lifetime = 0.85
        emitter.explosiveness = 0.0
        emitter.emitting = false
        emitter.process_material = tire_material.duplicate()
        emitter.draw_pass_1 = smoke_mesh
        emitter.position = Vector3(side * width * 0.52, 0.48, length * 0.34)
        add_child(emitter)
        drift_smoke_emitters.append(emitter)
    var engine_material := ParticleProcessMaterial.new()
    engine_material.direction = Vector3(0.0, 1.0, 0.0)
    engine_material.spread = 22.0
    engine_material.initial_velocity_min = 0.25
    engine_material.initial_velocity_max = 0.85
    engine_material.gravity = Vector3(0.0, 0.18, 0.0)
    engine_material.scale_min = 0.28
    engine_material.scale_max = 0.85
    engine_material.color = Color(0.28, 0.29, 0.30, 0.48)
    engine_smoke_emitter = GPUParticles3D.new()
    engine_smoke_emitter.name = "DamagedEngineSmoke"
    engine_smoke_emitter.amount = 14
    engine_smoke_emitter.lifetime = 1.25
    engine_smoke_emitter.emitting = false
    engine_smoke_emitter.process_material = engine_material
    engine_smoke_emitter.draw_pass_1 = smoke_mesh
    engine_smoke_emitter.position = Vector3(0.0, 1.38, -length * 0.34)
    add_child(engine_smoke_emitter)


func _build_engine_bay(width: float, length: float) -> void:
    # Compact, procedural engine assembly sits beneath the bonnet; the front
    # service hardware remains visible through the grille and damaged bonnet gap.
    var block := BoxMesh.new()
    block.size = Vector3(width * 0.43, 0.27, length * 0.25)
    _add_mesh(block, Vector3(0.0, 1.13, -length * 0.29), Color(0.12, 0.13, 0.14))
    var valve_cover := BoxMesh.new()
    valve_cover.size = Vector3(width * 0.31, 0.095, length * 0.17)
    _add_mesh(valve_cover, Vector3(0.0, 1.29, -length * 0.29), Color(0.24, 0.26, 0.27))
    var intake := BoxMesh.new()
    intake.size = Vector3(width * 0.20, 0.10, length * 0.12)
    _add_mesh(intake, Vector3(0.0, 1.37, -length * 0.25), Color(0.075, 0.085, 0.09))
    # Radiator core and upper/lower hoses at the nose.
    var radiator := BoxMesh.new()
    radiator.size = Vector3(width * 0.58, 0.30, 0.075)
    _add_mesh(radiator, Vector3(0.0, 1.08, -length * 0.48), Color(0.055, 0.065, 0.07))
    for row in range(9):
        var fin := BoxMesh.new()
        fin.size = Vector3(width * 0.55, 0.012, 0.012)
        _add_mesh(fin, Vector3(0.0, 0.94 + float(row) * 0.032, -length * 0.525), Color(0.28, 0.31, 0.32))
    for side in [-1.0, 1.0]:
        var hose := CylinderMesh.new()
        hose.top_radius = 0.035
        hose.bottom_radius = 0.035
        hose.height = length * 0.22
        var hose_node := MeshInstance3D.new()
        hose_node.mesh = hose
        hose_node.position = Vector3(side * width * 0.20, 1.18, -length * 0.39)
        hose_node.rotation.x = PI * 0.5
        hose_node.material_override = _mat_vehicle(Color(0.07, 0.08, 0.08))
        add_child(hose_node)
    # Cooling fan, shroud and animated central hub.
    var shroud := TorusMesh.new()
    shroud.inner_radius = 0.16
    shroud.outer_radius = 0.20
    var shroud_node := MeshInstance3D.new()
    shroud_node.mesh = shroud
    shroud_node.position = Vector3(0.0, 1.10, -length * 0.54)
    shroud_node.rotation.x = PI * 0.5
    shroud_node.material_override = _mat_vehicle(Color(0.16, 0.18, 0.19))
    add_child(shroud_node)
    engine_fan_node = Node3D.new()
    engine_fan_node.position = Vector3(0.0, 1.10, -length * 0.55)
    add_child(engine_fan_node)
    for blade_index in range(6):
        var blade := BoxMesh.new()
        blade.size = Vector3(0.045, 0.30, 0.025)
        var blade_node := MeshInstance3D.new()
        blade_node.mesh = blade
        blade_node.rotation.z = TAU * float(blade_index) / 6.0
        blade_node.material_override = _mat_vehicle(Color(0.20, 0.22, 0.23))
        engine_fan_node.add_child(blade_node)
    var fan_hub := SphereMesh.new()
    fan_hub.radius = 0.065
    fan_hub.height = 0.13
    var hub_node := MeshInstance3D.new()
    hub_node.mesh = fan_hub
    hub_node.material_override = _mat_vehicle(Color(0.55, 0.57, 0.58))
    engine_fan_node.add_child(hub_node)
    # Belt drive and pulleys add visible mechanical detail under an opened/damaged hood.
    for pulley_index in range(3):
        var pulley := Node3D.new()
        pulley.position = Vector3(-width * 0.19 + float(pulley_index) * width * 0.19, 1.17, -length * 0.17)
        add_child(pulley)
        var wheel := TorusMesh.new()
        wheel.inner_radius = 0.045
        wheel.outer_radius = 0.065
        var wheel_node := MeshInstance3D.new()
        wheel_node.mesh = wheel
        wheel_node.rotation.x = PI * 0.5
        wheel_node.material_override = _mat_vehicle(Color(0.32, 0.34, 0.35))
        pulley.add_child(wheel_node)
        engine_pulley_nodes.append(pulley)
    var belt := BoxMesh.new()
    belt.size = Vector3(width * 0.47, 0.025, 0.025)
    engine_belt_node = MeshInstance3D.new()
    engine_belt_node.mesh = belt
    engine_belt_node.position = Vector3(0.0, 1.17, -length * 0.17)
    engine_belt_node.material_override = _mat_vehicle(Color(0.035, 0.04, 0.045))
    add_child(engine_belt_node)
    # Distinct exhaust tips with inner dark cores.
    for side in [-1.0, 1.0]:
        var tip := CylinderMesh.new()
        tip.top_radius = 0.085
        tip.bottom_radius = 0.085
        tip.height = 0.16
        var tip_node := MeshInstance3D.new()
        tip_node.mesh = tip
        tip_node.position = Vector3(side * 0.55, 0.40, length * 0.55)
        tip_node.rotation.x = PI * 0.5
        tip_node.material_override = _mat_vehicle(Color(0.48, 0.49, 0.50))
        add_child(tip_node)
        exhaust_tip_nodes.append(tip_node)
        var core := CylinderMesh.new()
        core.top_radius = 0.052
        core.bottom_radius = 0.052
        core.height = 0.012
        var core_node := MeshInstance3D.new()
        core_node.mesh = core
        core_node.position = Vector3(side * 0.55, 0.40, length * 0.55 + 0.085)
        core_node.rotation.x = PI * 0.5
        core_node.material_override = _mat_vehicle(Color(0.045, 0.05, 0.055))
        add_child(core_node)


func _toggle_hood() -> void:
    if not is_instance_valid(hood_hinge):
        return
    hood_open = not hood_open
    var target := deg_to_rad(58.0) if hood_open else 0.0
    var tween := create_tween()
    tween.tween_property(hood_hinge, "rotation:x", target, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

func mobile_toggle_headlights() -> void:
    if driver != null:
        set_mobile_headlights(not headlights_enabled)

func mobile_toggle_windows() -> void:
    if driver == null:
        return
    side_windows_open = not side_windows_open
    for side_window in side_window_nodes:
        if is_instance_valid(side_window):
            var target_y := 1.18 if side_windows_open else 1.52
            var tween := create_tween()
            tween.tween_property(side_window, "position:y", target_y, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func mobile_toggle_hood() -> void:
    if driver != null:
        _toggle_hood()

func mobile_toggle_mirrors() -> void:
    if driver == null:
        return
    mirrors_folded = not mirrors_folded
    for mirror_pivot in mirror_pivots:
        if is_instance_valid(mirror_pivot):
            var side_sign := signf(mirror_pivot.position.x)
            var target := deg_to_rad(48.0) * side_sign if mirrors_folded else 0.0
            var tween := create_tween()
            tween.tween_property(mirror_pivot, "rotation:y", target, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func mobile_toggle_rear_seats() -> void:
    if driver != null and vehicle_style not in ["delivery"]:
        _toggle_rear_seats()

func mobile_toggle_trunk() -> void:
    if driver != null:
        _toggle_trunk()

func _toggle_rear_seats() -> void:
    if rear_seat_backrest_pivots.is_empty():
        return
    rear_seats_folded = not rear_seats_folded
    for seat_pivot in rear_seat_backrest_pivots:
        if is_instance_valid(seat_pivot):
            var target := deg_to_rad(66.0) if rear_seats_folded else 0.0
            var tween := create_tween()
            tween.tween_property(seat_pivot, "rotation:x", target, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

func _toggle_trunk() -> void:
    if not is_instance_valid(trunk_hinge):
        return
    trunk_open = not trunk_open
    var target := deg_to_rad(-52.0) if trunk_open else 0.0
    var tween := create_tween()
    tween.tween_property(trunk_hinge, "rotation:x", target, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
    if is_instance_valid(trunk_cargo_light):
        trunk_cargo_light.visible = trunk_open


func _update_engine_bay(delta: float, throttle: float) -> void:
    engine_animation_clock += delta
    var rpm_factor := clampf(0.22 + absf(throttle) * 0.78 + speed_value / maxf(max_speed, 1.0) * 0.35, 0.0, 1.8)
    if is_instance_valid(engine_fan_node):
        engine_fan_node.rotation.z = fposmod(engine_fan_node.rotation.z + delta * (5.0 + rpm_factor * 30.0), TAU)
    for index in range(engine_pulley_nodes.size()):
        var pulley := engine_pulley_nodes[index]
        if is_instance_valid(pulley):
            pulley.rotation.x = engine_animation_clock * (4.0 + rpm_factor * 24.0) * (1.0 if index % 2 == 0 else -1.0)
    if is_instance_valid(engine_belt_node):
        engine_belt_node.scale.x = 1.0 + sin(engine_animation_clock * (4.0 + rpm_factor * 18.0)) * 0.008
    for tip in exhaust_tip_nodes:
        if is_instance_valid(tip):
            var material := tip.material_override as StandardMaterial3D
            if material != null:
                material.emission_enabled = throttle > 0.35 and engine_condition > 20.0
                material.emission = Color(0.85, 0.20, 0.035)
                material.emission_energy_multiplier = 0.35 + rpm_factor * 0.45 if throttle > 0.35 else 0.0

func apply_road_roughness(world_position: Vector3) -> void:
    if wheel_nodes.is_empty() or suspension_impact.is_empty():
        return
    var local_hit := to_local(world_position)
    var nearest_index := 0
    var nearest_distance := INF
    for index in range(wheel_nodes.size()):
        var pivot := wheel_nodes[index].get_parent() as Node3D
        if is_instance_valid(pivot):
            var distance := pivot.position.distance_squared_to(local_hit)
            if distance < nearest_distance:
                nearest_distance = distance
                nearest_index = index
    # A short suspension kick, damped according to this vehicle's class.
    var jolt := 0.075 if vehicle_style in ["sports", "compact", "hatchback"] else 0.105
    suspension_impact[nearest_index] = minf(suspension_travel * 1.8, suspension_impact[nearest_index] + jolt)
    suspension_velocities[nearest_index] += jolt * (7.5 + suspension_damping * 0.22)
    var front_axle := -1.0 if (wheel_nodes[nearest_index].get_parent() as Node3D).position.z < 0.0 else 1.0
    body_motion_tilt.x = clampf(body_motion_tilt.x + front_axle * 0.018, -0.12, 0.12)
    body_motion_tilt.z = clampf(body_motion_tilt.z + (0.012 if nearest_index % 2 == 0 else -0.012), -0.12, 0.12)
    if speed_value > 8.0:
        velocity.y = maxf(velocity.y, 0.16)

func _update_cockpit_instruments(delta: float) -> void:
    if is_instance_valid(speedometer_needle):
        var speed_kmh := speed_value * 3.6
        var speed_angle := lerpf(-2.35, 2.35, clampf(speed_kmh / 240.0, 0.0, 1.0))
        speedometer_needle.rotation.z = lerp_angle(speedometer_needle.rotation.z, speed_angle, minf(delta * 8.0, 1.0))
    if is_instance_valid(tachometer_needle):
        var throttle_input := absf(mobile_input.y) if mobile_input.length() > 0.08 else absf(Input.get_axis("vehicle_reverse", "vehicle_accelerate"))
        var rpm_ratio := clampf(0.16 + throttle_input * 0.58 + speed_value / maxf(max_speed, 1.0) * 0.26, 0.0, 1.0)
        var rpm_angle := lerpf(-2.35, 2.35, rpm_ratio)
        tachometer_needle.rotation.z = lerp_angle(tachometer_needle.rotation.z, rpm_angle, minf(delta * 6.0, 1.0))
    if is_instance_valid(infotainment_screen):
        var screen_mat := infotainment_screen.material_override as StandardMaterial3D
        if screen_mat != null:
            screen_mat.emission_energy_multiplier = 0.65 if headlights_enabled or driver != null else 0.28

func _update_headlights() -> void:
    for index in range(headlight_lights.size()):
        var light := headlight_lights[index]
        if is_instance_valid(light):
            var damage := float(panel_damage["front"])
            light.visible = headlights_enabled and damage < 0.96
            light.light_energy = 2.8 * (1.0 - damage * 0.88)
    for index in range(headlamp_nodes.size()):
        var lamp := headlamp_nodes[index]
        if is_instance_valid(lamp):
            var material := lamp.material_override as StandardMaterial3D
            if material != null:
                material.emission_enabled = headlights_enabled and float(panel_damage["front"]) < 0.96
                material.emission = Color(1.0, 0.88, 0.66)
                material.emission_energy_multiplier = 1.25 if headlights_enabled and float(panel_damage["front"]) < 0.96 else 0.0

func set_mobile_headlights(active: bool) -> void:
    headlights_manual_override = true
    headlights_enabled = active
    _update_headlights()

func _update_damage_effects(is_drifting: bool) -> void:
    for emitter in drift_smoke_emitters:
        if is_instance_valid(emitter):
            emitter.emitting = is_drifting
    if is_instance_valid(engine_smoke_emitter):
        engine_smoke_emitter.emitting = (vehicle_health < 48.0 or engine_condition < 62.0 or cooling_condition < 45.0) and speed_value > 2.5

func _build_vehicle_interior(width: float, length: float) -> void:
    _add_mesh(_box_mesh(width * 0.78, 0.12, length * 0.66), Vector3(0, 0.98, 0.0), Color(0.055,0.062,0.07))
    var dash := BoxMesh.new()
    dash.size = Vector3(width * 0.82, 0.24, 0.48)
    _add_mesh(dash, Vector3(0,1.30,-0.79), Color(0.075,0.085,0.095))
    var dash_trim := BoxMesh.new()
    dash_trim.size = Vector3(width * 0.70,0.035,0.035)
    _add_mesh(dash_trim, Vector3(0,1.34,-1.035), Color(0.42,0.45,0.46))
    # Interior rear-view mirror, mounted at the top-center of the windshield.
    var rear_view_mount := BoxMesh.new()
    rear_view_mount.size = Vector3(0.035, 0.14, 0.045)
    _add_mesh(rear_view_mount, Vector3(0.0, 1.77, -0.98), Color(0.12, 0.13, 0.14))
    var rear_view := BoxMesh.new()
    rear_view.size = Vector3(0.28, 0.12, 0.035)
    _add_mesh(rear_view, Vector3(0.0, 1.72, -0.96), Color(0.035, 0.045, 0.052))
    var rear_view_glass := BoxMesh.new()
    rear_view_glass.size = Vector3(0.245, 0.085, 0.009)
    _add_mesh(rear_view_glass, Vector3(0.0, 1.72, -0.981), Color(0.31, 0.39, 0.43))
    # Overhead console, reading lamps and independently hinged sun visors.
    var roof_console := BoxMesh.new()
    roof_console.size = Vector3(0.34, 0.075, 0.20)
    _add_mesh(roof_console, Vector3(0.0, 1.83, -0.46), Color(0.075, 0.082, 0.09))
    cabin_dome_light = OmniLight3D.new()
    cabin_dome_light.position = Vector3(0.0, 1.78, -0.34)
    cabin_dome_light.light_color = Color(0.78, 0.86, 1.0)
    cabin_dome_light.light_energy = 0.38
    cabin_dome_light.omni_range = 2.8
    cabin_dome_light.shadow_enabled = false
    add_child(cabin_dome_light)
    for visor_side in [-1.0, 1.0]:
        var visor_pivot := Node3D.new()
        visor_pivot.position = Vector3(visor_side * 0.34, 1.79, -0.91)
        add_child(visor_pivot)
        var visor_mesh := BoxMesh.new()
        visor_mesh.size = Vector3(0.43, 0.045, 0.20)
        var visor_node := MeshInstance3D.new()
        visor_node.mesh = visor_mesh
        visor_node.position = Vector3(0.0, -0.055, 0.105)
        visor_node.material_override = _mat_vehicle(Color(0.16, 0.17, 0.18))
        visor_pivot.add_child(visor_node)
        var visor_clip := BoxMesh.new()
        visor_clip.size = Vector3(0.06, 0.07, 0.045)
        var clip_node := MeshInstance3D.new()
        clip_node.mesh = visor_clip
        clip_node.position = Vector3(0.0, -0.015, 0.0)
        clip_node.material_override = _mat_vehicle(Color(0.42, 0.43, 0.44))
        visor_pivot.add_child(clip_node)
        sun_visor_pivots.append(visor_pivot)
    # Footwell and articulated accelerator, brake and clutch pedals.
    var footwell := BoxMesh.new()
    footwell.size = Vector3(width * 0.66, 0.035, 0.36)
    _add_mesh(footwell, Vector3(0.0, 1.015, -0.77), Color(0.035, 0.039, 0.043))
    accelerator_pedal = _create_cabin_pedal(Vector3(-width * 0.23 + 0.13, 1.08, -0.72), Vector3(0.075, 0.16, 0.035))
    brake_pedal = _create_cabin_pedal(Vector3(-width * 0.23 - 0.01, 1.08, -0.72), Vector3(0.11, 0.15, 0.035))
    if vehicle_style not in ["sports", "compact", "hatchback"]:
        clutch_pedal = _create_cabin_pedal(Vector3(-width * 0.23 - 0.15, 1.08, -0.72), Vector3(0.075, 0.14, 0.035))
    # Small door lock pins and speaker grilles complete the front door cards.
    for side in [-1.0, 1.0]:
        var lock_pin := CylinderMesh.new()
        lock_pin.top_radius = 0.012
        lock_pin.bottom_radius = 0.012
        lock_pin.height = 0.10
        var pin_node := MeshInstance3D.new()
        pin_node.mesh = lock_pin
        pin_node.position = Vector3(side * width * 0.36, 1.35, 0.47)
        pin_node.material_override = _mat_vehicle(Color(0.52, 0.54, 0.56))
        add_child(pin_node)
        var speaker := CylinderMesh.new()
        speaker.top_radius = 0.095
        speaker.bottom_radius = 0.095
        speaker.height = 0.018
        var speaker_node := MeshInstance3D.new()
        speaker_node.mesh = speaker
        speaker_node.position = Vector3(side * width * 0.375, 1.045, 0.48)
        speaker_node.rotation.z = PI * 0.5
        speaker_node.material_override = _mat_vehicle(Color(0.035, 0.04, 0.045))
        add_child(speaker_node)

    var center_stack := BoxMesh.new()
    center_stack.size = Vector3(0.30,0.32,0.22)
    _add_mesh(center_stack, Vector3(0,1.20,-0.62), Color(0.10,0.12,0.14))
    var screen := BoxMesh.new()
    screen.size = Vector3(0.22,0.12,0.025)
    infotainment_screen = MeshInstance3D.new()
    infotainment_screen.mesh = screen
    infotainment_screen.position = Vector3(0,1.30,-0.74)
    var screen_mat := StandardMaterial3D.new()
    screen_mat.albedo_color = Color(0.025,0.12,0.16)
    screen_mat.emission_enabled = true
    screen_mat.emission = Color(0.08,0.48,0.72)
    screen_mat.emission_energy_multiplier = 0.65
    screen_mat.roughness = 0.25
    infotainment_screen.material_override = screen_mat
    add_child(infotainment_screen)
    # Layered infotainment graphics: status bar, navigation map and media controls.
    var screen_status := BoxMesh.new()
    screen_status.size = Vector3(0.19, 0.012, 0.006)
    _add_mesh(screen_status, Vector3(0.0, 1.347, -0.756), Color(0.22, 0.72, 0.82))
    var map_road := BoxMesh.new()
    map_road.size = Vector3(0.018, 0.006, 0.006)
    for road_index in range(4):
        var road_node := MeshInstance3D.new()
        road_node.mesh = map_road
        road_node.position = Vector3(-0.055 + float(road_index) * 0.034, 1.306 + sin(float(road_index) * 1.2) * 0.018, -0.756)
        road_node.rotation.z = 0.35 if road_index % 2 == 0 else -0.42
        road_node.material_override = _mat_vehicle(Color(0.28, 0.68, 0.72))
        add_child(road_node)
    var route_line := BoxMesh.new()
    route_line.size = Vector3(0.095, 0.008, 0.007)
    var route_node := MeshInstance3D.new()
    route_node.mesh = route_line
    route_node.position = Vector3(0.012, 1.296, -0.757)
    route_node.rotation.z = -0.30
    route_node.material_override = _mat_vehicle(Color(0.96, 0.68, 0.20))
    add_child(route_node)
    for media_index in range(3):
        var media_button := BoxMesh.new()
        media_button.size = Vector3(0.045, 0.025, 0.025)
        _add_mesh(media_button, Vector3(-0.10 + float(media_index) * 0.10, 1.185, -0.744), Color(0.20, 0.23, 0.25))
    var radio_volume := CylinderMesh.new()
    radio_volume.top_radius = 0.025
    radio_volume.bottom_radius = 0.025
    radio_volume.height = 0.025
    for radio_side in [-1.0, 1.0]:
        var radio_knob := MeshInstance3D.new()
        radio_knob.mesh = radio_volume
        radio_knob.position = Vector3(radio_side * 0.105, 1.20, -0.755)
        radio_knob.rotation.x = PI * 0.5
        radio_knob.material_override = _mat_vehicle(Color(0.42, 0.44, 0.46))
        add_child(radio_knob)
    # Fine instrument-cluster tick marks around both illuminated dials.
    for gauge_index in range(2):
        var gauge_x := -width * 0.23 + float(gauge_index) * 0.19
        for tick_index in range(11):
            var tick_angle := -2.35 + float(tick_index) * 0.47
            var tick := BoxMesh.new()
            tick.size = Vector3(0.009, 0.025 if tick_index % 5 == 0 else 0.014, 0.008)
            var tick_node := MeshInstance3D.new()
            tick_node.mesh = tick
            tick_node.position = Vector3(gauge_x + sin(tick_angle) * 0.083, 1.44 + cos(tick_angle) * 0.083, -0.817)
            tick_node.rotation.z = -tick_angle
            tick_node.material_override = _mat_vehicle(Color(0.60, 0.72, 0.76))
            add_child(tick_node)
    var ambient_strip := BoxMesh.new()
    ambient_strip.size = Vector3(width * 0.64, 0.012, 0.012)
    _add_mesh(ambient_strip, Vector3(0.0, 1.245, -1.045), Color(0.08, 0.42, 0.58))
    var vent_mat := Color(0.025,0.03,0.035)
    for side in [-1.0,1.0]:
        var vent := BoxMesh.new()
        vent.size = Vector3(0.22,0.045,0.035)
        _add_mesh(vent, Vector3(side * width * 0.29,1.31,-1.035), vent_mat)
        for slot in range(3):
            var vent_slit := BoxMesh.new()
            vent_slit.size = Vector3(0.012,0.035,0.012)
            _add_mesh(vent_slit, Vector3(side * width * 0.29 + (float(slot)-1.0)*0.055,1.31,-1.056), Color(0.34,0.37,0.39))
    # Two illuminated analogue-style instrument dials with moving needles.
    for gauge_index in range(2):
        var gauge_x := -width * 0.23 + float(gauge_index) * 0.19
        var gauge := CylinderMesh.new()
        gauge.top_radius = 0.105
        gauge.bottom_radius = 0.105
        gauge.height = 0.018
        var gauge_face := MeshInstance3D.new()
        gauge_face.mesh = gauge
        gauge_face.position = Vector3(gauge_x,1.44,-0.805)
        gauge_face.rotation.x = PI * 0.5
        var gauge_mat := StandardMaterial3D.new()
        gauge_mat.albedo_color = Color(0.018,0.025,0.032)
        gauge_mat.emission_enabled = true
        gauge_mat.emission = Color(0.06,0.20,0.26)
        gauge_mat.emission_energy_multiplier = 0.45
        gauge_face.material_override = gauge_mat
        add_child(gauge_face)
        var needle := Node3D.new()
        needle.position = Vector3(gauge_x,1.44,-0.825)
        add_child(needle)
        var needle_mesh := BoxMesh.new()
        needle_mesh.size = Vector3(0.012,0.075,0.012)
        var needle_node := MeshInstance3D.new()
        needle_node.mesh = needle_mesh
        needle_node.position = Vector3(0.0,0.035,0.0)
        needle_node.material_override = _mat_vehicle(Color(0.95,0.30,0.12))
        needle.add_child(needle_node)
        if gauge_index == 0:
            speedometer_needle = needle
        else:
            tachometer_needle = needle
    var console := BoxMesh.new()
    console.size = Vector3(0.34,0.16,0.78)
    _add_mesh(console, Vector3(0,1.06,0.02), Color(0.075,0.082,0.09))
    var seat_mat := Color(0.095,0.105,0.115) if vehicle_style not in ["van","delivery"] else Color(0.20,0.19,0.16)
    for row_z in [-0.48,0.82]:
        for side in [-1.0,1.0]:
            var seat_x: float = float(side) * width * 0.23
            var seat_base := BoxMesh.new()
            seat_base.size = Vector3(width * 0.31,0.18,0.48)
            _add_mesh(seat_base, Vector3(seat_x,1.10,row_z), seat_mat)
            var seat_back := BoxMesh.new()
            seat_back.size = Vector3(width * 0.30,0.52,0.16)
            _add_mesh(seat_back, Vector3(seat_x,1.40,row_z + 0.18), seat_mat)
            var headrest := BoxMesh.new()
            headrest.size = Vector3(width * 0.19,0.18,0.14)
            _add_mesh(headrest, Vector3(seat_x,1.73,row_z + 0.20), seat_mat.lightened(0.08))
            _build_seat_belt_and_rails(width, seat_x, row_z, side, seat_mat)
    var column := CylinderMesh.new()
    column.top_radius = 0.045
    column.bottom_radius = 0.055
    column.height = 0.34
    var column_node := MeshInstance3D.new()
    column_node.mesh = column
    column_node.position = Vector3(-width * 0.23,1.28,-0.70)
    column_node.rotation.x = PI * 0.5
    column_node.material_override = _mat_vehicle(Color(0.12,0.13,0.14))
    add_child(column_node)
    steering_wheel_node = Node3D.new()
    steering_wheel_node.position = Vector3(-width * 0.23,1.43,-0.91)
    add_child(steering_wheel_node)
    var wheel_ring := TorusMesh.new()
    wheel_ring.inner_radius = 0.16
    wheel_ring.outer_radius = 0.205
    var wheel_ring_node := MeshInstance3D.new()
    wheel_ring_node.mesh = wheel_ring
    wheel_ring_node.rotation.x = PI * 0.5
    wheel_ring_node.material_override = _mat_vehicle(Color(0.035,0.04,0.045))
    steering_wheel_node.add_child(wheel_ring_node)
    var wheel_hub := CylinderMesh.new()
    wheel_hub.top_radius = 0.055
    wheel_hub.bottom_radius = 0.055
    wheel_hub.height = 0.08
    var wheel_hub_node := MeshInstance3D.new()
    wheel_hub_node.mesh = wheel_hub
    wheel_hub_node.rotation.x = PI * 0.5
    wheel_hub_node.material_override = _mat_vehicle(Color(0.42,0.44,0.46))
    steering_wheel_node.add_child(wheel_hub_node)
    # Steering-wheel spokes, horn pad and tactile multifunction buttons.
    for spoke_angle in [0.0, PI * 0.66, -PI * 0.66]:
        var spoke := BoxMesh.new()
        spoke.size = Vector3(0.035, 0.17, 0.035)
        var spoke_node := MeshInstance3D.new()
        spoke_node.mesh = spoke
        spoke_node.position = Vector3(sin(spoke_angle) * 0.105, cos(spoke_angle) * 0.105, 0.0)
        spoke_node.rotation.z = -spoke_angle
        spoke_node.material_override = _mat_vehicle(Color(0.32, 0.34, 0.36))
        steering_wheel_node.add_child(spoke_node)
    var horn_pad := CylinderMesh.new()
    horn_pad.top_radius = 0.075
    horn_pad.bottom_radius = 0.075
    horn_pad.height = 0.035
    var horn_node := MeshInstance3D.new()
    horn_node.mesh = horn_pad
    horn_node.rotation.x = PI * 0.5
    horn_node.material_override = _mat_vehicle(Color(0.10, 0.11, 0.12))
    steering_wheel_node.add_child(horn_node)
    for button_side in [-1.0, 1.0]:
        for button_row in range(2):
            var wheel_button := BoxMesh.new()
            wheel_button.size = Vector3(0.045, 0.028, 0.018)
            var button_node := MeshInstance3D.new()
            button_node.mesh = wheel_button
            button_node.position = Vector3(button_side * 0.125, 0.025 - float(button_row) * 0.045, -0.012)
            button_node.material_override = _mat_vehicle(Color(0.22, 0.24, 0.26))
            steering_wheel_node.add_child(button_node)
    # Turn-signal and wiper stalks mounted on either side of the steering column.
    turn_signal_stalk = Node3D.new()
    turn_signal_stalk.position = Vector3(-width * 0.23 - 0.16, 1.43, -0.77)
    add_child(turn_signal_stalk)
    var signal_rod := BoxMesh.new()
    signal_rod.size = Vector3(0.24, 0.025, 0.035)
    var signal_rod_node := MeshInstance3D.new()
    signal_rod_node.mesh = signal_rod
    signal_rod_node.position.x = -0.10
    signal_rod_node.material_override = _mat_vehicle(Color(0.12, 0.13, 0.14))
    turn_signal_stalk.add_child(signal_rod_node)
    wiper_control_stalk = Node3D.new()
    wiper_control_stalk.position = Vector3(-width * 0.23 + 0.16, 1.43, -0.77)
    add_child(wiper_control_stalk)
    var wiper_rod := BoxMesh.new()
    wiper_rod.size = Vector3(0.21, 0.025, 0.035)
    var wiper_rod_node := MeshInstance3D.new()
    wiper_rod_node.mesh = wiper_rod
    wiper_rod_node.position.x = 0.09
    wiper_rod_node.material_override = _mat_vehicle(Color(0.12, 0.13, 0.14))
    wiper_control_stalk.add_child(wiper_rod_node)
    # Climate-control panel with rotary temperature and fan dials.
    var climate_panel := BoxMesh.new()
    climate_panel.size = Vector3(0.30, 0.16, 0.045)
    _add_mesh(climate_panel, Vector3(0.0, 1.13, -0.77), Color(0.045, 0.052, 0.058))
    for dial_index in range(3):
        var climate_dial := CylinderMesh.new()
        climate_dial.top_radius = 0.038
        climate_dial.bottom_radius = 0.038
        climate_dial.height = 0.035
        var dial_node := MeshInstance3D.new()
        dial_node.mesh = climate_dial
        dial_node.position = Vector3(-0.09 + float(dial_index) * 0.09, 1.13, -0.805)
        dial_node.rotation.x = PI * 0.5
        dial_node.material_override = _mat_vehicle(Color(0.34, 0.36, 0.38))
        add_child(dial_node)
    var hazard_button := BoxMesh.new()
    hazard_button.size = Vector3(0.075, 0.045, 0.025)
    hazard_button_lamp = MeshInstance3D.new()
    hazard_button_lamp.mesh = hazard_button
    hazard_button_lamp.position = Vector3(0.0, 1.25, -0.805)
    hazard_button_lamp.material_override = _mat_vehicle(Color(0.78, 0.10, 0.07))
    add_child(hazard_button_lamp)

    var gear := CylinderMesh.new()
    gear.top_radius = 0.055
    gear.bottom_radius = 0.035
    gear.height = 0.22
    var gear_node := MeshInstance3D.new()
    gear_node.mesh = gear
    gear_lever_node = gear_node
    gear_node.position = Vector3(0.16,1.24,-0.05)
    gear_node.material_override = _mat_vehicle(Color(0.16,0.17,0.18))
    add_child(gear_node)
    var gear_knob := SphereMesh.new()
    gear_knob.radius = 0.065
    gear_knob.height = 0.12
    var gear_knob_node := MeshInstance3D.new()
    gear_knob_node.mesh = gear_knob
    gear_knob_node.position = Vector3(0.16,1.36,-0.05)
    gear_knob_node.material_override = _mat_vehicle(Color(0.10,0.11,0.12))
    add_child(gear_knob_node)
    for cup_index in range(2):
        var cup_holder := CylinderMesh.new()
        cup_holder.top_radius = 0.065
        cup_holder.bottom_radius = 0.055
        cup_holder.height = 0.045
        var cup_node := MeshInstance3D.new()
        cup_node.mesh = cup_holder
        cup_node.position = Vector3(0.12 + cup_index * 0.15,1.16,0.32)
        cup_node.material_override = _mat_vehicle(Color(0.025,0.03,0.035))
        add_child(cup_node)
    var glovebox := BoxMesh.new()
    glovebox.size = Vector3(width * 0.30,0.15,0.025)
    _add_mesh(glovebox, Vector3(width * 0.22,1.15,-1.025), Color(0.065,0.072,0.08))
    for side in [-1.0,1.0]:
        var door_card := BoxMesh.new()
        door_card.size = Vector3(0.08,0.34,1.18)
        _add_mesh(door_card, Vector3(side * width * 0.37,1.14,0.10), Color(0.075,0.085,0.095))
        var door_handle_mesh := BoxMesh.new()
        door_handle_mesh.size = Vector3(0.035,0.035,0.16)
        _add_mesh(door_handle_mesh, Vector3(side * width * 0.405,1.20,-0.05), Color(0.55,0.57,0.58))

    # Tailor the cabin layout and trim to each vehicle class instead of reusing
    # one generic interior for the entire traffic fleet.
    match vehicle_style:
        "sports", "muscle":
            for side in [-1.0, 1.0]:
                var bolster := BoxMesh.new()
                bolster.size = Vector3(0.10, 0.42, 0.42)
                _add_mesh(bolster, Vector3(side * width * 0.23 + side * 0.13, 1.34, -0.43), Color(0.055, 0.06, 0.068))
            var sport_trim := BoxMesh.new()
            sport_trim.size = Vector3(width * 0.72, 0.025, 0.045)
            _add_mesh(sport_trim, Vector3(0, 1.385, -1.02), Color(0.72, 0.12, 0.055) if vehicle_style == "sports" else Color(0.16, 0.28, 0.68))
            for side in [-1.0, 1.0]:
                var paddle := BoxMesh.new()
                paddle.size = Vector3(0.025, 0.14, 0.055)
                _add_mesh(paddle, Vector3(-width * 0.23 + side * 0.22, 1.43, -0.88), Color(0.42, 0.44, 0.46))
        "suv", "offroad":
            var overhead := BoxMesh.new()
            overhead.size = Vector3(0.42, 0.10, 0.22)
            _add_mesh(overhead, Vector3(0, 1.91, -0.30), Color(0.045, 0.052, 0.058))
            for side in [-1.0, 1.0]:
                var grab := BoxMesh.new()
                grab.size = Vector3(0.30, 0.045, 0.055)
                _add_mesh(grab, Vector3(side * width * 0.36, 1.83, -0.15), Color(0.18, 0.19, 0.20))
            var rugged_console := BoxMesh.new()
            rugged_console.size = Vector3(0.22, 0.18, 0.40)
            _add_mesh(rugged_console, Vector3(0.0, 1.12, 0.30), Color(0.09, 0.10, 0.095))
            var terrain_selector := CylinderMesh.new()
            terrain_selector.top_radius = 0.045
            terrain_selector.bottom_radius = 0.035
            terrain_selector.height = 0.18
            var terrain_node := MeshInstance3D.new()
            terrain_node.mesh = terrain_selector
            terrain_node.position = Vector3(0.0, 1.27, 0.27)
            terrain_node.material_override = _mat_vehicle(Color(0.22, 0.24, 0.20))
            add_child(terrain_node)
        "van", "delivery":
            var partition := BoxMesh.new()
            partition.size = Vector3(width * 0.72, 0.72, 0.055)
            _add_mesh(partition, Vector3(0, 1.43, 0.58), Color(0.22, 0.23, 0.22))
            for side in [-1.0, 1.0]:
                var cargo_rail := BoxMesh.new()
                cargo_rail.size = Vector3(0.055, 0.055, 1.10)
                _add_mesh(cargo_rail, Vector3(side * width * 0.34, 1.12, 1.35), Color(0.48, 0.49, 0.47))
            var utility_console := BoxMesh.new()
            utility_console.size = Vector3(0.42, 0.12, 0.24)
            _add_mesh(utility_console, Vector3(0, 1.12, 0.18), Color(0.16, 0.17, 0.16))
            if vehicle_style == "delivery":
                var dispatch_screen := BoxMesh.new()
                dispatch_screen.size = Vector3(0.20, 0.13, 0.025)
                _add_mesh(dispatch_screen, Vector3(0.0, 1.40, -0.67), Color(0.06, 0.24, 0.18))
        "pickup":
            var transfer_case := BoxMesh.new()
            transfer_case.size = Vector3(0.18, 0.20, 0.32)
            _add_mesh(transfer_case, Vector3(0.30, 1.13, 0.22), Color(0.11, 0.12, 0.12))
            var grab_bar := BoxMesh.new()
            grab_bar.size = Vector3(0.045, 0.045, 0.46)
            _add_mesh(grab_bar, Vector3(-width * 0.40, 1.78, -0.12), Color(0.28, 0.29, 0.29))
            var floor_mat := BoxMesh.new()
            floor_mat.size = Vector3(width * 0.72, 0.025, length * 0.42)
            _add_mesh(floor_mat, Vector3(0, 1.055, 0.48), Color(0.12, 0.12, 0.11))
        "taxi":
            var meter := BoxMesh.new()
            meter.size = Vector3(0.24, 0.11, 0.16)
            _add_mesh(meter, Vector3(0.42, 1.48, -0.77), Color(0.035, 0.10, 0.065))
            var meter_glow := BoxMesh.new()
            meter_glow.size = Vector3(0.16, 0.012, 0.012)
            _add_mesh(meter_glow, Vector3(0.42, 1.50, -0.86), Color(0.18, 0.85, 0.34))
            var radio := BoxMesh.new()
            radio.size = Vector3(0.30, 0.09, 0.16)
            _add_mesh(radio, Vector3(0.0, 1.13, 0.28), Color(0.045, 0.05, 0.055))
        "wagon":
            var cargo_floor := BoxMesh.new()
            cargo_floor.size = Vector3(width * 0.68, 0.035, 0.72)
            _add_mesh(cargo_floor, Vector3(0, 1.045, 1.30), Color(0.12, 0.13, 0.14))
            for side in [-1.0, 1.0]:
                var cargo_hook := TorusMesh.new()
                cargo_hook.inner_radius = 0.018
                cargo_hook.outer_radius = 0.032
                var hook_node := MeshInstance3D.new()
                hook_node.mesh = cargo_hook
                hook_node.position = Vector3(side * width * 0.30, 1.09, 1.45)
                hook_node.material_override = _mat_vehicle(Color(0.48, 0.49, 0.50))
                add_child(hook_node)
        "compact", "hatchback":
            var compact_console := BoxMesh.new()
            compact_console.size = Vector3(0.25, 0.10, 0.28)
            _add_mesh(compact_console, Vector3(0, 1.10, 0.24), Color(0.09, 0.10, 0.11))
            var parcel_shelf := BoxMesh.new()
            parcel_shelf.size = Vector3(width * 0.66, 0.045, 0.32)
            _add_mesh(parcel_shelf, Vector3(0, 1.38, 1.12), Color(0.075, 0.08, 0.085))
        _:
            pass
    _build_rear_cabin(width, length)
    _build_cargo_compartment(width, length)

func _build_rear_cabin(width: float, length: float) -> void:
    # Rear passenger space: a full bench for passenger models, or a practical
    # cargo partition for delivery vans.
    if vehicle_style == "delivery":
        var partition := BoxMesh.new()
        partition.size = Vector3(width * 0.66, 0.66, 0.055)
        _add_mesh(partition, Vector3(0.0, 1.38, 0.18), Color(0.22, 0.23, 0.23))
        for side in [-1.0, 1.0]:
            var cargo_tie := TorusMesh.new()
            cargo_tie.inner_radius = 0.018
            cargo_tie.outer_radius = 0.032
            var tie_node := MeshInstance3D.new()
            tie_node.mesh = cargo_tie
            tie_node.position = Vector3(side * width * 0.29, 1.08, 0.70)
            tie_node.material_override = _mat_vehicle(Color(0.55, 0.56, 0.57))
            add_child(tie_node)
        return

    var seat_mat := Color(0.095, 0.105, 0.115) if vehicle_style not in ["van"] else Color(0.20, 0.19, 0.16)
    var rear_z := 0.62 if vehicle_style not in ["van", "wagon"] else 0.72
    var bench := BoxMesh.new()
    bench.size = Vector3(width * 0.68, 0.18, 0.52)
    _add_mesh(bench, Vector3(0.0, 1.10, rear_z), seat_mat)
    for seat_index in range(3):
        var seat_x := (float(seat_index) - 1.0) * width * 0.215
        var cushion_seam := BoxMesh.new()
        cushion_seam.size = Vector3(0.012, 0.012, 0.43)
        _add_mesh(cushion_seam, Vector3(seat_x + width * 0.105, 1.196, rear_z), seat_mat.lightened(0.22))
        # Three independently hinged backrest sections allow a practical 60/40-style fold.
        var backrest_pivot := Node3D.new()
        backrest_pivot.name = "RearBackrestSection%d" % seat_index
        backrest_pivot.position = Vector3(seat_x, 1.16, rear_z + 0.12)
        add_child(backrest_pivot)
        rear_seat_backrest_pivots.append(backrest_pivot)
        var backrest := BoxMesh.new()
        backrest.size = Vector3(width * 0.218, 0.48, 0.15)
        var backrest_node := MeshInstance3D.new()
        backrest_node.mesh = backrest
        backrest_node.position = Vector3(0.0, 0.24, 0.08)
        backrest_node.material_override = _mat_vehicle(seat_mat)
        backrest_pivot.add_child(backrest_node)
        var headrest_post := CylinderMesh.new()
        headrest_post.top_radius = 0.018
        headrest_post.bottom_radius = 0.018
        headrest_post.height = 0.15
        for post_side in [-1.0, 1.0]:
            var post_node := MeshInstance3D.new()
            post_node.mesh = headrest_post
            post_node.position = Vector3(post_side * 0.075, 0.56, 0.08)
            post_node.material_override = _mat_vehicle(Color(0.48, 0.49, 0.50))
            backrest_pivot.add_child(post_node)
        var headrest := BoxMesh.new()
        headrest.size = Vector3(width * 0.16, 0.20, 0.13)
        var headrest_node := MeshInstance3D.new()
        headrest_node.mesh = headrest
        headrest_node.position = Vector3(0.0, 0.65, 0.08)
        headrest_node.material_override = _mat_vehicle(seat_mat.lightened(0.07))
        backrest_pivot.add_child(headrest_node)
        # Rear three-point belts and visible buckles.
        var belt := BoxMesh.new()
        belt.size = Vector3(0.035, 0.43, 0.018)
        var belt_node := MeshInstance3D.new()
        belt_node.mesh = belt
        belt_node.position = Vector3(seat_x - 0.11, 1.47, rear_z + 0.115)
        belt_node.rotation.z = deg_to_rad(-12.0)
        belt_node.material_override = _mat_vehicle(Color(0.035, 0.038, 0.042))
        add_child(belt_node)
        var buckle := BoxMesh.new()
        buckle.size = Vector3(0.055, 0.075, 0.035)
        _add_mesh(buckle, Vector3(seat_x + 0.13, 1.20, rear_z - 0.10), Color(0.58, 0.16, 0.09))

    # Fold-down centre armrest with two cup wells.
    var armrest := BoxMesh.new()
    armrest.size = Vector3(0.25, 0.075, 0.24)
    _add_mesh(armrest, Vector3(0.0, 1.27, rear_z + 0.10), Color(0.065, 0.072, 0.078))
    for cup_x in [-0.065, 0.065]:
        var cup_well := CylinderMesh.new()
        cup_well.top_radius = 0.043
        cup_well.bottom_radius = 0.043
        cup_well.height = 0.012
        _add_mesh(cup_well, Vector3(cup_x, 1.313, rear_z + 0.10), Color(0.025, 0.028, 0.03))
    # Rear HVAC vents and charging ports on the back of the front console.
    var rear_vent_panel := BoxMesh.new()
    rear_vent_panel.size = Vector3(0.34, 0.16, 0.045)
    _add_mesh(rear_vent_panel, Vector3(0.0, 1.27, -0.02), Color(0.075, 0.085, 0.09))
    for vent_index in range(4):
        var vent_slit := BoxMesh.new()
        vent_slit.size = Vector3(0.25, 0.012, 0.012)
        _add_mesh(vent_slit, Vector3(0.0, 1.22 + float(vent_index) * 0.033, -0.046), Color(0.34, 0.37, 0.39))
    for port_side in [-1.0, 1.0]:
        var usb_port := BoxMesh.new()
        usb_port.size = Vector3(0.045, 0.026, 0.012)
        _add_mesh(usb_port, Vector3(port_side * 0.105, 1.14, -0.05), Color(0.025, 0.13, 0.18))
    # Rear floor mats and side armrests/door trim.
    var rear_mat := BoxMesh.new()
    rear_mat.size = Vector3(width * 0.62, 0.025, 0.43)
    _add_mesh(rear_mat, Vector3(0.0, 1.055, 0.91), Color(0.045, 0.048, 0.052))
    for side in [-1.0, 1.0]:
        var rear_door_card := BoxMesh.new()
        rear_door_card.size = Vector3(0.065, 0.25, 0.62)
        _add_mesh(rear_door_card, Vector3(side * width * 0.365, 1.20, 0.65), Color(0.085, 0.09, 0.095))
        var armrest_pad := BoxMesh.new()
        armrest_pad.size = Vector3(0.10, 0.055, 0.26)
        _add_mesh(armrest_pad, Vector3(side * width * 0.33, 1.31, 0.66), Color(0.14, 0.15, 0.16))
        var rear_speaker := CylinderMesh.new()
        rear_speaker.top_radius = 0.075
        rear_speaker.bottom_radius = 0.075
        rear_speaker.height = 0.018
        var speaker_node := MeshInstance3D.new()
        speaker_node.mesh = rear_speaker
        speaker_node.position = Vector3(side * width * 0.38, 1.09, 0.83)
        speaker_node.rotation.z = PI * 0.5
        speaker_node.material_override = _mat_vehicle(Color(0.035, 0.04, 0.045))
        add_child(speaker_node)
    # Style-specific rear passenger/cargo details.
    if vehicle_style in ["suv", "offroad"]:
        var roof_grab := BoxMesh.new()
        roof_grab.size = Vector3(0.22, 0.035, 0.055)
        for side in [-1.0, 1.0]:
            _add_mesh(roof_grab, Vector3(side * width * 0.34, 1.82, 0.40), Color(0.48, 0.49, 0.50))
    elif vehicle_style == "taxi":
        var fare_panel := BoxMesh.new()
        fare_panel.size = Vector3(0.22, 0.12, 0.035)
        _add_mesh(fare_panel, Vector3(0.0, 1.48, 0.06), Color(0.12, 0.13, 0.13))
    elif vehicle_style == "wagon":
        var cargo_cover := BoxMesh.new()
        cargo_cover.size = Vector3(width * 0.66, 0.045, 0.40)
        _add_mesh(cargo_cover, Vector3(0.0, 1.43, 1.18), Color(0.065, 0.07, 0.075))

func _build_cargo_compartment(width: float, length: float) -> void:
    if vehicle_style == "delivery":
        var cargo_floor := BoxMesh.new()
        cargo_floor.size = Vector3(width * 0.72, 0.055, length * 0.27)
        _add_mesh(cargo_floor, Vector3(0.0, 0.99, length * 0.31), Color(0.16, 0.17, 0.17))
        for side in [-1.0, 1.0]:
            var cargo_rib := BoxMesh.new()
            cargo_rib.size = Vector3(0.045, 0.06, length * 0.24)
            _add_mesh(cargo_rib, Vector3(side * width * 0.34, 1.04, length * 0.31), Color(0.42, 0.43, 0.43))
        return

    if vehicle_style not in ["sedan", "sports", "suv", "van", "muscle", "pickup", "wagon", "taxi", "offroad", "hatchback", "compact"]:
        return
    var cargo_z := length * 0.39
    var cargo_floor := BoxMesh.new()
    cargo_floor.size = Vector3(width * 0.68, 0.045, 0.70 if vehicle_style not in ["van", "wagon"] else 0.88)
    _add_mesh(cargo_floor, Vector3(0.0, 1.015, cargo_z), Color(0.075, 0.08, 0.085))
    var cargo_well := BoxMesh.new()
    cargo_well.size = Vector3(width * 0.38, 0.055, 0.32)
    _add_mesh(cargo_well, Vector3(0.0, 0.975, cargo_z + 0.12), Color(0.045, 0.05, 0.055))
    for side in [-1.0, 1.0]:
        var side_liner := BoxMesh.new()
        side_liner.size = Vector3(0.055, 0.25, 0.72)
        _add_mesh(side_liner, Vector3(side * width * 0.34, 1.15, cargo_z), Color(0.105, 0.11, 0.12))
        var tie_down := TorusMesh.new()
        tie_down.inner_radius = 0.025
        tie_down.outer_radius = 0.042
        var tie_node := MeshInstance3D.new()
        tie_node.mesh = tie_down
        tie_node.position = Vector3(side * width * 0.27, 1.055, cargo_z + 0.22)
        tie_node.material_override = _mat_vehicle(Color(0.52, 0.54, 0.56))
        add_child(tie_node)
    # A compact spare wheel and tool tray are visible in the boot well.
    if vehicle_style in ["sedan", "sports", "muscle", "taxi"]:
        var spare := CylinderMesh.new()
        spare.top_radius = 0.22
        spare.bottom_radius = 0.22
        spare.height = 0.11
        var spare_node := MeshInstance3D.new()
        spare_node.mesh = spare
        spare_node.position = Vector3(0.0, 1.10, cargo_z + 0.12)
        spare_node.rotation.x = PI * 0.5
        spare_node.material_override = _mat_vehicle(Color(0.045, 0.048, 0.052))
        add_child(spare_node)
        var tool_tray := BoxMesh.new()
        tool_tray.size = Vector3(0.24, 0.035, 0.13)
        _add_mesh(tool_tray, Vector3(0.0, 1.055, cargo_z - 0.22), Color(0.18, 0.19, 0.20))
    # Small boot lamp and latch trim make the compartment read as a finished space.
    var boot_lamp := BoxMesh.new()
    boot_lamp.size = Vector3(0.13, 0.055, 0.025)
    _add_mesh(boot_lamp, Vector3(0.0, 1.28, cargo_z - 0.28), Color(0.82, 0.72, 0.48))
    trunk_cargo_light = OmniLight3D.new()
    trunk_cargo_light.name = "BootCompartmentLight"
    trunk_cargo_light.position = Vector3(0.0, 1.30, cargo_z - 0.24)
    trunk_cargo_light.light_color = Color(1.0, 0.78, 0.48)
    trunk_cargo_light.light_energy = 0.75
    trunk_cargo_light.omni_range = 2.8
    trunk_cargo_light.visible = false
    add_child(trunk_cargo_light)
    var latch := BoxMesh.new()
    latch.size = Vector3(0.18, 0.035, 0.025)
    _add_mesh(latch, Vector3(0.0, 1.045, cargo_z - 0.20), Color(0.48, 0.49, 0.50))

func _box_mesh(x: float, y: float, z: float) -> BoxMesh:
    var mesh := BoxMesh.new()
    mesh.size = Vector3(x,y,z)
    return mesh

func _add_mesh(mesh: Mesh, pos: Vector3, color: Color) -> void:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.58
    instance.material_override = mat
    add_child(instance)

func set_custom_paint(color: Color) -> void:
    if is_instance_valid(paintable_body) and paintable_body.material_override is StandardMaterial3D:
        var paint := (paintable_body.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
        base_paint_color = color
        paint.albedo_color = color.darkened(_damage_ratio() * 0.32)
        paint.metallic = 0.42
        paint.roughness = lerpf(0.28, 0.72, _damage_ratio())
        paintable_body.material_override = paint

func _damage_ratio() -> float:
    return clampf(1.0 - vehicle_health / 100.0, 0.0, 1.0)

func _refresh_damage_visuals() -> void:
    var damage := _damage_ratio()
    if is_instance_valid(paintable_body):
        var paint := paintable_body.material_override as StandardMaterial3D
        if paint != null:
            paint.albedo_color = base_paint_color.darkened(damage * 0.32)
            paint.roughness = lerpf(0.28, 0.72, damage)
    if is_instance_valid(front_bumper):
        front_bumper.position = original_bumper_position + Vector3(0, -damage * 0.055, damage * 0.16)
        var front_upgrade_scale := Vector3(1.08, 1.45, 1.65) if upgrade_parts.has("bumper") else Vector3.ONE
        front_bumper.scale = front_upgrade_scale * Vector3(1.0 + damage * 0.08, 1.0 - damage * 0.18, 1.0 - damage * 0.42)
    if is_instance_valid(rear_bumper):
        rear_bumper.position.z = (original_bumper_position.z * -1.0) - damage * 0.12
        rear_bumper.scale = Vector3(1.0 + damage * 0.08, 1.0 - damage * 0.18, 1.0 - damage * 0.38)
    _refresh_panel_damage()
    _refresh_component_damage()

func _refresh_component_damage() -> void:
    var front := float(panel_damage["front"])
    var rear := float(panel_damage["rear"])
    if is_instance_valid(hood_panel):
        hood_panel.position = hood_home + Vector3(0.0, -front * 0.13, front * 0.11)
        hood_panel.rotation.x = front * 0.12
        hood_panel.scale.y = 1.0 - front * 0.24
    for index in range(headlamp_nodes.size()):
        var lamp := headlamp_nodes[index]
        if is_instance_valid(lamp):
            var damage := front
            lamp.scale = Vector3(1.0 - damage * 0.48, 1.0 - damage * 0.38, 1.0)
            var mat := lamp.material_override as StandardMaterial3D
            if mat != null:
                mat.albedo_color = Color(0.86,0.91,0.82).lerp(Color(0.24,0.12,0.08), damage * 0.82)
            if index < headlight_lights.size() and is_instance_valid(headlight_lights[index]):
                headlight_lights[index].light_energy = 2.8 * (1.0 - damage * 0.88)
                headlight_lights[index].visible = headlights_enabled and damage < 0.96
    for lamp in rear_lamp_nodes:
        if is_instance_valid(lamp):
            lamp.scale = Vector3(1.0 - rear * 0.38, 1.0 - rear * 0.30, 1.0)
            var mat := lamp.material_override as StandardMaterial3D
            if mat != null:
                mat.albedo_color = Color(0.72,0.055,0.035).lerp(Color(0.16,0.035,0.025), rear * 0.78)
    for lamp in reverse_lamps:
        if is_instance_valid(lamp):
            lamp.scale = Vector3.ONE * (1.0 - rear * 0.42)
            var reverse_mat := lamp.material_override as StandardMaterial3D
            if reverse_mat != null:
                reverse_mat.albedo_color = Color(0.92,0.96,1.0).lerp(Color(0.12,0.13,0.14), rear * 0.90)
    for index in range(door_visuals.size()):
        var door := door_visuals[index]
        if is_instance_valid(door):
            var key := "left" if index == 0 else "right"
            var amount := float(door_damage[key])
            door.position.x = (-1.0 if index == 0 else 1.0) * (0.38 - amount * 0.10)
            door.position.y = -amount * 0.07
            door.rotation.z = amount * (0.12 if index == 0 else -0.12)
            door.scale.y = 1.0 - amount * 0.18

func _refresh_panel_damage() -> void:
    var front: float = panel_damage["front"]
    var rear: float = panel_damage["rear"]
    var left: float = panel_damage["left"]
    var right: float = panel_damage["right"]
    if is_instance_valid(front_panel):
        front_panel.position = front_panel_home + Vector3(0.0, -front * 0.10, front * 0.10)
        front_panel.rotation.x = front * 0.10
        front_panel.scale.y = 1.0 - front * 0.22
    if is_instance_valid(rear_panel):
        rear_panel.position = rear_panel_home + Vector3(0.0, -rear * 0.09, -rear * 0.10)
        rear_panel.rotation.x = -rear * 0.09
        rear_panel.scale.y = 1.0 - rear * 0.20
    if is_instance_valid(left_panel):
        left_panel.position = left_panel_home + Vector3(left * 0.075, -left * 0.08, 0.0)
        left_panel.rotation.z = left * 0.08
        left_panel.scale.y = 1.0 - left * 0.18
    if is_instance_valid(right_panel):
        right_panel.position = right_panel_home + Vector3(-right * 0.075, -right * 0.08, 0.0)
        right_panel.rotation.z = -right * 0.08
        right_panel.scale.y = 1.0 - right * 0.18

func _apply_panel_damage(local_normal: Vector3, impact_speed: float) -> void:
    var amount := clampf((impact_speed - 5.0) / 26.0, 0.035, 0.42)
    if absf(local_normal.x) > absf(local_normal.z):
        var side_key := "left" if local_normal.x > 0.0 else "right"
        panel_damage[side_key] = minf(1.0, float(panel_damage[side_key]) + amount)
    else:
        var end_key := "front" if local_normal.z > 0.0 else "rear"
        panel_damage[end_key] = minf(1.0, float(panel_damage[end_key]) + amount)
    if absf(local_normal.x) > absf(local_normal.z):
        var door_key := "left" if local_normal.x > 0.0 else "right"
        door_damage[door_key] = minf(1.0, float(door_damage[door_key]) + amount * 1.15)
        if impact_speed > 12.0:
            _add_side_window_cracks(door_key)
        if impact_speed > 17.0:
            var mirror_index := 0 if door_key == "left" else 1
            if mirror_index < mirror_pivots.size() and is_instance_valid(mirror_pivots[mirror_index]):
                mirror_pivots[mirror_index].visible = false
                broken_mirrors[door_key] = true
    else:
        if local_normal.z > 0.0:
            engine_condition = maxf(0.0, engine_condition - impact_speed * 1.05)
            cooling_condition = maxf(0.0, cooling_condition - impact_speed * 1.35)
        elif local_normal.z < 0.0:
            engine_condition = maxf(0.0, engine_condition - impact_speed * 0.28)
    _refresh_panel_damage()
    _refresh_component_damage()
    if impact_speed > 10.0 and not glass_is_cracked:
        _add_windshield_cracks()

func _add_windshield_cracks() -> void:
    glass_is_cracked = true
    var origin := Vector3(0.0, 1.50, -1.078)
    var branches := [
        [Vector2(-0.02, 0.0), Vector2(-0.34, 0.19)],
        [Vector2(-0.02, 0.0), Vector2(0.22, 0.25)],
        [Vector2(0.22, 0.25), Vector2(0.39, 0.08)],
        [Vector2(-0.34, 0.19), Vector2(-0.43, -0.10)],
        [Vector2(-0.02, 0.0), Vector2(0.05, -0.25)],
        [Vector2(0.05, -0.25), Vector2(0.28, -0.34)]
    ]
    for branch in branches:
        var a: Vector2 = branch[0]
        var b: Vector2 = branch[1]
        var delta := b - a
        var crack := MeshInstance3D.new()
        var line := BoxMesh.new()
        line.size = Vector3(delta.length(), 0.012, 0.009)
        crack.mesh = line
        crack.position = origin + Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, 0.0)
        crack.rotation.z = delta.angle()
        crack.material_override = _mat_vehicle(Color(0.78, 0.88, 0.91, 0.88))
        add_child(crack)
        glass_crack_nodes.append(crack)


func _add_side_window_cracks(side_key: String) -> void:
    if bool(side_glass_cracked[side_key]):
        return
    side_glass_cracked[side_key] = true
    var side_sign := -1.0 if side_key == "left" else 1.0
    var origin := Vector3(side_sign * 0.428, 1.52, -0.10)
    var segments := [
        [Vector2(0.0, 0.0), Vector2(0.0, 0.23)],
        [Vector2(0.0, 0.0), Vector2(-0.18, 0.08)],
        [Vector2(0.0, 0.0), Vector2(0.17, -0.13)],
        [Vector2(-0.18, 0.08), Vector2(-0.26, -0.05)],
        [Vector2(0.17, -0.13), Vector2(0.28, -0.22)]
    ]
    for segment in segments:
        var a: Vector2 = segment[0]
        var b: Vector2 = segment[1]
        var delta := b - a
        var crack := MeshInstance3D.new()
        var line := BoxMesh.new()
        line.size = Vector3(0.012, 0.009, delta.length())
        crack.mesh = line
        crack.position = origin + Vector3(0.0, (a.x + b.x) * 0.5, (a.y + b.y) * 0.5)
        crack.rotation.x = -delta.angle()
        crack.material_override = _mat_vehicle(Color(0.82, 0.91, 0.94, 0.9))
        add_child(crack)
        glass_crack_nodes.append(crack)


func _spawn_detached_bumper(source: MeshInstance3D, is_front: bool) -> void:
    if not is_instance_valid(source):
        return
    var debris := MeshInstance3D.new()
    debris.mesh = source.mesh.duplicate()
    debris.material_override = source.material_override
    get_tree().current_scene.add_child(debris)
    debris.global_transform = source.global_transform
    source.visible = false
    var direction := global_transform.basis.z * (1.0 if is_front else -1.0)
    var tween := debris.create_tween()
    tween.tween_property(debris, "global_position", debris.global_position + direction * 1.1 + Vector3(0, 0.45, 0), 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tween.parallel().tween_property(debris, "rotation", debris.rotation + Vector3(0.8, 0.5, 0.9), 0.48)
    tween.tween_interval(3.0)
    tween.tween_callback(debris.queue_free)

func repair_vehicle() -> void:
    vehicle_health = 100.0
    engine_condition = 100.0
    cooling_condition = 100.0
    max_speed = base_max_speed
    acceleration = base_acceleration
    drag = base_drag
    crash_visual_tilt = Vector3.ZERO
    for index in range(wheel_condition.size()):
        wheel_condition[index] = 100.0
        if index < wheel_nodes.size() and is_instance_valid(wheel_nodes[index]):
            wheel_nodes[index].scale = Vector3.ONE
        if index < suspension_offsets.size():
            suspension_offsets[index] = 0.0
            suspension_velocities[index] = 0.0
            suspension_impact[index] = 0.0
        if index < wheel_home_y.size() and index < wheel_nodes.size():
            var pivot := wheel_nodes[index].get_parent() as Node3D
            if is_instance_valid(pivot):
                pivot.position.y = wheel_home_y[index]
    for scar in damage_scars:
        if is_instance_valid(scar):
            scar.queue_free()
    damage_scars.clear()
    for crack in glass_crack_nodes:
        if is_instance_valid(crack):
            crack.queue_free()
    glass_crack_nodes.clear()
    glass_is_cracked = false
    side_glass_cracked = {"left": false, "right": false}
    broken_mirrors = {"left": false, "right": false}
    for mirror_pivot in mirror_pivots:
        if is_instance_valid(mirror_pivot):
            mirror_pivot.visible = true
    panel_damage = {"front": 0.0, "rear": 0.0, "left": 0.0, "right": 0.0}
    door_damage = {"left": 0.0, "right": 0.0}
    front_bumper_detached = false
    rear_bumper_detached = false
    if is_instance_valid(front_bumper):
        front_bumper.visible = true
    if is_instance_valid(rear_bumper):
        rear_bumper.visible = true
    if is_instance_valid(paintable_body):
        paintable_body.rotation = Vector3.ZERO
    if is_instance_valid(front_bumper):
        front_bumper.position = original_bumper_position
        front_bumper.scale = Vector3(1.08, 1.45, 1.65) if upgrade_parts.has("bumper") else Vector3.ONE
    if is_instance_valid(rear_bumper):
        rear_bumper.position.z = -original_bumper_position.z
        rear_bumper.scale = Vector3.ONE
    if is_instance_valid(front_panel):
        front_panel.position = front_panel_home
        front_panel.rotation = Vector3.ZERO
        front_panel.scale = Vector3.ONE
    if is_instance_valid(rear_panel):
        rear_panel.position = rear_panel_home
        rear_panel.rotation = Vector3.ZERO
        rear_panel.scale = Vector3.ONE
    if is_instance_valid(left_panel):
        left_panel.position = left_panel_home
        left_panel.rotation = Vector3.ZERO
        left_panel.scale = Vector3.ONE
    if is_instance_valid(right_panel):
        right_panel.position = right_panel_home
        right_panel.rotation = Vector3.ZERO
        right_panel.scale = Vector3.ONE
    hood_open = false
    trunk_open = false
    rear_seats_folded = false
    for seat_pivot in rear_seat_backrest_pivots:
        if is_instance_valid(seat_pivot):
            seat_pivot.rotation = Vector3.ZERO
    if is_instance_valid(trunk_cargo_light):
        trunk_cargo_light.visible = false
    if is_instance_valid(hood_hinge):
        hood_hinge.rotation = Vector3.ZERO
    if is_instance_valid(trunk_hinge):
        trunk_hinge.rotation = Vector3.ZERO
    if is_instance_valid(trunk_panel):
        trunk_panel.position = trunk_home
    if is_instance_valid(hood_panel):
        hood_panel.position = hood_home
        hood_panel.rotation = Vector3.ZERO
        hood_panel.scale = Vector3.ONE
    for node in headlamp_nodes + rear_lamp_nodes:
        if is_instance_valid(node):
            node.scale = Vector3.ONE
    for door_index in range(door_visuals.size()):
        var door := door_visuals[door_index]
        if is_instance_valid(door):
            door.position = Vector3(0.38 if door_index == 0 else -0.38, 0.0, 0.02)
            door.rotation = Vector3.ZERO
            door.scale = Vector3.ONE
    _refresh_damage_visuals()

func _add_crash_scuff(local_normal: Vector3, impact_speed: float) -> void:
    if damage_scars.size() >= 5:
        var oldest: MeshInstance3D = damage_scars.pop_front()
        if is_instance_valid(oldest):
            oldest.queue_free()
    var scuff := MeshInstance3D.new()
    var mark := BoxMesh.new()
    var side_hit := absf(local_normal.x) > absf(local_normal.z)
    mark.size = Vector3(0.34, 0.035, 0.12) if side_hit else Vector3(0.12, 0.035, 0.34)
    scuff.mesh = mark
    var x := signf(local_normal.x) * 0.94 if side_hit else clampf(-local_normal.x * 0.45, -0.72, 0.72)
    var z := clampf(-local_normal.z * 1.65, -1.62, 1.62) if side_hit else (-1.88 if local_normal.z < 0.0 else 1.88)
    scuff.position = Vector3(x, 0.91, z)
    scuff.material_override = _mat_vehicle(Color(0.12, 0.12, 0.13).lerp(Color(0.42, 0.40, 0.36), clampf(impact_speed / 24.0, 0.0, 0.7)))
    add_child(scuff)
    damage_scars.append(scuff)

func _create_cabin_pedal(pedal_position: Vector3, pedal_size: Vector3) -> Node3D:
    var pivot := Node3D.new()
    pivot.position = pedal_position
    add_child(pivot)
    var stem := BoxMesh.new()
    stem.size = Vector3(0.035, 0.12, 0.035)
    var stem_node := MeshInstance3D.new()
    stem_node.mesh = stem
    stem_node.position = Vector3(0.0, -0.045, 0.0)
    stem_node.material_override = _mat_vehicle(Color(0.18, 0.19, 0.20))
    pivot.add_child(stem_node)
    var pad := BoxMesh.new()
    pad.size = pedal_size
    var pad_node := MeshInstance3D.new()
    pad_node.mesh = pad
    pad_node.position = Vector3(0.0, -0.105, -0.025)
    pad_node.material_override = _mat_vehicle(Color(0.08, 0.09, 0.10))
    pivot.add_child(pad_node)
    for groove in range(3):
        var grip := BoxMesh.new()
        grip.size = Vector3(pedal_size.x * 0.72, 0.012, 0.012)
        var grip_node := MeshInstance3D.new()
        grip_node.mesh = grip
        grip_node.position = Vector3(0.0, -0.105 + (float(groove) - 1.0) * 0.035, -0.046)
        grip_node.material_override = _mat_vehicle(Color(0.38, 0.40, 0.42))
        pivot.add_child(grip_node)
    return pivot

func _build_seat_belt_and_rails(width: float, seat_x: float, row_z: float, side: float, seat_mat: Color) -> void:
    # Adjustable seat runners and a small release lever under each seat.
    var rail_mat := Color(0.24, 0.26, 0.28)
    for rail_side in [-1.0, 1.0]:
        var runner := BoxMesh.new()
        runner.size = Vector3(0.045, 0.035, 0.56)
        _add_mesh(runner, Vector3(seat_x + rail_side * width * 0.105, 1.005, row_z), rail_mat)
        var runner_end := BoxMesh.new()
        runner_end.size = Vector3(0.055, 0.045, 0.045)
        _add_mesh(runner_end, Vector3(seat_x + rail_side * width * 0.105, 1.005, row_z - 0.25), Color(0.42, 0.44, 0.46))
    var adjuster := BoxMesh.new()
    adjuster.size = Vector3(0.22, 0.025, 0.035)
    _add_mesh(adjuster, Vector3(seat_x, 1.015, row_z + 0.23), Color(0.12, 0.13, 0.14))
    var lever := BoxMesh.new()
    lever.size = Vector3(0.19, 0.025, 0.035)
    _add_mesh(lever, Vector3(seat_x + side * width * 0.13, 1.045, row_z + 0.20), Color(0.48, 0.49, 0.50))

    # Contrasting stitching and side bolsters make the seat shape readable.
    for seam_side in [-1.0, 1.0]:
        var bolster := BoxMesh.new()
        bolster.size = Vector3(0.065, 0.34, 0.30)
        _add_mesh(bolster, Vector3(seat_x + seam_side * width * 0.125, 1.36, row_z + 0.17), seat_mat.darkened(0.28))
        var stitch := BoxMesh.new()
        stitch.size = Vector3(0.012, 0.012, 0.34)
        _add_mesh(stitch, Vector3(seat_x + seam_side * width * 0.105, 1.205, row_z - 0.015), Color(0.48, 0.31, 0.20))

    # Three-point belt: shoulder webbing, lap section, buckle and upper retractor.
    var belt_color := Color(0.035, 0.043, 0.048)
    var shoulder := BoxMesh.new()
    shoulder.size = Vector3(0.052, 0.47, 0.025)
    var shoulder_node := MeshInstance3D.new()
    shoulder_node.mesh = shoulder
    shoulder_node.position = Vector3(seat_x - side * 0.075, 1.405, row_z + 0.085)
    shoulder_node.rotation.z = side * 0.34
    shoulder_node.material_override = _mat_vehicle(belt_color)
    add_child(shoulder_node)
    var lap := BoxMesh.new()
    lap.size = Vector3(width * 0.235, 0.052, 0.026)
    _add_mesh(lap, Vector3(seat_x + side * 0.005, 1.135, row_z - 0.205), belt_color)
    var buckle := BoxMesh.new()
    buckle.size = Vector3(0.075, 0.095, 0.045)
    _add_mesh(buckle, Vector3(seat_x + side * 0.105, 1.16, row_z - 0.19), Color(0.16, 0.17, 0.18))
    var buckle_button := BoxMesh.new()
    buckle_button.size = Vector3(0.035, 0.025, 0.012)
    _add_mesh(buckle_button, Vector3(seat_x + side * 0.105, 1.17, row_z - 0.218), Color(0.78, 0.12, 0.075))
    var retractor := BoxMesh.new()
    retractor.size = Vector3(0.09, 0.13, 0.075)
    _add_mesh(retractor, Vector3(seat_x - side * width * 0.145, 1.55, row_z + 0.22), Color(0.12, 0.13, 0.14))
    var anchor := BoxMesh.new()
    anchor.size = Vector3(0.065, 0.10, 0.055)
    _add_mesh(anchor, Vector3(seat_x - side * width * 0.145, 1.16, row_z + 0.12), Color(0.28, 0.30, 0.32))

func _mat_vehicle(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.48
    material.metallic = 0.18
    return material

func apply_vehicle_upgrade(upgrade: String) -> void:
    if upgrade_parts.has(upgrade):
        return
    upgrade_parts[upgrade] = true
    match upgrade:
        "wheels":
            for wheel in wheel_nodes:
                wheel.scale = Vector3(1.16, 1.0, 1.16)
                wheel.material_override = _mat_vehicle(Color(0.12,0.13,0.15))
        "spoiler":
            var spoiler := MeshInstance3D.new()
            var mesh := BoxMesh.new()
            mesh.size = Vector3(1.55,0.10,0.34)
            spoiler.mesh = mesh
            spoiler.position = Vector3(0,1.58,1.72)
            spoiler.material_override = _mat_vehicle(Color(0.035,0.04,0.05))
            add_child(spoiler)
            upgrade_parts[upgrade] = spoiler
        "bumper":
            if is_instance_valid(front_bumper):
                front_bumper.scale = Vector3(1.08,1.45,1.65)
        "tint":
            if is_instance_valid(window_mesh):
                window_mesh.material_override = _mat_vehicle(Color(0.025,0.045,0.065))
        "suspension":
            for wheel in wheel_nodes:
                wheel.position.y -= 0.12
            position.y = maxf(-0.02, position.y - 0.08)
        "engine":
            acceleration *= 1.18
            max_speed *= 1.12
        "turbo":
            acceleration *= 1.32
            max_speed *= 1.22
        "brakes":
            drag *= 1.45
            reverse_acceleration *= 1.12

func set_mobile_input(value: Vector2) -> void:
    mobile_input = value.limit_length(1.0)

func _create_door_hinge(label: String, side: float, width: float) -> Node3D:
    var hinge := Node3D.new()
    hinge.name = label
    hinge.position = Vector3(side * width * 0.52, 1.05, -0.15)
    add_child(hinge)
    var door_mesh := BoxMesh.new()
    door_mesh.size = Vector3(0.08, 0.72, 1.55)
    var visual := MeshInstance3D.new()
    visual.mesh = door_mesh
    visual.position = Vector3(-side * 0.38, 0.0, 0.02)
    var material := StandardMaterial3D.new()
    material.albedo_color = body_color.darkened(0.12)
    visual.material_override = material
    hinge.add_child(visual)
    door_visuals.append(visual)
    return hinge

func animate_door(open: bool) -> void:
    var angle := deg_to_rad(62.0) if open else 0.0
    if is_instance_valid(driver_door):
        var driver_tween := create_tween()
        driver_tween.tween_property(driver_door, "rotation:y", -angle, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    if is_instance_valid(passenger_door):
        var passenger_tween := create_tween()
        passenger_tween.tween_property(passenger_door, "rotation:y", angle, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func enter(driver_node: CharacterBody3D) -> void:
    driver = driver_node
    for light in headlight_lights:
        if is_instance_valid(light):
            light.add_to_group("vehicle_headlight_shadow_lights")
    var graphics_settings := get_tree().get_first_node_in_group("graphics_settings")
    if graphics_settings != null:
        graphics_settings.call("_apply_all")
    mobile_input = Vector2.ZERO
    if is_instance_valid(driver):
        driver.global_position = global_transform * driver_seat_offset
        driver.global_rotation = Vector3(0.0, global_rotation.y, 0.0)

func exit() -> void:
    for light in headlight_lights:
        if is_instance_valid(light):
            light.remove_from_group("vehicle_headlight_shadow_lights")
            light.shadow_enabled = false
    driver = null
    mobile_input = Vector2.ZERO

func set_mobile_handbrake(active: bool) -> void:
    mobile_handbrake = active

func _key_just_pressed(keycode: int) -> bool:
    var pressed := Input.is_key_pressed(keycode)
    var was_pressed := bool(_key_was_pressed.get(keycode, false))
    _key_was_pressed[keycode] = pressed
    return pressed and not was_pressed

func _physics_process(delta: float) -> void:
    if driver != null and _key_just_pressed(KEY_N):
        side_windows_open = not side_windows_open
        for side_window in side_window_nodes:
            if is_instance_valid(side_window):
                var target_y := 1.18 if side_windows_open else 1.52
                var window_tween := create_tween()
                window_tween.tween_property(side_window, "position:y", target_y, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    if driver != null and Input.is_key_just_pressed(KEY_V):
        wipers_enabled = not wipers_enabled
    if driver != null and Input.is_key_just_pressed(KEY_M):
        mirrors_folded = not mirrors_folded
        for mirror_pivot in mirror_pivots:
            if is_instance_valid(mirror_pivot):
                var side_sign := signf(mirror_pivot.position.x)
                var fold_angle := deg_to_rad(48.0) if mirrors_folded else 0.0
                var mirror_tween := create_tween()
                mirror_tween.tween_property(mirror_pivot, "rotation:y", -side_sign * fold_angle, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    wiper_clock += delta * (9.0 if wipers_enabled and driver != null else 3.0)
    for index in range(wiper_pivots.size()):
        var pivot := wiper_pivots[index]
        if is_instance_valid(pivot):
            var phase := wiper_clock + float(index) * 0.24
            var sweep := sin(phase) * deg_to_rad(30.0) if wipers_enabled and driver != null else 0.0
            pivot.rotation.z = lerpf(pivot.rotation.z, sweep, minf(delta * 12.0, 1.0))
    if driver != null and Input.is_key_just_pressed(KEY_U):
        sun_visors_down = not sun_visors_down
        for visor_pivot in sun_visor_pivots:
            if is_instance_valid(visor_pivot):
                var visor_target := deg_to_rad(-68.0) if sun_visors_down else 0.0
                var visor_tween := create_tween()
                visor_tween.tween_property(visor_pivot, "rotation:x", visor_target, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    if driver != null and Input.is_key_just_pressed(KEY_H):
        _toggle_hood()
    if driver != null and Input.is_key_just_pressed(KEY_J):
        _toggle_trunk()
    if driver != null and vehicle_style not in ["delivery"] and Input.is_key_just_pressed(KEY_K):
        _toggle_rear_seats()
    for seat_index in range(rear_seat_backrest_pivots.size()):
        var seat_pivot := rear_seat_backrest_pivots[seat_index]
        if is_instance_valid(seat_pivot):
            var folded_angle := deg_to_rad(66.0) if rear_seats_folded else 0.0
            seat_pivot.rotation.x = lerp_angle(seat_pivot.rotation.x, folded_angle, minf(delta * 5.5, 1.0))
    if Input.is_action_just_pressed("vehicle_lights") and driver != null:
        headlights_manual_override = true
        headlights_enabled = not headlights_enabled
    if not headlights_manual_override:
        var world_controller := get_tree().get_first_node_in_group("world_controller")
        if world_controller != null:
            var cycle := float(world_controller.get("day_cycle"))
            var daylight := maxf(0.06, sin(cycle * TAU))
            headlights_enabled = daylight <= 0.34
    _update_headlights()
    _update_cockpit_instruments(delta)
    collision_cooldown = maxf(0.0, collision_cooldown - delta)
    crash_visual_tilt = crash_visual_tilt.lerp(Vector3.ZERO, minf(delta * 5.5, 1.0))
    body_motion_tilt = body_motion_tilt.lerp(Vector3.ZERO, minf(delta * 4.2, 1.0))
    if is_instance_valid(paintable_body):
        paintable_body.rotation = crash_visual_tilt + body_motion_tilt
    suspension_phase += delta * (5.0 + speed_value * 0.35)
    if driver == null:
        speed_value = Vector2(velocity.x, velocity.z).length()
        _update_damage_effects(false)
        velocity.x = move_toward(velocity.x, 0.0, drag * delta)
        velocity.z = move_toward(velocity.z, 0.0, drag * delta)
        if not is_on_floor():
            velocity.y -= 24.0 * delta
        else:
            velocity.y = minf(velocity.y, 0.0)
        move_and_slide()
        return

    var throttle := Input.get_axis("vehicle_reverse", "vehicle_accelerate")
    var steer_input := Input.get_axis("vehicle_right", "vehicle_left")
    if mobile_input.length() > 0.08:
        throttle = mobile_input.y
        steer_input = mobile_input.x

    var forward := -global_transform.basis.z
    var planar_velocity := Vector3(velocity.x, 0.0, velocity.z)
    var forward_speed := planar_velocity.dot(forward)
    _update_engine_bay(delta, throttle)
    var engine_health_factor := lerpf(0.38, 1.0, engine_condition / 100.0)
    var cooling_factor := lerpf(0.72, 1.0, cooling_condition / 100.0)
    var effective_max_speed := max_speed * engine_health_factor * cooling_factor
    var target_limit := effective_max_speed if throttle >= 0.0 else reverse_speed * engine_health_factor
    var engine_force := (acceleration if throttle > 0.0 else reverse_acceleration) * engine_health_factor
    if absf(throttle) > 0.05:
        # Reduce drive force as the vehicle approaches its class-specific top speed.
        var speed_headroom := clampf(1.0 - absf(forward_speed) / target_limit, 0.12, 1.0)
        var current_lateral_speed := absf(planar_velocity.dot(global_transform.basis.x))
        var wheel_slip := clampf(current_lateral_speed / maxf(absf(forward_speed), 3.0), 0.0, 1.0)
        var traction_factor := lerpf(1.0, 1.0 - traction_control_strength * 0.42, wheel_slip)
        planar_velocity += forward * throttle * engine_force * speed_headroom * traction_factor * offroad_drive_bias * delta
    else:
        planar_velocity = planar_velocity.move_toward(Vector3.ZERO, drag * (0.35 + planar_velocity.length()*0.045) * delta)
    if planar_velocity.length() > target_limit:
        planar_velocity = planar_velocity.normalized() * target_limit

    var braking := Input.is_action_pressed("vehicle_brake")
    var handbrake := Input.is_action_pressed("vehicle_handbrake") or mobile_handbrake
    if braking:
        var brake_direction := forward * signf(forward_speed)
        var brake_speed := absf(forward_speed)
        var braking_force := style_brake_force * (1.0 if brake_speed > 1.0 else 0.65)
        planar_velocity -= brake_direction * minf(brake_speed,braking_force*delta)
    if absf(forward_speed) > 0.7:
        var direction_sign := 1.0 if forward_speed >= 0.0 else -1.0
        var low_speed_authority := clampf(absf(forward_speed) / 5.0, 0.18, 1.0)
        var high_speed_stability := lerpf(1.0, 0.56, clampf(absf(forward_speed) / max_speed, 0.0, 1.0))
        var steering_factor := low_speed_authority * high_speed_stability
        rotate_y(-steer_input * steering_rate * delta * direction_sign * steering_factor)
    # Differentiate normal tire grip from a handbrake drift.
    forward = -global_transform.basis.z
    var right := global_transform.basis.x
    var longitudinal := planar_velocity.dot(forward)
    var lateral := planar_velocity.dot(right)
    var speed_ratio_for_grip := clampf(absf(longitudinal) / maxf(effective_max_speed, 1.0), 0.0, 1.0)
    var average_tire_condition := 100.0
    if not wheel_condition.is_empty():
        var tire_total := 0.0
        for condition in wheel_condition:
            tire_total += condition
        average_tire_condition = tire_total / float(wheel_condition.size())
    var grip := (style_grip + speed_ratio_for_grip * 3.2) * lerpf(0.62, 1.0, average_tire_condition / 100.0) * lerpf(1.0, 0.68, _damage_ratio())
    for weather in get_tree().get_nodes_in_group("weather_controller"):
        if is_instance_valid(weather) and bool(weather.get("raining")):
            grip *= 0.76
    # High-grip road cars calm small slides; off-road vehicles retain more throttle
    # authority and are deliberately less intrusive when the rear steps out.
    if not handbrake:
        grip *= lerpf(1.0, 1.10, traction_control_strength * speed_ratio_for_grip)
    if handbrake:
        grip *= 0.16
        longitudinal = move_toward(longitudinal,0.0,style_brake_force*0.52*delta)
    elif braking:
        grip *= 0.72
    lateral = move_toward(lateral,0.0,grip*delta)
    planar_velocity = forward * longitudinal + right * lateral
    var steering_angle := -steer_input * 0.48 * clampf(absf(forward_speed) / 7.0, 0.0, 1.0)
    for pivot in front_wheel_pivots:
        pivot.rotation.y = steering_angle
    var rear_lamp_health := 1.0 - float(panel_damage["rear"]) * 0.88
    for lamp in brake_lamps:
        var lamp_material := lamp.material_override as StandardMaterial3D
        if lamp_material != null:
            lamp_material.emission_enabled = (braking or handbrake) and rear_lamp_health > 0.04
            lamp_material.emission = Color(1.0,0.015,0.005)
            lamp_material.emission_energy_multiplier = 2.4 * rear_lamp_health if braking or handbrake else 0.0
            lamp_material.albedo_color = Color(0.95,0.015,0.005).lerp(Color(0.12,0.02,0.015), 1.0 - rear_lamp_health) if braking or handbrake else Color(0.22,0.025,0.018).lerp(Color(0.08,0.018,0.016), 1.0 - rear_lamp_health)
    var reverse_active := throttle < -0.08 and absf(forward_speed) < 8.0
    for lamp in reverse_lamps:
        var lamp_material := lamp.material_override as StandardMaterial3D
        if lamp_material != null:
            lamp_material.emission_enabled = reverse_active and rear_lamp_health > 0.04
            lamp_material.emission = Color(0.92,0.96,1.0)
            lamp_material.emission_energy_multiplier = 1.8 * rear_lamp_health if reverse_active else 0.0
            lamp_material.albedo_color = Color(0.92,0.96,1.0) if reverse_active and rear_lamp_health > 0.04 else Color(0.20,0.21,0.19)
    indicator_clock += delta
    var indicator_on := fmod(indicator_clock,0.82) < 0.41
    for index in range(indicator_lamps.size()):
        var indicator := indicator_lamps[index]
        var indicator_material := indicator.material_override as StandardMaterial3D
        if indicator_material != null:
            var selected := (steer_input > 0.12 and index < 2) or (steer_input < -0.12 and index >= 2)
            indicator_material.emission_enabled = selected and indicator_on
            indicator_material.emission = Color(1.0,0.36,0.025)
            indicator_material.emission_energy_multiplier = 2.0 if selected and indicator_on else 0.0
            indicator_material.albedo_color = Color(1.0,0.48,0.06) if selected and indicator_on else Color(0.32,0.12,0.015)
    velocity.x = planar_velocity.x
    velocity.z = planar_velocity.z
    if not is_on_floor():
        velocity.y -= 24.0 * delta
    else:
        velocity.y = minf(velocity.y, 0.0)
    speed_value = planar_velocity.length()
    _update_damage_effects(handbrake and speed_value > 5.0 and absf(lateral) > 2.8)
    var lateral_accel := (lateral - previous_planar_velocity.dot(right)) / maxf(delta, 0.001)
    var longitudinal_accel := (longitudinal - previous_planar_velocity.dot(forward)) / maxf(delta, 0.001)
    body_motion_tilt = Vector3(clampf(longitudinal_accel * 0.0045, -0.10, 0.10), 0.0, clampf(-lateral_accel * 0.006, -0.13, 0.13))
    previous_planar_velocity = planar_velocity
    if is_instance_valid(steering_wheel_node):
        steering_wheel_node.rotation.z = lerpf(steering_wheel_node.rotation.z, -steer_input * 0.52, minf(delta * 7.0, 1.0))
    if is_instance_valid(gear_lever_node):
        var shift_target := -0.10 if braking else (0.10 if throttle > 0.45 else 0.0)
        gear_lever_node.rotation.x = lerpf(gear_lever_node.rotation.x, shift_target, minf(delta * 5.0, 1.0))
    if is_instance_valid(turn_signal_stalk):
        turn_signal_stalk.rotation.z = lerpf(turn_signal_stalk.rotation.z, steer_input * 0.10, minf(delta * 5.0, 1.0))
    if is_instance_valid(wiper_control_stalk):
        wiper_control_stalk.rotation.z = lerpf(wiper_control_stalk.rotation.z, 0.0, minf(delta * 4.0, 1.0))
    if is_instance_valid(hazard_button_lamp):
        hazard_button_lamp.visible = true
    if is_instance_valid(accelerator_pedal):
        accelerator_pedal.rotation.x = lerpf(accelerator_pedal.rotation.x, -0.20 if throttle > 0.08 else 0.0, minf(delta * 10.0, 1.0))
    if is_instance_valid(brake_pedal):
        brake_pedal.rotation.x = lerpf(brake_pedal.rotation.x, -0.24 if braking else 0.0, minf(delta * 12.0, 1.0))
    if is_instance_valid(clutch_pedal):
        clutch_pedal.rotation.x = lerpf(clutch_pedal.rotation.x, -0.12 if throttle < -0.08 else 0.0, minf(delta * 8.0, 1.0))
    if is_instance_valid(cabin_dome_light):
        cabin_dome_light.visible = headlights_enabled and driver != null
    for wheel_index in range(wheel_nodes.size()):
        var wheel := wheel_nodes[wheel_index]
        wheel.rotate_x(-longitudinal * delta / 0.38)
        var pivot := wheel.get_parent() as Node3D
        # Wheel order is left-front, left-rear, right-front, right-rear.
        # Read the actual pivot position so suspension loads match the correct axle and side.
        var wheel_side := signf(pivot.position.x)
        var wheel_front := -1.0 if pivot.position.z < 0.0 else 1.0
        var bump_wave := sin(suspension_phase + float(wheel_index % 2) * PI) * 0.009
        var braking_dive := (0.045 if braking else 0.0) * (1.0 if wheel_front < 0.0 else -0.55)
        var corner_load := clampf(-steer_input * lateral_accel * wheel_side * 0.0007, -0.045, 0.045)
        var target_compression := clampf(bump_wave + braking_dive + corner_load, -suspension_travel * 0.45, suspension_travel)
        var spring_acceleration := (target_compression - suspension_offsets[wheel_index]) * 58.0 - suspension_velocities[wheel_index] * (suspension_damping * 1.65)
        suspension_velocities[wheel_index] += spring_acceleration * delta
        suspension_offsets[wheel_index] = clampf(suspension_offsets[wheel_index] + suspension_velocities[wheel_index] * delta, -suspension_travel * 0.48, suspension_travel)
        suspension_impact[wheel_index] = move_toward(suspension_impact[wheel_index], 0.0, delta * 1.8)
        pivot.position.y = wheel_home_y[wheel_index] - suspension_offsets[wheel_index] - suspension_impact[wheel_index]
    var incoming_velocity := velocity
    move_and_slide()
    if get_slide_collision_count() > 0 and collision_cooldown <= 0.0:
        var impact := get_slide_collision(0)
        var impact_speed := maxf(0.0, -incoming_velocity.dot(impact.get_normal()))
        if impact_speed > 5.5:
            vehicle_health = maxf(0.0, vehicle_health - impact_speed * 1.8)
            var normal := impact.get_normal()
            var local_normal := global_transform.basis.inverse() * normal
            # Pick the wheel nearest the collision point; this avoids confusing
            # front/rear and left/right when the vehicle hits at an angle.
            var local_impact_position := to_local(impact.get_position())
            var impacted_wheel := 0
            var nearest_wheel_distance := INF
            for wheel_index in range(wheel_nodes.size()):
                var wheel_pivot := wheel_nodes[wheel_index].get_parent() as Node3D
                if is_instance_valid(wheel_pivot):
                    var distance := wheel_pivot.position.distance_squared_to(local_impact_position)
                    if distance < nearest_wheel_distance:
                        nearest_wheel_distance = distance
                        impacted_wheel = wheel_index
            if impacted_wheel >= 0 and impacted_wheel < wheel_condition.size():
                wheel_condition[impacted_wheel] = maxf(0.0, wheel_condition[impacted_wheel] - impact_speed * 2.4)
                suspension_impact[impacted_wheel] = minf(suspension_travel * 1.8, suspension_impact[impacted_wheel] + impact_speed * 0.009)
                suspension_velocities[impacted_wheel] += impact_speed * 0.11
                var damaged_wheel := wheel_nodes[impacted_wheel]
                damaged_wheel.scale.y = lerpf(1.0, 0.82, 1.0 - wheel_condition[impacted_wheel] / 100.0)
            _add_crash_scuff(local_normal, impact_speed)
            _apply_panel_damage(local_normal, impact_speed)
            if impact_speed > 17.0:
                if local_normal.z > 0.62 and not front_bumper_detached:
                    _spawn_detached_bumper(front_bumper, true)
                    front_bumper_detached = true
                elif local_normal.z < -0.62 and not rear_bumper_detached:
                    _spawn_detached_bumper(rear_bumper, false)
                    rear_bumper_detached = true
            _refresh_damage_visuals()
            crash_visual_tilt = Vector3(
                clampf(local_normal.z * impact_speed * 0.006, -0.22, 0.22),
                0.0,
                clampf(-local_normal.x * impact_speed * 0.008, -0.25, 0.25)
            )
            var planar_normal := Vector3(normal.x, 0.0, normal.z).normalized()
            if planar_normal.length() > 0.01:
                var tangent_velocity := planar_velocity.slide(planar_normal)
                var bounce := minf(impact_speed * 0.10, 3.2)
                velocity = tangent_velocity * 0.76 - planar_normal * bounce
                if absf(local_normal.x) > 0.55:
                    rotate_y(signf(local_normal.x) * minf(impact_speed * 0.003, 0.12))
            collision_cooldown = 0.65
            if vehicle_health <= 0.0:
                velocity.x *= 0.35
                velocity.z *= 0.35
                max_speed = minf(max_speed, 8.0)
                acceleration = minf(acceleration, 6.0)
                drag = maxf(drag, 9.0)
    if is_instance_valid(driver):
        driver.global_position = global_transform * driver_seat_offset
        driver.global_rotation = Vector3(0.0, global_rotation.y, 0.0)
