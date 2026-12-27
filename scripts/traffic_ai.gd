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

func _ready() -> void:
    add_to_group("traffic")
    _rng.randomize()
    _build_car()

func _build_car() -> void:
    var body := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(1.65, 0.65, 3.1)
    body.mesh = box
    body.position.y = 0.65
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(
        _rng.randf_range(0.16, 0.48),
        _rng.randf_range(0.22, 0.48),
        _rng.randf_range(0.30, 0.68)
    )
    body.material_override = mat
    add_child(body)

    var shape := BoxShape3D.new()
    shape.size = Vector3(1.7, 1.0, 3.2)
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

func _physics_process(delta: float) -> void:
    if points.size() < 2:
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

    var blocked := _is_path_blocked(direction)
    var red_signal := _is_stopped_by_red_signal(direction)
    var must_stop := blocked or red_signal
    var target_speed := 0.0 if must_stop else speed
    var rate := braking if must_stop else acceleration
    current_speed = move_toward(current_speed, target_speed, rate * delta)
    _apply_motion(delta)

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

func _is_path_blocked(direction: Vector3) -> bool:
    var origin := global_position + Vector3.UP * 0.75
    var destination := origin + direction * obstacle_check_distance
    var query := PhysicsRayQueryParameters3D.create(origin, destination)
    query.exclude = [get_rid()]
    query.collision_mask = 1
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    return not hit.is_empty()

func _apply_motion(delta: float) -> void:
    var forward := -global_transform.basis.z
    velocity.x = forward.x * current_speed
    velocity.z = forward.z * current_speed
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    move_and_slide()
