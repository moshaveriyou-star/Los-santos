extends CharacterBody3D
## Fictional police pursuit unit; intentionally simplified game AI.
@export var patrol_speed := 4.5
@export var chase_speed := 7.0
var target: Node3D
var wanted: Node
var visible_body: MeshInstance3D

func _ready() -> void:
    add_to_group("police_units")
    var mesh := BoxMesh.new()
    mesh.size = Vector3(1.7, 0.8, 3.0)
    visible_body = MeshInstance3D.new()
    visible_body.mesh = mesh
    visible_body.position.y = 0.65
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.08, 0.14, 0.28)
    visible_body.material_override = mat
    add_child(visible_body)
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.8, 1.0, 3.1)
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.6
    add_child(collision)

func _physics_process(delta: float) -> void:
    if not is_instance_valid(target) or not is_instance_valid(wanted):
        return
    var level := int(wanted.wanted_level)
    if level <= 0:
        velocity.x = move_toward(velocity.x, 0.0, 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 5.0 * delta)
        move_and_slide()
        return
    var offset := target.global_position - global_position
    offset.y = 0
    if offset.length() > 2.8:
        var direction := offset.normalized()
        velocity.x = direction.x * chase_speed
        velocity.z = direction.z * chase_speed
        rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = 0
        velocity.z = 0
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    move_and_slide()
