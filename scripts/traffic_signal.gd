extends Node3D
## Two-direction traffic signal with green, yellow, and all-red clearance phases.

@export var east_green_seconds := 9.0
@export var west_green_seconds := 9.0
@export var yellow_seconds := 2.0
@export var all_red_seconds := 1.0

# 0 east green, 1 east yellow, 2 all red, 3 west green, 4 west yellow, 5 all red.
var phase := 0
var phase_time := 0.0
var east_lamps: Array[MeshInstance3D] = []
var west_lamps: Array[MeshInstance3D] = []

func _ready() -> void:
    _make_signal_heads()
    _refresh_lamps()

func _process(delta: float) -> void:
    phase_time += delta
    var duration := _phase_duration()
    if phase_time >= duration:
        phase_time -= duration
        phase = (phase + 1) % 6
        _refresh_lamps()

func _phase_duration() -> float:
    match phase:
        0:
            return east_green_seconds
        1, 4:
            return yellow_seconds
        3:
            return west_green_seconds
        _:
            return all_red_seconds

func is_green_for(direction_x: float) -> bool:
    if direction_x > 0.1:
        return phase == 0
    if direction_x < -0.1:
        return phase == 3
    return false

func _make_signal_heads() -> void:
    var pole := MeshInstance3D.new()
    var pole_mesh := CylinderMesh.new()
    pole_mesh.top_radius = 0.09
    pole_mesh.bottom_radius = 0.12
    pole_mesh.height = 3.2
    pole.mesh = pole_mesh
    pole.position.y = 1.6
    pole.material_override = _material(Color(0.20, 0.21, 0.22))
    add_child(pole)

    var east_head := _make_head(Vector3(-0.42, 3.35, -0.05))
    var west_head := _make_head(Vector3(0.42, 3.35, -0.05))
    for index in range(3):
        var y := 3.75 - float(index) * 0.40
        east_lamps.append(_make_lamp(east_head, Vector3(0.0, y - 3.35, -0.19)))
        west_lamps.append(_make_lamp(west_head, Vector3(0.0, y - 3.35, -0.19)))

func _make_head(pos: Vector3) -> Node3D:
    var head := Node3D.new()
    head.position = pos
    var casing := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(0.38, 1.25, 0.34)
    casing.mesh = box
    casing.material_override = _material(Color(0.07, 0.07, 0.075))
    head.add_child(casing)
    add_child(head)
    return head

func _make_lamp(parent: Node3D, local_pos: Vector3) -> MeshInstance3D:
    var lamp := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.115
    sphere.height = 0.23
    lamp.mesh = sphere
    lamp.position = local_pos
    parent.add_child(lamp)
    return lamp

func _refresh_lamps() -> void:
    if east_lamps.size() != 3 or west_lamps.size() != 3:
        return
    _set_direction_lamps(east_lamps, phase == 0, phase == 1)
    _set_direction_lamps(west_lamps, phase == 3, phase == 4)

func _set_direction_lamps(lamps: Array[MeshInstance3D], green: bool, yellow: bool) -> void:
    var colors := [Color(0.95, 0.08, 0.05), Color(1.0, 0.62, 0.05), Color(0.08, 0.92, 0.20)]
    for index in range(3):
        var active := (index == 0 and not green and not yellow) or (index == 1 and yellow) or (index == 2 and green)
        var color: Color = colors[index] if active else colors[index].darkened(0.82)
        lamps[index].material_override = _material(color, active)

func _material(color: Color, emissive: bool = false) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.emission_enabled = emissive
    if emissive:
        mat.emission = color
        mat.emission_energy_multiplier = 0.9
    return mat
