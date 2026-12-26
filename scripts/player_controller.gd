extends CharacterBody3D
## Original playable protagonist for the offline city sandbox.
## Visual placeholder is assembled from primitive meshes; replace with a commissioned/licensed rigged model later.

@export var walk_speed := 5.0
@export var run_speed := 8.0
@export var jump_velocity := 4.5
@export var mouse_sensitivity := 0.0025

var first_person := false
var camera_pivot: Node3D
var camera: Camera3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
    _build_character()
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.82
    return mat

func _part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color) -> void:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.position = pos
    instance.material_override = _material(color)
    parent.add_child(instance)

func _capsule(radius: float, height: float) -> CapsuleMesh:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    return mesh

func _build_character() -> void:
    # Distinct original character silhouette and streetwear palette.
    var torso := _capsule(0.30, 0.82)
    _part(self, torso, Vector3(0, 1.12, 0), Color(0.12, 0.28, 0.34))
    var head := SphereMesh.new()
    head.radius = 0.19
    head.height = 0.38
    _part(self, head, Vector3(0, 1.78, 0), Color(0.48, 0.31, 0.22))
    var hair := SphereMesh.new()
    hair.radius = 0.195
    hair.height = 0.20
    _part(self, hair, Vector3(0, 1.91, 0), Color(0.075, 0.06, 0.05))
    var pants := _capsule(0.29, 0.72)
    _part(self, pants, Vector3(0, 0.48, 0), Color(0.12, 0.14, 0.18))
    var shoe := BoxMesh.new()
    shoe.size = Vector3(0.22, 0.12, 0.36)
    _part(self, shoe, Vector3(-0.15, 0.08, -0.035), Color(0.08, 0.08, 0.09))
    _part(self, shoe, Vector3(0.15, 0.08, -0.035), Color(0.08, 0.08, 0.09))
    var arm := _capsule(0.105, 0.62)
    _part(self, arm, Vector3(-0.39, 1.12, 0), Color(0.48, 0.31, 0.22))
    _part(self, arm, Vector3(0.39, 1.12, 0), Color(0.48, 0.31, 0.22))

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.34
    shape.height = 1.85
    collision.shape = shape
    collision.position.y = 0.93
    add_child(collision)

    camera_pivot = Node3D.new()
    camera_pivot.position.y = 1.58
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 0.25, 4.3)
    camera.current = true
    camera_pivot.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
        camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -1.2, 1.2)
    if event.is_action_pressed("toggle_camera"):
        toggle_camera()
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func toggle_camera() -> void:
    first_person = not first_person
    camera.position = Vector3(0, 0.05, 0) if first_person else Vector3(0, 0.25, 4.3)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    var current_speed := run_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
    if direction:
        velocity.x = direction.x * current_speed
        velocity.z = direction.z * current_speed
    else:
        velocity.x = move_toward(velocity.x, 0, walk_speed * 5 * delta)
        velocity.z = move_toward(velocity.z, 0, walk_speed * 5 * delta)
    move_and_slide()
