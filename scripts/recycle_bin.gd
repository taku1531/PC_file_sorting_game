extends Button

func _ready() -> void:
	icon = load("res://assets/icons/recycle.svg")

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("id")

func _drop_data(_position: Vector2, data: Variant) -> void:
	if data is Dictionary:
		GameState.move_object(data.id, "recycle_bin")
