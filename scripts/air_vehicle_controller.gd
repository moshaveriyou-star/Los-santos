extends CharacterBody3D
## Original procedural helicopter, jet, and propeller-plane controller.
@export_enum("helicopter", "jet", "plane") var vehicle_kind := "helicopter"
@export var cruise_speed := 32.0
var driver: CharacterBody3D
var mobile_input := Vector2.ZERO
var vertical_input := 0.0
var rotor: Node3D
var tail_rotor: Node3D
var propeller: Node3D
var pilot_seat_offset := Vector3(-0.32, 0.15, -0.35)
var cabin_door: Node3D
var cockpit_controls: Node3D
var cyclic_control: Node3D
var throttle_control: Node3D
var left_aileron: Node3D
var right_aileron: Node3D
var elevator_surface: Node3D
var rudder_surface: Node3D
var landing_wheels: Array[Node3D] = []
var rotor_blur: MeshInstance3D
var engine_glows: Array[MeshInstance3D] = []

func _ready() -> void:
    add_to_group("drivable_vehicle")
    _build_aircraft()

func boarding_kind() -> String:
    return vehicle_kind

func boarding_offset() -> Vector3:
    return Vector3(-2.0, 0.1, 0.0) if vehicle_kind == "helicopter" else Vector3(-2.5, 0.1, 0.5)

func exit_offset() -> Vector3:
    return global_transform.basis.x * -3.0 + Vector3.UP * 0.2

func _mat(color: Color, metallic := 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.metallic = metallic
    m.roughness = 0.42
    return m

func _mesh(mesh: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.mesh = mesh
    n.position = pos
    n.material_override = _mat(color, 0.25)
    add_child(n)
    return n

func _box(size: Vector3, pos: Vector3, color: Color) -> void:
    var m := BoxMesh.new()
    m.size = size
    _mesh(m, pos, color)

func _build_aircraft() -> void:
    var paint := Color(0.13, 0.36, 0.48) if vehicle_kind == "helicopter" else (Color(0.72, 0.74, 0.77) if vehicle_kind == "jet" else Color(0.76, 0.69, 0.42))
    if vehicle_kind == "helicopter":
        var body := SphereMesh.new()
        body.radius = 1.0
        body.height = 1.45
        var fuselage := _mesh(body, Vector3(0, 1.15, 0), paint)
        fuselage.scale = Vector3(0.85, 0.8, 1.65)
        var glass := SphereMesh.new()
        glass.radius = 0.72
        glass.height = 0.9
        var canopy := _mesh(glass, Vector3(0, 1.38, -0.78), Color(0.12, 0.32, 0.42))
        canopy.scale = Vector3(0.92, 0.75, 0.65)
        _box(Vector3(0.12, 0.12, 3.8), Vector3(0, 1.65, 2.15), paint)
        _box(Vector3(0.1, 0.1, 1.2), Vector3(0, 1.65, 3.95), paint)
        rotor = Node3D.new()
        rotor.position = Vector3(0, 2.0, 0)
        add_child(rotor)
        var blade := BoxMesh.new()
        blade.size = Vector3(0.22, 0.055, 9.0)
        var b = MeshInstance3D.new()
        b.mesh = blade
        b.material_override = _mat(Color(0.09, 0.1, 0.12))
        rotor.add_child(b)
        var cross = MeshInstance3D.new()
        cross.mesh = blade
        cross.rotation.y = PI * 0.5
        cross.material_override = b.material_override
        rotor.add_child(cross)
        rotor_blur = MeshInstance3D.new()
        var blur_mesh := CylinderMesh.new()
        blur_mesh.top_radius = 4.15
        blur_mesh.bottom_radius = 4.15
        blur_mesh.height = 0.018
        rotor_blur.mesh = blur_mesh
        rotor_blur.position.y = 0.025
        var blur_mat := StandardMaterial3D.new()
        blur_mat.albedo_color = Color(0.28,0.32,0.35,0.12)
        blur_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        blur_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        rotor_blur.material_override = blur_mat
        rotor_blur.visible = false
        rotor.add_child(rotor_blur)
        _box(Vector3(0.3, 0.12, 1.0), Vector3(0, 0.45, 0.1), Color(0.08, 0.09, 0.1))
        # Tail rotor and landing skids give the helicopter a complete silhouette.
        tail_rotor = Node3D.new()
        tail_rotor.position = Vector3(0.0,1.65,4.35)
        add_child(tail_rotor)
        for angle in [0.0, PI * 0.5]:
            var tail_blade := MeshInstance3D.new()
            var tail_mesh := BoxMesh.new()
            tail_mesh.size = Vector3(0.12,1.35,0.08)
            tail_blade.mesh = tail_mesh
            tail_blade.rotation.z = angle
            tail_blade.material_override = _mat(Color(0.07,0.08,0.09))
            tail_rotor.add_child(tail_blade)
        for side in [-0.85,0.85]:
            _box(Vector3(0.12,0.12,3.0),Vector3(side,0.18,0.15),Color(0.07,0.08,0.09))
            _box(Vector3(0.12,0.62,0.12),Vector3(side,0.45,-1.05),Color(0.07,0.08,0.09))
    else:
        _box(Vector3(1.25, 0.85, 7.5), Vector3(0, 0.95, 0), paint)
        _box(Vector3(12.0, 0.16, 1.55), Vector3(0, 0.95, 0.15), paint)
        _box(Vector3(0.55, 0.5, 2.2), Vector3(0, 1.38, -1.65), Color(0.14, 0.27, 0.37))
        _box(Vector3(0.65, 0.14, 2.2), Vector3(0, 1.12, 3.55), paint)
        # Wing-mounted engine pods, wing tips, navigation lamps and a vertical fin.
        for side in [-1.0,1.0]:
            _box(Vector3(0.82,0.48,2.1),Vector3(side*3.1,0.62,0.15),paint.darkened(0.08))
            _box(Vector3(0.22,0.13,0.75),Vector3(side*5.8,1.02,0.12),Color(0.92,0.12,0.08) if side < 0 else Color(0.12,0.82,0.28))
        _box(Vector3(0.18,1.35,1.15),Vector3(0,1.65,3.55),paint)
        _box(Vector3(0.12,0.9,1.4),Vector3(0,1.45,-3.3),paint.darkened(0.12))
        # Articulated control surfaces and landing gear.
        for side in [-1.0,1.0]:
            var flap := Node3D.new()
            flap.position = Vector3(side*4.4,0.98,0.68)
            add_child(flap)
            var flap_mesh := BoxMesh.new()
            flap_mesh.size = Vector3(1.45,0.09,0.62)
            var flap_part := MeshInstance3D.new()
            flap_part.mesh = flap_mesh
            flap_part.position.x = -side*0.18
            flap_part.material_override = _mat(paint.darkened(0.16))
            flap.add_child(flap_part)
            if side < 0.0: left_aileron = flap
            else: right_aileron = flap
            var wheel_strut := MeshInstance3D.new()
            var strut_mesh := CylinderMesh.new()
            strut_mesh.top_radius = 0.055
            strut_mesh.bottom_radius = 0.07
            strut_mesh.height = 0.78
            wheel_strut.mesh = strut_mesh
            wheel_strut.position = Vector3(side*2.7,0.24,-0.05)
            wheel_strut.material_override = _mat(Color(0.28,0.30,0.32),0.7)
            add_child(wheel_strut)
            var wheel_node := Node3D.new()
            wheel_node.position = Vector3(side*2.7,-0.16,-0.05)
            add_child(wheel_node)
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.24
            wheel_mesh.bottom_radius = 0.24
            wheel_mesh.height = 0.14
            var wheel_vis := MeshInstance3D.new()
            wheel_vis.mesh = wheel_mesh
            wheel_vis.rotation.z = PI*0.5
            wheel_vis.material_override = _mat(Color(0.035,0.04,0.045))
            wheel_node.add_child(wheel_vis)
            landing_wheels.append(wheel_node)
        elevator_surface = Node3D.new()
        elevator_surface.position = Vector3(0,1.48,3.72)
        add_child(elevator_surface)
        var elevator_mesh := BoxMesh.new()
        elevator_mesh.size = Vector3(1.35,0.09,0.55)
        var elevator_part := MeshInstance3D.new()
        elevator_part.mesh = elevator_mesh
        elevator_part.material_override = _mat(paint.darkened(0.15))
        elevator_surface.add_child(elevator_part)
        rudder_surface = Node3D.new()
        rudder_surface.position = Vector3(0,1.85,3.55)
        add_child(rudder_surface)
        var rudder_mesh := BoxMesh.new()
        rudder_mesh.size = Vector3(0.10,0.72,0.55)
        var rudder_part := MeshInstance3D.new()
        rudder_part.mesh = rudder_mesh
        rudder_part.material_override = _mat(paint.darkened(0.18))
        rudder_surface.add_child(rudder_part)
        if vehicle_kind == "plane":
            propeller = Node3D.new()
            propeller.position = Vector3(0, 1.0, -3.9)
            add_child(propeller)
            for angle in [0.0, PI * 0.5]:
                var blade := MeshInstance3D.new()
                var bm := BoxMesh.new()
                bm.size = Vector3(0.16, 1.8, 0.12)
                blade.mesh = bm
                blade.rotation.z = angle
                blade.material_override = _mat(Color(0.08, 0.08, 0.09))
                propeller.add_child(blade)
    _build_aircraft_interior()
    _build_aircraft_door()
    _build_aircraft_exterior_details(paint)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(12.0, 2.2, 8.0) if vehicle_kind != "helicopter" else Vector3(2.4, 2.4, 7.5)
    collision.shape = shape
    collision.position.y = 1.0
    add_child(collision)

func _build_aircraft_exterior_details(paint: Color) -> void:
    var glass_mat := _mat(Color(0.055,0.22,0.30))
    var trim_mat := _mat(Color(0.16,0.18,0.20),0.65)
    var lamp_mat := _mat(Color(0.92,0.82,0.52))
    if vehicle_kind == "helicopter":
        # Side glazing and door hardware make the cabin read as a real utility helicopter.
        for side in [-1.0,1.0]:
            for index in range(2):
                var side_window := MeshInstance3D.new()
                side_window.mesh = _box_mesh(0.035,0.48,0.62)
                side_window.position = Vector3(side*0.73,1.36,-0.05 + index*0.82)
                side_window.material_override = glass_mat
                add_child(side_window)
            var step := MeshInstance3D.new()
            step.mesh = _box_mesh(0.48,0.07,0.10)
            step.position = Vector3(side*0.98,0.68,-0.15)
            step.material_override = trim_mat
            add_child(step)
        var tail_fin := MeshInstance3D.new()
        tail_fin.mesh = _box_mesh(0.12,0.82,0.72)
        tail_fin.position = Vector3(0,1.85,3.55)
        tail_fin.material_override = _mat(paint.darkened(0.12))
        add_child(tail_fin)
        var searchlight := MeshInstance3D.new()
        var light_mesh := SphereMesh.new()
        light_mesh.radius = 0.16
        light_mesh.height = 0.20
        searchlight.mesh = light_mesh
        searchlight.position = Vector3(0,0.92,-1.28)
        searchlight.material_override = lamp_mat
        add_child(searchlight)
        var antenna := MeshInstance3D.new()
        antenna.mesh = _box_mesh(0.035,0.34,0.035)
        antenna.position = Vector3(0,1.92,0.75)
        antenna.material_override = trim_mat
        add_child(antenna)
    else:
        # Jet/propeller nacelles get rounded intake lips, dark exhausts and service panels.
        for side in [-1.0,1.0]:
            var nacelle := MeshInstance3D.new()
            var nacelle_mesh := CylinderMesh.new()
            nacelle_mesh.top_radius = 0.40
            nacelle_mesh.bottom_radius = 0.40
            nacelle_mesh.height = 1.95
            nacelle.mesh = nacelle_mesh
            nacelle.position = Vector3(side*3.1,0.64,0.25)
            nacelle.rotation.x = PI*0.5
            nacelle.material_override = _mat(paint.darkened(0.10),0.45)
            add_child(nacelle)
            var intake := MeshInstance3D.new()
            var intake_mesh := CylinderMesh.new()
            intake_mesh.top_radius = 0.31
            intake_mesh.bottom_radius = 0.31
            intake_mesh.height = 0.055
            intake.mesh = intake_mesh
            intake.position = Vector3(side*3.1,0.64,-0.74)
            intake.rotation.x = PI*0.5
            intake.material_override = trim_mat
            add_child(intake)
            var exhaust := MeshInstance3D.new()
            var exhaust_mesh := CylinderMesh.new()
            exhaust_mesh.top_radius = 0.27
            exhaust_mesh.bottom_radius = 0.27
            exhaust_mesh.height = 0.07
            exhaust.mesh = exhaust_mesh
            exhaust.position = Vector3(side*3.1,0.64,1.24)
            exhaust.rotation.x = PI*0.5
            exhaust.material_override = _mat(Color(0.035,0.04,0.045),0.7)
            add_child(exhaust)
            var exhaust_glow := MeshInstance3D.new()
            var glow_mesh := SphereMesh.new()
            glow_mesh.radius = 0.22
            glow_mesh.height = 0.36
            exhaust_glow.mesh = glow_mesh
            exhaust_glow.position = Vector3(side*3.1,0.64,1.31)
            var glow_mat := StandardMaterial3D.new()
            glow_mat.albedo_color = Color(0.95,0.30,0.06,0.72)
            glow_mat.emission_enabled = true
            glow_mat.emission = Color(1.0,0.20,0.025)
            glow_mat.emission_energy_multiplier = 1.2
            glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
            exhaust_glow.material_override = glow_mat
            exhaust_glow.scale = Vector3.ONE * 0.18
            add_child(exhaust_glow)
            engine_glows.append(exhaust_glow)
            var wing_light := MeshInstance3D.new()
            wing_light.mesh = _box_mesh(0.20,0.12,0.24)
            wing_light.position = Vector3(side*5.72,1.08,0.10)
            wing_light.material_override = _mat(Color(0.95,0.12,0.08) if side < 0.0 else Color(0.12,0.88,0.34))
            add_child(wing_light)
            var service_panel := MeshInstance3D.new()
            service_panel.mesh = _box_mesh(0.72,0.018,0.48)
            service_panel.position = Vector3(side*2.15,1.045,0.92)
            service_panel.material_override = _mat(paint.lightened(0.12))
            add_child(service_panel)
        var nose_light := MeshInstance3D.new()
        nose_light.mesh = _box_mesh(0.24,0.12,0.12)
        nose_light.position = Vector3(0,0.78,-3.76)
        nose_light.material_override = lamp_mat
        add_child(nose_light)
        var antenna := MeshInstance3D.new()
        antenna.mesh = _box_mesh(0.035,0.32,0.035)
        antenna.position = Vector3(0,1.52,2.1)
        antenna.material_override = trim_mat
        add_child(antenna)

func _build_aircraft_door() -> void:
    cabin_door = Node3D.new()
    cabin_door.name = "CabinDoorHinge"
    cabin_door.position = Vector3(-0.88,1.05,0.15) if vehicle_kind == "helicopter" else Vector3(-0.68,1.05,-0.45)
    add_child(cabin_door)
    var door_panel := MeshInstance3D.new()
    door_panel.mesh = _box_mesh(0.08,0.92,1.15 if vehicle_kind == "helicopter" else 1.65)
    door_panel.position = Vector3(-0.02,0.0,0.48 if vehicle_kind == "helicopter" else 0.62)
    door_panel.material_override = _mat(Color(0.12,0.16,0.19))
    cabin_door.add_child(door_panel)
    var window := MeshInstance3D.new()
    window.mesh = _box_mesh(0.035,0.43,0.82 if vehicle_kind == "helicopter" else 1.18)
    window.position = Vector3(-0.065,0.22,0.48 if vehicle_kind == "helicopter" else 0.62)
    window.material_override = _mat(Color(0.10,0.30,0.38))
    cabin_door.add_child(window)

func _build_aircraft_interior() -> void:
    var seat_mat := _mat(Color(0.075,0.085,0.095))
    var seat_count := 2 if vehicle_kind == "helicopter" else (6 if vehicle_kind == "jet" else 2)
    var seat_z := [-0.55,0.45] if vehicle_kind == "helicopter" else ([-2.2,-1.2,-0.2,0.8,1.8,2.7] if vehicle_kind == "jet" else [-0.55,0.65])
    for index in range(seat_count):
        var side := -0.36 if index % 2 == 0 else 0.36
        var z: float = float(seat_z[index])
        var base := MeshInstance3D.new()
        base.mesh = _box_mesh(0.58,0.16,0.62)
        base.position = Vector3(side,0.82,z)
        base.material_override = seat_mat
        add_child(base)
        var back := MeshInstance3D.new()
        back.mesh = _box_mesh(0.58,0.72,0.16)
        back.position = Vector3(side,1.22,z+0.20)
        back.material_override = seat_mat
        add_child(back)
        var head := MeshInstance3D.new()
        head.mesh = _box_mesh(0.30,0.22,0.14)
        head.position = Vector3(side,1.68,z+0.22)
        head.material_override = seat_mat
        add_child(head)
    var dash := MeshInstance3D.new()
    dash.mesh = _box_mesh(1.35,0.24,0.42) if vehicle_kind == "helicopter" else _box_mesh(1.1,0.30,0.72)
    dash.position = Vector3(0,1.28,-1.05)
    dash.material_override = _mat(Color(0.07,0.085,0.10))
    add_child(dash)
    var panel := MeshInstance3D.new()
    panel.mesh = _box_mesh(0.92,0.18,0.035)
    panel.position = Vector3(0,1.43,-1.27)
    panel.material_override = _mat(Color(0.10,0.28,0.34))
    add_child(panel)
    for side in [-1.0,1.0]:
        var gauge := MeshInstance3D.new()
        var gauge_mesh := CylinderMesh.new()
        gauge_mesh.top_radius = 0.075
        gauge_mesh.bottom_radius = 0.075
        gauge_mesh.height = 0.035
        gauge.mesh = gauge_mesh
        gauge.position = Vector3(side*0.28,1.48,-1.30)
        gauge.rotation.x = PI*0.5
        gauge.material_override = _mat(Color(0.62,0.76,0.72))
        add_child(gauge)
    var column := MeshInstance3D.new()
    column.mesh = _box_mesh(0.08,0.42,0.08)
    column.position = Vector3(-0.32,1.35,-0.72)
    column.rotation.x = -0.35
    column.material_override = _mat(Color(0.12,0.13,0.14))
    add_child(column)
    cyclic_control = Node3D.new()
    cyclic_control.position = Vector3(-0.32,1.35,-0.65)
    add_child(cyclic_control)
    var control := MeshInstance3D.new()
    control.mesh = _box_mesh(0.48,0.06,0.06) if vehicle_kind == "helicopter" else _box_mesh(0.42,0.07,0.07)
    control.position = Vector3(0,0.20,0)
    control.material_override = _mat(Color(0.045,0.05,0.055))
    cyclic_control.add_child(control)
    throttle_control = Node3D.new()
    throttle_control.position = Vector3(0.52,1.03,-0.48)
    add_child(throttle_control)
    var throttle_handle := MeshInstance3D.new()
    throttle_handle.mesh = _box_mesh(0.12,0.36,0.12)
    throttle_handle.material_override = _mat(Color(0.13,0.14,0.15))
    throttle_control.add_child(throttle_handle)
    if vehicle_kind == "helicopter":
        for side in [-1.0,1.0]:
            var pedal := MeshInstance3D.new()
            pedal.mesh = _box_mesh(0.16,0.07,0.32)
            pedal.position = Vector3(side*0.35,0.72,-0.88)
            pedal.material_override = _mat(Color(0.18,0.19,0.20))
            add_child(pedal)
    else:
        var throttle := MeshInstance3D.new()
        throttle.mesh = _box_mesh(0.12,0.36,0.12)
        throttle.position = Vector3(0.52,1.03,-0.48)
        throttle.material_override = _mat(Color(0.13,0.14,0.15))
        add_child(throttle)

func _box_mesh(x: float, y: float, z: float) -> BoxMesh:
    var mesh := BoxMesh.new()
    mesh.size = Vector3(x,y,z)
    return mesh

func set_mobile_input(value: Vector2) -> void:
    mobile_input = value.limit_length(1.0)

func set_vertical_input(value: float) -> void:
    vertical_input = clampf(value, -1.0, 1.0)

func animate_door(open: bool) -> void:
    if not is_instance_valid(cabin_door):
        return
    var target_angle := deg_to_rad(-68.0 if open else 0.0)
    var tween := create_tween()
    tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tween.tween_property(cabin_door,"rotation:y",target_angle,0.32)

func enter(driver_node: CharacterBody3D) -> void:
    driver = driver_node
    mobile_input = Vector2.ZERO

func exit() -> void:
    driver = null
    mobile_input = Vector2.ZERO
    vertical_input = 0.0

func _physics_process(delta: float) -> void:
    if rotor != null:
        rotor.rotate_y(delta * (18.0 if driver != null else 3.0))
    if is_instance_valid(rotor_blur):
        rotor_blur.visible = driver != null
    if tail_rotor != null:
        tail_rotor.rotate_z(delta * (24.0 if driver != null else 2.0))
    if propeller != null:
        propeller.rotate_z(delta * (28.0 if driver != null else 2.0))
    var glow_strength := clampf(absf(mobile_input.y),0.0,1.0) if driver != null else 0.0
    for glow in engine_glows:
        if is_instance_valid(glow):
            var glow_scale := 0.18 + glow_strength*0.82
            glow.scale = glow.scale.lerp(Vector3.ONE*glow_scale,minf(delta*5.0,1.0))
    if driver == null:
        velocity = velocity.move_toward(Vector3.ZERO, 2.0 * delta)
        move_and_slide()
        return
    var throttle := mobile_input.y
    var steer := mobile_input.x
    if not OS.has_feature("mobile"):
        throttle = Input.get_axis("vehicle_reverse", "vehicle_accelerate")
        steer = Input.get_axis("vehicle_right", "vehicle_left")
        vertical_input = Input.get_axis("move_back", "jump")
    var planar_speed := Vector2(velocity.x,velocity.z).length()
    var speed_ratio := clampf(planar_speed / cruise_speed,0.0,1.0)
    var yaw_authority := 0.28 + speed_ratio * 0.72
    rotate_y(-steer * (0.78 if vehicle_kind == "helicopter" else 0.52) * yaw_authority * delta)
    var forward := -global_transform.basis.z
    var target_speed := cruise_speed * (1.0 if vehicle_kind == "jet" else 0.78)
    var desired := forward * throttle * target_speed
    var response := 7.5 if vehicle_kind == "jet" else (5.8 if vehicle_kind == "helicopter" else 6.4)
    var planar_velocity := Vector3(velocity.x,0.0,velocity.z)
    var acceleration := (desired - planar_velocity).limit_length(response * delta)
    planar_velocity += acceleration
    # Air resistance increases with speed and gently preserves momentum when the throttle is released.
    var drag := 0.10 if vehicle_kind == "jet" else (0.24 if vehicle_kind == "helicopter" else 0.16)
    planar_velocity = planar_velocity.move_toward(Vector3.ZERO,drag * planar_speed * delta)
    velocity.x = planar_velocity.x
    velocity.z = planar_velocity.z
    var lift := 8.5 if vehicle_kind == "helicopter" else (3.8 if vehicle_kind == "jet" else 4.8)
    var gravity := 0.8 if vehicle_kind == "helicopter" else 2.4
    var aerodynamic_lift := 0.0 if vehicle_kind == "helicopter" else speed_ratio * (3.0 if vehicle_kind == "jet" else 2.2)
    var vertical_target := vertical_input * lift + aerodynamic_lift - gravity
    if vehicle_kind == "helicopter" and absf(vertical_input) < 0.04:
        vertical_target = -0.15 if velocity.y > 0.4 else 0.0
    if is_instance_valid(cyclic_control):
        cyclic_control.rotation.x = lerpf(cyclic_control.rotation.x,clampf(-vertical_input*0.28,-0.3,0.3),5.0*delta)
        cyclic_control.rotation.z = lerpf(cyclic_control.rotation.z,clampf(-steer*0.32,-0.35,0.35),5.0*delta)
    if is_instance_valid(throttle_control):
        throttle_control.rotation.z = lerpf(throttle_control.rotation.z,clampf(throttle*0.32,-0.35,0.35),4.0*delta)
    if left_aileron != null:
        left_aileron.rotation.x = lerpf(left_aileron.rotation.x,steer*0.22,5.0*delta)
    if right_aileron != null:
        right_aileron.rotation.x = lerpf(right_aileron.rotation.x,-steer*0.22,5.0*delta)
    if elevator_surface != null:
        elevator_surface.rotation.x = lerpf(elevator_surface.rotation.x,-vertical_input*0.18,5.0*delta)
    if rudder_surface != null:
        rudder_surface.rotation.y = lerpf(rudder_surface.rotation.y,steer*0.20,5.0*delta)
    for wheel_node in landing_wheels:
        wheel_node.rotate_x(speed_ratio*delta*8.0)
    velocity.y = move_toward(velocity.y,vertical_target,4.2*delta)
    # Banking and pitch respond to controls, then settle smoothly instead of snapping.
    var target_bank := clampf(-steer * (0.38 if vehicle_kind == "helicopter" else 0.46) * maxf(speed_ratio,0.25),-0.52,0.52)
    var target_pitch := clampf(-vertical_input*0.19 + throttle*speed_ratio*0.045,-0.24,0.24)
    rotation.z = lerpf(rotation.z,target_bank, minf(delta*2.8,1.0))
    rotation.x = lerpf(rotation.x,target_pitch, minf(delta*2.2,1.0))
    move_and_slide()
    if is_instance_valid(driver):
        driver.global_position = global_transform * pilot_seat_offset
        driver.global_rotation = Vector3(0.0, global_rotation.y, 0.0)
