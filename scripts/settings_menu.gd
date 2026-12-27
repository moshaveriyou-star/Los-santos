extends CanvasLayer
## Runtime graphics controls with persistent mobile-friendly presets.

var panel: PanelContainer
var world: Node3D
var config := ConfigFile.new()
var graphics := {
    "reflections": 1,
    "long_shadows": true,
    "night_shadows": true,
    "shadow_quality": 1,
    "texture_quality": 1,
    "water_quality": 2,
    "resolution_scale": 1.0,
    "anti_aliasing": 1
}

func _ready() -> void:
    add_to_group("graphics_settings")
    layer = 12
    _load_settings()
    _build()
    _apply_all()

func _load_settings() -> void:
    if config.load("user://graphics.cfg") == OK:
        for key in graphics.keys():
            graphics[key] = config.get_value("graphics", key, graphics[key])

func _save_settings() -> void:
    for key in graphics.keys():
        config.set_value("graphics", key, graphics[key])
    config.save("user://graphics.cfg")

func _build() -> void:
    var open_button := Button.new()
    open_button.text = "گرافیک"
    open_button.position = Vector2(18, 82)
    open_button.size = Vector2(112, 46)
    open_button.pressed.connect(_toggle)
    add_child(open_button)

    panel = PanelContainer.new()
    panel.position = Vector2(14, 135)
    panel.size = Vector2(340, 520)
    panel.visible = false
    add_child(panel)

    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    panel.add_child(scroll)
    var list := VBoxContainer.new()
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list.add_theme_constant_override("separation", 8)
    scroll.add_child(list)

    var title := Label.new()
    title.text = "تنظیمات گرافیکی"
    title.add_theme_font_size_override("font_size", 22)
    list.add_child(title)

    _add_option(list, "بازتاب‌ها (Reflection)", ["خاموش", "متوسط", "زیاد"], "reflections", 1)
    _add_check(list, "سایه‌های بلند (Long Shadow)", "long_shadows")
    _add_check(list, "سایه‌های شب (Night Shadows)", "night_shadows")
    _add_option(list, "کیفیت سایه", ["خاموش", "متوسط", "بالا", "خیلی بالا"], "shadow_quality", 1)
    _add_option(list, "کیفیت فیلتر بافت‌ها", ["پایین", "متوسط", "بالا"], "texture_quality", 1)
    _add_option(list, "کیفیت آب", ["پایین", "متوسط", "بالا"], "water_quality", 2)
    _add_option(list, "وضوح رندر", ["۵۵٪ - عملکرد", "۷۵٪ - متعادل", "۱۰۰٪ - واضح", "۱۱۵٪ - سنگین"], "resolution_scale", 2, [0.55, 0.75, 1.0, 1.15])
    _add_option(list, "ضد لبه (Anti-Aliasing)", ["خاموش", "۲ برابر", "۴ برابر", "۸ برابر"], "anti_aliasing", 1)

    var note := Label.new()
    note.text = "کیفیت بالاتر ممکن است نرخ فریم را کاهش دهد."
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    list.add_child(note)

    var close := Button.new()
    close.text = "بستن"
    close.pressed.connect(_toggle)
    list.add_child(close)

func _add_option(parent: VBoxContainer, title_text: String, labels: Array, key: String, default_index: int, values: Array = []) -> void:
    var label := Label.new()
    label.text = title_text
    parent.add_child(label)
    var option := OptionButton.new()
    for item in labels:
        option.add_item(String(item))
    var selected := default_index
    if key == "resolution_scale":
        selected = values.find(float(graphics[key]))
        if selected < 0:
            selected = default_index
    else:
        selected = int(graphics[key])
    option.select(clampi(selected, 0, labels.size() - 1))
    option.item_selected.connect(func(index: int):
        graphics[key] = values[index] if not values.is_empty() else index
        _apply_all()
        _save_settings()
    )
    parent.add_child(option)

func _add_check(parent: VBoxContainer, title_text: String, key: String) -> void:
    var check := CheckButton.new()
    check.text = title_text
    check.button_pressed = bool(graphics[key])
    check.toggled.connect(func(enabled: bool):
        graphics[key] = enabled
        _apply_all()
        _save_settings()
    )
    parent.add_child(check)

func _toggle() -> void:
    panel.visible = not panel.visible

func _apply_all() -> void:
    var quality := int(graphics["shadow_quality"])
    var shadows := quality > 0
    var long_shadows := bool(graphics["long_shadows"])
    var max_distance := 55.0 if quality == 1 else (95.0 if quality == 2 else 135.0)
    if long_shadows:
        max_distance *= 1.55
    for light in get_tree().get_nodes_in_group("sun_lights"):
        if light is DirectionalLight3D:
            light.shadow_enabled = shadows
            light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if quality <= 2 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
            light.directional_shadow_max_distance = max_distance
            light.shadow_blur = 0.5 if quality == 1 else (1.2 if quality == 2 else 1.8)
            light.shadow_bias = 0.035 if quality <= 2 else 0.025

    var night_shadows := bool(graphics["night_shadows"]) and shadows
    for light in get_tree().get_nodes_in_group("street_shadow_lights"):
        if light is OmniLight3D or light is SpotLight3D:
            light.shadow_enabled = night_shadows

    var viewport := get_viewport()
    viewport.scaling_3d_scale = float(graphics["resolution_scale"])

    for node in get_tree().get_nodes_in_group("water_surface"):
        if node is MeshInstance3D and node.material_override is ShaderMaterial:
            var water_mat := node.material_override as ShaderMaterial
            var water_quality := int(graphics["water_quality"])
            var reflection_level := int(graphics["reflections"])
            var reflection_factor: float = [0.0, 0.55, 1.0][reflection_level]
            var reflection_strength: float = [0.0, 0.18, 0.38][water_quality] * reflection_factor
            water_mat.set_shader_parameter("reflection_strength", reflection_strength)
            water_mat.set_shader_parameter("surface_roughness", [0.72, 0.38, 0.16][water_quality])

    var environment_nodes := get_tree().get_nodes_in_group("world_controller")
    if not environment_nodes.is_empty():
        var controller = environment_nodes[0]
        if controller.get("world_environment") is Environment:
            var env: Environment = controller.get("world_environment")
            var reflection_quality := int(graphics["reflections"])
            env.ambient_light_energy = 0.62 + float(reflection_quality) * 0.08
            env.glow_enabled = reflection_quality > 0
            env.glow_intensity = [0.0, 0.22, 0.38][reflection_quality]
            env.glow_strength = [0.0, 0.55, 0.75][reflection_quality]

    _apply_texture_quality(int(graphics["texture_quality"]))

func _apply_texture_quality(level: int) -> void:
    var filter := BaseMaterial3D.TEXTURE_FILTER_NEAREST if level == 0 else (BaseMaterial3D.TEXTURE_FILTER_LINEAR if level == 1 else BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
    for node in get_tree().current_scene.find_children("*", "MeshInstance3D", true, false):
        if node is MeshInstance3D:
            var material = node.material_override
            if material is BaseMaterial3D:
                material.texture_filter = filter

func _set_ui_scale(index: int) -> void:
    var factor: float = [0.9, 1.0, 1.12][clampi(index, 0, 2)]
    get_viewport().content_scale_factor = factor
