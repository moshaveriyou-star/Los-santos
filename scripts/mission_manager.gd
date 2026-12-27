extends Node3D
## First playable mission loop: take the starter car to a marked destination and earn cash.

const DESTINATIONS := [
    {"name": "گاراژ مرکزی", "position": Vector3(62.0, 0.0, 54.0), "reward": 500},
    {"name": "فروشگاه ساحلی", "position": Vector3(-62.0, 0.0, 54.0), "reward": 650},
    {"name": "پارک صنعتی", "position": Vector3(62.0, 0.0, -54.0), "reward": 800}
]

var player: CharacterBody3D
var mission_index := 0
var stage := 0
var active := false
var cash := 0
var marker: Node3D
var objective_label: Label
var cash_label: Label
var toast_label: Label
var toast_time := 0.0
var save_path := "user://sandbox_progress.json"

func _ready() -> void:
    add_to_group("mission_manager")
    _build_marker()
    _build_hud()
    _load_progress()
    marker.visible = active and stage == 1
    _refresh_hud()

func _process(delta: float) -> void:
    if not is_instance_valid(player):
        return
    if toast_time > 0.0:
        toast_time = maxf(0.0, toast_time - delta)
        if toast_time == 0.0:
            toast_label.text = ""
    if not active:
        return
    if stage == 0:
        if player.current_vehicle != null and is_instance_valid(player.current_vehicle):
            stage = 1
            marker.visible = true
            _show_toast("وسیله نقلیه آماده است؛ به مقصد برو!")
            _refresh_hud()
    elif stage == 1:
        var target: Vector3 = DESTINATIONS[mission_index]["position"]
        var distance := player.global_position.distance_to(target)
        if distance < 8.0 and player.current_vehicle != null and is_instance_valid(player.current_vehicle):
            var reward := int(DESTINATIONS[mission_index]["reward"])
            cash += reward
            for economy in get_tree().get_nodes_in_group("business_manager"):
                if economy.has_method("add_cash"):
                    economy.add_cash(reward)
            stage = 2
            _show_toast("ماموریت انجام شد! +$%d" % reward)
            _save_progress()
            _refresh_hud()
    elif stage == 2:
        # Continue the delivery campaign after each completed contract.
        if toast_label.text == "":
            marker.visible = false
            stage = 0
            if mission_index < DESTINATIONS.size() - 1:
                mission_index += 1
                active = true
                _show_toast("قرارداد بعدی آماده است؛ وسیله نقلیه را انتخاب کن.")
            else:
                mission_index = 0
                active = false
                _show_toast("فصل اول قراردادها کامل شد! پاداش‌ها ذخیره شدند.")
            _save_progress()
            _refresh_hud()

func _build_marker() -> void:
    marker = Node3D.new()
    marker.name = "MissionWaypoint"
    add_child(marker)
    var ring := MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = 1.5
    torus.outer_radius = 2.0
    ring.mesh = torus
    ring.position.y = 0.18
    var ring_mat := StandardMaterial3D.new()
    ring_mat.albedo_color = Color(1.0, 0.72, 0.12, 0.9)
    ring_mat.emission_enabled = true
    ring_mat.emission = Color(1.0, 0.48, 0.05)
    ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    ring.material_override = ring_mat
    marker.add_child(ring)
    var beam := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()
    cylinder.top_radius = 0.08
    cylinder.bottom_radius = 0.32
    cylinder.height = 5.0
    beam.mesh = cylinder
    beam.position.y = 2.6
    var beam_mat := StandardMaterial3D.new()
    beam_mat.albedo_color = Color(1.0, 0.65, 0.08, 0.25)
    beam_mat.emission_enabled = true
    beam_mat.emission = Color(0.8, 0.34, 0.02)
    beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    beam.material_override = beam_mat
    marker.add_child(beam)
    _move_marker()

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 11
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 120)
    panel.custom_minimum_size = Vector2(265, 82)
    layer.add_child(panel)
    var box := VBoxContainer.new()
    panel.add_child(box)
    objective_label = Label.new()
    objective_label.add_theme_font_size_override("font_size", 16)
    box.add_child(objective_label)
    cash_label = Label.new()
    cash_label.add_theme_font_size_override("font_size", 17)
    cash_label.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55))
    box.add_child(cash_label)
    toast_label = Label.new()
    toast_label.position = Vector2(0, 220)
    toast_label.anchor_left = 0.5
    toast_label.anchor_right = 0.5
    toast_label.offset_left = -180
    toast_label.offset_right = 180
    toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    toast_label.add_theme_font_size_override("font_size", 22)
    toast_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.22))
    layer.add_child(toast_label)

func _refresh_hud() -> void:
    if not is_instance_valid(objective_label):
        return
    var destination: Dictionary = DESTINATIONS[mission_index]
    if not active:
        objective_label.text = "گشت آزاد • برای قرارداد اختیاری دکمه فعالیت را بزن"
    elif stage == 0:
        objective_label.text = "قرارداد: سوار وسیله نقلیه شو"
    elif stage == 1:
        objective_label.text = "مقصد: %s  •  به نشانگر برو" % destination["name"]
    else:
        objective_label.text = "ماموریت کامل شد!"
    cash_label.text = "پول: $%d" % cash
    _move_marker()

func _move_marker() -> void:
    if is_instance_valid(marker):
        marker.global_position = DESTINATIONS[mission_index]["position"]

func _show_toast(message: String) -> void:
    toast_label.text = message
    toast_time = 3.5

func toggle_optional_activity() -> void:
    active = not active
    if active:
        stage = 0
        marker.visible = false
        _show_toast("قرارداد اختیاری فعال شد؛ سوار یک وسیله نقلیه شو.")
    else:
        stage = 0
        marker.visible = false
        _show_toast("گشت آزاد ادامه دارد.")
    _save_progress()
    _refresh_hud()

func _save_progress() -> void:
    var file := FileAccess.open(save_path, FileAccess.WRITE)
    if file != null:
        file.store_string(JSON.stringify({
            "cash": cash,
            "mission_index": mission_index,
            "active": active,
            "stage": stage
        }))
        file.close()

func _load_progress() -> void:
    if not FileAccess.file_exists(save_path):
        return
    var file := FileAccess.open(save_path, FileAccess.READ)
    if file == null:
        return
    var data: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    if data is Dictionary:
        cash = maxi(0, int(data.get("cash", 0)))
        mission_index = posmod(int(data.get("mission_index", 0)), DESTINATIONS.size())
        active = bool(data.get("active", false))
        stage = clampi(int(data.get("stage", 0)), 0, 1)
        marker.visible = active and stage == 1
