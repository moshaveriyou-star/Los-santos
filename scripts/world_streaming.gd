extends Node
## Distance-based activation for mobile-friendly ambient simulation.
## Distant actors stay instantiated but stop processing, rendering, and collision.

@export var pedestrian_active_distance := 58.0
@export var traffic_active_distance := 92.0
@export var police_active_distance := 125.0
@export var refresh_interval := 0.4

var player: Node3D
var _refresh_timer := 0.0
var _original_collision := {}

func _ready() -> void:
    _refresh_actors()

func _process(delta: float) -> void:
    if not is_instance_valid(player):
        return
    _refresh_timer -= delta
    if _refresh_timer <= 0.0:
        _refresh_timer = refresh_interval
        _refresh_actors()

func _refresh_actors() -> void:
    if not is_instance_valid(player):
        return
    _update_group("pedestrians", pedestrian_active_distance)
    _update_group("traffic", traffic_active_distance)
    _update_group("police_units", police_active_distance)

func _update_group(group_name: String, active_distance: float) -> void:
    for actor in get_tree().get_nodes_in_group(group_name):
        if not is_instance_valid(actor) or not actor is Node3D:
            continue
        var actor_3d := actor as Node3D
        var active := actor_3d.global_position.distance_to(player.global_position) <= active_distance
        if actor.has_method("set_physics_process"):
            actor.set_physics_process(active)
        actor_3d.visible = active
        if actor is CollisionObject3D:
            var id := actor.get_instance_id()
            if not _original_collision.has(id):
                _original_collision[id] = [actor.collision_layer, actor.collision_mask]
            if active:
                actor.collision_layer = int(_original_collision[id][0])
                actor.collision_mask = int(_original_collision[id][1])
            else:
                actor.collision_layer = 0
                actor.collision_mask = 0
