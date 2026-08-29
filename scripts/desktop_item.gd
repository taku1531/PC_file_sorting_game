extends Button

var item: Dictionary
var host: Control

func setup(data: Dictionary, owner_control: Control) -> void:
	item = data
	host = owner_control
	custom_minimum_size = Vector2(140, 86)
	size = custom_minimum_size
	icon = load("res://assets/icons/folder.svg") if item.type == "folder" else load("res://assets/icons/file.svg")
	text = item.name
	tooltip_text = _tooltip()
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _tooltip() -> String:
	if item.type == "folder":
		return "現在 / 本来: " + host.folder_capacity_text(item)
	return item.display_type + "  " + host.format_size(item.size_kb)

func _get_drag_data(_position: Vector2) -> Variant:
	var preview := Label.new()
	preview.text = text
	preview.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	set_drag_preview(preview)
	return {"id": item.id}

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return item.type == "folder" and data is Dictionary and data.has("id")

func _drop_data(_position: Vector2, data: Variant) -> void:
	if data is Dictionary and item.type == "folder":
		GameState.move_object(data.id, item.id)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.double_click:
		if item.id == "rules_file":
			host.show_rules()
		elif item.type == "folder":
			host.open_folder_window(item.id)
