extends CharacterBody3D
## Lightweight pedestrian wander AI with obstacle avoidance and varied appearances.

@export var walk_speed := 1.4
@export var acceleration := 3.0
@export var turn_rate := 4.0
@export var obstacle_check_distance := 2.2

var target := Vector3.ZERO
var wait_time := 0.0
var mesh_root: Node3D
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
    add_to_group("pedestrians")
    _rng.randomize()
    walk_speed = _rng.randf_range(1.1, 1.65)
    _build_visual()
    _pick_target()

func _build_visual() -> void:
    mesh_root = Node3D.new()
    add_child(mesh_root)

    var clothing := [
        Color(0.18, 0.28, 0.48), Color(0.48, 0.20, 0.17),
        Color(0.22, 0.39, 0.28), Color(0.48, 0.43, 0.31),
        Color(0.30, 0.29, 0.34), Color(0.55, 0.48, 0.38)
    ]
    var mat := StandardMaterial3D.new()
    mat.albedo_color = clothing[_rng.randi_range(0, clothing.size() - 1)]

    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.25
    capsule.height = 1.35
    body.mesh = capsule
    body.position.y = 0.9
    body.material_override = mat
    mesh_root.add_child(body)

    var head := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.17
    sphere.height = 0.34
    head.mesh = sphere
    head.position.y = 1.7
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.72, 0.53, 0.39)
    head.material_override = skin
    mesh_root.add_child(head)

    var shape := CapsuleShape3D.new()
    shape.radius = 0.28
    shape.height = 1.8
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

func _pick_target() -> void:
    target = global_position + Vector3(
        _rng.randf_range(-10.0, 10.0), 0.0, _rng.randf_range(-10.0, 10.0)
    )
    target.x = clampf(target.x, -86.0, 86.0)
    target.z = clampf(target.z, -86.0, 86.0)
    wait_time = _rng.randf_range(0.7, 2.2)

func _physics_process(delta: float) -> void:
    if wait_time > 0.0:
        wait_time = maxf(0.0, wait_time - delta)
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
    else:
        var offset := target - global_position
        offset.y = 0.0
        if offset.length() < 1.0:
            _pick_target()
        else:
            var desired := offset.normalized()
            var avoidance := _get_avoidance_direction(desired)
            if avoidance.length_squared() > 0.01:
                desired = (desired + avoidance * 1.35).normalized()

            var desired_yaw := atan2(-desired.x, -desired.z)
            mesh_root.rotation.y = rotate_toward(mesh_root.rotation.y, desired_yaw, turn_rate * delta)
            var desired_velocity := desired * walk_speed
            velocity.x = move_toward(velocity.x, desired_velocity.x, acceleration * delta)
            velocity.z = move_toward(velocity.z, desired_velocity.z, acceleration * delta)

    if not is_on_floor():
        velocity.y -= 18.0 * delta
    move_and_slide()

func _get_avoidance_direction(direction: Vector3) -> Vector3:
    var origin := global_position + Vector3.UP * 0.9
    var forward_hit := _ray_hit(origin, direction)
    if not forward_hit:
        return Vector3.ZERO

    var left := Vector3(-direction.z, 0.0, direction.x).normalized()
    var right := -left
    var left_clear := not _ray_hit(origin, (direction + left * 0.85).normalized())
    var right_clear := not _ray_hit(origin, (direction + right * 0.85).normalized())

    if left_clear and right_clear:
        return left if _rng.randf() < 0.5 else right
    if left_clear:
        return left
    if right_clear:
        return right
    return -direction

func _ray_hit(origin: Vector3, direction: Vector3) -> bool:
    var query := PhysicsRayQueryParameters3D.create(
        origin, origin + direction * obstacle_check_distance
    )
    query.exclude = [get_rid()]
    query.collision_mask = 1
    return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()
