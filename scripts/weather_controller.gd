extends Node3D
## Lightweight local rain system with changing weather and wet-road handling.

@export var player: Node3D
@export var environment: Environment
var raining := false
var rain_strength := 0.0
var weather_timer := 0.0
var rain_particles: CPUParticles3D
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
    add_to_group("weather_controller")
    _rng.randomize()
    _build_rain()
    weather_timer = _rng.randf_range(70.0, 115.0)

func _build_rain() -> void:
    rain_particles = CPUParticles3D.new()
    rain_particles.name = "Rainfall"
    rain_particles.amount = 420
    rain_particles.lifetime = 0.72
    rain_particles.explosiveness = 0.0
    rain_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
    rain_particles.emission_box_extents = Vector3(23.0, 7.0, 23.0)
    rain_particles.direction = Vector3(0.0, -1.0, 0.0)
    rain_particles.spread = 5.0
    rain_particles.gravity = Vector3(0.0, -31.0, 0.0)
    rain_particles.initial_velocity_min = 22.0
    rain_particles.initial_velocity_max = 29.0
    rain_particles.scale_amount_min = 0.8
    rain_particles.scale_amount_max = 1.2
    var drop := BoxMesh.new()
    drop.size = Vector3(0.018, 0.42, 0.018)
    var drop_material := StandardMaterial3D.new()
    drop_material.albedo_color = Color(0.55, 0.72, 0.86, 0.52)
    drop_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    drop_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    drop.material = drop_material
    rain_particles.mesh = drop
    rain_particles.position.y = 7.0
    rain_particles.emitting = false
    add_child(rain_particles)

func _process(delta: float) -> void:
    if is_instance_valid(player):
        global_position = player.global_position
    rain_strength = move_toward(rain_strength, 1.0 if raining else 0.0, delta * 0.12)
    weather_timer -= delta
    if weather_timer <= 0.0:
        _set_rain(not raining)
        weather_timer = _rng.randf_range(65.0, 125.0) if raining else _rng.randf_range(95.0, 175.0)

func _set_rain(active: bool) -> void:
    raining = active
    rain_particles.emitting = active
    if environment != null:
        environment.fog_enabled = active
        environment.fog_density = 0.0065 if active else 0.0
        environment.fog_light_color = Color(0.42, 0.49, 0.58)
