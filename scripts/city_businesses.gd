extends Node3D
## Original city storefronts and abstract, arcade-style services/activities.

const BUSINESS_DATA := [
    {"name":"Los Santos Customs","kind":"customs","pos":Vector3(70,0,70),"color":Color(0.95,0.42,0.08)},
    {"name":"Los Santos Customs","kind":"customs","pos":Vector3(-70,0,-70),"color":Color(0.95,0.42,0.08)},
    {"name":"THREADS","kind":"clothes","pos":Vector3(34,0,70),"color":Color(0.85,0.25,0.55)},
    {"name":"URBAN STYLE","kind":"clothes","pos":Vector3(-34,0,-52),"color":Color(0.85,0.25,0.55)},
    {"name":"CUT & STYLE","kind":"barber","pos":Vector3(70,0,-34),"color":Color(0.25,0.72,0.85)},
    {"name":"FRESH MARKET","kind":"market","pos":Vector3(-70,0,34),"color":Color(0.28,0.78,0.38)},
    {"name":"24/7 MARKET","kind":"market","pos":Vector3(16,0,-70),"color":Color(0.28,0.78,0.38)},
    {"name":"AMMUNATION OUTLET","kind":"armory","pos":Vector3(-16,0,70),"color":Color(0.75,0.28,0.22)},
    {"name":"CITY BANK","kind":"bank","pos":Vector3(70,0,16),"color":Color(0.22,0.48,0.82)},
    {"name":"PACIFIC BANK","kind":"bank","pos":Vector3(-70,0,-16),"color":Color(0.22,0.48,0.82)},
    {"name":"Los Santos Customs","kind":"customs","pos":Vector3(-110,0,70),"color":Color(0.95,0.42,0.08)},
    {"name":"Los Santos Customs","kind":"customs","pos":Vector3(110,0,-70),"color":Color(0.95,0.42,0.08)},
    {"name":"THREADS WEST","kind":"clothes","pos":Vector3(110,0,70),"color":Color(0.85,0.25,0.55)},
    {"name":"FRESH MARKET NORTH","kind":"market","pos":Vector3(-110,0,-70),"color":Color(0.28,0.78,0.38)},
    {"name":"CITY BANK EAST","kind":"bank","pos":Vector3(70,0,110),"color":Color(0.22,0.48,0.82)},
    {"name":"CUT & STYLE WEST","kind":"barber","pos":Vector3(-70,0,-110),"color":Color(0.25,0.72,0.85)}
]

var cash := 2500
var wanted: Node
var player: CharacterBody3D
var notice: Label
var cash_label: Label
var notice_timer := 0.0
var robbery_timer := 0.0
var robbery_business: Node3D
var save_path := "user://city_economy.json"

func _ready() -> void:
    add_to_group("business_manager")
    _load_cash()
    _build_notice()
    for data in BUSINESS_DATA:
        _spawn_business(data)

func _process(delta: float) -> void:
    if notice_timer > 0.0:
        notice_timer -= delta
        if notice_timer <= 0.0:
            notice.text = ""
    if robbery_timer > 0.0:
        robbery_timer -= delta
        if robbery_timer <= 0.0:
            cash += int(robbery_business.get_meta("robbery_reward", 350)) if is_instance_valid(robbery_business) else 350
            if is_instance_valid(wanted):
                wanted.add_attention(int(robbery_business.get_meta("robbery_attention", 2))) if is_instance_valid(robbery_business) else wanted.add_attention(2)
            _save_cash()
            _refresh_cash()
            _say("برداشت داخل بازی انجام شد • موجودی: $%d" % cash)
            robbery_business = null

func _build_notice() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 15
    add_child(layer)
    notice = Label.new()
    notice.anchor_left = 0.5
    notice.anchor_right = 0.5
    notice.anchor_top = 0.12
    notice.offset_left = -260
    notice.offset_right = 260
    notice.offset_bottom = 48
    notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    notice.add_theme_font_size_override("font_size", 22)
    notice.add_theme_color_override("font_color", Color(1.0,0.9,0.55))
    layer.add_child(notice)
    cash_label = Label.new()
    cash_label.anchor_left = 1.0
    cash_label.anchor_right = 1.0
    cash_label.anchor_top = 0.02
    cash_label.offset_left = -230
    cash_label.offset_right = -18
    cash_label.offset_top = 10
    cash_label.offset_bottom = 48
    cash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    cash_label.add_theme_font_size_override("font_size", 22)
    cash_label.add_theme_color_override("font_color", Color(0.35, 0.96, 0.58))
    layer.add_child(cash_label)
    _refresh_cash()

func _spawn_business(data: Dictionary) -> void:
    var root := Node3D.new()
    root.name = String(data.name).replace(" ","_")
    root.position = data.pos
    root.set_meta("kind", data.kind)
    root.set_meta("business_name", data.name)
    root.add_to_group("city_business")
    add_child(root)
    var base := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(7.5, 3.4, 5.2)
    base.mesh = box
    base.position.y = 1.7
    base.material_override = _mat(Color(0.28,0.30,0.32))
    root.add_child(base)
    var awning := MeshInstance3D.new()
    var awning_mesh := BoxMesh.new()
    awning_mesh.size = Vector3(7.8,0.35,1.0)
    awning.mesh = awning_mesh
    awning.position = Vector3(0,2.7,2.8)
    awning.material_override = _mat(data.color)
    root.add_child(awning)
    var sign := Label3D.new()
    sign.text = String(data.name)
    sign.position = Vector3(0,3.35,2.68)
    sign.font_size = 34
    sign.pixel_size = 0.008
    sign.modulate = Color.WHITE
    sign.outline_size = 8
    root.add_child(sign)
    var glass := MeshInstance3D.new()
    var glass_mesh := BoxMesh.new()
    glass_mesh.size = Vector3(3.2,1.8,0.12)
    glass.mesh = glass_mesh
    glass.position = Vector3(0,1.45,2.66)
    glass.material_override = _mat(Color(0.12,0.32,0.4))
    root.add_child(glass)
    var area := Area3D.new()
    area.position = Vector3(0,1.0,4.0)
    area.collision_layer = 0
    area.collision_mask = 1
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 4.0
    collision.shape = shape
    area.add_child(collision)
    root.add_child(area)

func _mat(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.78
    return material

func interact_nearby(player_node: CharacterBody3D) -> bool:
    var nearest: Node3D = null
    var nearest_distance := 5.5
    for candidate in get_tree().get_nodes_in_group("city_business"):
        if not is_instance_valid(candidate):
            continue
        var distance := player_node.global_position.distance_to(candidate.global_position + Vector3(0, 0, 3.5))
        if distance < nearest_distance:
            nearest = candidate
            nearest_distance = distance
    if nearest == null:
        return false
    _interact_business(player_node, nearest)
    return true

func _interact_business(player_node: CharacterBody3D, business: Node3D) -> void:
    player = player_node
    var kind := String(business.get_meta("kind"))
    var shop_name := String(business.get_meta("business_name"))
    match kind:
        "customs":
            if cash < 450:
                _say("برای ارتقای خودرو $450 لازم داری.")
                return
            cash -= 450
            for vehicle in get_tree().get_nodes_in_group("drivable_vehicle"):
                if is_instance_valid(vehicle) and player.global_position.distance_to(vehicle.global_position) < 12.0 and vehicle.has_method("set_custom_paint"):
                    vehicle.set_custom_paint(Color(randf_range(0.15,0.95),randf_range(0.15,0.95),randf_range(0.15,0.95)))
            _say("Los Santos Customs • رنگ و تیون ظاهری خودرو تغییر کرد. -$450")
        "clothes":
            if cash < 180:
                _say("لباس جدید $180 قیمت دارد.")
                return
            cash -= 180
            player.set_meta("outfit_variant", int(player.get_meta("outfit_variant",0))+1)
            if player.has_method("apply_outfit_variant"):
                player.apply_outfit_variant()
            _say("استایل جدید خریدی: %s • -$180" % shop_name)
        "barber":
            if cash < 90:
                _say("اصلاح مو $90 قیمت دارد.")
                return
            cash -= 90
            player.set_meta("hair_variant", int(player.get_meta("hair_variant",0))+1)
            if player.has_method("apply_hair_variant"):
                player.apply_hair_variant()
            _say("مدل موی جدید • -$90")
        "armory":
            if cash < 300:
                _say("تجهیزات نمایشی فروشگاه $300 قیمت دارد.")
                return
            cash -= 300
            player.set_meta("equipment_style", int(player.get_meta("equipment_style",0))+1)
            _say("ظاهر تجهیزات بازی تغییر کرد • -$300")
        "market":
            _say("فروشگاه: خرید خوراکی و اقلام بازی با E. برای فعالیت سرقتی، تعامل دوباره را انتخاب کن.")
            _begin_robbery(4.0, 350, 2, business)
        "bank":
            _say("بانک: فعالیت سرقتی آرکید آغاز شد؛ پس از چند ثانیه پاداش و سطح تعقیب ثبت می‌شود.")
            _begin_robbery(7.0, 1800, 3, business)
    _save_cash()
    _refresh_cash()

func add_cash(amount: int) -> void:
    cash = maxi(0, cash + amount)
    _save_cash()
    _refresh_cash()

func _refresh_cash() -> void:
    if is_instance_valid(cash_label):
        cash_label.text = "$%d" % cash

func _begin_robbery(seconds: float, reward: int, attention: int, business: Node3D) -> void:
    if robbery_timer > 0.0:
        _say("یک فعالیت در حال انجام است.")
        return
    robbery_timer = seconds
    robbery_business = business
    business.set_meta("robbery_reward", reward)
    business.set_meta("robbery_attention", attention)

func _say(message: String) -> void:
    if is_instance_valid(notice):
        notice.text = message
        notice_timer = 3.8

func _save_cash() -> void:
    var file := FileAccess.open(save_path,FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify({"cash":cash}))
        file.close()

func _load_cash() -> void:
    if not FileAccess.file_exists(save_path):
        return
    var file := FileAccess.open(save_path,FileAccess.READ)
    if file:
        var data: Variant = JSON.parse_string(file.get_as_text())
        file.close()
        if data is Dictionary:
            cash = maxi(0,int(data.get("cash",cash)))
