extends CanvasLayer
## Lightweight graphics and accessibility settings overlay.
var panel: PanelContainer
var world: Node3D
var shadows_enabled := true

func _ready() -> void:
    layer = 12
    _build()

func _build() -> void:
    var open_button := Button.new()
    open_button.text = "تنظیمات"
    open_button.position = Vector2(18, 82)
    open_button.size = Vector2(110, 44)
    open_button.pressed.connect(_toggle)
    add_child(open_button)

    panel = PanelContainer.new()
    panel.position = Vector2(18, 135)
    panel.size = Vector2(270, 250)
    panel.visible = false
    add_child(panel)
    var list := VBoxContainer.new()
    panel.add_child(list)
    var title := Label.new()
    title.text = "تنظیمات گرافیکی"
    list.add_child(title)
    var shadow := CheckButton.new()
    shadow.text = "سایه‌ها"
    shadow.button_pressed = true
    shadow.toggled.connect(_set_shadows)
    list.add_child(shadow)
    var scale_label := Label.new()
    scale_label.text = "مقیاس رابط کاربری"
    list.add_child(scale_label)
    var scale := OptionButton.new()
    scale.add_item("کوچک", 0)
    scale.add_item("متوسط", 1)
    scale.add_item("بزرگ", 2)
    scale.select(1)
    scale.item_selected.connect(_set_ui_scale)
    list.add_child(scale)
    var close := Button.new()
    close.text = "بستن"
    close.pressed.connect(_toggle)
    list.add_child(close)

func _toggle() -> void:
    panel.visible = not panel.visible

func _set_shadows(enabled: bool) -> void:
    shadows_enabled = enabled
    for light in get_tree().get_nodes_in_group("sun_lights"):
        if light is DirectionalLight3D:
            light.shadow_enabled = enabled

func _set_ui_scale(index: int) -> void:
    var factor := [0.9, 1.0, 1.12][clampi(index, 0, 2)]
    get_viewport().content_scale_factor = factor
