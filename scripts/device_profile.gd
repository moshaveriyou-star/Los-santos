extends Node
## Conservative runtime quality selection for a broad range of Android devices.
## The profile scales ambient simulation before the city spawns.

var tier := "medium"
var pedestrian_count := 36
var traffic_per_route := 2
var police_count := 4
var pedestrian_distance := 48.0
var traffic_distance := 78.0
var police_distance := 105.0
var shadows_enabled := false
var target_fps := 30

func _ready() -> void:
    _detect_profile()

func _detect_profile() -> void:
    # Android devices use a deliberately conservative baseline. The mobile GPU
    # cannot sustain desktop crowd, traffic and shadow budgets.
    if OS.has_feature("mobile"):
        _apply_mobile()
        return
    var cores := maxi(1, OS.get_processor_count())
    var screen := DisplayServer.screen_get_size()
    var pixels := maxi(1, screen.x * screen.y)

    # CPU count and display load are portable signals available on common
    # Godot Android builds; avoid relying on vendor-specific model strings.
    if cores <= 4 or pixels >= 3000000 and cores <= 6:
        _apply_low()
    elif cores >= 8 and pixels <= 3000000:
        _apply_high()
    else:
        _apply_medium()

func _apply_mobile() -> void:
    tier = "mobile"
    pedestrian_count = 8
    traffic_per_route = 1
    police_count = 1
    pedestrian_distance = 28.0
    traffic_distance = 42.0
    police_distance = 55.0
    shadows_enabled = false
    target_fps = 30

func _apply_low() -> void:
    tier = "low"
    pedestrian_count = 12
    traffic_per_route = 1
    police_count = 1
    pedestrian_distance = 32.0
    traffic_distance = 48.0
    police_distance = 65.0
    shadows_enabled = false
    target_fps = 30

func _apply_medium() -> void:
    tier = "medium"
    pedestrian_count = 36
    traffic_per_route = 2
    police_count = 4
    pedestrian_distance = 48.0
    traffic_distance = 78.0
    police_distance = 105.0
    shadows_enabled = true
    target_fps = 45

func _apply_high() -> void:
    tier = "high"
    pedestrian_count = 64
    traffic_per_route = 3
    police_count = 6
    pedestrian_distance = 58.0
    traffic_distance = 92.0
    police_distance = 125.0
    shadows_enabled = true
    target_fps = 60

func get_summary() -> Dictionary:
    return {
        "tier": tier,
        "pedestrians": pedestrian_count,
        "traffic_per_route": traffic_per_route,
        "police": police_count,
        "target_fps": target_fps
    }
