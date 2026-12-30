class_name DialogBox
extends Control

@onready var _session := Combat.session_of(self)


signal finished(choice: String)
signal chosen(choice: String)
signal said

const BOX_H := 104.0
const HISTORY_W := 320.0
const EXCERPT := 18

const FACES := {
	"玛拉": "mara", "艾琳": "eileen", "独眼库伯": "kuber", "莉娅": "lia", "格雷戈": "gregor", "塞拉菲娜": "serafina",
	"贝拉": "bella", "提姆": "tim", "小皮普": "pip", "洛温": "rowan", "老雷格": "reg", "布兰": "bran", "托马": "tomas", "老霍布": "hob",
	"塞拉菲娜的幻影": "serafina",
	"奥莎": "osha", "贝恩": "bain", "萨尔": "sal", "贝壳婆婆": "shell", "诺拉": "nora", "卡姆": "cam", "琳": "lin", "小鳔": "biao", "托斯": "tos",
	"赫尔达": "helda", "塔克": "tuck", "老布伦": "brun", "敲石人": "knocker", "薇拉": "vera", "艾拉": "ela", "科尔": "cole", "吉姆": "jim", "老狗": "dog", "瑟恩": "sern",
	"哈康": "hakon", "补网的女人": "mira", "科班": "koban", "凯洛": "kailo", "老萨格": "sag", "娜妲": "nada", "小锚": "anchor",
	"老鲁": "lu", "罗莎": "rosa", "温德": "wend",
	"火焰恶魔的化身": "ember",
	"水魔王的化身": "tide",
	"古代狂战士的化身": "war",
	"邪恶术士的化身": "warlock",
	"冰魔的化身": "frost",
	"瘟疫法师的化身": "plague",
	"堕落国王的化身": "king",
	"智者": "sage",
}

var speaker := ""
var role := ""
var portrait_color := Color(0.4, 0.3, 0.25)
var lines: Array = []
var action := ""
var actions: Array = []
var menu := Callable()
var history := Callable()
var greeting := ""

var _i := 0
var _text: Label
var _progress: Label
var _arrow: Label
var _end: HBoxContainer
var _skip: Button
var _history_box: Control
var _speaking := false
var _t := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := UiKit.dim(0.4)
	dim.gui_input.connect(_on_tap)
	add_child(dim)
	_skip = UiKit.button("跳过 →", 11)
	_skip.anchor_left = 1.0
	_skip.anchor_right = 1.0
	_skip.offset_left = -86
	_skip.offset_right = -12
	_skip.offset_top = 8
	_skip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_skip.pressed.connect( func():
		_mark_read()
		if menu.is_valid():
			_show_end()
		else:
			finished.emit("离开"))
	add_child(_skip)
	var box := UiKit.panel()
	box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	box.offset_left = 12
	box.offset_right = -12
	box.offset_top = - BOX_H - 8
	box.offset_bottom = -8
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.gui_input.connect(_on_tap)
	add_child(box)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(h)
	var face := Portrait.new()
	face.color = portrait_color
	face.letter = speaker.left(1)
	if FACES.has(speaker):
		face.tex = load("res://assets/placeholder/characters/portrait_%s.png" % FACES[speaker])
	h.add_child(face)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.add_child(UiKit.label(speaker, 13, UiKit.GOLD))
	head.add_child(UiKit.label(role, 11, UiKit.DIM))
	head.add_child(UiKit.spacer())
	_progress = UiKit.label("", 11, UiKit.DIM)
	head.add_child(_progress)
	v.add_child(head)
	_text = UiKit.label("", 12)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_text)
	var foot := HBoxContainer.new()
	foot.add_child(UiKit.spacer())
	_end = HBoxContainer.new()
	_end.add_theme_constant_override("separation", 6)
	_end.visible = false
	foot.add_child(_end)
	_arrow = UiKit.label("↓", 11, UiKit.GOLD)
	foot.add_child(_arrow)
	v.add_child(foot)
	for c in [head, foot]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if menu.is_valid() and lines.is_empty():
		_text.text = greeting
		_text.visible_characters = -1
		_show_menu()
	else:
		say(lines)


func say(new_lines: Array, replay := false) -> void:
	if new_lines.is_empty():
		new_lines = ["……"]
	lines = new_lines
	_speaking = true
	_skip.visible = true
	_close_history()
	_show_line(0)
	if not replay and _session.options.value("skip_read") == 0 and _key() in _session.profile.get("read_dialogs", []):
		_show_line(lines.size() - 1)
		_show_end()


func _key() -> int:
	return hash("\n".join(lines))


func _mark_read() -> void:
	if _session.profile.is_empty():
		return
	var read: Array = _session.profile.get_or_add("read_dialogs", [])
	if not _key() in read:
		read.append(_key())


func _process(delta: float) -> void:
	_t += delta
	_arrow.visible = _i < lines.size() and not _end.visible
	_arrow.position.y = - absf(sin(_t * 5.0)) * 2.0


func _show_line(i: int) -> void:
	_i = i
	_text.text = String(lines[i])
	_text.visible_characters = -1
	_progress.text = "%d/%d" % [i + 1, lines.size()]
	_end.visible = false


func _on_tap(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or _end.visible:
		return
	if _i + 1 < lines.size():
		_show_line(_i + 1)
	else:
		_show_end()


func _show_end() -> void:
	_mark_read()
	if menu.is_valid():
		if _speaking and not lines.is_empty():
			_show_line(lines.size() - 1)
		_speaking = false
		said.emit()
		if not _speaking and not is_queued_for_deletion():
			_show_menu()
		return
	UiScreen.clear(_end)
	var opts: Array = actions + ["离开"] if not actions.is_empty() else ([action] if action != "" else []) + ["再听一遍", "离开"]
	for o in opts:
		var b := UiKit.button(o, 12)
		b.pressed.connect( func():
			if o == "再听一遍":
				_show_line(0)
			else:
				finished.emit(o))
		_end.add_child(b)
	_end.visible = true


func _show_menu() -> void:
	_skip.visible = false
	_progress.text = ""
	UiScreen.clear(_end)
	for o: String in menu.call():
		var b := UiKit.button(o, 12)
		var key := o.split(" ")[0]
		b.pressed.connect( func():
			if key == "往事":
				_open_history()
			elif key == "离开":
				finished.emit("离开")
			else:
				chosen.emit(key))
		_end.add_child(b)
	_end.visible = true


func _open_history() -> void:
	_close_history()
	var list: Array = history.call() if history.is_valid() else []
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_bottom = - BOX_H - 12
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_history_box = center
	var p := UiKit.panel(Vector2(HISTORY_W, 0))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var head := HBoxContainer.new()
	head.add_child(UiKit.label("往事 · " + speaker, 13, UiKit.GOLD))
	head.add_child(UiKit.spacer())
	var back := UiKit.button("返回", 11)
	back.pressed.connect(_close_history)
	head.add_child(back)
	v.add_child(head)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(HISTORY_W, minf(list.size() * 30.0, get_viewport_rect().size.y - BOX_H - 80.0))
	v.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 4)
	scroll.add_child(rows)
	for i in list.size():
		var chapter: Array = list[i]
		var first := String(chapter[0])
		var b := UiKit.button("%d　%s" % [i + 1, first.left(EXCERPT) + ("…" if first.length() > EXCERPT else "")], 11)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect( func(): say(chapter, true))
		rows.add_child(b)


func _close_history() -> void:
	if _history_box != null:
		_history_box.queue_free()
		_history_box = null


var _notices: VBoxContainer


func notice(text: String, seconds := 2.6) -> void:
	if _notices == null:
		_notices = VBoxContainer.new()
		_notices.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_notices)
		_notices.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		_notices.offset_left = 100.0
		_notices.offset_right = -100.0
		_notices.offset_top = 40.0
	var l := UiKit.label(text, 12, UiKit.GOLD)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notices.add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(seconds)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)


class Portrait extends Control:
	var color := Color.GRAY
	var letter := ""
	var tex: Texture2D

	func _init() -> void:
		custom_minimum_size = Vector2(64, 64)
		size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if tex != null:
			draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
			draw_style_box(UiKit.frame_box(), Rect2(Vector2.ZERO, size).grow(1.0))
			return
		draw_rect(Rect2(Vector2.ZERO, size), color.darkened(0.4))
		draw_rect(Rect2(Vector2(8, 8), size - Vector2(16, 8)), color)
		draw_style_box(UiKit.frame_box(), Rect2(Vector2.ZERO, size).grow(1.0))
		draw_string(ThemeDB.fallback_font, Vector2(0, 42), letter, HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, Color(1, 1, 1, 0.85))
