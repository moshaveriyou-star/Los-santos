extends CanvasLayer
## Touch HUD for phones and tablets. Uses built-in Godot controls only.
signal jump_pressed
signal run_changed(active: bool)
signal handbrake_changed(active: bool)
signal camera_pressed
signal save_pressed
signal interact_pressed
signal activity_pressed
signal trunk_pressed
signal rear_seats_pressed
signal headlights_pressed
signal windows_pressed
signal hood_pressed
signal mirrors_pressed
var vehicle_action_buttons: Array[Button] = []

class VirtualJoystick extends Control:
    signal vector_changed(value: Vector2)
    var knob := Vector2.ZERO
    var active_index := -1
    var radius := 68.0

    func _ready() -> void:
        custom_minimum_size = Vector2(150, 150)
        mouse_filter = Control.MOUSE_FILTER_STOP

    func _gui_input(event: InputEvent) -> void:
        if event is InputEventScreenTouch:
            if event.pressed and active_index == -1:
                active_index = event.index
                _update_knob(event.position)
                accept_event()
            elif not event.pressed and event.index == active_index:
                active_index = -1
                knob = Vector2.ZERO
                vector_changed.emit(Vector2.ZERO)
                queue_redraw()
                accept_event()
        elif event is InputEventScreenDrag and event.index == active_index:
            _update_knob(event.position)
            accept_event()
        elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
            if event.pressed:
                active_index = 0
                _update_knob(event.position)
            else:
                active_index = -1
                knob = Vector2.ZERO
                vector_changed.emit(Vector2.ZERO)
                queue_redraw()
        elif event is InputEventMouseMotion and active_index == 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            _update_knob(event.position)

    func _update_knob(point: Vector2) -> void:
        var center := size * 0.5
        knob = (point - center).limit_length(radius)
        vector_changed.emit(Vector2(knob.x / radius, -knob.y / radius))
        queue_redraw()

    func _draw() -> void:
        var center := size * 0.5
        draw_circle(center, radius, Color(0.04, 0.06, 0.08, 0.42))
        draw_arc(center, radius, 0.0, TAU, 48, Color(0.8, 0.88, 0.95, 0.75), 2.0)
        draw_circle(center + knob, 27.0, Color(0.65, 0.82, 0.94, 0.72))

var joystick: VirtualJoystick
var status_label: Label
var minimap_camera: Camera3D
var minimap_target: Node3D
var speed_label: Label
var health_bar: ProgressBar
var health_text: Label
var stamina_bar: ProgressBar
var stamina_text: Label

func _ready() -> void:
    layer = 10
    _build_hud()

func setup_minimap(world: World3D, target: Node3D) -> void:
    minimap_target = target
    var frame := PanelContainer.new()
    frame.anchor_left = 1.0
    frame.anchor_right = 1.0
    frame.anchor_top = 0.02
    frame.offset_left = -174
    frame.offset_right = -14
    frame.offset_top = 68
    frame.offset_bottom = 228
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.025, 0.045, 0.06, 0.82)
    style.border_color = Color(0.72, 0.84, 0.91, 0.9)
    style.set_border_width_all(2)
    style.set_corner_radius_all(12)
    frame.add_theme_stylebox_override("panel", style)
    add_child(frame)
    var viewport_container := SubViewportContainer.new()
    viewport_container.stretch = true
    viewport_container.custom_minimum_size = Vector2(156, 156)
    frame.add_child(viewport_container)
    var map_view := SubViewport.new()
    map_view.size = Vector2i(156, 156)
    map_view.world_3d = world
    map_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    viewport_container.add_child(map_view)
    minimap_camera = Camera3D.new()
    minimap_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    minimap_camera.size = 82.0
    minimap_camera.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
    minimap_camera.current = true
    map_view.add_child(minimap_camera)
    var player_marker := Label.new()
    player_marker.text = "▲"
    player_marker.anchor_left = 0.5
    player_marker.anchor_right = 0.5
    player_marker.anchor_top = 0.5
    player_marker.anchor_bottom = 0.5
    player_marker.offset_left = -9
    player_marker.offset_right = 9
    player_marker.offset_top = -12
    player_marker.offset_bottom = 12
    player_marker.add_theme_font_size_override("font_size", 20)
    player_marker.add_theme_color_override("font_color", Color(1.0, 0.83, 0.22))
    frame.add_child(player_marker)

func _process(_delta: float) -> void:
    if is_instance_valid(minimap_camera) and is_instance_valid(minimap_target):
        minimap_camera.global_position = minimap_target.global_position + Vector3(0, 70, 0)

func set_health(value: float) -> void:
    if is_instance_valid(health_bar):
        health_bar.value = clampf(value, 0.0, 100.0)
    if is_instance_valid(health_text):
        health_text.text = "HP %d" % int(round(value))

func set_stamina(value: float) -> void:
    if is_instance_valid(stamina_bar):
        stamina_bar.value = clampf(value, 0.0, 100.0)
    if is_instance_valid(stamina_text):
        stamina_text.text = "STAMINA %d" % int(round(value))

func set_vehicle_speed(speed_mps: float) -> void:
    if is_instance_valid(speed_label):
        speed_label.text = "%03d km/h" % int(round(speed_mps * 3.6))

func _build_hud() -> void:
    joystick = VirtualJoystick.new()
    joystick.anchor_left = 0.02
    joystick.anchor_top = 1.0
    joystick.anchor_bottom = 1.0
    joystick.offset_left = 0
    joystick.offset_top = -170
    joystick.offset_right = 150
    joystick.offset_bottom = -20
    add_child(joystick)

    var jump := _make_button("پرش", Vector2(1, 1), Vector2(-105, -190), Vector2(-20, -135))
    jump.pressed.connect(func(): jump_pressed.emit())
    var run := _make_button("دویدن", Vector2(1, 1), Vector2(-205, -105), Vector2(-115, -50))
    run.button_down.connect(func(): run_changed.emit(true))
    run.button_up.connect(func(): run_changed.emit(false))
    var camera := _make_button("دوربین", Vector2(1, 0), Vector2(-115, 18), Vector2(-20, 72))
    camera.pressed.connect(func(): camera_pressed.emit())
    var save := _make_button("ذخیره", Vector2(1, 0), Vector2(-220, 18), Vector2(-125, 72))
    save.pressed.connect(func(): save_pressed.emit())
    var interact := _make_button("سوار / پیاده", Vector2(1, 1), Vector2(-220, -190), Vector2(-115, -135))
    interact.pressed.connect(func(): interact_pressed.emit())
    var activity := _make_button("فعالیت", Vector2(1, 0), Vector2(-325, 18), Vector2(-230, 72))
    activity.pressed.connect(func(): activity_pressed.emit())
    var handbrake := _make_button("ترمز دستی", Vector2(1, 1), Vector2(-325, -190), Vector2(-230, -135))
    handbrake.button_down.connect(func(): handbrake_changed.emit(true))
    handbrake.button_up.connect(func(): handbrake_changed.emit(false))
    # Compact 2-column cabin panel: stays inside narrow phone screens.
    var trunk := _make_vehicle_button("صندوق", Vector2(-174, 236), Vector2(-92, 282))
    trunk.pressed.connect(func(): trunk_pressed.emit())
    var rear_seats := _make_vehicle_button("صندلی عقب", Vector2(-88, 236), Vector2(-6, 282))
    rear_seats.pressed.connect(func(): rear_seats_pressed.emit())
    var lights := _make_vehicle_button("چراغ", Vector2(-174, 286), Vector2(-92, 332))
    lights.pressed.connect(func(): headlights_pressed.emit())
    var windows := _make_vehicle_button("شیشه‌ها", Vector2(-88, 286), Vector2(-6, 332))
    windows.pressed.connect(func(): windows_pressed.emit())
    var hood := _make_vehicle_button("کاپوت", Vector2(-174, 336), Vector2(-92, 382))
    hood.pressed.connect(func(): hood_pressed.emit())
    var mirrors := _make_vehicle_button("آینه‌ها", Vector2(-88, 336), Vector2(-6, 382))
    mirrors.pressed.connect(func(): mirrors_pressed.emit())
    vehicle_action_buttons = [trunk, rear_seats, lights, windows, hood, mirrors]
    set_vehicle_mode(false)

    health_bar = ProgressBar.new()
    health_bar.anchor_left = 0.02
    health_bar.anchor_top = 0.02
    health_bar.offset_left = 8
    health_bar.offset_top = 34
    health_bar.offset_right = 190
    health_bar.offset_bottom = 48
    health_bar.max_value = 100.0
    health_bar.value = 100.0
    health_bar.show_percentage = false
    add_child(health_bar)
    health_text = Label.new()
    health_text.text = "HP 100"
    health_text.anchor_left = 0.02
    health_text.anchor_top = 0.02
    health_text.offset_left = 8
    health_text.offset_top = 50
    health_text.offset_bottom = 76
    health_text.add_theme_font_size_override("font_size", 14)
    add_child(health_text)

    speed_label = Label.new()
    speed_label.anchor_left = 0.5
    speed_label.anchor_right = 0.5
    speed_label.anchor_top = 1.0
    speed_label.anchor_bottom = 1.0
    speed_label.offset_left = -82
    speed_label.offset_right = 82
    speed_label.offset_top = -82
    speed_label.offset_bottom = -42
    speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    speed_label.add_theme_font_size_override("font_size", 25)
    speed_label.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
    speed_label.visible = false
    add_child(speed_label)

    status_label = Label.new()
    status_label.text = "SANDBOX  •  آفلاین"
    status_label.add_theme_font_size_override("font_size", 16)
    status_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
    status_label.anchor_left = 0.02
    status_label.anchor_top = 0.02
    status_label.offset_left = 8
    status_label.offset_top = 8
    add_child(status_label)

func _make_vehicle_button(caption: String, top_left: Vector2, bottom_right: Vector2) -> Button:
    var button := _make_button(caption, Vector2(1, 0), top_left, bottom_right)
    button.add_theme_font_size_override("font_size", 12)
    button.custom_minimum_size = Vector2(0, 44)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.tooltip_text = caption
    return button

func set_vehicle_mode(active: bool, style: String = "sedan") -> void:
    for action_button in vehicle_action_buttons:
        if is_instance_valid(action_button):
            action_button.visible = active
    if not active:
        return
    # Cargo vans have no passenger rear-seat folding or conventional trunk lid.
    if vehicle_action_buttons.size() >= 2:
        vehicle_action_buttons[0].visible = style != "delivery"
        vehicle_action_buttons[1].visible = style not in ["delivery", "pickup"]

func _make_button(caption: String, anchor: Vector2, top_left: Vector2, bottom_right: Vector2) -> Button:
    var button := Button.new()
    button.text = caption
    button.anchor_left = anchor.x
    button.anchor_right = anchor.x
    button.anchor_top = anchor.y
    button.anchor_bottom = anchor.y
    button.offset_left = top_left.x
    button.offset_top = top_left.y
    button.offset_right = bottom_right.x
    button.offset_bottom = bottom_right.y
    button.add_theme_font_size_override("font_size", 16)
    button.modulate = Color(0.88, 0.94, 1.0, 0.88)
    add_child(button)
    return button
