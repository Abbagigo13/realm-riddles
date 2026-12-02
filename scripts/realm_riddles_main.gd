extends Node2D

var map_texture: Texture2D
var landmark_textures: Array = []
var mark_texture: Texture2D
const LEADERBOARD_PANEL_SCRIPT := preload("res://scripts/realm_riddles_leaderboard_panel.gd")
const ONYX_RPC_URL := "https://rpc.onyx.testnets.gno.land:443/"
const REALM_PATH := "gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles"
const REALM_URL := "https://onyx.testnets.gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles"
const PUZZLE_IDS := ["memory", "paths", "calling"]
const ANSWER_CODES := ["realm_scope", "realm_path", "realm_call"]
const ROOMS := [
	{"name":"The Memory Grove", "tag":"REALM STATE", "prompt":"Which declaration persists between realm function calls?", "choices":["var score := 1 inside a function", "var score int at realm scope", "return score"], "answer":1, "explain":"A realm-level variable persists across transactions. A function-local `var` does not."},
	{"name":"The Path Library", "tag":"REALM OR PACKAGE", "prompt":"Which path names a realm rather than a package?", "choices":["gno.land/p/demo/math", "gno.land/r/demo/ledger", "/home/demo/ledger"], "answer":1, "explain":"Realm paths live under `/r/`. Reusable packages live under `/p/`."},
	{"name":"The Calling Bridge", "tag":"CALLING A REALM", "prompt":"What is the purpose of calling a realm function?", "choices":["Execute a realm function in a transaction", "Import a file from /home", "Open a package path as a URL"], "answer":0, "explain":"A transaction calls an exposed realm function and records its state changes on-chain."}
	]

var solved := [false, false, false]
var onchain_solved := [false, false, false]
var room_buttons: Array[Button] = []
var options: VBoxContainer
var title_label: Label
var feedback: Label
var marks: Label
var landmark_hint: Label
var map_container: Control
var puzzle_card: PanelContainer
var wallet_status: Label
var wallet_call_button: Button
var wallet_toggle_button: Button
var wallet_panel: VBoxContainer
var wallet_address_input: LineEdit
var leaderboard_panel: Control
var passport_request: HTTPRequest
var passport_request_in_flight := false
var current_wallet_query_address := ""
var last_passport_query_address := ""
var current_room := 0

func _load_tex(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		push_warning("Texture resource not found: %s" % path)
		return null
	var texture := load(path) as Texture2D
	if texture == null:
		push_warning("Texture resource could not be loaded: %s" % path)
	return texture

func _ready() -> void:
	map_texture = _load_tex("res://assets/realm/world-map-v2.png")
	landmark_textures = [
		_load_tex("res://assets/realm/landmark-memory.png"),
		_load_tex("res://assets/realm/landmark-paths.png"),
		_load_tex("res://assets/realm/landmark-calling.png")
	]
	mark_texture = _load_tex("res://assets/realm/explorer-marks.png")
	_load_progress()
	_build_ui()
	passport_request = HTTPRequest.new()
	passport_request.timeout = 18.0
	add_child(passport_request)
	passport_request.request_completed.connect(_on_passport_query_completed)
	_select_room(_first_open_room())

func _build_ui() -> void:
	var canvas_layer := CanvasLayer.new()
	add_child(canvas_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas_layer.add_child(root)
	var background := ColorRect.new()
	background.color = Color("101820")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(background)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	root.add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 20)
	scroll.add_child(margin)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	var eyebrow := Label.new()
	eyebrow.text = "GNO.LAND   /   FIELD NOTES 01"
	eyebrow.add_theme_font_size_override("font_size", 12)
	eyebrow.add_theme_color_override("font_color", Color("69e0c1"))
	column.add_child(eyebrow)
	var header := HBoxContainer.new()
	column.add_child(header)
	var brand := Label.new()
	brand.text = "REALM RIDDLES"
	brand.add_theme_font_size_override("font_size", 27)
	brand.add_theme_color_override("font_color", Color("f4e6c1"))
	header.add_child(brand)
	header.add_spacer(false)
	marks = Label.new()
	marks.add_theme_color_override("font_color", Color("ffd166"))
	marks.add_theme_font_size_override("font_size", 13)
	header.add_child(marks)
	var map_title := Label.new()
	map_title.text = "THE ONYX FIELD MAP     ·     3 LANDMARKS"
	map_title.add_theme_font_size_override("font_size", 11)
	map_title.add_theme_color_override("font_color", Color("b5c9c7"))
	column.add_child(map_title)
	var map_frame := PanelContainer.new()
	map_frame.custom_minimum_size = Vector2(0, 190)
	map_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_frame.add_theme_stylebox_override("panel", _panel_style(Color("172630"), Color("3d776f")))
	column.add_child(map_frame)
	map_container = Control.new()
	map_container.custom_minimum_size = Vector2(0, 184)
	map_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_frame.add_child(map_container)
	var map_art := TextureRect.new()
	map_art.texture = map_texture
	map_art.visible = map_texture != null
	map_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	map_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_container.add_child(map_art)
	for i in range(3):
		var hotspot := Button.new()
		hotspot.text = ["MEMORY", "PATHS", "CALLING"][i]
		if landmark_textures[i] != null:
			hotspot.icon = landmark_textures[i]
		hotspot.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hotspot.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		hotspot.expand_icon = true
		hotspot.custom_minimum_size = Vector2(90, 64)
		hotspot.add_theme_font_size_override("font_size", 8 if get_viewport_rect().size.x <= 480.0 else 10)
		hotspot.anchor_left = [0.04, 0.36, 0.68][i]
		hotspot.anchor_right = [0.32, 0.64, 0.96][i]
		hotspot.anchor_top = 0.60
		hotspot.anchor_bottom = 0.98
		hotspot.offset_left = 0
		hotspot.offset_right = 0
		hotspot.offset_top = 0
		hotspot.offset_bottom = 0
		_style_button(hotspot)
		hotspot.pressed.connect(_select_room.bind(i))
		room_buttons.append(hotspot)
		map_container.add_child(hotspot)
	landmark_hint = Label.new()
	landmark_hint.text = "SELECT A LANDMARK TO BEGIN"
	landmark_hint.add_theme_font_size_override("font_size", 11)
	landmark_hint.add_theme_color_override("font_color", Color("69e0c1"))
	column.add_child(landmark_hint)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _panel_style(Color("16232c"), Color("426d68")))
	column.add_child(panel)
	var panel_content := VBoxContainer.new()
	panel_content.add_theme_constant_override("separation", 9)
	panel.add_child(panel_content)
	title_label = Label.new()
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 19)
	title_label.add_theme_color_override("font_color", Color("f4e6c1"))
	panel_content.add_child(title_label)
	options = VBoxContainer.new()
	options.add_theme_constant_override("separation", 8)
	panel_content.add_child(options)
	wallet_call_button = Button.new()
	wallet_call_button.custom_minimum_size.y = 42
	wallet_call_button.add_theme_font_size_override("font_size", 14)
	_style_button(wallet_call_button)
	wallet_call_button.pressed.connect(_open_current_wallet_call)
	wallet_call_button.visible = false
	panel_content.add_child(wallet_call_button)
	feedback = Label.new()
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback.custom_minimum_size.y = 52
	feedback.add_theme_color_override("font_color", Color("d7e1dc"))
	panel_content.add_child(feedback)
	var status := Label.new()
	status.text = "ONYX TESTNET  ·  REALM LIVE  ·  onyx-1"
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 11)
	status.add_theme_color_override("font_color", Color("69e0c1"))
	column.add_child(status)
	wallet_toggle_button = Button.new()
	wallet_toggle_button.text = "CHECK ON-CHAIN PASSPORT"
	wallet_toggle_button.custom_minimum_size.y = 42
	wallet_toggle_button.add_theme_font_size_override("font_size", 14)
	_style_button(wallet_toggle_button)
	wallet_toggle_button.pressed.connect(_toggle_wallet_panel)
	column.add_child(wallet_toggle_button)
	wallet_panel = VBoxContainer.new()
	wallet_panel.add_theme_constant_override("separation", 7)
	wallet_panel.visible = false
	column.add_child(wallet_panel)
	var address_label := Label.new()
	address_label.text = "Public Onyx address (the game does not connect to or store a wallet):"
	address_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	address_label.add_theme_color_override("font_color", Color("c9d7d4"))
	wallet_panel.add_child(address_label)
	wallet_address_input = LineEdit.new()
	wallet_address_input.placeholder_text = "g1…"
	wallet_address_input.clear_button_enabled = true
	wallet_address_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wallet_panel.add_child(wallet_address_input)
	var passport_button := Button.new()
	passport_button.text = "REFRESH PASSPORT FROM ONYX"
	passport_button.custom_minimum_size.y = 40
	_style_button(passport_button)
	passport_button.pressed.connect(_query_passport)
	wallet_panel.add_child(passport_button)
	wallet_status = Label.new()
	wallet_status.text = "Offline play works without a wallet. A passport read checks only the address entered above."
	wallet_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wallet_status.add_theme_color_override("font_color", Color("c9d7d4"))
	wallet_panel.add_child(wallet_status)
	leaderboard_panel = LEADERBOARD_PANEL_SCRIPT.new()
	leaderboard_panel.run_started.connect(_on_leaderboard_run_started)
	column.add_child(leaderboard_panel)
	_refresh_map()
func _panel_style(fill: Color, edge: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style
func _style_button(button: Button) -> void:
	var normal := _panel_style(Color("18333a"), Color("3d776f"))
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
	landmark_hint.visible = false
	var room: Dictionary = ROOMS[current_room]
	title_label.text = "%s  /  %s\n%s" % [room["tag"], room["name"], room["prompt"]]
	feedback.text = "Choose the best answer. Correct solutions earn a local explorer mark."
	for child in options.get_children():
		child.queue_free()
	for i in range(room["choices"].size()):
		var button := Button.new()
		button.text = room["choices"][i]
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size.y = 64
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
		feedback.text = "LOCAL MARK EARNED  ·  " + str(room["explain"])
		_refresh_map()
		leaderboard_panel.record_room_solved(current_room)
	else:
		feedback.text = "Not quite. Re-read the question and try again."

func _refresh_map() -> void:
	if not is_instance_valid(marks):
		return
	var local_total := 0
	for done in solved:
		if done:
			local_total += 1
	marks.text = "*  %d / 3 LOCAL" % local_total
	for i in range(room_buttons.size()):
		var unlocked: bool = i == 0 or solved[i - 1]
		room_buttons[i].disabled = not unlocked
		var badge := "ON-CHAIN MARK ✓" if onchain_solved[i] else ("EXPLORER MARK ✓" if solved[i] else ("SELECTED · ENTER" if i == current_room else ("TAP TO EXPLORE" if unlocked else "LOCKED · SOLVE NEXT")))
		room_buttons[i].text = ["MEMORY\n", "PATHS\n", "CALLING\n"][i] + badge
		room_buttons[i].disabled = not unlocked
		room_buttons[i].modulate = Color(1, 1, 1, 1) if unlocked else Color(0.62, 0.69, 0.71, 1)
		room_buttons[i].tooltip_text = ROOMS[i]["name"]
		if solved[i] and mark_texture != null:
			var mark := AtlasTexture.new()
			mark.atlas = mark_texture
			mark.region = Rect2(i * 400, 340, 400, 460)
			room_buttons[i].icon = mark
	_refresh_wallet_call_button()

func _refresh_wallet_call_button() -> void:
	if not is_instance_valid(wallet_call_button):
		return
	wallet_call_button.visible = solved[current_room]
	wallet_call_button.disabled = onchain_solved[current_room]
	wallet_call_button.text = "ON-CHAIN MARK VERIFIED" if onchain_solved[current_room] else "OPEN GNOCONNECT WALLET CALL"

func _open_current_wallet_call() -> void:
	if not solved[current_room] or onchain_solved[current_room]:
		return
	var tx_link := "%s$help&func=Solve&arg1=%s&arg2=%s" % [REALM_URL, PUZZLE_IDS[current_room], ANSWER_CODES[current_room]]
	var manual_entry := "If Gnoweb shows blank fields, enter puzzleID: %s  ·  answer: %s." % [PUZZLE_IDS[current_room], ANSWER_CODES[current_room]]
	wallet_panel.visible = true
	wallet_toggle_button.text = "HIDE ON-CHAIN PASSPORT TOOLS"
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.open(%s, '_blank', 'noopener,noreferrer');" % JSON.stringify(tx_link), true)
		wallet_status.text = "Gnoweb wallet call requested. Complete it in your GnoConnect wallet, then refresh this address's passport. Signing is not confirmed by this game.\n" + manual_entry
		feedback.text = "Wallet handoff started. Finish the call in your wallet, then refresh the matching address's passport to verify the mark."
	else:
		var open_error := OS.shell_open(tx_link)
		if open_error == OK:
			wallet_status.text = "Wallet call opened. Complete it in your GnoConnect wallet, then refresh this address's passport. Signing is not confirmed by this game.\n" + manual_entry
			feedback.text = "Wallet handoff started. Finish the call in your wallet, then refresh the matching address's passport to verify the mark."
		else:
			wallet_status.text = "Could not open the wallet call. Keep playing offline or open the live realm page manually.\n" + manual_entry
			feedback.text = "Wallet call could not be opened (error %d). Your local mark is safe." % open_error

func _toggle_wallet_panel() -> void:
	wallet_panel.visible = not wallet_panel.visible
	wallet_toggle_button.text = "HIDE ON-CHAIN PASSPORT TOOLS" if wallet_panel.visible else "CHECK OR REFRESH ON-CHAIN PASSPORT"

func _on_leaderboard_run_started() -> void:
	_select_room(0)

func _query_passport() -> void:
	var owner_address := wallet_address_input.text.strip_edges()
	if not _looks_like_gno_address(owner_address):
		if owner_address != last_passport_query_address:
			onchain_solved = [false, false, false]
			_refresh_map()
		wallet_status.text = "Enter a checksum-valid lowercase Gno address beginning with g1. No query was sent."
		return
	if passport_request_in_flight:
		wallet_status.text = "An Onyx passport read is already in progress."
		return
	if owner_address != last_passport_query_address:
		onchain_solved = [false, false, false]
		_refresh_map()
	var expression := "%s.GetPassport(address(%s))" % [REALM_PATH, JSON.stringify(owner_address)]
	var request_body := {
		"jsonrpc": "2.0",
		"id": 1,
		"method": "abci_query",
		"params": {
			"path": "vm/qeval_json",
			"data": Marshalls.raw_to_base64(expression.to_utf8_buffer()),
			"height": "0"
		}
	}
	current_wallet_query_address = owner_address
	passport_request_in_flight = true
	wallet_status.text = "Reading the public passport from Onyx…"
	var request_error := passport_request.request(ONYX_RPC_URL, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(request_body))
	if request_error != OK:
		passport_request_in_flight = false
		wallet_status.text = "Could not start the Onyx read (error %d). Local play remains available." % request_error

func _looks_like_gno_address(candidate: String) -> bool:
	if candidate.length() < 9 or candidate.length() > 90 or candidate != candidate.to_lower():
		return false
	if not candidate.begins_with("g1"):
		return false
	var charset := "qpzry9x8gf2tvdw0s3jn54khce6mua7l"
	var values: Array[int] = [3, 0, 7]
	for i in range(2, candidate.length()):
		var digit := charset.find(candidate.substr(i, 1))
		if digit < 0:
			return false
		values.append(digit)
	var checksum := 1
	var generators: Array[int] = [0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3]
	for value in values:
		var top := checksum >> 25
		checksum = ((checksum & 0x1ffffff) << 5) ^ value
		for i in range(generators.size()):
			if ((top >> i) & 1) != 0:
				checksum = checksum ^ generators[i]
	return checksum == 1

func _on_passport_query_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	passport_request_in_flight = false
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		wallet_status.text = "Onyx passport read failed (HTTP %d). Local progress is unchanged." % response_code
		return
	var rpc_reply: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(rpc_reply) != TYPE_DICTIONARY:
		wallet_status.text = "Onyx returned an unreadable response. Local progress is unchanged."
		return
	if rpc_reply.get("error") != null:
		wallet_status.text = "Onyx RPC query failed. Local progress is unchanged."
		return
	var rpc_result: Variant = rpc_reply.get("result", {})
	if typeof(rpc_result) != TYPE_DICTIONARY:
		wallet_status.text = "Onyx returned no query result. Local progress is unchanged."
		return
	var response: Variant = rpc_result.get("response", {})
	if typeof(response) != TYPE_DICTIONARY:
		wallet_status.text = "Onyx returned no query response. Local progress is unchanged."
		return
	var response_base: Variant = response.get("ResponseBase", {})
	if typeof(response_base) != TYPE_DICTIONARY:
		wallet_status.text = "Onyx returned no application response. Local progress is unchanged."
		return
	if response_base.get("Error") != null:
		wallet_status.text = "Onyx could not read this passport. Check the address and try again. Local progress is unchanged."
		return
	var data_b64 := str(response_base.get("Data", ""))
	if data_b64.is_empty():
		wallet_status.text = "Onyx returned an empty passport response. Local progress is unchanged."
		return
	var query_bytes := Marshalls.base64_to_raw(data_b64)
	var query_result: Variant = JSON.parse_string(query_bytes.get_string_from_utf8())
	if typeof(query_result) != TYPE_DICTIONARY:
		wallet_status.text = "Onyx passport data could not be decoded. Local progress is unchanged."
		return
	var results: Variant = query_result.get("results", [])
	if typeof(results) != TYPE_ARRAY or results.is_empty():
		wallet_status.text = "Onyx returned no passport fields. Local progress is unchanged."
		return
	var first_result: Variant = results[0]
	if typeof(first_result) != TYPE_DICTIONARY:
		wallet_status.text = "Onyx passport fields were not recognized. Local progress is unchanged."
		return
	var struct_value: Variant = first_result.get("V", {})
	if typeof(struct_value) != TYPE_DICTIONARY:
		wallet_status.text = "Onyx passport value was not recognized. Local progress is unchanged."
		return
	var fields: Variant = struct_value.get("Fields", [])
	if typeof(fields) != TYPE_ARRAY or fields.size() != 3:
		wallet_status.text = "Onyx passport has an unexpected shape. Local progress is unchanged."
		return
	var local_changed := false
	for i in range(3):
		if typeof(fields[i]) != TYPE_DICTIONARY:
			wallet_status.text = "Onyx passport field was not recognized. Local progress is unchanged."
			return
		onchain_solved[i] = _amino_bool(fields[i])
		if onchain_solved[i] and not solved[i]:
			solved[i] = true
			local_changed = true
	if local_changed:
		_save_progress()
	last_passport_query_address = current_wallet_query_address
	var onchain_total := 0
	for has_mark in onchain_solved:
		if has_mark:
			onchain_total += 1
	_refresh_map()
	wallet_status.text = "Public passport read for %s: %d / 3 marks on Onyx." % [current_wallet_query_address, onchain_total]

func _amino_bool(field: Dictionary) -> bool:
	var encoded_number := str(field.get("N", ""))
	if not encoded_number.is_empty():
		var numeric_bytes := Marshalls.base64_to_raw(encoded_number)
		for byte_value in numeric_bytes:
			if byte_value != 0:
				return true
		return false
	var typed_value: Variant = field.get("V", {})
	if typeof(typed_value) == TYPE_DICTIONARY:
		var text_value := str(typed_value.get("value", "")).to_lower()
		return text_value == "true" or text_value == "1"
	return false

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
