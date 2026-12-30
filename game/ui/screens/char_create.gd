class_name CharCreate
extends Control


signal created(c: Dictionary)
signal back_pressed

var can_go_back := true
var _cls := ClassDefs.DEFAULT
var _class_btns := {}
var _pic: TextureRect
var _title: Label
var _story: Label
var _hint: Label

var _name_edit: LineEdit
var _error: Label


var store: CampaignStore


func _init(repository: CampaignStore) -> void:
	store = repository


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = UiKit.BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	add_child(margin)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	margin.add_child(v)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	v.add_child(top)
	if can_go_back:
		var back := UiKit.button("← 返回", 12)
		back.pressed.connect( func(): back_pressed.emit())
		top.add_child(back)
	top.add_child(UiKit.label("创建角色", 15, UiKit.GOLD))

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	v.add_child(body)
	var classes := VBoxContainer.new()
	classes.custom_minimum_size = Vector2(200, 0)
	classes.add_theme_constant_override("separation", 6)
	body.add_child(classes)
	for k: String in ClassDefs.ids():
		var d := ClassDefs.def(k)
		var cb := UiKit.button("""%s
%s""" %[d.name, d.tag], 12)
		cb.toggle_mode = true
		cb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		cb.custom_minimum_size = Vector2(0, 44)
		cb.pressed.connect(_pick.bind(k))
		classes.add_child(cb)
		_class_btns[k] = cb
	var more := UiKit.button("""【锁】更多职业
以后加入""", 12)
	more.disabled = true
	more.alignment = HORIZONTAL_ALIGNMENT_LEFT
	more.custom_minimum_size = Vector2(0, 44)
	classes.add_child(more)

	var right := UiKit.panel()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(right)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	right.add_child(rv)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	rv.add_child(head)
	_pic = TextureRect.new()
	_pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pic.custom_minimum_size = Vector2(80, 80)
	head.add_child(_pic)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(text)
	_title = UiKit.label("", 16)
	text.add_child(_title)
	_story = UiKit.label("", 11, UiKit.DIM)
	_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(_story)
	_hint = UiKit.label("", 11)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(_hint)
	_pick(_cls)

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(fill)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	rv.add_child(row)
	row.add_child(UiKit.label("名字", 12))
	_name_edit = LineEdit.new()
	_name_edit.max_length = 12
	_name_edit.placeholder_text = "1～12 个字符"
	_name_edit.custom_minimum_size = Vector2(180, 0)
	_name_edit.add_theme_font_size_override("font_size", 12)
	_name_edit.text_submitted.connect( func(_t): _submit())
	row.add_child(_name_edit)
	var bottom := HBoxContainer.new()
	rv.add_child(bottom)
	_error = UiKit.label("", 11, UiKit.RED)
	_error.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(_error)
	var go := UiKit.button("开始冒险", 13, 120)
	go.pressed.connect(_submit)
	bottom.add_child(go)


func _submit() -> void:
	var n := _name_edit.text.strip_edges()
	if n.is_empty():
		_error.text = "请输入名字"
		return
	if n.length() > 12:
		_error.text = "名字最多 12 个字符"
		return
	if store.name_taken(n):
		_error.text = "已有同名角色，换一个名字"
		return
	created.emit(store.new_character(n, _cls))


func _pick(cls: String) -> void:
	_cls = cls
	for k in _class_btns:
		_class_btns[k].button_pressed = k == cls
	var d := ClassDefs.def(cls)
	_pic.texture = load(d.texture)
	_title.text = d.name
	_story.text = d.story
	_hint.text = d.skills_hint
