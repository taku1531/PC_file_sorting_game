extends Node

signal state_changed(object_id: String, old_parent: String, new_parent: String)
signal game_cleared

const DATA_PATH := "res://data/files.json"
const RECYCLE_BIN := "recycle_bin"
var objects: Dictionary = {}
var moves := 0
var started_at := 0
var clear_time := 0
var cleared := false
var recycle_order: Dictionary = {}

func _ready() -> void:
	started_at = Time.get_ticks_msec()
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Game data could not be opened: " + DATA_PATH)
		return
	var parsed = JSON.parse_string(file.get_as_text())
	for object in parsed.objects:
		object.current_parent = RECYCLE_BIN
		object.display_type = _display_type(object)
		objects[object.id] = object
	objects["rules_file"] = {
		"id": "rules_file", "type": "file", "level": "system", "name": "ルール.txt",
		"current_parent": "desktop", "correct_parent": "desktop", "size_kb": 1,
		"extension": ".txt", "display_type": "テキスト文書"
	}
	var shuffled_ids: Array = objects.keys()
	shuffled_ids.shuffle()
	for index in shuffled_ids.size():
		recycle_order[shuffled_ids[index]] = index

func children_of(parent_id: String) -> Array:
	var result: Array = []
	for object in objects.values():
		if object.current_parent == parent_id:
			result.append(object)
	if parent_id == RECYCLE_BIN:
		result.sort_custom(func(a, b): return recycle_order[a.id] < recycle_order[b.id])
	else:
		result.sort_custom(func(a, b): return a.name.naturalnocasecmp_to(b.name) < 0)
	return result

func move_object(object_id: String, new_parent: String) -> void:
	if not objects.has(object_id) or (new_parent != RECYCLE_BIN and new_parent != "desktop" and not objects.has(new_parent)):
		return
	var object: Dictionary = objects[object_id]
	if object.current_parent == new_parent or object_id == new_parent or is_descendant(new_parent, object_id):
		return
	var old_parent: String = object.current_parent
	object.current_parent = new_parent
	objects[object_id] = object
	moves += 1
	_recalculate()
	state_changed.emit(object_id, old_parent, new_parent)

func _display_type(object: Dictionary) -> String:
	if object.id == "rules_file": return "テキスト文書"
	if object.type == "folder": return "ファイル フォルダー"
	match object.extension.to_lower():
		".jpg": return "JPEG画像"
		".png": return "PNG画像"
		".mp4": return "MP4動画"
		".mov": return "MOV動画"
		".mp3": return "MP3オーディオ"
		".wav": return "WAVオーディオ"
		".flac": return "FLACオーディオ"
		".m4a": return "M4Aオーディオ"
		".pdf": return "PDF文書"
		".txt": return "テキスト文書"
		".docx", ".docs": return "文書"
		".exe": return "アプリケーション"
		".epub": return "EPUB文書"
	return "ファイル"

func is_descendant(candidate: String, ancestor: String) -> bool:
	var cursor := candidate
	while cursor != RECYCLE_BIN and objects.has(cursor):
		cursor = objects[cursor].current_parent
		if cursor == ancestor:
			return true
	return false

func current_size(folder_id: String) -> int:
	var total := 0
	for object in objects.values():
		if object.type == "file" and object.current_parent == folder_id:
			total += int(object.size_kb)
	return total

func current_folder_size(parent_id: String) -> int:
	var total := 0
	for object in objects.values():
		if object.type == "folder" and object.current_parent == parent_id:
			total += int(object.original_size_kb)
	return total

func is_complete(object_id: String) -> bool:
	if not objects.has(object_id): return false
	var object: Dictionary = objects[object_id]
	if object.type == "file": return object.current_parent == object.correct_parent
	if object.level == "child":
		for child in objects.values():
			if child.type == "file" and child.correct_parent == object_id and child.current_parent != object_id: return false
		for child in objects.values():
			if child.type == "file" and child.current_parent == object_id and child.correct_parent != object_id: return false
		return true
	for child in objects.values():
		if child.type == "folder" and child.correct_parent == object_id and (child.current_parent != object_id or not is_complete(child.id)): return false
	for child in objects.values():
		if child.type == "folder" and child.current_parent == object_id and child.correct_parent != object_id: return false
	return true

func _recalculate() -> void:
	var all_complete := true
	for object in objects.values():
		if object.level == "parent" and not is_complete(object.id):
			all_complete = false
	if all_complete and objects.size() > 0 and not cleared:
		cleared = true
		clear_time = Time.get_ticks_msec() - started_at
		game_cleared.emit()

func elapsed_seconds() -> int:
	return int((clear_time if cleared else Time.get_ticks_msec() - started_at) / 1000.0)
