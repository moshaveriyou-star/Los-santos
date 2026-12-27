extends Node3D
## Original procedural character rig and animation set. Replace with a licensed mocap rig later.
var player: AnimationPlayer
var rig: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var left_forearm: Node3D
var right_forearm: Node3D
var left_shin: Node3D
var right_shin: Node3D
var torso: Node3D
var head: MeshInstance3D
var hair: MeshInstance3D
var shirt_mesh: MeshInstance3D
var base_torso_scale := Vector3.ONE
var base_arm_scales := [Vector3.ONE, Vector3.ONE]

func _ready() -> void:
    _build_rig()
    _build_animations()
    play("idle")

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.78
    return m

func _capsule(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = pos
    node.material_override = _mat(color)
    parent.add_child(node)
    return node

func _build_rig() -> void:
    rig = Node3D.new()
    rig.name = "Rig"
    add_child(rig)
    torso = Node3D.new()
    torso.name = "Torso"
    torso.position.y = 1.15
    rig.add_child(torso)
    shirt_mesh = _capsule(torso, 0.29, 0.78, Vector3.ZERO, Color(0.10, 0.25, 0.32))
    head = MeshInstance3D.new()
    var hm := SphereMesh.new()
    hm.radius = 0.19
    hm.height = 0.38
    head.mesh = hm
    head.position = Vector3(0, 0.64, 0)
    head.material_override = _mat(Color(0.48, 0.31, 0.22))
    torso.add_child(head)
    hair = MeshInstance3D.new()
    var hair_mesh := SphereMesh.new()
    hair_mesh.radius = 0.195
    hair_mesh.height = 0.20
    hair.mesh = hair_mesh
    hair.position = Vector3(0, 0.77, 0)
    hair.material_override = _mat(Color(0.06, 0.05, 0.045))
    torso.add_child(hair)
    # A shaped hairline and ears give the head a more readable silhouette.
    var hairline := MeshInstance3D.new()
    var hairline_mesh := BoxMesh.new()
    hairline_mesh.size = Vector3(0.29,0.075,0.22)
    hairline.mesh = hairline_mesh
    hairline.position = Vector3(0,0.75,-0.025)
    hairline.material_override = _mat(Color(0.055,0.045,0.04))
    torso.add_child(hairline)
    for ear_x in [-0.19,0.19]:
        var ear := MeshInstance3D.new()
        var ear_mesh := SphereMesh.new()
        ear_mesh.radius = 0.045
        ear_mesh.height = 0.075
        ear.mesh = ear_mesh
        ear.position = Vector3(ear_x,0.62,0)
        ear.material_override = _mat(Color(0.45,0.28,0.20))
        torso.add_child(ear)
    var neck := MeshInstance3D.new()
    var neck_mesh := CylinderMesh.new()
    neck_mesh.top_radius = 0.09
    neck_mesh.bottom_radius = 0.11
    neck_mesh.height = 0.18
    neck.mesh = neck_mesh
    neck.position = Vector3(0,0.43,0)
    neck.material_override = _mat(Color(0.48,0.31,0.22))
    torso.add_child(neck)
    # Subtle facial features face the character's forward (-Z) direction.
    for eye_x in [-0.072,0.072]:
        var eye := MeshInstance3D.new()
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.026
        eye_mesh.height = 0.04
        eye.mesh = eye_mesh
        eye.position = Vector3(eye_x,0.67,-0.165)
        eye.material_override = _mat(Color(0.035,0.03,0.025))
        torso.add_child(eye)
    var nose := MeshInstance3D.new()
    var nose_mesh := SphereMesh.new()
    nose_mesh.radius = 0.045
    nose_mesh.height = 0.075
    nose.mesh = nose_mesh
    nose.position = Vector3(0,0.59,-0.18)
    nose.material_override = _mat(Color(0.43,0.27,0.19))
    torso.add_child(nose)
    for brow_x in [-0.072,0.072]:
        var brow := MeshInstance3D.new()
        var brow_mesh := BoxMesh.new()
        brow_mesh.size = Vector3(0.075,0.018,0.025)
        brow.mesh = brow_mesh
        brow.position = Vector3(brow_x,0.715,-0.17)
        brow.material_override = _mat(Color(0.055,0.045,0.04))
        torso.add_child(brow)
    var mouth := MeshInstance3D.new()
    var mouth_mesh := BoxMesh.new()
    mouth_mesh.size = Vector3(0.075,0.014,0.018)
    mouth.mesh = mouth_mesh
    mouth.position = Vector3(0,0.525,-0.177)
    mouth.material_override = _mat(Color(0.20,0.075,0.065))
    torso.add_child(mouth)
    # Layered clothing details: collar, belt line and front pockets.
    var collar := MeshInstance3D.new()
    var collar_mesh := BoxMesh.new()
    collar_mesh.size = Vector3(0.24,0.07,0.24)
    collar.mesh = collar_mesh
    collar.position = Vector3(0,0.365,-0.025)
    collar.material_override = _mat(Color(0.16,0.20,0.22))
    torso.add_child(collar)
    var belt := MeshInstance3D.new()
    var belt_mesh := BoxMesh.new()
    belt_mesh.size = Vector3(0.49,0.075,0.32)
    belt.mesh = belt_mesh
    belt.position = Vector3(0,-0.365,0)
    belt.material_override = _mat(Color(0.055,0.045,0.035))
    torso.add_child(belt)
    var buckle := MeshInstance3D.new()
    var buckle_mesh := BoxMesh.new()
    buckle_mesh.size = Vector3(0.09,0.075,0.035)
    buckle.mesh = buckle_mesh
    buckle.position = Vector3(0,-0.365,-0.17)
    buckle.material_override = _mat(Color(0.68,0.58,0.30))
    torso.add_child(buckle)
    for pocket_x in [-0.16,0.16]:
        var pocket := MeshInstance3D.new()
        var pocket_mesh := BoxMesh.new()
        pocket_mesh.size = Vector3(0.14,0.16,0.025)
        pocket.mesh = pocket_mesh
        pocket.position = Vector3(pocket_x,-0.02,-0.265)
        pocket.material_override = _mat(Color(0.08,0.19,0.25))
        torso.add_child(pocket)

    left_arm = _limb("LeftArm", Vector3(-0.34, 0.28, 0), 0.105, 0.62, Color(0.48, 0.31, 0.22))
    right_arm = _limb("RightArm", Vector3(0.34, 0.28, 0), 0.105, 0.62, Color(0.48, 0.31, 0.22))
    left_leg = _limb("LeftLeg", Vector3(-0.15, 0.76, 0), 0.14, 0.78, Color(0.12, 0.14, 0.18))
    right_leg = _limb("RightLeg", Vector3(0.15, 0.76, 0), 0.14, 0.78, Color(0.12, 0.14, 0.18))
    left_forearm = _add_lower_limb(left_arm, "LeftForearm", Color(0.48,0.31,0.22), 0.31, 0.105)
    right_forearm = _add_lower_limb(right_arm, "RightForearm", Color(0.48,0.31,0.22), 0.31, 0.105)
    left_shin = _add_lower_limb(left_leg, "LeftShin", Color(0.12,0.14,0.18), 0.39, 0.13)
    right_shin = _add_lower_limb(right_leg, "RightShin", Color(0.12,0.14,0.18), 0.39, 0.13)
    for arm in [left_arm,right_arm]:
        var hand := MeshInstance3D.new()
        var hand_mesh := SphereMesh.new()
        hand_mesh.radius = 0.105
        hand_mesh.height = 0.18
        hand.mesh = hand_mesh
        hand.position = Vector3(0,-0.28,0)
        hand.material_override = _mat(Color(0.48,0.31,0.22))
        (left_forearm if arm == left_arm else right_forearm).add_child(hand)
    for leg in [left_leg,right_leg]:
        var shoe := MeshInstance3D.new()
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.29,0.16,0.42)
        shoe.mesh = shoe_mesh
        shoe.position = Vector3(0,-0.42,-0.10)
        shoe.material_override = _mat(Color(0.045,0.045,0.05))
        (left_shin if leg == left_leg else right_shin).add_child(shoe)
    left_arm.position.y += 1.15
    right_arm.position.y += 1.15
    base_torso_scale = torso.scale
    base_arm_scales = [left_arm.scale, right_arm.scale]

func _add_lower_limb(parent: Node3D, label: String, color: Color, length: float, radius: float) -> Node3D:
    var pivot := Node3D.new()
    pivot.name = label
    pivot.position = Vector3(0,-0.34,0)
    parent.add_child(pivot)
    _capsule(pivot,radius,length,Vector3(0,-length*0.34,0),color)
    return pivot

func _limb(label: String, pos: Vector3, radius: float, height: float, color: Color) -> Node3D:
    var pivot := Node3D.new()
    pivot.name = label
    pivot.position = pos
    rig.add_child(pivot)
    _capsule(pivot, radius, height * 0.58, Vector3(0, -height * 0.19, 0), color)
    return pivot


func apply_outfit_variant(index: int) -> void:
    if not is_instance_valid(shirt_mesh):
        return
    var palette := [Color(0.10,0.25,0.32), Color(0.12,0.36,0.22), Color(0.42,0.12,0.16), Color(0.18,0.20,0.48), Color(0.48,0.39,0.16), Color(0.12,0.12,0.14)]
    var material := _mat(palette[posmod(index, palette.size())])
    shirt_mesh.material_override = material
    left_arm.get_child(0).material_override = material
    right_arm.get_child(0).material_override = material
    left_forearm.get_child(0).material_override = material
    right_forearm.get_child(0).material_override = material
    var pants_palette := [Color(0.12,0.14,0.18), Color(0.28,0.22,0.16), Color(0.16,0.22,0.28), Color(0.08,0.08,0.09)]
    var pants_material := _mat(pants_palette[posmod(index, pants_palette.size())])
    left_leg.get_child(0).material_override = pants_material
    right_leg.get_child(0).material_override = pants_material
    left_shin.get_child(0).material_override = pants_material
    right_shin.get_child(0).material_override = pants_material

func apply_muscle_levels(chest_level: int, arm_level: int, leg_level: int) -> void:
    var chest_factor := 1.0 + clampf(float(chest_level), 0.0, 5.0) * 0.055
    var arm_factor := 1.0 + clampf(float(arm_level), 0.0, 5.0) * 0.075
    var leg_factor := 1.0 + clampf(float(leg_level), 0.0, 5.0) * 0.06
    if is_instance_valid(shirt_mesh):
        shirt_mesh.scale = Vector3(chest_factor, 1.0, chest_factor)
    if is_instance_valid(left_arm) and left_arm.get_child_count() > 0:
        left_arm.get_child(0).scale = Vector3(arm_factor, 1.0, arm_factor)
        left_forearm.get_child(0).scale = Vector3(arm_factor,1.0,arm_factor)
    if is_instance_valid(right_arm) and right_arm.get_child_count() > 0:
        right_arm.get_child(0).scale = Vector3(arm_factor, 1.0, arm_factor)
        right_forearm.get_child(0).scale = Vector3(arm_factor,1.0,arm_factor)
    if is_instance_valid(left_leg) and left_leg.get_child_count() > 0:
        left_leg.get_child(0).scale = Vector3(leg_factor, 1.0, leg_factor)
        left_shin.get_child(0).scale = Vector3(leg_factor,1.0,leg_factor)
    if is_instance_valid(right_leg) and right_leg.get_child_count() > 0:
        right_leg.get_child(0).scale = Vector3(leg_factor, 1.0, leg_factor)
        right_shin.get_child(0).scale = Vector3(leg_factor,1.0,leg_factor)

func apply_hair_variant(index: int) -> void:
    if not is_instance_valid(hair):
        return
    var palette := [Color(0.06,0.05,0.045), Color(0.20,0.10,0.04), Color(0.32,0.25,0.16), Color(0.04,0.04,0.05)]
    hair.material_override = _mat(palette[posmod(index, palette.size())])
    var mesh := SphereMesh.new()
    mesh.radius = 0.17 if index % 3 == 1 else 0.195
    mesh.height = 0.13 if index % 3 == 1 else 0.20
    hair.mesh = mesh

func _build_animations() -> void:
    player = AnimationPlayer.new()
    player.name = "AnimationPlayer"
    add_child(player)
    var library := AnimationLibrary.new()
    for clip in ["idle", "walk", "run", "jump", "fall", "land", "hit", "enter_vehicle", "exit_vehicle", "enter_helicopter", "exit_helicopter", "enter_jet", "exit_jet", "enter_plane", "exit_plane", "enter_boat", "exit_boat", "drive", "workout_chest", "workout_arms", "workout_legs", "workout_cardio"]:
        library.add_animation(clip, _make_clip(clip))
    player.add_animation_library("", library)

func _make_clip(clip: String) -> Animation:
    var a := Animation.new()
    var duration := 1.0
    if clip == "jump": duration = 0.72
    elif clip == "fall": duration = 0.8
    elif clip == "land": duration = 0.42
    elif clip == "hit": duration = 0.48
    a.length = duration
    a.loop_mode = Animation.LOOP_LINEAR if clip in ["idle", "walk", "run", "fall", "drive", "workout_chest", "workout_arms", "workout_legs", "workout_cardio"] else Animation.LOOP_NONE
    var paths := {
        "LeftArm": NodePath("Rig/LeftArm:rotation"),
        "RightArm": NodePath("Rig/RightArm:rotation"),
        "LeftLeg": NodePath("Rig/LeftLeg:rotation"),
        "RightLeg": NodePath("Rig/RightLeg:rotation"),
        "LeftForearm": NodePath("Rig/LeftArm/LeftForearm:rotation"),
        "RightForearm": NodePath("Rig/RightArm/RightForearm:rotation"),
        "LeftShin": NodePath("Rig/LeftLeg/LeftShin:rotation"),
        "RightShin": NodePath("Rig/RightLeg/RightShin:rotation"),
        "Torso": NodePath("Rig/Torso:rotation")
    }
    var amplitude := 0.0
    if clip == "walk": amplitude = 0.52
    elif clip == "run": amplitude = 0.95
    for key in paths:
        var idx := a.add_track(Animation.TYPE_VALUE)
        a.track_set_path(idx, paths[key])
        var base := Vector3.ZERO
        var swing := amplitude
        if key == "LeftArm" or key == "RightArm":
            swing *= -0.75
        elif key in ["LeftForearm","RightForearm"]:
            swing = amplitude * 0.22
        elif key in ["LeftShin","RightShin"]:
            swing = amplitude * 0.58
        if clip in ["walk", "run"]:
            if key == "Torso":
                swing = 0.07 if clip == "run" else 0.035
            var sign := -1.0 if key in ["LeftArm", "RightLeg","LeftForearm","RightShin"] else 1.0
            a.track_insert_key(idx, 0.0, base + Vector3(swing * sign, 0, 0))
            a.track_insert_key(idx, 0.5, base - Vector3(swing * sign, 0, 0))
            a.track_insert_key(idx, 1.0, base + Vector3(swing * sign, 0, 0))
        elif clip == "idle":
            a.track_insert_key(idx, 0.0, Vector3.ZERO)
            a.track_insert_key(idx, 0.5, Vector3(0.025 if key == "Torso" else 0.01, 0, 0))
            a.track_insert_key(idx, 1.0, Vector3.ZERO)
        elif clip == "jump":
            var pose := Vector3(-0.55, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.45, 0, 0)
            a.track_insert_key(idx, 0.0, Vector3.ZERO)
            a.track_insert_key(idx, 0.35, pose)
            a.track_insert_key(idx, 1.0, pose * 0.35)
        elif clip == "fall":
            var pose := Vector3(-1.18, 0, 0.22 if key == "LeftArm" else -0.22) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.18, 0, 0)
            if key == "Torso":
                pose = Vector3(-0.16, 0, 0)
            elif "Shin" in String(key):
                pose = Vector3(0.28, 0, 0)
            a.track_insert_key(idx, 0.0, pose * 0.82)
            a.track_insert_key(idx, 0.4, pose)
            a.track_insert_key(idx, 0.8, pose * 0.82)
        elif clip == "land":
            var crouch := Vector3(-0.62, 0, 0) if "Leg" in String(key) else Vector3(0.82, 0, 0)
            if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"]:
                crouch = Vector3(-0.78, 0, 0)
            elif "Forearm" in String(key):
                crouch = Vector3(-0.22, 0, 0)
            elif key == "Torso":
                crouch = Vector3(0.20, 0, 0)
            a.track_insert_key(idx, 0.0, Vector3.ZERO)
            a.track_insert_key(idx, 0.12, crouch)
            a.track_insert_key(idx, 0.42, Vector3.ZERO)
        elif clip == "hit":
            var recoil := Vector3(0.52, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(-0.18, 0, 0)
            if key == "Torso":
                recoil = Vector3(0.28, 0, 0)
            a.track_insert_key(idx, 0.0, Vector3.ZERO)
            a.track_insert_key(idx, 0.10, recoil)
            a.track_insert_key(idx, 0.48, Vector3.ZERO)
        elif clip == "drive":
            var pose := Vector3.ZERO
            if key in ["LeftArm", "RightArm"]:
                pose = Vector3(-1.05, 0.0, 0.0)
            elif key in ["LeftForearm", "RightForearm"]:
                pose = Vector3(-0.72, 0.0, 0.0)
            elif key in ["LeftLeg", "RightLeg"]:
                pose = Vector3(-1.08, 0.0, 0.0)
            elif key in ["LeftShin", "RightShin"]:
                pose = Vector3(1.02, 0.0, 0.0)
            elif key == "Torso":
                pose = Vector3(-0.055, 0.0, 0.0)
            a.track_insert_key(idx, 0.0, pose)
            a.track_insert_key(idx, 1.0, pose)
        elif clip.begins_with("workout_"):
            var pose := Vector3(-1.15, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.25, 0, 0)
            if clip == "workout_chest" and key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"]:
                pose = Vector3(-1.45, 0, 0)
            elif clip == "workout_arms" and key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"]:
                pose = Vector3(-1.25, 0, 0)
            elif clip == "workout_legs" and "Leg" in String(key):
                pose = Vector3(0.72, 0, 0)
            elif clip == "workout_cardio":
                pose = Vector3(-0.48, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.52, 0, 0)
            a.track_insert_key(idx, 0.0, Vector3.ZERO)
            a.track_insert_key(idx, 0.25, pose)
            a.track_insert_key(idx, 0.5, Vector3.ZERO)
            a.track_insert_key(idx, 0.75, pose)
            a.track_insert_key(idx, 1.0, Vector3.ZERO)
        elif clip == "enter_vehicle" or clip.begins_with("enter_"):
            var pose := Vector3(-0.9, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.75, 0, 0)
            if clip == "enter_helicopter": pose = Vector3(-1.15, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.95, 0, 0)
            elif clip == "enter_jet" or clip == "enter_plane": pose = Vector3(-0.8, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.9, 0, 0)
            elif clip == "enter_boat": pose = Vector3(-0.7, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.5, 0, 0)
            a.track_insert_key(idx, 0.0, Vector3.ZERO)
            a.track_insert_key(idx, 0.35, pose)
            a.track_insert_key(idx, 0.8, pose * 0.55)
            a.track_insert_key(idx, 1.0, Vector3.ZERO)
        elif clip == "exit_vehicle" or clip.begins_with("exit_"):
            var pose := Vector3(-0.65, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.55, 0, 0)
            if clip == "exit_helicopter" or clip == "exit_jet" or clip == "exit_plane": pose = Vector3(-1.0, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.8, 0, 0)
            elif clip == "exit_boat": pose = Vector3(-0.75, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3(0.6, 0, 0)
            a.track_insert_key(idx, 0.0, pose * 0.5)
            a.track_insert_key(idx, 0.65, pose)
            a.track_insert_key(idx, 1.0, Vector3.ZERO)
        else:
            var pose := Vector3(0.15, 0, 0) if key in ["LeftArm", "RightArm", "LeftForearm", "RightForearm"] else Vector3.ZERO
            a.track_insert_key(idx, 0.0, pose)
            a.track_insert_key(idx, 1.0, pose)
    return a

func play(clip: String, custom_blend: float = 0.12) -> void:
    if is_instance_valid(player) and player.has_animation(clip) and player.current_animation != clip:
        player.play(clip, custom_blend)

func is_playing(clip: String) -> bool:
    return is_instance_valid(player) and player.current_animation == clip and player.is_playing()
