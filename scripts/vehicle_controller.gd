extends VehicleBody3D
## Placeholder vehicle controller; requires a vehicle scene with wheels and collision.
@export var engine_power := 110.0
@export var steering_limit := 0.45
@export var brake_power := 25.0

func _physics_process(_delta: float) -> void:
    engine_force = Input.get_axis("vehicle_reverse", "vehicle_accelerate") * engine_power
    steering = move_toward(steering, Input.get_axis("vehicle_right", "vehicle_left") * steering_limit, 0.04)
    brake = brake_power if Input.is_action_pressed("vehicle_brake") else 0.0
