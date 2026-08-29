extends PanelContainer

var location_id := "recycle_bin"
var host: Control
var list: ItemList
var path_label: Label
var count_label: Label
var header: PanelContainer
var dragging := false
var drag_offset := Vector2.ZERO
var populate_generation := 0

func setup(location: String, owner_control: Control) -> void:
	location_id = location
	host = owner_control
	custom_minimum_size = Vector2(700, 440)
	size = Vector2(700, 440)
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 6)
	add_child(root)
	header = PanelContainer.new()
	header.custom_minimum_size.y = 34
	header.gui_input.connect(_header_input)
	root.add_child(header)
	var title_row := HBoxContainer.new()
	header.add_child(title_row)
	var title_label := Label.new()
	title_label.text = "  Explorer"
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_child(title_label)
	var close_button := Button.new()
	close_button.text = "×"
	close_button.custom_minimum_size = Vector2(44, 32)
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_button.pressed.connect(_close_pressed)
	title_row.add_child(close_button)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 10)
	root.add_child(margin)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	margin.add_child(content)
	var address := PanelContainer.new()
	content.add_child(address)
	path_label = Label.new()
	path_label.add_theme_color_override("font_color", Color("#ffffff"))
	address.add_child(path_label)
	var headers := Label.new()
	headers.text = "   名前                                      種類                         容量"
	headers.add_theme_color_override("font_color", Color("#ffffff"))
	content.add_child(headers)
	count_label = Label.new()
	count_label.add_theme_color_override("font_color", Color("#ffffff"))
	content.add_child(count_label)
	list = preload("res://scripts/file_list.gd").new()
	list.host = host
	list.fallback_parent = location_id
	list.icon_provider = host
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.custom_minimum_size = Vector2(650, 300)
	list.select_mode = ItemList.SELECT_SINGLE
	list.fixed_column_width = 640
	list.item_activated.connect(_item_activated)
	list.add_theme_color_override("font_color", Color("#eef6ff"))
	list.add_theme_color_override("font_selected_color", Color.WHITE)
	list.add_theme_constant_override("separation", 4)
	content.add_child(list)
	set_drag_forwarding(func(_p): return null, _can_drop_data, _drop_data)
	refresh()

func _header_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed
		drag_offset = get_global_mouse_position() - position
		move_to_front()
	if event is InputEventMouseMotion and dragging:
		position = get_global_mouse_position() - drag_offset

func _close_pressed() -> void:
	host.close_folder_window(self)

func refresh() -> void:
	if not is_instance_valid(list): return
	populate_generation += 1
	var generation := populate_generation
	list.clear()
	list.item_ids.clear()
	var items: Array = []
	if location_id == "recycle_bin":
		path_label.text = "場所: ごみ箱"
		items = GameState.children_of("recycle_bin")
	else:
		var data: Dictionary = GameState.objects[location_id]
		var current := GameState.current_folder_size(data.id) if data.level == "parent" else GameState.current_size(data.id)
		path_label.text = "場所: デスクトップ > %s    本来の容量: %s    現在の容量: %s" % [data.name, host.format_size(data.original_size_kb), host.format_size(current)]
		items = GameState.children_of(location_id)
	count_label.text = "%d 個の項目" % items.size()
	_populate_items(items, generation)

func _populate_items(items: Array, generation: int) -> void:
	for index in items.size():
		if generation != populate_generation: return
		var data: Dictionary = items[index]
		var size_text: String = host.folder_capacity_text(data) if data.type == "folder" else host.format_size(data.size_kb)
		var icon: Texture2D = load("res://assets/icons/folder.svg") if data.type == "folder" else load("res://assets/icons/file.svg")
		list.add_item("%-32s  %-20s  %s" % [data.name, data.display_type, size_text], icon)
		list.item_ids.append(data.id)
		if index % 32 == 31:
			await get_tree().process_frame

func _item_activated(index: int) -> void:
	list.open_selected_item(index)

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("id")

func _drop_data(_position: Vector2, data: Variant) -> void:
	if data is Dictionary: GameState.move_object(data.id, location_id)
