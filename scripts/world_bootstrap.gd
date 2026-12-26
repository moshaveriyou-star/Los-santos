extends Node3D
## Temporary greybox city made from original procedural placeholder geometry.

func _ready() -> void:
    _make_environment()
    _make_city()
    var player := preload("res://scenes/player.tscn").instantiate()
    player.position = Vector3(0, 1.2, 8)
    add_child(player)

func _make_environment() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.72, 0.78, 0.88)
    e.ambient_light_energy = 0.7
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -30, 0)
    sun.shadow_enabled = true
    add_child(sun)

func _make_city() -> void:
    _box(Vector3(0, -0.15, 0), Vector3(180, 0.3, 180), Color(0.16, 0.17, 0.18))
    for i in range(-4, 5):
        _box(Vector3(i * 18.0, 0.02, 0), Vector3(5, 0.04, 180), Color(0.25, 0.25, 0.25))
        _box(Vector3(0, 0.025, i * 18.0), Vector3(180, 0.04, 5), Color(0.25, 0.25, 0.25))
    for x in range(-4, 5):
        for z in range(-4, 5):
            if abs(x) < 2 and abs(z) < 2:
                continue
            var h := 8.0 + float(abs(x * 7 + z * 3) % 5) * 3.0
            _box(Vector3(x * 18.0 + 8.0, h / 2.0, z * 18.0 + 8.0),
                Vector3(9, h, 9), Color(0.38, 0.40, 0.43))

func _box(pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mesh.material_override = mat
    body.add_child(mesh)
    var shape := CollisionShape3D.new()
    var box_shape := BoxShape3D.new()
    box_shape.size = size
    shape.shape = box_shape
    body.add_child(shape)
    add_child(body)
