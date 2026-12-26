extends CharacterBody3D
## Lightweight pedestrian wander AI for the offline city.
@export var walk_speed := 1.4
var target := Vector3.ZERO
var wait_time := 0.0
var mesh_root: Node3D

func _ready() -> void:
    add_to_group("pedestrians")
    _build_visual()
    _pick_target()

func _build_visual() -> void:
    mesh_root = Node3D.new()
    add_child(mesh_root)
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.25
    capsule.height = 1.35
    body.mesh = capsule
    body.position.y = 0.9
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.55, 0.36, 0.23)
    body.material_override = mat
    mesh_root.add_child(body)
    var head := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.17
    sphere.height = 0.34
    head.mesh = sphere
    head.position.y = 1.7
    head.material_override = mat
    mesh_root.add_child(head)
    var shape := CapsuleShape3D.new()
    shape.radius = 0.28
    shape.height = 1.8
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

func _pick_target() -> void:
    target = global_position + Vector3(randf_range(-12, 12), 0, randf_range(-12, 12))
    wait_time = randf_range(1.0, 3.0)

func _physics_process(delta: float) -> void:
    if wait_time > 0.0:
        wait_time -= delta
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * delta)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * delta)
    else:
        var offset := target - global_position
        offset.y = 0
        if offset.length() < 1.0:
            _pick_target()
        else:
            var dir := offset.normalized()
            velocity.x = dir.x * walk_speed
            velocity.z = dir.z * walk_speed
            mesh_root.rotation.y = atan2(-dir.x, -dir.z)
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    move_and_slide()
