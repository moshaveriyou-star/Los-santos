extends Node
## Six-level offline wanted system with passive cooldown.
signal wanted_level_changed(level: int)
var wanted_level: int = 0
var cooldown := 0.0
var hud_label: Label

func _ready() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 8
    add_child(layer)
    hud_label = Label.new()
    hud_label.position = Vector2(18, 42)
    hud_label.add_theme_font_size_override("font_size", 22)
    hud_label.add_theme_color_override("font_color", Color(1.0, 0.83, 0.25))
    layer.add_child(hud_label)
    _refresh_hud()

func _process(delta: float) -> void:
    if wanted_level > 0:
        cooldown += delta
        if cooldown >= 24.0:
            cooldown = 0.0
            set_wanted_level(wanted_level - 1)

func set_wanted_level(level: int) -> void:
    var next_level := clampi(level, 0, 6)
    if next_level == wanted_level:
        return
    wanted_level = next_level
    cooldown = 0.0
    wanted_level_changed.emit(wanted_level)
    _refresh_hud()

func add_attention(amount: int = 1) -> void:
    set_wanted_level(wanted_level + amount)

func clear_wanted_level() -> void:
    set_wanted_level(0)

func _refresh_hud() -> void:
    if is_instance_valid(hud_label):
        var stars := ""
        for i in range(wanted_level):
            stars += "★"
        hud_label.text = "تعقیب پلیس  " + (stars if stars != "" else "—")
