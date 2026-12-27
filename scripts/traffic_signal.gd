extends Node3D
## Simple alternating traffic signal for the district's central crossing.

@export var east_green_seconds := 9.0
@export var west_green_seconds := 9.0
@export var all_red_seconds := 1.2

var phase := 0 # 0 eastbound, 1 all-red, 2 westbound, 3 all-red
var phase_time := 0.0
var east_lamp: MeshInstance3D
var west_lamp: MeshInstance3D

func _ready() -> void:
    _make_signal_head()
    _refresh_lamps()

func _process(delta: float) -> void:
    phase_time += delta
    var duration := east_green_seconds if phase == 0 else west_green_seconds if phase == 2 else all_red_seconds
    if phase_time >= duration:
        phase_time = 0.0
        phase = (phase + 1) % 4
        _refresh_lamps()

func is_green_for(direction_x: float) -> bool:
    if direction_x > 0.1:
        return phase == 0
    if direction_x < -0.1:
        return phase == 2
    return false

func _make_signal_head() -> void:
    var pole := MeshInstance3D.new()
    var pole_mesh := CylinderMesh.new()
    pole_mesh.top_radius = 0.09
    pole_mesh.bottom_radius = 0.12
    pole_mesh.height = 3.2
    pole.mesh = pole_mesh
    pole.position.y = 1.6
    pole.material_override = _material(Color(0.20, 0.21, 0.22))
    add_child(pole)

    var head := MeshInstance3D.new()
    var head_mesh := BoxMesh.new()
    head_mesh.size = Vector3(0.42, 1.0, 0.34)
    head.mesh = head_mesh
    head.position = Vector3(0.0, 3.35, 0.0)
    head.material_override = _material(Color(0.08, 0.08, 0.08))
    add_child(head)

    east_lamp = _make_lamp(Vector3(-0.12, 3.58, -0.19))
    west_lamp = _make_lamp(Vector3(0.12, 3.12, -0.19))

func _make_lamp(pos: Vector3) -> MeshInstance3D:
    var lamp := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.13
    sphere.height = 0.26
    lamp.mesh = sphere
    lamp.position = pos
    add_child(lamp)
    return lamp

func _refresh_lamps() -> void:
    if not is_instance_valid(east_lamp) or not is_instance_valid(west_lamp):
        return
    east_lamp.material_override = _material(Color(0.12, 0.95, 0.22) if phase == 0 else Color(0.85, 0.08, 0.06))
    west_lamp.material_override = _material(Color(0.12, 0.95, 0.22) if phase == 2 else Color(0.85, 0.08, 0.06))

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.emission_enabled = true
    mat.emission = color
    mat.emission_energy_multiplier = 0.7
    return mat
