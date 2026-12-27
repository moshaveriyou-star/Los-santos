extends CharacterBody3D
## Original placeholder protagonist with keyboard, mouse, and mobile touch controls.

@export var walk_speed := 5.0
@export var run_speed := 8.0
@export var jump_velocity := 4.5
@export var mouse_sensitivity := 0.0025

var first_person := false
var camera_pivot: Node3D
var camera: Camera3D
var mobile_hud: CanvasLayer
var mobile_move := Vector2.ZERO
var mobile_running := false
var mobile_handbrake := false
var current_vehicle: Variant
var wanted_system: Node
var in_vehicle_transition := false
var saved_collision_layer := 1
var saved_collision_mask := 1
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var health := 100.0
var is_dead := false
var death_layer: CanvasLayer
var death_overlay: ColorRect
var respawn_button: Button
var death_audio: AudioStreamPlayer
var death_original_time_scale := 1.0
var damage_cooldown := 0.0
var muscle_chest := 0
var muscle_arms := 0
var muscle_legs := 0
var cardio_level := 0
var stamina := 100.0
var stamina_regen := 18.0
var training_timer := 0.0
var was_on_floor := false
var impact_reaction_cooldown := 0.0
var camera_default_fov := 75.0

func _ready() -> void:
    add_to_group("player")
    _build_character()
    _setup_mobile_hud()
    _setup_death_screen()
    _load_game()
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.82
    return mat

func _part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color) -> void:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.position = pos
    instance.material_override = _material(color)
    parent.add_child(instance)

func _capsule(radius: float, height: float) -> CapsuleMesh:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    return mesh

func _build_character() -> void:
    var animator := preload("res://scripts/character_animator.gd").new()
    animator.name = "CharacterAnimator"
    add_child(animator)
    set_meta("animator", animator)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.34
    shape.height = 1.85
    collision.shape = shape
    collision.position.y = 0.93
    add_child(collision)

    camera_pivot = Node3D.new()
    camera_pivot.position.y = 1.58
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 0.25, 4.3)
    camera.current = true
    camera_pivot.add_child(camera)

func _setup_mobile_hud() -> void:
    mobile_hud = preload("res://scripts/mobile_hud.gd").new()
    get_tree().root.add_child(mobile_hud)
    mobile_hud.setup_minimap(get_world_3d(), self)
    mobile_hud.joystick.vector_changed.connect(func(value: Vector2): mobile_move = value)
    mobile_hud.jump_pressed.connect(_jump)
    mobile_hud.handbrake_changed.connect(func(active: bool):
        mobile_handbrake = active
        if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.has_method("set_mobile_handbrake"):
            current_vehicle.set_mobile_handbrake(active))
    mobile_hud.run_changed.connect(func(active: bool):
        mobile_running = active
        if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.has_method("set_vertical_input"):
            current_vehicle.set_vertical_input(1.0 if active else 0.0))
    mobile_hud.camera_pressed.connect(toggle_camera)
    mobile_hud.interact_pressed.connect(_toggle_vehicle)
    mobile_hud.activity_pressed.connect(_toggle_optional_activity)
    mobile_hud.trunk_pressed.connect(func():
        if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.has_method("mobile_toggle_trunk"):
            current_vehicle.mobile_toggle_trunk())
    mobile_hud.rear_seats_pressed.connect(func():
        if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.has_method("mobile_toggle_rear_seats"):
            current_vehicle.mobile_toggle_rear_seats())
    mobile_hud.headlights_pressed.connect(func():
        if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.has_method("mobile_toggle_headlights"):
            current_vehicle.mobile_toggle_headlights())
    mobile_hud.windows_pressed.connect(func():
        if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.has_method("mobile_toggle_windows"):
            current_vehicle.mobile_toggle_windows())
    mobile_hud.hood_pressed.connect(func():
        if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.has_method("mobile_toggle_hood"):
            current_vehicle.mobile_toggle_hood())
    mobile_hud.mirrors_pressed.connect(func():
        if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.has_method("mobile_toggle_mirrors"):
            current_vehicle.mobile_toggle_mirrors())
    mobile_hud.save_pressed.connect(_save_game)

func _setup_death_screen() -> void:
    death_layer = CanvasLayer.new()
    death_layer.layer = 30
    get_tree().root.add_child.call_deferred(death_layer)
    var shader := Shader.new()
    shader.code = "shader_type canvas_item; uniform sampler2D screen_texture : hint_screen_texture, filter_linear; uniform float amount : hint_range(0.0, 1.0) = 0.0; void fragment(){ vec4 c = texture(screen_texture, SCREEN_UV); float g = dot(c.rgb, vec3(0.299,0.587,0.114)); COLOR = vec4(mix(c.rgb, vec3(g), amount), c.a); }"
    var material := ShaderMaterial.new()
    material.shader = shader
    material.set_shader_parameter("amount", 0.0)
    death_overlay = ColorRect.new()
    death_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    death_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    death_overlay.material = material
    death_overlay.color = Color(0.04, 0.04, 0.05, 0.0)
    death_layer.add_child(death_overlay)
    var title := Label.new()
    title.text = "YOU ARE DOWN"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.anchor_left = 0.0
    title.anchor_right = 1.0
    title.anchor_top = 0.43
    title.anchor_bottom = 0.43
    title.add_theme_font_size_override("font_size", 34)
    death_overlay.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "در بیمارستان به هوش می‌آیی"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.anchor_left = 0.0
    subtitle.anchor_right = 1.0
    subtitle.anchor_top = 0.51
    subtitle.anchor_bottom = 0.51
    subtitle.add_theme_font_size_override("font_size", 20)
    death_overlay.add_child(subtitle)
    respawn_button = Button.new()
    respawn_button.text = "بازگشت به بیمارستان"
    respawn_button.anchor_left = 0.5
    respawn_button.anchor_right = 0.5
    respawn_button.anchor_top = 0.66
    respawn_button.anchor_bottom = 0.66
    respawn_button.offset_left = -125
    respawn_button.offset_right = 125
    respawn_button.offset_bottom = 58
    respawn_button.pressed.connect(respawn_at_hospital)
    death_overlay.add_child(respawn_button)
    death_overlay.visible = false
    death_audio = AudioStreamPlayer.new()
    death_audio.volume_db = -16.0
    death_audio.stream = _make_death_music()
    death_layer.add_child(death_audio)

func _make_death_music() -> AudioStreamWAV:
    var stream := AudioStreamWAV.new()
    stream.mix_rate = 22050
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    var count := 22050 * 7
    var data := PackedByteArray()
    data.resize(count * 2)
    var notes := [196.0, 246.94, 293.66, 246.94, 174.61, 220.0, 261.63]
    for i in range(count):
        var t := float(i) / 22050.0
        var local_t := fposmod(t, 1.0)
        var envelope := minf(1.0, local_t * 5.0) * (1.0 - pow(local_t, 3.0) * 0.75)
        var frequency: float = notes[int(t) % notes.size()]
        var tone := sin(TAU * frequency * t) * 0.62 + sin(TAU * frequency * 0.5 * t) * 0.22
        data.encode_s16(i * 2, int(clampf(tone * envelope * 0.10, -1.0, 1.0) * 32767.0))
    stream.data = data
    return stream

func take_damage(amount: float) -> void:
    if is_dead or amount <= 0.0:
        return
    health = maxf(0.0, health - amount)
    mobile_hud.set_health(health)
    if health <= 0.0:
        die()

func die() -> void:
    if is_dead:
        return
    is_dead = true
    in_vehicle_transition = false
    mobile_move = Vector2.ZERO
    mobile_running = false
    if current_vehicle != null and is_instance_valid(current_vehicle):
        current_vehicle.exit()
        current_vehicle = null
    visible = true
    collision_layer = saved_collision_layer
    collision_mask = saved_collision_mask
    velocity = Vector3.ZERO
    death_original_time_scale = Engine.time_scale
    Engine.time_scale = 0.24
    death_audio.play()
    death_overlay.visible = true
    death_overlay.color.a = 0.0
    (death_overlay.material as ShaderMaterial).set_shader_parameter("amount", 1.0)
    respawn_button.visible = false
    var tween := create_tween()
    tween.tween_property(death_overlay, "color:a", 0.84, 2.4).set_trans(Tween.TRANS_SINE)
    await get_tree().create_timer(2.6, true, false, true).timeout
    if is_inside_tree() and is_dead:
        respawn_button.visible = true

func respawn_at_hospital() -> void:
    if not is_dead:
        return
    Engine.time_scale = death_original_time_scale
    var spawn := Vector3(140.0, 0.1, 20.0)
    var markers := get_tree().get_nodes_in_group("hospital_spawn")
    if not markers.is_empty() and is_instance_valid(markers[0]):
        spawn = markers[0].global_position
    global_position = spawn
    rotation.y = PI
    velocity = Vector3.ZERO
    health = 100.0
    mobile_hud.set_health(health)
    is_dead = false
    if is_instance_valid(wanted_system):
        wanted_system.clear_wanted_level()
    death_audio.stop()
    death_overlay.visible = false
    (death_overlay.material as ShaderMaterial).set_shader_parameter("amount", 0.0)
    _save_game()

func _toggle_optional_activity() -> void:
    for manager in get_tree().get_nodes_in_group("mission_manager"):
        if manager.has_method("toggle_optional_activity"):
            manager.toggle_optional_activity()

func apply_outfit_variant() -> void:
    var animator: Node = get_meta("animator")
    if animator.has_method("apply_outfit_variant"):
        animator.apply_outfit_variant(int(get_meta("outfit_variant", 0)))

func train_muscle(group_name: String, amount: int = 1) -> void:
    match group_name:
        "chest": muscle_chest = mini(5, muscle_chest + amount)
        "arms": muscle_arms = mini(5, muscle_arms + amount)
        "legs": muscle_legs = mini(5, muscle_legs + amount)
    _apply_muscle_visuals()
    training_timer = 2.4
    velocity = Vector3.ZERO
    var animator: Node = get_meta("animator")
    if animator.has_method("play"):
        animator.play("workout_" + group_name)
    _save_game()

func train_cardio(amount: int = 1) -> void:
    cardio_level = mini(5, cardio_level + amount)
    stamina = 100.0
    stamina_regen = 18.0 + float(cardio_level) * 3.0
    training_timer = 2.4
    velocity = Vector3.ZERO
    var animator: Node = get_meta("animator")
    if animator.has_method("play"):
        animator.play("workout_cardio")
    _save_game()

func _apply_muscle_visuals() -> void:
    var animator: Node = get_meta("animator")
    if animator.has_method("apply_muscle_levels"):
        animator.apply_muscle_levels(muscle_chest, muscle_arms, muscle_legs)

func apply_hair_variant() -> void:
    var animator: Node = get_meta("animator")
    if animator.has_method("apply_hair_variant"):
        animator.apply_hair_variant(int(get_meta("hair_variant", 0)))

func _apply_look(relative: Vector2) -> void:
    rotate_y(-relative.x * mouse_sensitivity)
    camera_pivot.rotate_x(-relative.y * mouse_sensitivity)
    camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -1.2, 1.2)

func _toggle_vehicle() -> void:
    if in_vehicle_transition:
        return
    if current_vehicle == null or not is_instance_valid(current_vehicle):
        for manager in get_tree().get_nodes_in_group("business_manager"):
            if manager.has_method("interact_nearby") and manager.interact_nearby(self):
                return
    var animator: Node = get_meta("animator")
    if current_vehicle != null and is_instance_valid(current_vehicle):
        var vehicle: Node3D = current_vehicle
        var kind := String(vehicle.call("boarding_kind")) if vehicle.has_method("boarding_kind") else "vehicle"
        in_vehicle_transition = true
        animator.play("exit_" + kind if kind in ["helicopter", "jet", "plane", "boat"] else "exit_vehicle")
        if vehicle.has_method("animate_door"):
            vehicle.animate_door(true)
        await get_tree().create_timer(0.95).timeout
        var exit_position: Vector3
        if vehicle.has_method("exit_offset"):
            exit_position = vehicle.global_position + vehicle.call("exit_offset")
        else:
            exit_position = vehicle.global_position - vehicle.global_transform.basis.x * 2.2 + Vector3.UP * 0.2
        vehicle.exit()
        current_vehicle = null
        mobile_handbrake = false
        collision_layer = saved_collision_layer
        collision_mask = saved_collision_mask
        visible = true
        global_position = exit_position
        rotation.y = vehicle.global_rotation.y
        velocity = Vector3.ZERO
        in_vehicle_transition = false
        if vehicle.has_method("animate_door"):
            vehicle.animate_door(false)
        animator.play("idle")
        return

    var nearest: Node3D
    var nearest_distance := 6.0
    for candidate in get_tree().get_nodes_in_group("drivable_vehicle"):
        if not is_instance_valid(candidate):
            continue
        var distance := global_position.distance_to(candidate.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = candidate
    if nearest == null:
        return
    current_vehicle = nearest
    if is_instance_valid(wanted_system):
        wanted_system.add_attention(1)
    in_vehicle_transition = true
    saved_collision_layer = collision_layer
    saved_collision_mask = collision_mask
    var kind := String(nearest.call("boarding_kind")) if nearest.has_method("boarding_kind") else "vehicle"
    animator.play("enter_" + kind if kind in ["helicopter", "jet", "plane", "boat"] else "enter_vehicle")
    if nearest.has_method("animate_door"):
        nearest.animate_door(true)
    var offset := Vector3(-1.15, 0.05, 0.0)
    if nearest.has_method("boarding_offset"):
        offset = nearest.call("boarding_offset")
    var target := nearest.global_position + nearest.global_transform.basis * offset
    var tween := create_tween()
    tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tween.tween_property(self, "global_position", target, 0.62)
    tween.parallel().tween_property(self, "global_rotation:y", nearest.global_rotation.y, 0.38)
    await tween.finished
    await get_tree().create_timer(0.38).timeout
    collision_layer = 0
    collision_mask = 0
    nearest.enter(self)
    visible = true
    in_vehicle_transition = false
    if nearest.has_method("animate_door"):
        nearest.animate_door(false)

func _jump() -> void:
    if is_on_floor():
        velocity.y = jump_velocity
        var animator: Node = get_meta("animator")
        animator.play("jump")

func _unhandled_input(event: InputEvent) -> void:
    if Input.is_action_just_pressed("mission_toggle"):
        _toggle_optional_activity()
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _apply_look(event.relative)
    elif event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
        _apply_look(event.relative * 1.6)
    if is_dead and event is InputEventKey and event.pressed and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_E]:
        respawn_at_hospital()
        return
    if is_dead:
        return
    if event.is_action_pressed("toggle_camera"):
        toggle_camera()
    if event.is_action_pressed("interact"):
        _toggle_vehicle()
    if event.is_action_pressed("mission_toggle"):
        _toggle_optional_activity()
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_F5:
            _save_game()
        elif event.keycode == KEY_F9:
            _load_game()
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
        _save_game()

func _collect_vehicle_state() -> Array:
    var saved: Array = []
    for vehicle in get_tree().get_nodes_in_group("drivable_vehicle"):
        if not is_instance_valid(vehicle):
            continue
        var style_value: Variant = vehicle.get("vehicle_style")
        var kind_value: Variant = vehicle.get("vehicle_kind")
        if style_value == null and kind_value == null:
            continue
        var vehicle_type := String(style_value) if style_value != null else String(kind_value)
        var color: Color = vehicle.get("body_color") if vehicle.get("body_color") is Color else Color.WHITE
        saved.append({
            "type": vehicle_type,
            "position": [vehicle.global_position.x, vehicle.global_position.y, vehicle.global_position.z],
            "rotation_y": vehicle.global_rotation.y,
            "health": float(vehicle.get("vehicle_health")) if vehicle.get("vehicle_health") != null else 100.0,
            "color": [color.r, color.g, color.b, color.a]
        })
    return saved

func _restore_vehicle_state(saved: Array) -> void:
    var vehicles: Array = []
    for vehicle in get_tree().get_nodes_in_group("drivable_vehicle"):
        if is_instance_valid(vehicle) and (vehicle.get("vehicle_style") != null or vehicle.get("vehicle_kind") != null):
            vehicles.append(vehicle)
    var count := mini(vehicles.size(), saved.size())
    for index in range(count):
        var state: Variant = saved[index]
        var vehicle: Node3D = vehicles[index]
        if not state is Dictionary:
            continue
        var vehicle_type := String(vehicle.get("vehicle_style")) if vehicle.get("vehicle_style") != null else String(vehicle.get("vehicle_kind"))
        if String(state.get("type", state.get("style", ""))) != vehicle_type:
            continue
        var position_data: Variant = state.get("position", [])
        if position_data is Array and position_data.size() == 3:
            vehicle.global_position = Vector3(float(position_data[0]), float(position_data[1]), float(position_data[2]))
        vehicle.global_rotation.y = float(state.get("rotation_y", vehicle.global_rotation.y))
        if vehicle.get("vehicle_health") != null:
            vehicle.set("vehicle_health", clampf(float(state.get("health", 100.0)), 0.0, 100.0))
        var color_data: Variant = state.get("color", [])
        if color_data is Array and color_data.size() == 4 and vehicle.get("body_color") != null:
            var restored_color := Color(float(color_data[0]), float(color_data[1]), float(color_data[2]), float(color_data[3]))
            vehicle.set("body_color", restored_color)
            if vehicle.get("paintable_body") is MeshInstance3D:
                var paint_mesh := vehicle.get("paintable_body") as MeshInstance3D
                if paint_mesh.material_override is StandardMaterial3D:
                    var paint_material := (paint_mesh.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
                    paint_material.albedo_color = restored_color
                    paint_mesh.material_override = paint_material

func _save_game() -> void:
    var data := {
        "version": 1,
        "position": [global_position.x, global_position.y, global_position.z],
        "rotation_y": rotation.y,
        "first_person": first_person,
        "outfit_variant": int(get_meta("outfit_variant", 0)),
        "hair_variant": int(get_meta("hair_variant", 0)),
        "muscle_chest": muscle_chest,
        "muscle_arms": muscle_arms,
        "muscle_legs": muscle_legs,
        "cardio_level": cardio_level,
        "vehicles": _collect_vehicle_state()
    }
    var file := FileAccess.open("user://sandbox_save.json", FileAccess.WRITE)
    if file == null:
        push_warning("Could not open local save file for writing.")
        return
    file.store_string(JSON.stringify(data))
    file.close()

func _load_game() -> void:
    if not FileAccess.file_exists("user://sandbox_save.json"):
        return
    var file := FileAccess.open("user://sandbox_save.json", FileAccess.READ)
    if file == null:
        push_warning("Could not open local save file.")
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY:
        push_warning("Save file is invalid; starting a new session.")
        return
    var saved_vehicles: Variant = parsed.get("vehicles", [])
    if saved_vehicles is Array:
        call_deferred("_restore_vehicle_state", saved_vehicles)
    var saved_position: Variant = parsed.get("position", [])
    if saved_position is Array and saved_position.size() == 3:
        global_position = Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
    rotation.y = float(parsed.get("rotation_y", rotation.y))
    first_person = bool(parsed.get("first_person", false))
    set_meta("outfit_variant", int(parsed.get("outfit_variant", 0)))
    set_meta("hair_variant", int(parsed.get("hair_variant", 0)))
    muscle_chest = clampi(int(parsed.get("muscle_chest", 0)), 0, 5)
    muscle_arms = clampi(int(parsed.get("muscle_arms", 0)), 0, 5)
    muscle_legs = clampi(int(parsed.get("muscle_legs", 0)), 0, 5)
    cardio_level = clampi(int(parsed.get("cardio_level", 0)), 0, 5)
    stamina_regen = 18.0 + float(cardio_level) * 3.0
    apply_outfit_variant()
    apply_hair_variant()
    _apply_muscle_visuals()
    if is_instance_valid(camera):
        camera.position = Vector3(0, 0.05, 0) if first_person else Vector3(0, 0.25, 4.3)

func toggle_camera() -> void:
    first_person = not first_person
    camera.position = Vector3(0, 0.05, 0) if first_person else Vector3(0, 0.25, 4.3)

func _physics_process(delta: float) -> void:
    damage_cooldown = maxf(0.0, damage_cooldown - delta)
    impact_reaction_cooldown = maxf(0.0, impact_reaction_cooldown - delta)
    if is_dead:
        velocity = Vector3.ZERO
        return
    if training_timer > 0.0:
        training_timer = maxf(0.0, training_timer - delta)
        velocity = Vector3.ZERO
        move_and_slide()
        mobile_hud.set_stamina(stamina)
        return
    if global_position.y < -18.0:
        die()
        return
    var animator: Node = get_meta("animator")
    if in_vehicle_transition:
        return
    if current_vehicle != null and is_instance_valid(current_vehicle):
        var active_vehicle_style := "sedan"
        if current_vehicle.get("vehicle_style") != null:
            active_vehicle_style = String(current_vehicle.get("vehicle_style"))
        elif current_vehicle.get("vehicle_kind") != null:
            active_vehicle_style = String(current_vehicle.get("vehicle_kind"))
        mobile_hud.set_vehicle_mode(true, active_vehicle_style)
        current_vehicle.set_mobile_input(mobile_move)
        if current_vehicle.has_method("set_mobile_handbrake"):
            current_vehicle.set_mobile_handbrake(mobile_handbrake)
        mobile_hud.speed_label.visible = true
        var vehicle_speed: float = current_vehicle.velocity.length()
        mobile_hud.set_vehicle_speed(vehicle_speed)
        var camera_target := Vector3(0.0, 0.04, -0.14) if first_person else Vector3(0.0, 0.72, 6.8)
        camera.position = camera.position.lerp(camera_target, minf(delta * 4.8, 1.0))
        var speed_fov := camera_default_fov + clampf(vehicle_speed / 34.0, 0.0, 1.0) * 7.0
        camera.fov = lerpf(camera.fov, speed_fov, minf(delta * 2.4, 1.0))
        animator.play("drive")
        return
    mobile_hud.speed_label.visible = false
    mobile_hud.set_vehicle_mode(false)
    var foot_camera_target := Vector3(0.0, 0.05, 0.0) if first_person else Vector3(0.0, 0.25, 4.3)
    camera.position = camera.position.lerp(foot_camera_target, minf(delta * 5.0, 1.0))
    camera.fov = lerpf(camera.fov, camera_default_fov, minf(delta * 3.0, 1.0))
    mobile_hud.set_stamina(stamina)
    was_on_floor = is_on_floor()
    if not was_on_floor:
        velocity.y -= gravity * delta
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity
        animator.play("jump")

    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if mobile_move.length() > 0.12:
        input_dir = mobile_move
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    if direction.length() > 0.01:
        var animator_root: Node3D = get_meta("animator")
        var facing_angle := atan2(-input_dir.x, -input_dir.y)
        animator_root.rotation.y = rotate_toward(animator_root.rotation.y, facing_angle, 10.0 * delta)
    var running := Input.is_key_pressed(KEY_SHIFT) or mobile_running
    var current_speed := run_speed if running and stamina > 1.0 else walk_speed
    if running and direction.length() > 0.01:
        stamina = maxf(0.0, stamina - (13.0 - float(cardio_level) * 1.2) * delta)
    else:
        stamina = minf(100.0, stamina + stamina_regen * delta)
    if not was_on_floor and velocity.y < -1.0 and not animator.is_playing("jump") and not animator.is_playing("land"):
        animator.play("fall")
    if direction.length() > 0.01:
        velocity.x = direction.x * current_speed
        velocity.z = direction.z * current_speed
        if is_on_floor() and not animator.is_playing("jump") and not animator.is_playing("land"):
            animator.play("run" if running else "walk")
    else:
        velocity.x = move_toward(velocity.x, 0, walk_speed * 5 * delta)
        velocity.z = move_toward(velocity.z, 0, walk_speed * 5 * delta)
        if is_on_floor() and not animator.is_playing("jump") and not animator.is_playing("land"):
            animator.play("idle")
    var incoming_velocity := velocity
    move_and_slide()
    if not was_on_floor and is_on_floor():
        animator.play("land", 0.06)
    if damage_cooldown <= 0.0:
        for collision_index in range(get_slide_collision_count()):
            var hit := get_slide_collision(collision_index)
            var collider := hit.get_collider()
            var impact_speed := maxf(0.0, -incoming_velocity.dot(hit.get_normal()))
            var vehicle_hit: bool = collider is Node and collider.is_in_group("drivable_vehicle")
            var hard_world_hit := impact_speed > 9.0
            if (vehicle_hit and impact_speed > 4.0) or hard_world_hit:
                take_damage(clampf(impact_speed * (2.0 if vehicle_hit else 1.15), 8.0, 42.0))
                velocity += hit.get_normal() * minf(impact_speed * 0.22, 3.5)
                if impact_reaction_cooldown <= 0.0:
                    animator.play("hit", 0.06)
                    impact_reaction_cooldown = 0.5
                damage_cooldown = 1.0
                break
