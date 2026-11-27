extends Node2D

const MAP_TEXTURE := preload("res://assets/realm/map-isles.png")
const ROOMS := [
	{"name":"The Memory Grove", "tag":"REALM STATE", "prompt":"Which declaration persists between realm function calls?", "choices":["var score := 1 inside a function", "var score int at realm scope", "return score"], "answer":1, "explain":"A realm-level variable persists across transactions. A function-local `var` does not."},
	{"name":"The Path Library", "tag":"REALM OR PACKAGE", "prompt":"Which path names a realm rather than a package?", "choices":["gno.land/p/demo/math", "gno.land/r/demo/ledger", "/home/demo/ledger"], "answer":1, "explain":"Realm paths live under `/r/`. Reusable packages live under `/p/`."},
	{"name":"The Calling Bridge", "tag":"CALLING A REALM", "prompt":"What is the purpose of calling a realm function?", "choices":["Execute a realm function in a transaction", "Import a file from /home", "Open a package path as a URL"], "answer":0, "explain":"A transaction calls an exposed realm function and records its state changes on-chain."}
]
var solved := [false, false, false]
var room_buttons: Array[Button] = []
var options: VBoxContainer
var title_label: Label
var feedback: Label
var marks: Label
var map_container: GridContainer
var current_room := 0

func _ready() -> void:
	_load_progress()
	_build_ui()
	_select_room(_first_open_room())

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var background := ColorRect.new()
	background.color = Color("111922")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(background)
	var map_art := TextureRect.new()
	map_art.texture = MAP_TEXTURE
	map_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_art.stretch_mode = TextureRect.STRETCH_SCALE
	map_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map_art.modulate = Color(0.92, 0.98, 0.96, 0.78)
	root.add_child(map_art)
	var veil := ColorRect.new()
	veil.color = Color(0.035, 0.06, 0.08, 0.34)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(veil)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	root.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)
	var eyebrow := Label.new()
	eyebrow.text = "GNO.LAND  /  FIELD NOTES 01"
	eyebrow.add_theme_color_override("font_color", Color("69e0c1"))
	column.add_child(eyebrow)
	var header := HBoxContainer.new()
	column.add_child(header)
	var brand := Label.new()
	brand.text = "REALM RIDDLES"
	brand.add_theme_font_size_override("font_size", 30)
	brand.add_theme_color_override("font_color", Color("f4e6c1"))
	header.add_child(brand)
	header.add_spacer(false)
	marks = Label.new()
	marks.add_theme_color_override("font_color", Color("ffd166"))
	header.add_child(marks)
	column.add_child(HSeparator.new())
	var map_strip := TextureRect.new()
	map_strip.texture = MAP_TEXTURE
	map_strip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_strip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	map_strip.custom_minimum_size = Vector2(0, 92)
	map_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(map_strip)
	map_container = GridContainer.new()
	map_container.columns = 3 if get_viewport_rect().size.x >= 620 else 1
	map_container.add_theme_constant_override("h_separation", 10)
	map_container.add_theme_constant_override("v_separation", 5)
	column.add_child(map_container)
	for i in range(3):
		var room_button := Button.new()
		room_button.custom_minimum_size = Vector2(0, 50)
		room_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		room_button.add_theme_font_size_override("font_size", 17)
		_style_button(room_button)
		room_button.pressed.connect(_select_room.bind(i))
		room_buttons.append(room_button)
		map_container.add_child(room_button)
	title_label = Label.new()
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 22)
	title_label.add_theme_color_override("font_color", Color("f4e6c1"))
	column.add_child(title_label)
	options = VBoxContainer.new()
	options.add_theme_constant_override("separation", 8)
	column.add_child(options)
	feedback = Label.new()
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback.custom_minimum_size.y = 88
	feedback.add_theme_color_override("font_color", Color("c9d7d4"))
	column.add_child(feedback)
	var status := Label.new()
	status.text = "ONYX PASSPORT  ·  Realm is not deployed. Marks stay on this device; wallet handoff is pending."
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_color_override("font_color", Color("f0a36b"))
	column.add_child(status)
	_refresh_map()
	get_viewport().size_changed.connect(_resize_room_map)

func _resize_room_map() -> void:
	if is_instance_valid(map_container):
		map_container.columns = 3 if get_viewport_rect().size.x >= 620 else 1

func _style_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("18333a")
	normal.border_color = Color("3d776f")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(7)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("23484a")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("2a655c")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", normal.duplicate())
	button.add_theme_color_override("font_color", Color("e4f0e8"))
	button.add_theme_color_override("font_disabled_color", Color("96aaa4"))

func _select_room(index: int) -> void:
	current_room = clampi(index, 0, 2)
	var room: Dictionary = ROOMS[current_room]
	title_label.text = "%s  /  %s\n%s" % [room["tag"], room["name"], room["prompt"]]
	feedback.text = "Choose the best answer. Correct solutions earn an explorer mark."
	for child in options.get_children():
		child.queue_free()
	for i in range(room["choices"].size()):
		var button := Button.new()
		button.text = room["choices"][i]
		button.custom_minimum_size.y = 44
		button.add_theme_font_size_override("font_size", 20)
		_style_button(button)
		button.pressed.connect(_answer.bind(i))
		options.add_child(button)
	_refresh_map()

func _answer(choice: int) -> void:
	var room: Dictionary = ROOMS[current_room]
	if choice == int(room["answer"]):
		solved[current_room] = true
		_save_progress()
		feedback.text = "MARK EARNED  ·  " + str(room["explain"])
		_refresh_map()
	else:
		feedback.text = "Not quite. Re-read the question and try again."

func _refresh_map() -> void:
	if not is_instance_valid(marks):
		return
	var total := 0
	for done in solved:
		if done:
			total += 1
	marks.text = "*  %d / 3 MARKS" % total
	for i in range(room_buttons.size()):
		var unlocked: bool = i == 0 or solved[i - 1]
		room_buttons[i].disabled = not unlocked
		var badge := "*" if solved[i] else ("o" if unlocked else "LOCK")
		room_buttons[i].text = "%s  %s" % [badge, ROOMS[i]["name"]]

func _first_open_room() -> int:
	for i in range(3):
		if not solved[i]:
			return i
	return 2

func _save_progress() -> void:
	var file := FileAccess.open("user://realm_riddles.save", FileAccess.WRITE)
	if file != null:
		file.store_var(solved)

func _load_progress() -> void:
	if not FileAccess.file_exists("user://realm_riddles.save"):
		return
	var file := FileAccess.open("user://realm_riddles.save", FileAccess.READ)
	if file == null:
		return
	var saved = file.get_var()
	if saved is Array and saved.size() == 3:
		solved = saved
