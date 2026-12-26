extends CharacterBody3D
## Simple autonomous traffic car following a looped waypoint route.
@export var speed := 7.0
var points: PackedVector3Array = []
var target_index := 0

func _ready() -> void:
    add_to_group("traffic")
    _build_car()

func _build_car() -> void:
    var body := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(1.65, 0.65, 3.1)
    body.mesh = box
    body.position.y = 0.65
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.22, 0.38, 0.62)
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
    target_index = 0

func _physics_process(delta: float) -> void:
    if points.size() < 2:
        return
    var offset := points[target_index] - global_position
    offset.y = 0
    if offset.length() < 2.0:
        target_index = (target_index + 1) % points.size()
        offset = points[target_index] - global_position
    var direction := offset.normalized()
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    rotation.y = atan2(-direction.x, -direction.z)
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    move_and_slide()
