extends CharacterBody3D
## Original small motorboat with arcade water-surface movement and boarding points.
@export var max_speed := 22.0
var driver: CharacterBody3D
var cabin_door: Node3D
var mobile_input := Vector2.ZERO
var waterline_y := 0.0
var propeller: Node3D
var steering_console: Node3D
var driver_seat_offset := Vector3(-0.38,0.15,0.10)
var hull_roll := 0.0
var throttle_lever: Node3D
var wake_left: MeshInstance3D
var wake_right: MeshInstance3D
var wave_phase := 0.0

func _ready() -> void:
    add_to_group("drivable_vehicle")
    waterline_y = global_position.y
    _build_boat()

func boarding_kind() -> String:
    return "boat"

func boarding_offset() -> Vector3:
    return Vector3(-2.2, 0.1, 0.0)

func exit_offset() -> Vector3:
    return global_transform.basis.x * -2.7 + Vector3.UP * 0.15

func _build_boat() -> void:
    var hull := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(2.8, 0.85, 5.8)
    hull.mesh = mesh
    hull.position.y = 0.55
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.08, 0.24, 0.34)
    mat.metallic = 0.2
    hull.material_override = mat
    add_child(hull)
    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.7, 1.0, 1.7)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 1.35, 0.2)
    var cabin_mat := StandardMaterial3D.new()
    cabin_mat.albedo_color = Color(0.78, 0.8, 0.78)
    cabin.material_override = cabin_mat
    add_child(cabin)
    var windshield := MeshInstance3D.new()
    var glass := BoxMesh.new()
    glass.size = Vector3(1.5, 0.65, 0.08)
    windshield.mesh = glass
    windshield.position = Vector3(0, 1.48, -0.7)
    var glass_mat := StandardMaterial3D.new()
    glass_mat.albedo_color = Color(0.12, 0.34, 0.43)
    windshield.material_override = glass_mat
    add_child(windshield)
    # Open bow deck, safety rails, seats and rear outboard motor.
    for side in [-1.0,1.0]:
        var rail := MeshInstance3D.new()
        var rail_mesh := BoxMesh.new()
        rail_mesh.size = Vector3(0.07,0.07,4.2)
        rail.mesh = rail_mesh
        rail.position = Vector3(side*1.22,1.05,0.0)
        rail.material_override = _boat_mat(Color(0.72,0.75,0.76),0.55)
        add_child(rail)
        var seat := MeshInstance3D.new()
        var seat_mesh := BoxMesh.new()
        seat_mesh.size = Vector3(0.72,0.16,0.55)
        seat.mesh = seat_mesh
        seat.position = Vector3(side*0.52,1.02,1.35)
        seat.material_override = _boat_mat(Color(0.18,0.20,0.22))
        add_child(seat)
    var bow_deck := MeshInstance3D.new()
    var bow_mesh := BoxMesh.new()
    bow_mesh.size = Vector3(2.0,0.12,1.1)
    bow_deck.mesh = bow_mesh
    bow_deck.position = Vector3(0,0.99,-2.0)
    bow_deck.material_override = _boat_mat(Color(0.78,0.78,0.70))
    add_child(bow_deck)
    var motor := MeshInstance3D.new()
    var motor_mesh := BoxMesh.new()
    motor_mesh.size = Vector3(0.48,0.9,0.38)
    motor.mesh = motor_mesh
    motor.position = Vector3(0,0.75,2.85)
    motor.material_override = _boat_mat(Color(0.12,0.14,0.16))
    add_child(motor)
    propeller = Node3D.new()
    propeller.position = Vector3(0,0.35,3.12)
    add_child(propeller)
    for angle in [0.0, PI * 0.5]:
        var prop_blade := MeshInstance3D.new()
        var prop_mesh := BoxMesh.new()
        prop_mesh.size = Vector3(0.10,0.72,0.10)
        prop_blade.mesh = prop_mesh
        prop_blade.rotation.z = angle
        prop_blade.material_override = _boat_mat(Color(0.55,0.58,0.60),0.5)
        propeller.add_child(prop_blade)
    _build_boat_cockpit()
    _build_boat_exterior_details()
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.8, 1.2, 5.8)
    collision.shape = shape
    collision.position.y = 0.65
    add_child(collision)

func _build_boat_exterior_details() -> void:
    var trim := _boat_mat(Color(0.72,0.75,0.76),0.55)
    var glass := _boat_mat(Color(0.07,0.23,0.30),0.15)
    var accent := _boat_mat(Color(0.82,0.76,0.54),0.25)
    # Continuous accent stripe and rubber rubbing strakes along both hull sides.
    for side in [-1.0,1.0]:
        var stripe := MeshInstance3D.new()
        stripe.mesh = _box_mesh(0.035,0.20,4.75)
        stripe.position = Vector3(side*1.405,0.52,0.0)
        stripe.material_override = accent
        add_child(stripe)
        var rub_rail := MeshInstance3D.new()
        rub_rail.mesh = _box_mesh(0.10,0.12,4.95)
        rub_rail.position = Vector3(side*1.43,0.88,0.0)
        rub_rail.material_override = _boat_mat(Color(0.045,0.055,0.065))
        add_child(rub_rail)
        # Cabin side windows and slim frames.
        var side_window := MeshInstance3D.new()
        side_window.mesh = _box_mesh(0.045,0.48,1.12)
        side_window.position = Vector3(side*0.87,1.48,0.20)
        side_window.material_override = glass
        add_child(side_window)
        var window_frame := MeshInstance3D.new()
        window_frame.mesh = _box_mesh(0.07,0.055,1.22)
        window_frame.position = Vector3(side*0.90,1.75,0.20)
        window_frame.material_override = trim
        add_child(window_frame)
        for z in [-1.75,1.72]:
            var rail_post := MeshInstance3D.new()
            rail_post.mesh = _box_mesh(0.065,0.42,0.065)
            rail_post.position = Vector3(side*1.20,1.24,z)
            rail_post.material_override = trim
            add_child(rail_post)
        var fender := MeshInstance3D.new()
        var fender_mesh := SphereMesh.new()
        fender_mesh.radius = 0.16
        fender_mesh.height = 0.34
        fender.mesh = fender_mesh
        fender.position = Vector3(side*1.48,0.95,0.95)
        fender.material_override = _boat_mat(Color(0.88,0.88,0.84))
        add_child(fender)
    # Bow cleat, anchor roller, stern swim platform and ladder.
    var bow_cleat := MeshInstance3D.new()
    bow_cleat.mesh = _box_mesh(0.32,0.08,0.13)
    bow_cleat.position = Vector3(0,1.12,-2.62)
    bow_cleat.material_override = trim
    add_child(bow_cleat)
    var anchor_roller := MeshInstance3D.new()
    anchor_roller.mesh = _box_mesh(0.28,0.16,0.42)
    anchor_roller.position = Vector3(0,0.88,-2.82)
    anchor_roller.material_override = trim
    add_child(anchor_roller)
    var swim_platform := MeshInstance3D.new()
    swim_platform.mesh = _box_mesh(1.65,0.14,0.62)
    swim_platform.position = Vector3(0,0.35,3.10)
    swim_platform.material_override = _boat_mat(Color(0.22,0.25,0.27))
    add_child(swim_platform)
    for side in [-1.0,1.0]:
        var ladder_rail := MeshInstance3D.new()
        ladder_rail.mesh = _box_mesh(0.06,0.75,0.06)
        ladder_rail.position = Vector3(side*0.28,0.30,3.34)
        ladder_rail.material_override = trim
        add_child(ladder_rail)
    var roof_light := MeshInstance3D.new()
    var roof_mesh := SphereMesh.new()
    roof_mesh.radius = 0.09
    roof_mesh.height = 0.16
    roof_light.mesh = roof_mesh
    roof_light.position = Vector3(0,1.92,0.20)
    roof_light.material_override = _boat_mat(Color(0.95,0.86,0.58))
    add_child(roof_light)

func _build_boat_cockpit() -> void:
    var dark := Color(0.055,0.07,0.085)
    var seat := MeshInstance3D.new()
    seat.mesh = _box_mesh(0.68,0.18,0.62)
    seat.position = Vector3(-0.38,1.18,0.12)
    seat.material_override = _boat_mat(Color(0.10,0.12,0.14))
    add_child(seat)
    var back := MeshInstance3D.new()
    back.mesh = _box_mesh(0.68,0.68,0.16)
    back.position = Vector3(-0.38,1.52,0.34)
    back.material_override = seat.material_override
    add_child(back)
    var helm_pedestal := MeshInstance3D.new()
    helm_pedestal.mesh = _box_mesh(0.18,0.50,0.20)
    helm_pedestal.position = Vector3(-0.38,1.30,-0.50)
    helm_pedestal.material_override = _boat_mat(dark)
    add_child(helm_pedestal)
    steering_console = Node3D.new()
    steering_console.position = Vector3(-0.38,1.60,-0.57)
    add_child(steering_console)
    var wheel_ring := MeshInstance3D.new()
    var ring := TorusMesh.new()
    ring.inner_radius = 0.14
    ring.outer_radius = 0.18
    wheel_ring.mesh = ring
    wheel_ring.rotation.x = PI*0.5
    wheel_ring.material_override = _boat_mat(Color(0.035,0.04,0.045),0.4)
    steering_console.add_child(wheel_ring)
    var dash := MeshInstance3D.new()
    dash.mesh = _box_mesh(1.28,0.34,0.32)
    dash.position = Vector3(0.0,1.65,-0.92)
    dash.material_override = _boat_mat(dark)
    add_child(dash)
    var display := MeshInstance3D.new()
    display.mesh = _box_mesh(0.42,0.22,0.035)
    display.position = Vector3(0.0,1.78,-1.10)
    display.material_override = _boat_mat(Color(0.08,0.34,0.43))
    add_child(display)
    for side in [-1.0,1.0]:
        var gauge := MeshInstance3D.new()
        var gm := CylinderMesh.new()
        gm.top_radius = 0.07
        gm.bottom_radius = 0.07
        gm.height = 0.04
        gauge.mesh = gm
        gauge.position = Vector3(side*0.43,1.80,-1.12)
        gauge.rotation.x = PI*0.5
        gauge.material_override = _boat_mat(Color(0.68,0.75,0.70))
        add_child(gauge)
    throttle_lever = Node3D.new()
    throttle_lever.position = Vector3(0.55,1.35,-0.40)
    add_child(throttle_lever)
    var throttle := MeshInstance3D.new()
    throttle.mesh = _box_mesh(0.10,0.32,0.12)
    throttle.material_override = _boat_mat(Color(0.16,0.17,0.18))
    throttle_lever.add_child(throttle)
    for side in [-1.0,1.0]:
        var cleat := MeshInstance3D.new()
        cleat.mesh = _box_mesh(0.22,0.07,0.12)
        cleat.position = Vector3(side*1.12,1.08,1.85)
        cleat.material_override = _boat_mat(Color(0.58,0.60,0.62),0.75)
        add_child(cleat)
        var nav_light := MeshInstance3D.new()
        nav_light.mesh = _box_mesh(0.12,0.10,0.18)
        nav_light.position = Vector3(side*1.20,1.10,-2.55)
        nav_light.material_override = _boat_mat(Color(0.9,0.12,0.08) if side < 0.0 else Color(0.10,0.75,0.30))
        add_child(nav_light)
    var wake_material := StandardMaterial3D.new()
    wake_material.albedo_color = Color(0.72,0.84,0.88,0.34)
    wake_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    wake_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    for side in [-1.0,1.0]:
        var wake := MeshInstance3D.new()
        wake.mesh = _box_mesh(0.45,0.025,2.4)
        wake.position = Vector3(side*0.82,0.12,3.55)
        wake.material_override = wake_material
        add_child(wake)
        if side < 0.0: wake_left = wake
        else: wake_right = wake

func _box_mesh(x: float, y: float, z: float) -> BoxMesh:
    var mesh := BoxMesh.new()
    mesh.size = Vector3(x,y,z)
    return mesh

func _boat_mat(color: Color, metallic := 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metallic
    material.roughness = 0.38
    return material

func set_mobile_input(value: Vector2) -> void:
    mobile_input = value.limit_length(1.0)

func animate_door(open: bool) -> void:
    if not is_instance_valid(cabin_door):
        return
    var target_angle := deg_to_rad(72.0 if open else 0.0)
    var tween := create_tween()
    tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tween.tween_property(cabin_door,"rotation:y",target_angle,0.34)

func enter(driver_node: CharacterBody3D) -> void:
    driver = driver_node
    mobile_input = Vector2.ZERO

func exit() -> void:
    driver = null
    mobile_input = Vector2.ZERO

func _physics_process(delta: float) -> void:
    if propeller != null:
        propeller.rotate_z(delta * (32.0 if driver != null and mobile_input.length() > 0.08 else 3.0))
    if driver == null:
        velocity.x = move_toward(velocity.x, 0.0, 2.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 2.0 * delta)
        _apply_buoyancy(delta)
        move_and_slide()
        return
    var throttle := mobile_input.y
    var steer := mobile_input.x
    if not OS.has_feature("mobile"):
        throttle = Input.get_axis("vehicle_reverse", "vehicle_accelerate")
        steer = Input.get_axis("vehicle_right", "vehicle_left")
    var forward_speed := Vector2(velocity.x,velocity.z).length()
    rotate_y(-steer * 0.8 * delta * clampf(forward_speed/4.0,0.2,1.0))
    var forward := -global_transform.basis.z
    var right := global_transform.basis.x
    var planar := Vector3(velocity.x,0.0,velocity.z)
    var longitudinal := planar.dot(forward)
    var lateral := planar.dot(right)
    longitudinal = move_toward(longitudinal,throttle*max_speed,(7.0 if absf(throttle)>0.05 else 2.8)*delta)
    lateral = move_toward(lateral,0.0,4.5*delta)
    planar = forward*longitudinal + right*lateral
    velocity.x = planar.x
    velocity.z = planar.z
    velocity.y = 0.0
    rotation.z = lerpf(rotation.z,clampf(-steer*0.08,-0.1,0.1),2.5*delta)
    hull_roll = lerpf(hull_roll,clampf(-steer*lateral*0.012,-0.10,0.10),2.8*delta)
    rotation.z = hull_roll
    if is_instance_valid(steering_console):
        steering_console.rotation.z = lerpf(steering_console.rotation.z,-steer*0.42,5.0*delta)
    if is_instance_valid(throttle_lever):
        throttle_lever.rotation.z = lerpf(throttle_lever.rotation.z,-throttle*0.34,4.0*delta)
    var wake_scale := clampf(absf(longitudinal)/max_speed,0.0,1.0)
    if is_instance_valid(wake_left):
        wake_left.scale = Vector3(0.35 + wake_scale*0.8,1.0,0.35 + wake_scale*0.75)
        wake_left.visible = wake_scale > 0.08
    if is_instance_valid(wake_right):
        wake_right.scale = Vector3(0.35 + wake_scale*0.8,1.0,0.35 + wake_scale*0.75)
        wake_right.visible = wake_scale > 0.08
    wave_phase += delta * (1.5 + wake_scale*1.8)
    var target_pitch := clampf(-longitudinal/max_speed*0.10,-0.12,0.08) + sin(wave_phase)*0.012
    var target_roll := clampf(-steer*0.045 - lateral*0.006,-0.12,0.12)
    rotation.x = lerpf(rotation.x,target_pitch,minf(delta*2.4,1.0))
    hull_roll = lerpf(hull_roll,target_roll,minf(delta*2.8,1.0))
    rotation.z = hull_roll
    _apply_buoyancy(delta)
    move_and_slide()
    if is_instance_valid(driver):
        driver.global_position = global_transform * driver_seat_offset
        driver.global_rotation = Vector3(0.0,global_rotation.y,0.0)

func _apply_buoyancy(delta: float) -> void:
    var time := Time.get_ticks_msec() * 0.001
    var wave_a := sin(time*1.45 + global_position.x*0.075 + global_position.z*0.035)
    var wave_b := sin(time*0.92 - global_position.x*0.045 + global_position.z*0.065)
    var wave := (wave_a*0.032 + wave_b*0.018)
    var target_y := waterline_y + wave
    global_position.y = move_toward(global_position.y,target_y,(0.72 + absf(velocity.z)*0.025)*delta)
