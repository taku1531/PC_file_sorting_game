extends Control

func _ready() -> void:
	var main := preload("res://scripts/main.gd").new()
	main.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(main)
	await get_tree().process_frame
	main.open_folder_window("recycle_bin")
	for frame in 8:
		await get_tree().process_frame
	var explorer: PanelContainer = main.windows[0]
	assert(explorer.list.item_count == 168)
	assert(explorer.list.size.y >= 300.0)
	var dragged_id: String = explorer.list.item_ids[0]
	main._drop_desktop(Vector2(900, 600), {"id": dragged_id})
	await get_tree().process_frame
	assert(GameState.objects[dragged_id].current_parent == "desktop")
	assert(main.desktop_positions[dragged_id] == Vector2(830, 557))
	var target_folder_id := "child_001"
	GameState.move_object(dragged_id, target_folder_id)
	assert(GameState.objects[dragged_id].current_parent == target_folder_id)
	GameState.move_object(dragged_id, "recycle_bin")
	assert(GameState.objects[dragged_id].current_parent == "recycle_bin")
	assert(GameState.objects["rules_file"].current_parent == "desktop")
	assert(GameState.objects["rules_file"].correct_parent == "desktop")
	GameState.move_object("file_001", "desktop")
	explorer.list._drop_data(Vector2(-10, -10), {"id": "file_001"})
	assert(GameState.objects["file_001"].current_parent == "recycle_bin")
	main.open_folder_window("child_001")
	await get_tree().process_frame
	var child_explorer: PanelContainer = main.windows[1]
	var before_capacity: String = child_explorer.path_label.text
	GameState.move_object("file_000", "child_001")
	await get_tree().process_frame
	assert(child_explorer.path_label.text != before_capacity)
	main.show_rules()
	assert(is_instance_valid(main.rules_panel))
	main.close_folder_window(explorer)
	main.close_folder_window(child_explorer)
	await get_tree().process_frame
	assert(main.windows.is_empty())
	print("UI smoke test: list, close, desktop drop, and rules panel OK")
	get_tree().quit()
