class_name DeathScreen
extends Control

@onready var _session := Combat.session_of(self)


signal revive_pressed
signal revive_here_pressed

const TIPS := [
	"战吼能降低敌人的护甲",
	"跳斩落地时会把周围的怪震开",
	"红圈出现后就不会再跟着你走，往外走就能躲开",
	"腐尸死后会爆炸，杀完快走开",
	"先打掉施法者，后面会轻松很多",
	"药水的冷却很短，别等到快死了才喝",
	"旋风斩可以一边转一边走",
]

var gold_lost := 0
var can_revive_here := false
var revive_text := ""
var revives_left := 0
var revive_note := ""
var cause := ""
var revive_wait := Callable()
var wait_text := "等退潮"
var _ad: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SceneFeedback.of(self).play(&"player_death", -2.0, 0.0)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tint := UiKit.dim(0.0)
	tint.color = Color(0.25, 0.02, 0.02, 0.0)
	add_child(tint)
	tint.create_tween().tween_property(tint, "color:a", 0.55, 0.8)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	center.add_child(v)
	var title := UiKit.label("你倒下了", 22, UiKit.RED)
	title.add_theme_constant_override("outline_size", 5)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	var lost := UiKit.label("损失了 %d 金币（身上的 10%%）" % gold_lost if gold_lost > 0 else "身上没有金币可以损失", 12)
	var btn := UiKit.button(revive_text if revive_text != "" else "在%s复活" % String(RegionDefs.get_def(RegionDefs.act_town(int(_session.hero.get("act", 1)) - 1)).title), 13, 140)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect( func(): revive_pressed.emit())
	var tip := UiKit.label("提示：" + TIPS[randi() % TIPS.size()], 11, UiKit.DIM)
	var items: Array = [title]
	if cause != "":
		items.append(UiKit.label("死亡原因：" + cause, 13, Color(1.0, 0.75, 0.6)))
	items.append(lost)
	if can_revive_here:
		var ad := UiKit.ad_button("看广告 · 原地复活（金币不损失）", 13, 140)
		ad.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ad.pressed.connect( func():
			if _wait_left() <= 0.0:
				revive_here_pressed.emit())
		_ad = ad
		_update_ad()
		items.append(ad)
		items.append(_note("这趟出城还能原地复活 %d 次 · 回城重置" % revives_left))
	elif revive_note != "":
		items.append(_note(revive_note))
	items.append_array([btn, tip])
	for l in items:
		if l is Label:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.5)


func _process(_delta: float) -> void:
	if _ad != null:
		_update_ad()


func _wait_left() -> float:
	return float(revive_wait.call()) if revive_wait.is_valid() else 0.0


func _update_ad() -> void:
	var w := _wait_left()
	_ad.disabled = w > 0.0
	var text := "◆ %s（还有 %d 秒）· 原地复活" % [wait_text, ceili(w)] if w > 0.0 else "◆ 看广告 · 原地复活（金币不损失）"
	if _ad.text != text:
		_ad.text = text


func _note(text: String) -> Label:
	var l := UiKit.label(text, 10, UiKit.DIM)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l
