extends ItemList

var item_ids: Array[String] = []
var host: Control
var fallback_parent := "recycle_bin"
var icon_provider: Control

func _get_drag_data(position: Vector2) -> Variant:
	var index := get_item_at_position(position, true)
	if index < 0 or index >= item_ids.size():
		return null
	var preview := Label.new()
	preview.text = get_item_text(index)
	preview.add_theme_font_size_override("font_size", 16)
	set_drag_preview(preview)
	return {"id": item_ids[index]}

func _can_drop_data(position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("id")

func _drop_data(position: Vector2, data: Variant) -> void:
	var index := get_item_at_position(position, true)
	if not data is Dictionary: return
	if index >= 0 and index < item_ids.size() and GameState.objects[item_ids[index]].type == "folder":
		GameState.move_object(data.id, item_ids[index])
	else:
		GameState.move_object(data.id, fallback_parent)

func open_selected_item(index: int) -> void:
	if index < 0 or index >= item_ids.size(): return
	var item: Dictionary = GameState.objects[item_ids[index]]
	if item.id == "rules_file": host.show_rules()
	elif item.type == "folder": host.open_folder_window(item.id)
