extends CharacterBody3D
## Lightweight autonomous traffic car with smooth steering, waypoint stops,
## and forward obstacle awareness for the mobile city prototype.

@export var speed := 7.0
@export var acceleration := 3.2
@export var braking := 8.0
@export var turn_rate := 3.0
@export var waypoint_radius := 2.8
@export var obstacle_check_distance := 6.0

var points: PackedVector3Array = []
var target_index := 0
var current_speed := 0.0
var stop_timer := 0.0
var signal_controller: Node = null
var _rng := RandomNumberGenerator.new()
var body_mesh: MeshInstance3D
var front_wheels: Array[MeshInstance3D] = []
var rear_wheels: Array[MeshInstance3D] = []
var model_length := 3.1
var brake_lamps: Array[StandardMaterial3D] = []
var steering_angle := 0.0
var vehicle_style_override := ""
var bus_stop_positions: Array[Vector3] = []
var bus_stop_index := 0
var bus_dwell_timer := 0.0
var passenger_count := 0
var bus_door_panels: Array[MeshInstance3D] = []
var bus_door_open := false

func _ready() -> void:
    add_to_group("traffic")
    _rng.randomize()
    speed *= _rng.randf_range(0.82, 1.12)
    acceleration *= _rng.randf_range(0.9, 1.1)
    _build_car()

func _build_car() -> void:
    var styles := ["sedan","compact","suv","van","pickup","sports","wagon","taxi","bus"]
    var style := vehicle_style_override if vehicle_style_override != "" else styles[_rng.randi_range(0,styles.size()-1)]
    var width := 1.65
    model_length = 3.1
    var body_height := 0.65
    match style:
        "bus":
            width = 2.35
            model_length = 8.2
            body_height = 1.30
        "compact":
            width = 1.48
            model_length = 2.65
            body_height = 0.58
        "suv":
            width = 1.82
            model_length = 3.45
            body_height = 0.82
        "van":
            width = 1.86
            model_length = 3.8
            body_height = 0.86
        "pickup":
            width = 1.78
            model_length = 3.55
        "sports":
            model_length = 3.45
            body_height = 0.55
        "wagon":
            model_length = 3.55
        "taxi":
            body_height = 0.68
    body_mesh = MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(width, body_height, model_length)
    body_mesh.mesh = box
    body_mesh.position.y = 0.65
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(
        _rng.randf_range(0.16, 0.48),
        _rng.randf_range(0.22, 0.48),
        _rng.randf_range(0.30, 0.68)
    )
    body_mesh.material_override = mat
    add_child(body_mesh)
    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(width * 0.82, 1.16 if style == "bus" else (0.56 if style in ["compact","sports"] else 0.76), model_length * (0.80 if style == "bus" else 0.48))
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0,1.62,-0.12 if style != "bus" else 0.0)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.12,0.22,0.28)
    cabin.material_override = glass
    add_child(cabin)

    if style == "bus":
        passenger_count = _rng.randi_range(4, 18)
        for side in [-1.0, 1.0]:
            var door := MeshInstance3D.new()
            var door_mesh := BoxMesh.new()
            door_mesh.size = Vector3(0.06, 1.45, 0.88)
            door.mesh = door_mesh
            door.position = Vector3(side * width * 0.515, 1.05, -2.95)
            var door_mat := StandardMaterial3D.new()
            door_mat.albedo_color = Color(0.08, 0.17, 0.20, 0.65)
            door_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
            door.material_override = door_mat
            add_child(door)
            bus_door_panels.append(door)
        for side in [-1.0, 1.0]:
            for window_index in range(5):
                var passenger_glass := MeshInstance3D.new()
                var glass_mesh := BoxMesh.new()
                glass_mesh.size = Vector3(0.05, 0.70, 0.92)
                passenger_glass.mesh = glass_mesh
                passenger_glass.position = Vector3(side * width * 0.51, 1.82, -2.55 + float(window_index) * 1.2)
                var glass_mat := StandardMaterial3D.new()
                glass_mat.albedo_color = Color(0.12, 0.25, 0.31)
                passenger_glass.material_override = glass_mat
                add_child(passenger_glass)
        var bus_roof := MeshInstance3D.new()
        var bus_roof_mesh := BoxMesh.new()
        bus_roof_mesh.size = Vector3(width * 0.94, 0.14, model_length * 0.90)
        bus_roof.mesh = bus_roof_mesh
        bus_roof.position = Vector3(0, 2.30, 0)
        bus_roof.material_override = mat
        add_child(bus_roof)
    if style == "pickup":
        var bed := MeshInstance3D.new()
        var bed_mesh := BoxMesh.new()
        bed_mesh.size = Vector3(width * 0.78,0.28,0.82)
        bed.mesh = bed_mesh
        bed.position = Vector3(0,0.98,model_length * 0.32)
        bed.material_override = mat
        add_child(bed)
    for side in [-1.0,1.0]:
        var tail_lamp := MeshInstance3D.new()
        var tail_mesh := BoxMesh.new()
        tail_mesh.size = Vector3(0.22, 0.12, 0.055)
        tail_lamp.mesh = tail_mesh
        tail_lamp.position = Vector3(side * width * 0.36, 0.67, model_length * 0.505)
        var tail_mat := StandardMaterial3D.new()
        tail_mat.albedo_color = Color(0.42, 0.025, 0.018)
        tail_mat.emission_enabled = true
        tail_mat.emission = Color(0.16, 0.008, 0.004)
        tail_lamp.material_override = tail_mat
        add_child(tail_lamp)
        brake_lamps.append(tail_mat)
        for z in [-model_length * 0.32,model_length * 0.32]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.30 if style in ["suv","pickup"] else 0.25
            wheel_mesh.bottom_radius = wheel_mesh.top_radius
            wheel_mesh.height = 0.16
            wheel.mesh = wheel_mesh
            wheel.position = Vector3(side * width * 0.51,0.34,z)
            wheel.rotation.z = PI * 0.5
            var wheel_mat := StandardMaterial3D.new()
            wheel_mat.albedo_color = Color(0.035,0.035,0.04)
            wheel.material_override = wheel_mat
            add_child(wheel)
            if z < 0.0:
                front_wheels.append(wheel)
            else:
                rear_wheels.append(wheel)

    var shape := BoxShape3D.new()
    shape.size = Vector3(width, 1.0, model_length + 0.1)
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.6
    add_child(collision)

func set_route(route: PackedVector3Array) -> void:
    points = route
    if points.size() < 2:
        target_index = 0
        return

    # Start by heading toward the next waypoint, not driving backward
    # to the first point when a car is spawned halfway along a route.
    var nearest_index := 0
    var nearest_distance := INF
    for i in range(points.size()):
        var distance := global_position.distance_squared_to(points[i])
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_index = i
    target_index = (nearest_index + 1) % points.size()

func set_bus_stops(stops: Array[Vector3]) -> void:
    bus_stop_positions = stops
    bus_stop_index = 0

func _physics_process(delta: float) -> void:
    if points.size() < 2:
        return

    if bus_dwell_timer > 0.0:
        bus_dwell_timer = maxf(0.0, bus_dwell_timer - delta)
        current_speed = move_toward(current_speed, 0.0, braking * delta)
        _apply_motion(delta)
        if bus_dwell_timer <= 0.0:
            passenger_count = clampi(passenger_count + _rng.randi_range(-5, 7), 0, 32)
            _set_bus_doors(false)
        return

    if not bus_stop_positions.is_empty() and vehicle_style_override == "bus":
        var stop_position: Vector3 = bus_stop_positions[bus_stop_index % bus_stop_positions.size()]
        if global_position.distance_to(stop_position) < 4.2 and current_speed < 2.0:
            current_speed = move_toward(current_speed, 0.0, braking * delta)
            if current_speed < 0.35:
                bus_dwell_timer = 3.2
                bus_stop_index = (bus_stop_index + 1) % bus_stop_positions.size()
                _set_bus_doors(true)
                return

    if stop_timer > 0.0:
        stop_timer = maxf(0.0, stop_timer - delta)
        current_speed = move_toward(current_speed, 0.0, braking * delta)
        _apply_motion(delta)
        return

    var offset := points[target_index] - global_position
    offset.y = 0.0
    var distance := offset.length()

    if distance <= waypoint_radius:
        # A short randomized pause at corners makes traffic less robotic.
        stop_timer = _rng.randf_range(0.15, 0.65)
        target_index = (target_index + 1) % points.size()
        current_speed = move_toward(current_speed, 0.0, braking * delta)
        _apply_motion(delta)
        return

    var direction := offset.normalized()
    var desired_yaw := atan2(-direction.x, -direction.z)
    rotation.y = rotate_toward(rotation.y, desired_yaw, turn_rate * delta)

    var obstacle_distance := _get_obstacle_distance(direction)
    var obstacle_speed := speed
    if obstacle_distance < obstacle_check_distance:
        obstacle_speed = clampf((obstacle_distance - 2.7) * 1.55, 0.0, speed)
    var red_signal := _is_stopped_by_red_signal(direction)
    var target_speed := 0.0 if red_signal else obstacle_speed
    var is_braking := target_speed < current_speed - 0.05
    var rate := braking if is_braking else acceleration
    current_speed = move_toward(current_speed, target_speed, rate * delta)
    var steering_error := wrapf(atan2(-direction.x, -direction.z) - rotation.y, -PI, PI)
    steering_angle = move_toward(steering_angle, clampf(steering_error, -0.55, 0.55), 2.8 * delta)
    for wheel in front_wheels:
        wheel.rotation.y = steering_angle
    _update_brake_lamps(is_braking)
    _apply_motion(delta)

func _set_bus_doors(open: bool) -> void:
    bus_door_open = open
    for panel_index in range(bus_door_panels.size()):
        var panel := bus_door_panels[panel_index]
        if is_instance_valid(panel):
            var side_sign := -1.0 if panel_index == 0 else 1.0
            var target_x := side_sign * 1.15 if open else side_sign * 1.29
            var tween := create_tween()
            tween.tween_property(panel, "position:x", target_x, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _is_stopped_by_red_signal(direction: Vector3) -> bool:
    if not is_instance_valid(signal_controller):
        return false
    # The central crossing is at x=0. Stop on the approach lane, before
    # entering the junction, and resume only when this travel direction is green.
    if absf(direction.x) < 0.65:
        return false
    # Keep a generous braking zone so cars can stop smoothly before the
    # crossing instead of entering it while their speed is falling.
    var approaching_east := direction.x > 0.0 and global_position.x >= -14.0 and global_position.x < -7.0
    var approaching_west := direction.x < 0.0 and global_position.x <= 14.0 and global_position.x > 7.0
    if not approaching_east and not approaching_west:
        return false
    return not signal_controller.is_green_for(direction.x)

func _get_obstacle_distance(direction: Vector3) -> float:
    var origin := global_position + Vector3.UP * 0.75
    var destination := origin + direction * obstacle_check_distance
    var query := PhysicsRayQueryParameters3D.create(origin, destination)
    query.exclude = [get_rid()]
    query.collision_mask = 1
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty():
        return obstacle_check_distance + 1.0
    return origin.distance_to(hit.position)

func _update_brake_lamps(braking_now: bool) -> void:
    var glow := Color(0.95, 0.025, 0.012) if braking_now else Color(0.16, 0.008, 0.004)
    for lamp_material in brake_lamps:
        lamp_material.emission = glow
        lamp_material.albedo_color = Color(0.85, 0.035, 0.02) if braking_now else Color(0.42, 0.025, 0.018)

func _apply_motion(delta: float) -> void:
    var forward := -global_transform.basis.z
    velocity.x = forward.x * current_speed
    velocity.z = forward.z * current_speed
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    move_and_slide()
    for wheel in front_wheels + rear_wheels:
        wheel.rotate_x(-current_speed * delta / 0.30)
