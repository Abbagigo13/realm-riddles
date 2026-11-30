extends PanelContainer

signal run_started

const ONLINE_CLIENT := preload("res://scripts/online_leaderboard.gd")
const BOARD_ID := "fastest-three-rooms-v1"
const RULES_VERSION := "v1"
const ROOM_NAMES := ["MEMORY", "PATHS", "CALLING"]

var _client: Node
var _name_input: LineEdit
var _run_button: Button
var _retry_button: Button
var _refresh_button: Button
var _run_status: Label
var _board_status: Label
var _entries: VBoxContainer
var _busy := false
var _active_run_id := ""
var _run_started_msec := 0
var _next_room := 0
var _pending_run_id := ""
var _pending_elapsed_ms := 0

func _ready() -> void:
	add_theme_stylebox_override("panel", _panel_style())
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	add_child(content)
	var heading := Label.new()
	heading.text = "FIELD TRIAL  /  ONLINE TIMES"
	heading.add_theme_font_size_override("font_size", 18)
	heading.add_theme_color_override("font_color", Color("f4e6c1"))
	content.add_child(heading)
	var description := Label.new()
	description.text = "Clear MEMORY → PATHS → CALLING. Fastest full run wins. Guest nickname only; your wallet marks stay separate. Offline play and local saves work without this board."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_color_override("font_color", Color("c9d7d4"))
	content.add_child(description)
	var trust := Label.new()
	trust.text = "CASUAL · CLIENT-REPORTED TIME · NOT ANTI-CHEAT VERIFIED"
	trust.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trust.add_theme_font_size_override("font_size", 11)
	trust.add_theme_color_override("font_color", Color("ffd166"))
	content.add_child(trust)
	_name_input = LineEdit.new()
	_name_input.text = "Explorer"
	_name_input.placeholder_text = "Public nickname (1–48 characters)"
	_name_input.max_length = 48
	_name_input.custom_minimum_size.y = 44
	content.add_child(_name_input)
	_run_button = Button.new()
	_run_button.text = "START THREE-ROOM TIMED RUN"
	_run_button.custom_minimum_size.y = 48
	_style_button(_run_button)
	_run_button.pressed.connect(_start_timed_run)
	content.add_child(_run_button)
	_run_status = Label.new()
	_run_status.text = "A server-issued guest ticket starts only when you choose a timed run."
	_run_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_run_status.add_theme_color_override("font_color", Color("d7e1dc"))
	content.add_child(_run_status)
	var row := HBoxContainer.new()
	content.add_child(row)
	_refresh_button = Button.new()
	_refresh_button.text = "REFRESH TIMES"
	_refresh_button.custom_minimum_size.y = 42
	_style_button(_refresh_button)
	_refresh_button.pressed.connect(_refresh_board)
	row.add_child(_refresh_button)
	_retry_button = Button.new()
	_retry_button.text = "RETRY SAME RESULT"
	_retry_button.custom_minimum_size.y = 42
	_retry_button.visible = false
	_style_button(_retry_button)
	_retry_button.pressed.connect(_retry_submission)
	row.add_child(_retry_button)
	_board_status = Label.new()
	_board_status.text = "Loading the online board…"
	_board_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_board_status.add_theme_color_override("font_color", Color("69e0c1"))
	content.add_child(_board_status)
	_entries = VBoxContainer.new()
	_entries.add_theme_constant_override("separation", 3)
	content.add_child(_entries)
	_client = ONLINE_CLIENT.new()
	_client.board_id = BOARD_ID
	_client.rules_version = RULES_VERSION
	add_child(_client)
	call_deferred("_refresh_board")

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("16232c")
	style.border_color = Color("426d68")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

func _style_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("18333a")
	normal.border_color = Color("3d776f")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("23484a")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover.duplicate())
	button.add_theme_stylebox_override("disabled", normal.duplicate())
	button.add_theme_color_override("font_color", Color("e4f0e8"))
	button.add_theme_color_override("font_disabled_color", Color("96aaa4"))

func _start_timed_run() -> void:
	if _busy:
		return
	var nickname := _name_input.text.strip_edges()
	if nickname.is_empty() or nickname.length() > 48:
		_run_status.text = "Enter a nickname between 1 and 48 characters."
		return
	if not _pending_run_id.is_empty():
		_run_status.text = "Starting a fresh run; the previous unconfirmed result will no longer be retryable."
		_pending_run_id = ""
		_pending_elapsed_ms = 0
		_retry_button.visible = false
	_busy = true
	_set_busy(true)
	_run_status.text = "Connecting to the online board… local play remains available."
	var guest: Dictionary = await _client.ensure_guest(nickname)
	if not guest.get("ok", false):
		_finish_start_error(guest)
		return
	if guest.get("identity_persistent", true) == false:
		_run_status.text = "Guest identity is active for this session, but could not be saved on this device."
	var ticket: Dictionary = await _client.begin_run()
	if not ticket.get("ok", false):
		_finish_start_error(ticket)
		return
	var data: Variant = ticket.get("data", {})
	if not data is Dictionary or str(data.get("runId", "")).is_empty():
		_finish_start_error({"error":"invalid_server_response"})
		return
	_active_run_id = str(data["runId"])
	_next_room = 0
	_run_started_msec = Time.get_ticks_msec()
	_busy = false
	_set_busy(false)
	_run_status.text = "TIMED RUN LIVE · Solve MEMORY, then PATHS, then CALLING. Time starts now."
	run_started.emit()

func record_room_solved(room_index: int) -> void:
	if _active_run_id.is_empty() or _busy:
		return
	if room_index != _next_room:
		_run_status.text = "Ranked order is MEMORY → PATHS → CALLING. This room did not count for the timed run; keep your local mark."
		return
	_next_room += 1
	if _next_room < ROOM_NAMES.size():
		_run_status.text = "%d / 3 rooms cleared in the timed run. Next: %s." % [_next_room, ROOM_NAMES[_next_room]]
		return
	_pending_run_id = _active_run_id
	_pending_elapsed_ms = maxi(1000, Time.get_ticks_msec() - _run_started_msec)
	_active_run_id = ""
	_run_status.text = "All three rooms clear in %s. Submitting to the online board…" % _format_time(_pending_elapsed_ms)
	_submit_pending()

func _submit_pending() -> void:
	if _pending_run_id.is_empty() or _busy:
		return
	_busy = true
	_set_busy(true)
	_retry_button.visible = false
	var result: Dictionary = await _client.submit_run(_pending_run_id, _pending_elapsed_ms, _pending_elapsed_ms)
	_busy = false
	_set_busy(false)
	if not result.get("ok", false):
		_run_status.text = "Submission not confirmed (%s). Local marks are safe; retry sends this same run and exact time." % _error_code(result)
		_retry_button.visible = true
		return
	_pending_run_id = ""
	var accepted: Variant = result.get("data", {})
	_run_status.text = "Time %s accepted as a client-reported casual result. Refreshing standings…" % _format_time(_pending_elapsed_ms)
	if accepted is Dictionary and accepted.get("trust", "") == "client_reported":
		_run_status.text = "Time %s accepted (client-reported casual result). Refreshing standings…" % _format_time(_pending_elapsed_ms)
	_pending_elapsed_ms = 0
	await _refresh_board()

func _retry_submission() -> void:
	if _pending_run_id.is_empty() or _busy:
		return
	_run_status.text = "Retrying the same server run and elapsed time…"
	_submit_pending()

func _refresh_board() -> void:
	if _client == null or _busy:
		return
	_refresh_button.disabled = true
	_board_status.text = "Refreshing live standings…"
	var result: Dictionary = await _client.read_board(10)
	_refresh_button.disabled = false
	for child in _entries.get_children():
		child.queue_free()
	if not result.get("ok", false):
		_board_status.text = "Online standings unavailable (%s). This does not affect local play." % _error_code(result)
		return
	var data: Variant = result.get("data", {})
	if not data is Dictionary:
		_board_status.text = "The leaderboard response was not recognized. Local play is unaffected."
		return
	_board_status.text = "TOP TIMES · %s · CLIENT-REPORTED" % str(data.get("rulesVersion", RULES_VERSION)).to_upper()
	var entries: Variant = data.get("entries", [])
	if not entries is Array or entries.is_empty():
		var empty := Label.new()
		empty.text = "No ranked runs yet. Clear all three rooms to set the first time."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_entries.add_child(empty)
		return
	for value in entries:
		if not value is Dictionary:
			continue
		var line := Label.new()
		line.text = "%02d   %s   ·   %s" % [int(value.get("rank", _entries.get_child_count() + 1)), str(value.get("displayName", "Explorer")), _format_time(int(value.get("score", 0)))]
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.add_theme_color_override("font_color", Color("f4e6c1") if _entries.get_child_count() == 0 else Color("c9d7d4"))
		_entries.add_child(line)

func _finish_start_error(result: Dictionary) -> void:
	_busy = false
	_set_busy(false)
	_run_status.text = "Online run could not start (%s). Offline puzzles, marks, and saves still work." % _error_code(result)

func _set_busy(value: bool) -> void:
	_run_button.disabled = value
	_refresh_button.disabled = value
	_retry_button.disabled = value

func _error_code(result: Dictionary) -> String:
	var code := str(result.get("error", "online_leaderboard_unavailable"))
	match code:
		"online_preview_requires_checkpoint":
			return "checkpoint Preview is required for online rankings"
		"leaderboard_read_only":
			return "this saved-version preview is read-only"
		"online_leaderboard_not_configured":
			return "online API is not configured"
		"client_upgrade_required":
			return "refresh to load the current rules; offline play is unchanged"
		"guest_session_expired", "guest_session_required":
			return "guest identity expired; start a new guest session"
		"score_outside_rules", "run_rules_changed":
			return "the server rejected this time under the current board rules"
		_:
			return code

func _format_time(milliseconds: int) -> String:
	var minutes := int(milliseconds / 60000)
	var seconds := int(milliseconds / 1000) % 60
	var remainder := milliseconds % 1000
	return "%02d:%02d.%03d" % [minutes, seconds, remainder]
