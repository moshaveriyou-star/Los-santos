extends CharacterBody3D
## Lightweight pedestrian wander AI with obstacle avoidance and varied appearances.

@export var walk_speed := 1.4
@export var acceleration := 3.0
@export var turn_rate := 4.0
@export var obstacle_check_distance := 2.2

var target := Vector3.ZERO
var walk_axis := Vector3.RIGHT
var wait_time := 0.0
var mesh_root: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var body_mesh: MeshInstance3D
var head_mesh: MeshInstance3D
var idle_look_yaw := 0.0
var idle_sway_phase := 0.0
var anim_time := 0.0
var _rng := RandomNumberGenerator.new()
var crossing_signal: Node
var crossing_target := Vector3.ZERO
var crossing_mode := false
var crossing_started := false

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

    body_mesh = MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.25
    capsule.height = 1.35
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.9
    body_mesh.material_override = mat
    mesh_root.add_child(body_mesh)

    var head := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.17
    sphere.height = 0.34
    head.mesh = sphere
    head.position.y = 1.7
    head_mesh = head
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.72, 0.53, 0.39)
    head.material_override = skin
    mesh_root.add_child(head)

    var limb_material := StandardMaterial3D.new()
    limb_material.albedo_color = skin.albedo_color
    for side in [-1.0, 1.0]:
        var arm_pivot := Node3D.new()
        arm_pivot.position = Vector3(side * 0.31,1.35,0)
        mesh_root.add_child(arm_pivot)
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radius = 0.075
        arm_mesh.height = 0.62
        var arm := MeshInstance3D.new()
        arm.mesh = arm_mesh
        arm.position.y = -0.30
        arm.material_override = limb_material
        arm_pivot.add_child(arm)
        var leg_pivot := Node3D.new()
        leg_pivot.position = Vector3(side * 0.12,0.55,0)
        mesh_root.add_child(leg_pivot)
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radius = 0.10
        leg_mesh.height = 0.72
        var leg := MeshInstance3D.new()
        leg.mesh = leg_mesh
        leg.position.y = -0.30
        leg.material_override = mat
        leg_pivot.add_child(leg)
        if side < 0.0:
            left_arm = arm_pivot
            left_leg = leg_pivot
        else:
            right_arm = arm_pivot
            right_leg = leg_pivot

    var shape := CapsuleShape3D.new()
    shape.radius = 0.28
    shape.height = 1.8
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

func _pick_target() -> void:
    var direction := walk_axis.normalized()
    if _rng.randf() < 0.5:
        direction = -direction
    target = global_position + direction * _rng.randf_range(5.0, 13.0)
    target.x = clampf(target.x, -116.0, 116.0)
    target.z = clampf(target.z, -116.0, 116.0)
    # Occasional pauses make sidewalks feel inhabited rather than like moving conveyor belts.
    var idle_pause := _rng.randf() < 0.20
    wait_time = _rng.randf_range(1.8, 4.2) if idle_pause else _rng.randf_range(0.7, 2.2)
    idle_look_yaw = _rng.randf_range(-0.75, 0.75) if idle_pause else 0.0
    idle_sway_phase = _rng.randf_range(0.0, TAU)

func _physics_process(delta: float) -> void:
    if crossing_mode:
        var can_cross: bool = is_instance_valid(crossing_signal) and crossing_signal.has_method("is_pedestrian_walk_allowed") and crossing_signal.is_pedestrian_walk_allowed()
        if not crossing_started and can_cross:
            crossing_started = true
        if crossing_started:
            var crossing_offset := crossing_target - global_position
            crossing_offset.y = 0.0
            if crossing_offset.length() < 0.45:
                crossing_mode = false
                velocity.x = 0.0
                velocity.z = 0.0
            else:
                var crossing_direction := crossing_offset.normalized()
                mesh_root.rotation.y = rotate_toward(mesh_root.rotation.y, atan2(-crossing_direction.x, -crossing_direction.z), turn_rate * delta)
                velocity.x = crossing_direction.x * walk_speed
                velocity.z = crossing_direction.z * walk_speed
        else:
            velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
            velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
    elif wait_time > 0.0:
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
            var crowd_avoidance := _get_crowd_avoidance()
            var vehicle_avoidance := _get_vehicle_avoidance(desired)
            var combined_avoidance := avoidance * 1.35 + crowd_avoidance * 1.8 + vehicle_avoidance * 2.4
            if combined_avoidance.length_squared() > 0.01:
                desired = (desired + combined_avoidance).normalized()

            var desired_yaw := atan2(-desired.x, -desired.z)
            mesh_root.rotation.y = rotate_toward(mesh_root.rotation.y, desired_yaw, turn_rate * delta)
            var desired_velocity := desired * walk_speed
            velocity.x = move_toward(velocity.x, desired_velocity.x, acceleration * delta)
            velocity.z = move_toward(velocity.z, desired_velocity.z, acceleration * delta)

    if not is_on_floor():
        velocity.y -= 18.0 * delta
    move_and_slide()
    var horizontal_speed := Vector2(velocity.x,velocity.z).length()
    anim_time += delta * (5.0 if horizontal_speed > 0.25 else 1.6)
    var stride := sin(anim_time) * clampf(horizontal_speed / maxf(walk_speed,0.1),0.0,1.0) * 0.48
    left_arm.rotation.x = stride
    right_arm.rotation.x = -stride
    left_leg.rotation.x = -stride * 0.82
    right_leg.rotation.x = stride * 0.82
    body_mesh.position.y = 0.9 + absf(sin(anim_time * 2.0)) * 0.035 * clampf(horizontal_speed,0.0,1.0)
    var idle_amount := 1.0 if wait_time > 0.0 and horizontal_speed < 0.18 else 0.0
    head_mesh.rotation.y = sin(anim_time * 0.35) * 0.08 + idle_look_yaw * idle_amount
    head_mesh.rotation.x = sin(anim_time * 0.22 + idle_sway_phase) * 0.025 * idle_amount
    mesh_root.rotation.z = sin(anim_time * 0.7 + idle_sway_phase) * 0.012 * idle_amount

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

func _get_crowd_avoidance() -> Vector3:
    var push := Vector3.ZERO
    var nearby := 0
    for other in get_tree().get_nodes_in_group("pedestrians"):
        if other == self or not is_instance_valid(other):
            continue
        var offset: Vector3 = global_position - other.global_position
        offset.y = 0.0
        var distance := offset.length()
        if distance > 1.65 or distance < 0.001:
            continue
        push += offset.normalized() * (1.65 - distance) / 1.65
        nearby += 1
        if nearby >= 8:
            break
    return push.normalized() if push.length_squared() > 0.01 else Vector3.ZERO

func _get_vehicle_avoidance(direction: Vector3) -> Vector3:
    var push := Vector3.ZERO
    for vehicle in get_tree().get_nodes_in_group("traffic"):
        if not is_instance_valid(vehicle):
            continue
        var offset: Vector3 = global_position - vehicle.global_position
        offset.y = 0.0
        var distance := offset.length()
        if distance > 4.5 or distance < 0.01:
            continue
        var toward_vehicle := -offset.normalized()
        # React mainly to cars approaching the pedestrian's current path.
        if direction.dot(toward_vehicle) < 0.15:
            continue
        var strength := (4.5 - distance) / 4.5
        push += offset.normalized() * strength
    return push.normalized() if push.length_squared() > 0.01 else Vector3.ZERO

func _ray_hit(origin: Vector3, direction: Vector3) -> bool:
    var query := PhysicsRayQueryParameters3D.create(
        origin, origin + direction * obstacle_check_distance
    )
    query.exclude = [get_rid()]
    query.collision_mask = 1
    return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()
