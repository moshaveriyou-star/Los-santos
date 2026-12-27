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
    {"name":"CUT & STYLE WEST","kind":"barber","pos":Vector3(-70,0,-110),"color":Color(0.25,0.72,0.85)},
    {"name":"IRON PARADISE GYM","kind":"gym","pos":Vector3(-110,0,110),"color":Color(0.95,0.55,0.16)},
    {"name":"MUSCLE FACTORY","kind":"gym","pos":Vector3(110,0,110),"color":Color(0.95,0.55,0.16)},
    {"name":"SUNSET DINER","kind":"diner","pos":Vector3(16,0,110),"color":Color(0.88,0.32,0.18)},
    {"name":"CITY AUTO","kind":"dealer","pos":Vector3(-16,0,-110),"color":Color(0.20,0.58,0.78)}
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
var shop_layer: CanvasLayer
var shop_panel: PanelContainer
var selected_business: Node3D

func _ready() -> void:
    add_to_group("business_manager")
    _load_cash()
    _build_notice()
    _build_shop_ui()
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
    if String(data.kind) == "gym":
        _build_gym_equipment(root)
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
    _build_business_interior(root, String(data.kind))


func _business_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := BoxMesh.new()
    mesh.size = size
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    var material := _mat(color)
    visual.material_override = material
    body.add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    parent.add_child(body)

func _build_business_interior(shop: Node3D, kind: String) -> void:
    var index := get_tree().get_nodes_in_group("city_business").size() - 1
    var room_origin := Vector3(520.0 + float(index) * 16.0, -35.0, 0.0)
    var room := Node3D.new()
    room.name = "Interior_" + String(shop.get_meta("business_name")).replace(" ","_")
    room.position = room_origin
    add_child(room)
    var floor_color := Color(0.20,0.23,0.25)
    var wall_color := Color(0.38,0.41,0.43)
    match kind:
        "clothes":
            floor_color = Color(0.26,0.20,0.27)
            wall_color = Color(0.43,0.30,0.40)
        "barber":
            floor_color = Color(0.20,0.25,0.29)
            wall_color = Color(0.30,0.39,0.45)
        "market", "diner":
            floor_color = Color(0.30,0.27,0.20)
            wall_color = Color(0.48,0.42,0.31)
        "bank":
            floor_color = Color(0.22,0.25,0.30)
            wall_color = Color(0.32,0.39,0.48)
        "gym":
            floor_color = Color(0.12,0.15,0.18)
            wall_color = Color(0.27,0.30,0.33)
        "dealer", "customs":
            floor_color = Color(0.18,0.21,0.24)
            wall_color = Color(0.30,0.34,0.38)
    _business_box(room,Vector3(0,-0.18,0),Vector3(10,0.36,10),floor_color)
    _business_box(room,Vector3(0,2.0,-5),Vector3(10,4,0.25),wall_color)
    _business_box(room,Vector3(-5,2.0,0),Vector3(0.25,4,10),wall_color)
    _business_box(room,Vector3(5,2.0,0),Vector3(0.25,4,10),wall_color)
    _business_box(room,Vector3(0,2.0,5),Vector3(10,4,0.25),wall_color)
    _business_box(room,Vector3(0,4.05,0),Vector3(10,0.2,10),wall_color.darkened(0.25))
    var counter_color := Color(0.18,0.20,0.22)
    if kind == "diner":
        counter_color = Color(0.68,0.24,0.13)
    elif kind == "bank":
        counter_color = Color(0.60,0.62,0.65)
    elif kind == "clothes":
        counter_color = Color(0.55,0.24,0.46)
    _business_box(room,Vector3(0,0.65,-2.8),Vector3(5.2,1.3,0.9),counter_color)
    _business_box(room,Vector3(-2.8,1.25,1.2),Vector3(1.0,2.5,0.16),Color(0.12,0.30,0.38))
    _business_box(room,Vector3(2.8,1.25,1.2),Vector3(1.0,2.5,0.16),Color(0.12,0.30,0.38))
    for table_x in [-2.4,2.4]:
        _business_box(room,Vector3(table_x,0.62,2.7),Vector3(1.7,0.16,1.3),Color(0.34,0.22,0.14))
        for chair_x in [-0.65,0.65]:
            _business_box(room,Vector3(table_x+chair_x,0.35,3.55),Vector3(0.45,0.7,0.45),Color(0.22,0.24,0.26))
    var room_label := Label3D.new()
    room_label.text = String(shop.get_meta("business_name"))
    room_label.position = Vector3(0,3.3,-4.75)
    room_label.font_size = 34
    room_label.pixel_size = 0.012
    room_label.modulate = Color(0.95,0.91,0.72)
    room.add_child(room_label)
    var entrance := Area3D.new()
    entrance.position = Vector3(0,0.9,5.2)
    entrance.collision_layer = 0
    entrance.collision_mask = 1
    var entrance_shape := CollisionShape3D.new()
    var entrance_box := BoxShape3D.new()
    entrance_box.size = Vector3(1.8,2.0,1.4)
    entrance_shape.shape = entrance_box
    entrance.add_child(entrance_shape)
    entrance.body_entered.connect(_teleport_business_player.bind(room_origin + Vector3(0,0.15,2.8)))
    shop.add_child(entrance)
    var exit_area := Area3D.new()
    exit_area.position = Vector3(0,0.9,4.3)
    exit_area.collision_layer = 0
    exit_area.collision_mask = 1
    var exit_shape := CollisionShape3D.new()
    var exit_box := BoxShape3D.new()
    exit_box.size = Vector3(2.0,2.0,1.2)
    exit_shape.shape = exit_box
    exit_area.add_child(exit_shape)
    exit_area.body_entered.connect(_teleport_business_player.bind(shop.global_position + Vector3(0,0.15,6.8)))
    room.add_child(exit_area)

func _teleport_business_player(body: Node3D, destination: Vector3) -> void:
    if body.is_in_group("player"):
        body.global_position = destination
        if body is CharacterBody3D:
            body.velocity = Vector3.ZERO

func _gym_piece(parent: Node3D, size: Vector3, pos: Vector3, color: Color, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.rotation = rotation
    node.material_override = _mat(color)
    parent.add_child(node)
    return node

func _gym_cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    node.mesh = mesh
    node.position = pos
    node.rotation = rotation
    node.material_override = _mat(color)
    parent.add_child(node)
    return node

func _build_gym_equipment(gym: Node3D) -> void:
    var dark := Color(0.055, 0.075, 0.095)
    var steel := Color(0.55, 0.61, 0.66)
    var pad := Color(0.16, 0.20, 0.25)
    var orange := Color(0.96, 0.43, 0.08)
    _gym_piece(gym, Vector3(8.8,0.12,8.0), Vector3(0,0.08,7.8), Color(0.12,0.14,0.16))
    _gym_piece(gym, Vector3(8.8,0.08,0.16), Vector3(0,0.16,11.75), orange)
    _gym_piece(gym, Vector3(0.12,0.08,8.0), Vector3(-4.35,0.16,7.8), orange)
    _gym_piece(gym, Vector3(0.12,0.08,8.0), Vector3(4.35,0.16,7.8), orange)
    var bench := Node3D.new()
    bench.name = "BenchPressStation"
    bench.position = Vector3(-2.8,0,6.0)
    bench.set_meta("station_type","chest")
    bench.set_meta("station_name","BENCH PRESS")
    bench.add_to_group("gym_station")
    gym.add_child(bench)
    _gym_piece(bench,Vector3(0.24,0.52,0.24),Vector3(-0.58,0.27,0),dark)
    _gym_piece(bench,Vector3(0.24,0.52,0.24),Vector3(0.58,0.27,0),dark)
    _gym_piece(bench,Vector3(0.18,0.18,2.25),Vector3(0,0.63,0),steel)
    _gym_piece(bench,Vector3(0.72,0.18,1.35),Vector3(0,0.43,0.15),pad)
    _gym_cylinder(bench,0.11,2.15,Vector3(0,1.36,0),steel,Vector3(0,0,PI*0.5))
    for side in [-1,1]:
        _gym_cylinder(bench,0.34,0.12,Vector3(0,1.36,float(side)*0.82),dark,Vector3(0,0,PI*0.5))
        _gym_cylinder(bench,0.24,0.12,Vector3(0,1.36,float(side)*0.98),orange,Vector3(0,0,PI*0.5))
    var dumbbells := Node3D.new()
    dumbbells.name = "DumbbellRackStation"
    dumbbells.position = Vector3(2.7,0,6.0)
    dumbbells.set_meta("station_type","arms")
    dumbbells.set_meta("station_name","DUMBBELL RACK")
    dumbbells.add_to_group("gym_station")
    gym.add_child(dumbbells)
    _gym_piece(dumbbells,Vector3(1.7,0.12,0.55),Vector3(0,0.72,0),steel)
    for row in range(2):
        _gym_piece(dumbbells,Vector3(1.7,0.12,0.12),Vector3(0,0.38+float(row)*0.36,0.18),dark)
        for i in range(4):
            var x := -0.62 + float(i)*0.4
            _gym_cylinder(dumbbells,0.12,0.38,Vector3(x,0.5+float(row)*0.36,0.18),orange,Vector3(0,0,PI*0.5))
            _gym_cylinder(dumbbells,0.12,0.38,Vector3(x,0.5+float(row)*0.36,-0.18),orange,Vector3(0,0,PI*0.5))
    var squat := Node3D.new()
    squat.name = "SquatRackStation"
    squat.position = Vector3(-2.7,0,10.0)
    squat.set_meta("station_type","legs")
    squat.set_meta("station_name","SQUAT RACK")
    squat.add_to_group("gym_station")
    gym.add_child(squat)
    for side in [-1,1]:
        _gym_piece(squat,Vector3(0.16,2.25,0.16),Vector3(float(side)*0.72,1.12,0),steel)
        _gym_piece(squat,Vector3(0.18,0.14,0.65),Vector3(float(side)*0.72,1.55,0),orange)
    _gym_cylinder(squat,0.07,1.85,Vector3(0,1.68,0),steel,Vector3(0,0,PI*0.5))
    var treadmill := Node3D.new()
    treadmill.name = "TreadmillStation"
    treadmill.position = Vector3(2.6,0,10.0)
    treadmill.set_meta("station_type","cardio")
    treadmill.set_meta("station_name","TREADMILL")
    treadmill.add_to_group("gym_station")
    gym.add_child(treadmill)
    _gym_piece(treadmill,Vector3(1.15,0.16,2.15),Vector3(0,0.28,0),dark,Vector3(-0.12,0,0))
    _gym_piece(treadmill,Vector3(0.12,1.25,0.12),Vector3(-0.48,0.7,0.8),steel)
    _gym_piece(treadmill,Vector3(0.12,1.25,0.12),Vector3(0.48,0.7,0.8),steel)
    _gym_piece(treadmill,Vector3(1.15,0.12,0.22),Vector3(0,1.32,0.8),orange)
    _gym_piece(treadmill,Vector3(0.72,0.48,0.18),Vector3(0,1.05,0.95),dark)
    for station in [bench,dumbbells,squat,treadmill]:
        var label := Label3D.new()
        label.text = String(station.get_meta("station_name"))
        label.position = Vector3(0,2.15,0)
        label.font_size = 24
        label.pixel_size = 0.009
        label.modulate = Color(0.95,0.97,1.0)
        station.add_child(label)

func _mat(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.78
    return material

func interact_nearby(player_node: CharacterBody3D) -> bool:
    var nearest_station: Node3D = null
    var station_distance := 3.8
    for station in get_tree().get_nodes_in_group("gym_station"):
        if not is_instance_valid(station):
            continue
        var distance := player_node.global_position.distance_to(station.global_position)
        if distance < station_distance:
            nearest_station = station
            station_distance = distance
    if nearest_station != null:
        _use_gym_station(player_node, nearest_station)
        return true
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

func _use_gym_station(player_node: CharacterBody3D, station: Node3D) -> void:
    if is_instance_valid(shop_panel) and shop_panel.visible:
        _close_shop()
        return
    player = player_node
    var station_type := String(station.get_meta("station_type","chest"))
    var current_level: int = int(player.cardio_level) if station_type == "cardio" else int(player.get("muscle_" + station_type))
    if current_level >= 5:
        _say("این بخش به حداکثر سطح رسیده است.")
        return
    var cost := 90 if station_type == "cardio" else 120
    if cash < cost:
        _say("برای این تمرین پول کافی نداری.")
        return
    cash -= cost
    if station_type == "cardio":
        player.train_cardio(1)
    else:
        player.train_muscle(station_type, 1)
    _save_cash()
    _refresh_cash()
    _say("تمرین %s انجام شد • پیشرفت ثبت شد" % String(station.get_meta("station_name","GYM")))

func _interact_business(player_node: CharacterBody3D, business: Node3D) -> void:
    if is_instance_valid(shop_panel) and shop_panel.visible:
        _close_shop()
        return
    player = player_node
    selected_business = business
    _open_shop(String(business.get_meta("kind")), String(business.get_meta("business_name")))

func _build_shop_ui() -> void:
    shop_layer = CanvasLayer.new()
    shop_layer.layer = 22
    add_child(shop_layer)
    shop_panel = PanelContainer.new()
    shop_panel.anchor_left = 0.5
    shop_panel.anchor_right = 0.5
    shop_panel.anchor_top = 0.5
    shop_panel.anchor_bottom = 0.5
    shop_panel.offset_left = -190
    shop_panel.offset_right = 190
    shop_panel.offset_top = -220
    shop_panel.offset_bottom = 220
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.035, 0.055, 0.075, 0.96)
    style.border_color = Color(0.35, 0.68, 0.82, 0.95)
    style.set_border_width_all(2)
    style.set_corner_radius_all(16)
    style.content_margin_left = 18
    style.content_margin_right = 18
    style.content_margin_top = 16
    style.content_margin_bottom = 16
    shop_panel.add_theme_stylebox_override("panel", style)
    shop_layer.add_child(shop_panel)
    shop_panel.visible = false

func _open_shop(kind: String, shop_name: String) -> void:
    for child in shop_panel.get_children():
        child.queue_free()
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 10)
    shop_panel.add_child(column)
    var title := Label.new()
    title.text = shop_name
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 25)
    title.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
    column.add_child(title)
    var balance := Label.new()
    balance.text = "موجودی: $%d" % cash
    balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    balance.add_theme_color_override("font_color", Color(0.35, 0.96, 0.58))
    column.add_child(balance)
    if kind == "gym" and is_instance_valid(player):
        var stats := Label.new()
        stats.text = "سینه %d/5  •  بازو %d/5  •  پا %d/5  •  هوازی %d/5" % [player.muscle_chest, player.muscle_arms, player.muscle_legs, player.cardio_level]
        stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        stats.add_theme_color_override("font_color", Color(0.75,0.86,0.95))
        column.add_child(stats)
    var options: Array[Dictionary] = []
    match kind:
        "customs":
            options = [{"label":"رنگ قرمز اسپرت • $450","action":"paint_red"},{"label":"رنگ آبی متالیک • $450","action":"paint_blue"},{"label":"رنگ مشکی لوکس • $450","action":"paint_black"},{"label":"رنگ طلایی • $450","action":"paint_gold"},{"label":"رینگ اسپرت • $650","action":"wheels"},{"label":"اسپویلر عقب • $500","action":"spoiler"},{"label":"سپر اسپرت • $550","action":"bumper"},{"label":"شیشه دودی • $350","action":"tint"},{"label":"ارتفاع اسپرت • $400","action":"suspension"},{"label":"ارتقای موتور • $900","action":"engine"},{"label":"توربو • $1200","action":"turbo"},{"label":"ترمز مسابقه‌ای • $600","action":"brakes"},{"label":"تعمیر کامل خودرو • هزینه بر اساس خسارت","action":"repair"}]
        "clothes":
            options = [{"label":"استایل خیابانی • $180","action":"outfit_1"},{"label":"استایل اسپرت • $180","action":"outfit_2"},{"label":"استایل رسمی • $180","action":"outfit_3"},{"label":"استایل شب • $180","action":"outfit_4"}]
        "barber":
            options = [{"label":"مدل موی کلاسیک • $90","action":"hair_1"},{"label":"مدل موی کوتاه • $90","action":"hair_2"},{"label":"مدل موی مدرن • $90","action":"hair_3"}]
        "armory":
            options = [{"label":"استایل تجهیزات ۱ • $300","action":"gear_1"},{"label":"استایل تجهیزات ۲ • $300","action":"gear_2"}]
        "market":
            options = [{"label":"خرید خوراکی • $25","action":"snack"},{"label":"شروع فعالیت آرکید • پاداش $350","action":"market_activity"}]
        "bank":
            options = [{"label":"فعالیت آرکید بانک • پاداش $1800","action":"bank_activity"}]
        "gym":
            options = [{"label":"تمرین سینه و پشت • $120","action":"gym_chest"},{"label":"تمرین بازو • $120","action":"gym_arms"},{"label":"تمرین پا • $120","action":"gym_legs"},{"label":"تمرین هوازی • $90","action":"gym_cardio"}]
        "diner":
            options = [{"label":"غذای کامل • $45","action":"diner_meal"},{"label":"نوشیدنی • $15","action":"diner_drink"}]
        "dealer":
            options = [{"label":"خودروی شهری • $3500","action":"car_sedan"},{"label":"خودروی اسپرت • $8500","action":"car_sports"},{"label":"شاسی‌بلند • $6500","action":"car_suv"}]
    var scroll := ScrollContainer.new()
    scroll.custom_minimum_size = Vector2(0, 265)
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    column.add_child(scroll)
    var option_column := VBoxContainer.new()
    option_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(option_column)
    for option in options:
        var button := Button.new()
        button.text = String(option.label)
        button.custom_minimum_size = Vector2(0, 46)
        button.add_theme_font_size_override("font_size", 17)
        var action := String(option.action)
        button.pressed.connect(func(): _purchase_option(action))
        option_column.add_child(button)
    var close := Button.new()
    close.text = "بستن"
    close.custom_minimum_size.y = 42
    close.pressed.connect(_close_shop)
    column.add_child(close)
    shop_panel.visible = true

func _close_shop() -> void:
    if is_instance_valid(shop_panel):
        shop_panel.visible = false
    selected_business = null

func _purchase_option(action: String) -> void:
    if not is_instance_valid(player) or not is_instance_valid(selected_business):
        _close_shop()
        return
    var cost := 0
    match action:
        "paint_red", "paint_blue", "paint_black", "paint_gold": cost = 450
        "outfit_1", "outfit_2", "outfit_3", "outfit_4": cost = 180
        "hair_1", "hair_2", "hair_3": cost = 90
        "gear_1", "gear_2": cost = 300
        "snack": cost = 25
        "gym_chest", "gym_arms", "gym_legs": cost = 120
        "gym_cardio": cost = 90
        "diner_meal": cost = 45
        "diner_drink": cost = 15
        "car_sedan": cost = 3500
        "car_sports": cost = 8500
        "car_suv": cost = 6500
        "wheels": cost = 650
        "spoiler": cost = 500
        "bumper": cost = 550
        "tint": cost = 350
        "suspension": cost = 400
        "engine": cost = 900
        "turbo": cost = 1200
        "brakes": cost = 600
        "repair": cost = 0
    if action in ["gym_chest","gym_arms","gym_legs","gym_cardio"] and is_instance_valid(player):
        var training_key := action.trim_prefix("gym_")
        var training_level: int = int(player.cardio_level) if training_key == "cardio" else int(player.get("muscle_" + training_key))
        if training_level >= 5:
            _say("این بخش به حداکثر سطح رسیده است.")
            return
    if action == "repair":
        var repair_vehicle: Node = null
        for candidate in get_tree().get_nodes_in_group("drivable_vehicle"):
            if is_instance_valid(candidate) and player.global_position.distance_to(candidate.global_position) < 14.0 and candidate.has_method("repair_vehicle"):
                repair_vehicle = candidate
                break
        if repair_vehicle == null:
            _say("برای تعمیر باید خودرو را کنار تعمیرگاه بیاوری.")
            return
        cost = maxi(100, int(round((100.0 - float(repair_vehicle.vehicle_health)) * 18.0)))
        if float(repair_vehicle.vehicle_health) >= 99.5:
            _say("خودرو سالم است و نیازی به تعمیر ندارد.")
            return
    if action in ["wheels","spoiler","bumper","tint","suspension","engine","turbo","brakes"]:
        var nearby_upgrade_vehicle: Node = null
        for candidate in get_tree().get_nodes_in_group("drivable_vehicle"):
            if is_instance_valid(candidate) and player.global_position.distance_to(candidate.global_position) < 14.0 and candidate.has_method("apply_vehicle_upgrade"):
                nearby_upgrade_vehicle = candidate
                break
        if nearby_upgrade_vehicle == null:
            _say("برای ارتقای خودرو باید کنار آن باشی.")
            return
        if nearby_upgrade_vehicle.get("upgrade_parts") is Dictionary and nearby_upgrade_vehicle.upgrade_parts.has(action):
            _say("این قطعه از قبل نصب شده است.")
            return
    if cost > 0 and cash < cost:
        _say("موجودی کافی نیست.")
        return
    cash -= cost
    match action:
        "paint_red", "paint_blue", "paint_black", "paint_gold":
            var colors := {"paint_red":Color(0.82,0.08,0.06),"paint_blue":Color(0.08,0.24,0.82),"paint_black":Color(0.025,0.03,0.04),"paint_gold":Color(0.88,0.58,0.12)}
            var painted := false
            for vehicle in get_tree().get_nodes_in_group("drivable_vehicle"):
                if is_instance_valid(vehicle) and player.global_position.distance_to(vehicle.global_position) < 14.0 and vehicle.has_method("set_custom_paint"):
                    vehicle.set_custom_paint(colors[action])
                    painted = true
            if not painted:
                cash += cost
                _say("برای رنگ‌آمیزی باید کنار خودرو باشی.")
                return
            _say("رنگ خودرو تغییر کرد!")
        "outfit_1", "outfit_2", "outfit_3", "outfit_4":
            player.set_meta("outfit_variant", int(action.get_slice("_",1)))
            player.apply_outfit_variant()
            _say("لباس جدید خریداری شد.")
        "hair_1", "hair_2", "hair_3":
            player.set_meta("hair_variant", int(action.get_slice("_",1)))
            player.apply_hair_variant()
            _say("مدل مو تغییر کرد.")
        "gear_1", "gear_2":
            player.set_meta("equipment_style", int(action.get_slice("_",1)))
            _say("استایل تجهیزات تغییر کرد.")
        "snack":
            _say("خوراکی خریدی؛ سلامتی بازی بازیابی شد.")
            player.health = minf(100.0, player.health + 20.0)
            if is_instance_valid(player.mobile_hud):
                player.mobile_hud.set_health(player.health)
        "gym_chest", "gym_arms", "gym_legs":
            var muscle_key := action.trim_prefix("gym_")
            player.train_muscle(muscle_key, 1)
            _say("تمرین انجام شد؛ پیشرفت عضلانی ثبت شد.")
        "gym_cardio":
            player.train_cardio(1)
            _say("استقامتت بهتر شد.")
        "diner_meal", "diner_drink":
            player.health = minf(100.0, player.health + (45.0 if action == "diner_meal" else 15.0))
            if is_instance_valid(player.mobile_hud):
                player.mobile_hud.set_health(player.health)
            _say("سفارشت آماده شد؛ سلامتی بازی بازیابی شد.")
        "car_sedan", "car_sports", "car_suv":
            var style := "sedan" if action == "car_sedan" else ("sports" if action == "car_sports" else "suv")
            var new_car := CharacterBody3D.new()
            new_car.set_script(preload("res://scripts/vehicle_controller.gd"))
            new_car.vehicle_style = style
            new_car.position = player.global_position + player.global_transform.basis.x * 4.0 + Vector3(0,0.1,0)
            get_parent().add_child(new_car)
            _say("خودروی جدید خریداری شد و کنار نمایندگی تحویل داده شد.")
        "repair":
            for candidate in get_tree().get_nodes_in_group("drivable_vehicle"):
                if is_instance_valid(candidate) and player.global_position.distance_to(candidate.global_position) < 14.0 and candidate.has_method("repair_vehicle"):
                    candidate.repair_vehicle()
                    break
            _say("خودرو تعمیر شد؛ بدنه و سلامت به حالت کامل برگشت.")
        "wheels", "spoiler", "bumper", "tint", "suspension", "engine", "turbo", "brakes":
            var customized := false
            for vehicle in get_tree().get_nodes_in_group("drivable_vehicle"):
                if is_instance_valid(vehicle) and player.global_position.distance_to(vehicle.global_position) < 14.0 and vehicle.has_method("apply_vehicle_upgrade"):
                    vehicle.apply_vehicle_upgrade(action)
                    customized = true
                    break
            if not customized:
                cash += cost
                _say("برای ارتقای خودرو باید کنار آن باشی.")
                return
            _say("قطعه و تنظیمات خودرو ارتقا یافت!")
        "market_activity":
            var market_target := selected_business
            _close_shop()
            _begin_robbery(4.0, 350, 2, market_target)
            return
        "bank_activity":
            var bank_target := selected_business
            _close_shop()
            _begin_robbery(7.0, 1800, 3, bank_target)
            return
    _save_cash()
    _refresh_cash()
    _close_shop()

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
