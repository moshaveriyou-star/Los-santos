extends CharacterBody3D
## Original small motorboat with arcade water-surface movement and boarding points.
@export var max_speed := 22.0
var driver: CharacterBody3D
var mobile_input := Vector2.ZERO

func _ready() -> void:
    add_to_group("drivable_vehicle")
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
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.8, 1.2, 5.8)
    collision.shape = shape
    collision.position.y = 0.65
    add_child(collision)

func set_mobile_input(value: Vector2) -> void:
    mobile_input = value.limit_length(1.0)

func animate_door(_open: bool) -> void:
    pass

func enter(driver_node: CharacterBody3D) -> void:
    driver = driver_node
    mobile_input = Vector2.ZERO

func exit() -> void:
    driver = null
    mobile_input = Vector2.ZERO

func _physics_process(delta: float) -> void:
    if driver == null:
        velocity.x = move_toward(velocity.x, 0.0, 2.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 2.0 * delta)
        move_and_slide()
        return
    var throttle := mobile_input.y
    var steer := mobile_input.x
    if not OS.has_feature("mobile"):
        throttle = Input.get_axis("vehicle_reverse", "vehicle_accelerate")
        steer = Input.get_axis("vehicle_right", "vehicle_left")
    rotate_y(-steer * 0.8 * delta)
    var forward := -global_transform.basis.z
    var target := forward * throttle * max_speed
    velocity.x = move_toward(velocity.x, target.x, 8.0 * delta)
    velocity.z = move_toward(velocity.z, target.z, 8.0 * delta)
    velocity.y = sin(Time.get_ticks_msec() * 0.0018) * 0.035
    move_and_slide()
    if is_instance_valid(driver):
        driver.global_position = global_position + Vector3.UP * 0.9
        driver.global_rotation.y = global_rotation.y
