extends Node
## Fictional six-stage wanted meter for the offline game.
signal wanted_level_changed(level: int)
var wanted_level: int = 0

func set_wanted_level(level: int) -> void:
    var next_level := clampi(level, 0, 6)
    if next_level == wanted_level:
        return
    wanted_level = next_level
    wanted_level_changed.emit(wanted_level)

func add_attention(amount: int = 1) -> void:
    set_wanted_level(wanted_level + amount)

func clear_wanted_level() -> void:
    set_wanted_level(0)
