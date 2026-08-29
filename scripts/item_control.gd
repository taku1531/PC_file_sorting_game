extends PanelContainer

signal open_requested(item_id: String)

var item: Dictionary
var host: Control

func setup(data: Dictionary, owner_control: Control) -> void:
	item = data
	host = owner_control
	custom_minimum_size = Vector2(650, 54)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	var icon := Label.new()
	icon.text = "📁" if item.type == "folder" else host.icon_for(item.extension)
	icon.add_theme_font_size_override("font_size", 24)
	icon.custom_minimum_size = Vector2(36, 0)
	row.add_child(icon)
	var name_label := Label.new()
	name_label.text = item.name
	name_label.add_theme_color_override("font_color", Color("#eef6ff"))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_label)
	var type_label := Label.new()
	type_label.text = item.display_type
	type_label.add_theme_color_override("font_color", Color("#c6d8e8"))
	type_label.custom_minimum_size = Vector2(120, 0)
	type_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(type_label)
	var size_label := Label.new()
	size_label.text = host.folder_capacity_text(item) if item.type == "folder" else host.format_size(item.size_kb)
	size_label.add_theme_color_override("font_color", Color("#c6d8e8"))
	size_label.custom_minimum_size = Vector2(110, 0)
	size_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	size_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(size_label)
	if item.type == "folder":
		var status := Label.new()
		status.text = "✓ 整理済み" if host.is_item_complete(item.id) else ""
		status.modulate = Color("#77e6a6")
		status.custom_minimum_size = Vector2(100, 0)
		row.add_child(status)

func _get_drag_data(_position: Vector2) -> Variant:
	var preview := Label.new()
	preview.text = ("📁 " if item.type == "folder" else "📄 ") + item.name
	preview.add_theme_font_size_override("font_size", 18)
	set_drag_preview(preview)
	return {"id": item.id}

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.double_click and item.type == "folder":
		open_requested.emit(item.id)

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return item.type == "folder" and data is Dictionary and data.has("id")

func _drop_data(_position: Vector2, data: Variant) -> void:
	if data is Dictionary:
		GameState.move_object(data.id, item.id)
