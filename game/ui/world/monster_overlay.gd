extends Node2D

const BURN_COLOR := Color(1.0, 0.55, 0.15)
const SHOCK_COLOR := Color(0.78, 0.62, 1.0)

const ELEM_HINT_GAP := 700

var m: Monster
var custom_draw := true
var _had_content := false
var _elem_hint_at := 0


func _ready() -> void:
	m.freeze_changed.connect(_freeze)
	m.shield_absorbed.connect(_shield)
	m.element_scaled.connect(_element)


func _freeze(frozen: bool, shattered: bool) -> void:
	m.anim.still = frozen
	if not m.dead:
		m.anim.tint = Monster.ICE_TINT if frozen else m._tint0
	if shattered:
		FxLib.ice_shatter(SceneFeedback.of(self), m.center())


func _shield(origin: Vector2, broken: bool) -> void:
	m.anim.flash(0.06, Color(1.0, 0.5, 0.5))
	FxLib.sparks(SceneFeedback.of(self), m.center(), (m.global_position - origin).normalized(), 4)
	if broken:
		FxLib.blood_mist(SceneFeedback.of(self), m.center(), 8)


func _element(element: StringName, weak: bool) -> void:
	var now := Time.get_ticks_msec()
	if now < _elem_hint_at:
		return
	_elem_hint_at = now + ELEM_HINT_GAP
	var color: Color = Combat.ELEM_COLORS.get(element, Color(0.6, 0.85, 1.0)) if weak else Color(0.75, 0.62, 0.5)
	m.combat.damage_text(m.global_position + Vector2(0, -m.body_height - 14), "弱点" if weak else "抵抗", color)


func _process(_delta: float) -> void:
	var active := custom_draw or m.needs_overlay()
	if active or _had_content:
		queue_redraw()
	_had_content = active


func _draw() -> void:
	if custom_draw:
		m._draw_overlay(self)
	if m.dead or (not custom_draw and not m.needs_overlay()):
		return
	var top := - m.body_height + m.visual.position.y
	if m.burn_stacks > 0 or m.freeze_left > 0.0 or m.shock_left > 0.0 or m.prison_left > 0.0:
		m._draw_elements(self, top)
	var ccy := top - 8.0 - float(int(m._clock * 3.0) % 2)
	var pair := m.curse != &"" and m.curse2 != &""
	for k in 2:
		var cid: StringName = m.curse if k == 0 else m.curse2
		if cid == &"":
			continue
		var cc: Color = Monster.CURSE_COLORS.get(cid, Color.WHITE)
		var cx := (-2.0 if k == 0 else 2.0) if pair else 0.0
		for q in [Vector2(0, -1), Vector2(-1, 0), Vector2(0, 0), Vector2(1, 0), Vector2(0, 1)]:
			draw_rect(Rect2(Vector2(cx + q.x, ccy + q.y), Vector2.ONE), cc if q != Vector2.ZERO else cc.lightened(0.5))
	if m.shield_hp > 0.0:
		PrimDraw.arc(self, Vector2(0, top * 0.5), m.body_height * 0.45 + 3.0, 0.0, TAU, 24, Color(1.0, 0.3, 0.3, 0.7), 1.0, Vector2(1.0, 1.25))
	if m.stun_left > 0.0 and m.freeze_left <= 0.0 and m.prison_left <= 0.0:
		for i in 3:
			var a := m._clock * 6.0 + TAU * i / 3.0
			draw_rect(Rect2((Vector2(cos(a) * 6.0, top - 4.0 + sin(a) * 2.0)).round(), Vector2.ONE), Color(1.0, 0.95, 0.4))

	if m.fear_left > 0.0:
		var y := top - 9.0 - float(int(m._clock * 8.0) % 2)
		draw_rect(Rect2(Vector2(-1, y), Vector2(2, 4)), Color(0.75, 0.45, 1.0))
		draw_rect(Rect2(Vector2(-1, y + 5.0), Vector2(2, 1)), Color(0.75, 0.45, 1.0))
	if m.is_vulnerable() and int(m._clock * 5.0) % 3 != 0:
		var cy := top * 0.55
		var col := Color(1.0, 0.25, 0.15, 0.9)
		for p in [Vector2(-2, 0), Vector2(-1, 1), Vector2(0, 0), Vector2(1, -1), Vector2(2, 0), Vector2(0, 2), Vector2(-1, 3)]:
			draw_rect(Rect2(Vector2(p.x, cy + p.y), Vector2.ONE), col)
	if m.is_slowed():
		var col := Color(0.75, 0.95, 1.0, 0.95) if m.chill_left > 0.0 else Color(0.6, 0.75, 0.9, 0.85)
		for i in 3:
			var x := - m.radius + (m.radius * 2.0) * (i + 0.5) / 3.0 + sin(m._clock * 3.0 + i) * 1.0
			draw_rect(Rect2(Vector2(roundf(x), 1), Vector2.ONE), col)
	if m.life < m.max_life and m.head_bar:
		var w := 22.0 if m.elite else (24.0 if m.body_height > 40.0 else 12.0)
		var at := Vector2( - roundf(w / 2.0), top - 4.0)
		var edge := Color(0.85, 0.65, 0.2) if m.elite else (Color(0.4, 0.55, 1.0) if m.champion else Color(0, 0, 0, 0.7))
		draw_rect(Rect2(at - Vector2.ONE, Vector2(w + 2.0, 3.0)), edge)
		draw_rect(Rect2(at, Vector2(w, 1.0)), Color(0.2, 0.05, 0.05))
		draw_rect(Rect2(at, Vector2(roundf(w * m.life / m.max_life), 1.0)), Color(0.9, 0.15, 0.1))


static func draw_elements(m: Monster, o: Node2D, top: float) -> void:
	var w := m.radius + 1.0
	if m.freeze_left > 0.0:
		o.draw_rect(Rect2(Vector2( - w, top + 1.0), Vector2(w * 2.0, - top - 1.0)), Color(0.55, 0.85, 1.0, 0.3))
		o.draw_rect(Rect2(Vector2( - w, top + 1.0), Vector2(w * 2.0, 1.0)), Color(0.9, 1.0, 1.0, 0.8))
		for k in 3:
			var x := - w + 1.0 + (w * 2.0 - 2.0) * k / 2.0
			o.draw_rect(Rect2(Vector2(roundf(x), roundf(top * (0.3 + 0.2 * k))), Vector2(1, 2)), Color(0.95, 1.0, 1.0, 0.9))

	if m.burn_stacks > 0:
		for k in m.burn_stacks:
			var x := - w + (w * 2.0) * (k + 0.5) / float(m.burn_stacks)
			var h := 2.0 + float(int(m._clock * 10.0 + k * 3) % 3)
			var y := roundf(top * (0.35 + 0.12 * (k % 3)))
			o.draw_rect(Rect2(Vector2(roundf(x), y - h), Vector2(1, h)), BURN_COLOR)
			o.draw_rect(Rect2(Vector2(roundf(x), y - h - 1.0), Vector2(1, 1)), Color(1.0, 0.95, 0.55))
	if m.shock_left > 0.0 and int(m._clock * 12.0) % 3 != 0:
		var y0 := roundf(top * 0.6)
		var x := - w + float(int(m._clock * 23.0) % int(w * 2.0))
		var pts := [Vector2(0, 0), Vector2(1, 1), Vector2(0, 2), Vector2(1, 3), Vector2(2, 3)]
		for pt in pts:
			o.draw_rect(Rect2(Vector2(x, y0) + pt, Vector2.ONE), SHOCK_COLOR)
