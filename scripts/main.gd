extends Control

var desktop: Control
var desktop_icons: Control
var status_label: Label
var windows: Array[PanelContainer] = []
var next_window_offset := 0
var desktop_positions: Dictionary = {}
var rules_panel: PanelContainer
var rules_dragging := false
var rules_drag_offset := Vector2.ZERO

func _ready() -> void:
	var japanese_font: Font = load("res://assets/fonts/NotoSansJP-Regular.ttf")
	if japanese_font != null:
		var ui_theme := Theme.new()
		ui_theme.default_font = japanese_font
		ui_theme.default_font_size = 16
		theme = ui_theme
	_build_ui()
	GameState.state_changed.connect(_on_state_changed)
	GameState.game_cleared.connect(show_clear)
	refresh()

func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color("#0876a8")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	desktop = Control.new()
	desktop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	desktop.set_drag_forwarding(func(_p): return null, _can_drop_desktop, _drop_desktop)
	add_child(desktop)
	var top := ColorRect.new()
	top.color = Color("#075b82")
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.custom_minimum_size.y = 56
	desktop.add_child(top)
	var heading := Label.new()
	heading.text = "  PCファイルソーティング"
	heading.add_theme_font_size_override("font_size", 22)
	heading.position = Vector2(18, 12)
	top.add_child(heading)
	status_label = Label.new()
	status_label.position = Vector2(420, 18)
	status_label.add_theme_color_override("font_color", Color("#d9f4ff"))
	top.add_child(status_label)
	desktop_icons = Control.new()
	desktop_icons.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	desktop_icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desktop.add_child(desktop_icons)

func refresh() -> void:
	if not is_instance_valid(desktop_icons): return
	for child in desktop_icons.get_children(): child.queue_free()
	var bin := preload("res://scripts/recycle_bin.gd").new()
	bin.text = "🗑️\nごみ箱"
	bin.custom_minimum_size = Vector2(130, 82)
	bin.position = Vector2(28, 88)
	bin.pressed.connect(func(): open_folder_window("recycle_bin"))
	desktop_icons.add_child(bin)
	var fallback_index := 0
	for data in GameState.children_of("desktop"):
		var icon := preload("res://scripts/desktop_item.gd").new()
		icon.setup(data, self)
		if not desktop_positions.has(data.id):
			desktop_positions[data.id] = Vector2(28 + (fallback_index % 7) * 150, 190 + (fallback_index / 7) * 96)
			fallback_index += 1
		icon.position = desktop_positions[data.id]
		desktop_icons.add_child(icon)
	status_label.text = "移動 %d回   |   プレイ時間 %s" % [GameState.moves, format_time(GameState.elapsed_seconds())]

func _on_state_changed(_object_id: String, old_parent: String, new_parent: String) -> void:
	if old_parent == "desktop" or new_parent == "desktop": refresh()
	else: status_label.text = "移動 %d回   |   プレイ時間 %s" % [GameState.moves, format_time(GameState.elapsed_seconds())]
	for window in windows:
		if is_instance_valid(window):
			window.refresh()

func open_folder_window(location_id: String) -> void:
	for window in windows:
		if is_instance_valid(window) and window.location_id == location_id:
			window.grab_focus()
			return
	var window: PanelContainer = preload("res://scripts/explorer_window.gd").new()
	add_child(window)
	window.setup(location_id, self)
	window.position = Vector2(230 + next_window_offset, 80 + next_window_offset)
	next_window_offset = (next_window_offset + 28) % 180
	windows.append(window)

func close_folder_window(window: PanelContainer) -> void:
	windows.erase(window)
	window.queue_free()

func _can_drop_desktop(_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("id")

func _drop_desktop(_position: Vector2, data: Variant) -> void:
	if data is Dictionary:
		desktop_positions[data.id] = Vector2(clamp(_position.x - 70.0, 0.0, size.x - 140.0), clamp(_position.y - 43.0, 60.0, size.y - 86.0))
		if GameState.objects[data.id].current_parent == "desktop": refresh()
		else: GameState.move_object(data.id, "desktop")

func show_rules() -> void:
	if is_instance_valid(rules_panel):
		rules_panel.move_to_front()
		return
	rules_panel = PanelContainer.new()
	rules_panel.custom_minimum_size = Vector2(620, 460)
	rules_panel.size = Vector2(620, 460)
	rules_panel.position = Vector2(350, 150)
	var rules_background := StyleBoxFlat.new()
	rules_background.bg_color = Color("#26364a")
	rules_background.border_color = Color("#8fb9df")
	rules_background.set_border_width_all(2)
	rules_background.corner_radius_top_left = 8
	rules_background.corner_radius_top_right = 8
	rules_background.corner_radius_bottom_left = 8
	rules_background.corner_radius_bottom_right = 8
	rules_panel.add_theme_stylebox_override("panel", rules_background)
	add_child(rules_panel)
	var box := VBoxContainer.new()
	rules_panel.add_child(box)
	var bar := HBoxContainer.new()
	bar.custom_minimum_size.y = 34
	bar.gui_input.connect(_rules_header_input)
	box.add_child(bar)
	var title := Label.new()
	title.text = "  ルール.txt - メモ帳"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	var close := Button.new()
	close.text = "×"
	close.custom_minimum_size = Vector2(44, 32)
	close.pressed.connect(func(): rules_panel.queue_free(); rules_panel = null)
	bar.add_child(close)
	var text := RichTextLabel.new()
	text.bbcode_enabled = false
	text.fit_content = true
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var rules_file := FileAccess.open("res://rules.txt", FileAccess.READ)
	text.text = rules_file.get_as_text() if rules_file != null else "ルール.txtを読み込めませんでした。"
	box.add_child(text)

func _rules_header_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		rules_dragging = event.pressed
		rules_drag_offset = get_global_mouse_position() - rules_panel.position
		rules_panel.move_to_front()
	if event is InputEventMouseMotion and rules_dragging:
		rules_panel.position = get_global_mouse_position() - rules_drag_offset

func format_size(kb: int) -> String:
	return "%d KB" % kb if kb < 1024 else "%.1f MB" % (kb / 1024.0)

func format_time(seconds: int) -> String:
	return "%02d:%02d" % [seconds / 60, seconds % 60]

func icon_for(extension: String) -> String:
	if extension in [".jpg", ".png"]: return "🖼️"
	if extension in [".mp4", ".mov"]: return "🎬"
	if extension in [".mp3", ".wav", ".flac", ".m4a"]: return "🎵"
	if extension == ".exe": return "⚙️"
	if extension == ".epub": return "📚"
	return "📄"

func folder_capacity_text(item: Dictionary) -> String:
	var current := GameState.current_folder_size(item.id) if item.level == "parent" else GameState.current_size(item.id)
	return "%s / %s" % [format_size(current), format_size(int(item.original_size_kb))]

func is_item_complete(id: String) -> bool:
	return GameState.is_complete(id)

func show_clear() -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0.02, 0.05, 0.09, 0.96)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	var message := Label.new()
	message.text = "お片付け完了！\n\n移動回数：%d\nプレイ時間：%s" % [GameState.moves, format_time(GameState.elapsed_seconds())]
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	message.add_theme_font_size_override("font_size", 30)
	overlay.add_child(message)
