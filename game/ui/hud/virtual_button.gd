class_name VirtualButton
extends Control


const TEXT_COLOR: Color = Color(0.96, 0.9, 0.8)

const RINGS := {"ring_attack": 8.0, "ring_skill": 6.0, "ring_small": 5.0}


var radius: float = 24.0:
	set(value):
		if is_equal_approx(radius, value):
			return
		radius = value
		queue_redraw()

var square: bool = false:
	set(value):
		if square == value:
			return
		square = value
		queue_redraw()

var label: String = "":
	set(value):
		if label == value:
			return
		label = value
		queue_redraw()

var label_size: int = 16:
	set(value):
		if label_size == value:
			return
		label_size = value
		queue_redraw()

var label_color: Color = TEXT_COLOR:
	set(value):
		if label_color == value:
			return
		label_color = value
		queue_redraw()

var key_hint: String = "":
	set(value):
		if key_hint == value:
			return
		key_hint = value
		queue_redraw()

var skill: Skill:
	set(value):
		if skill == value:
			return
		skill = value
		_glow = 0.0
		_skill_affordable = true
		if skill != null:
			_update_skill_display(0.0)
		_update_processing()
		queue_redraw()


var count: int = -1:
	set(value):
		if count == value:
			return
		count = value
		queue_redraw()


var cooldown_left: float = 0.0:
	set(value):
		if is_equal_approx(cooldown_left, value):
			return
		cooldown_left = value
		queue_redraw()

var cooldown_total: float = 0.0:
	set(value):
		if is_equal_approx(cooldown_total, value):
			return
		cooldown_total = value
		queue_redraw()

var held: bool = false:
	set(value):
		if held == value:
			return
		held = value
		if not held:
			held_time = 0.0
		_update_processing()
		queue_redraw()

var held_time: float = 0.0
var release_cast: bool = false
var key_held: bool = false:
	set(value):
		if key_held == value:
			return
		key_held = value
		queue_redraw()

var drag_vec: Vector2 = Vector2.ZERO:
	set(value):
		if drag_vec == value:
			return
		drag_vec = value
		queue_redraw()

var alpha: float = 0.8:
	set(value):
		if is_equal_approx(alpha, value):
			return
		alpha = value
		queue_redraw()

var accent: Color = Color(0.85, 0.72, 0.5):
	set(value):
		if accent == value:
			return
		accent = value
		queue_redraw()

var glow_when_affordable: bool = false


var notify: int = 0:
	set(value):
		if notify == value:
			return
		notify = value
		_notify_t = 0.0
		_update_processing()
		queue_redraw()
var _notify_t := 0.0

var _glow: float = 0.0
var _skill_affordable: bool = true
var _cooldown_ratio: float = 0.0
var _cooldown_seconds: int = 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_update_processing()


func place(center: Vector2, r: float) -> void:
	radius = r
	size = Vector2(r * 2.0, r * 2.0)
	position = center - Vector2(r, r)


func center_global() -> Vector2:
	return global_position + size * 0.5


func hit(pos: Vector2) -> bool:
	if square:
		return get_global_rect().grow(3.0).has_point(pos)
	return pos.distance_to(center_global()) <= radius + 5.0


func is_down() -> bool:
	return held or key_held


func _update_processing() -> void:
	set_process(skill != null or held or notify > 0)


func _process(delta: float) -> void:
	if held:
		held_time += delta
	if notify > 0:
		_notify_t += delta
		queue_redraw()
	if skill != null:
		_update_skill_display(delta)


func _update_skill_display(delta: float) -> void:
	var affordable: bool = skill.affordable()
	var ratio: float = skill.cooldown_ratio() if skill.cd_left > 0.0 else 0.0
	if ratio <= 0.02:
		ratio = 0.0
	var seconds: int = ceili(skill.cd_left) if ratio > 0.0 else 0
	var previous_glow: float = _glow
	if glow_when_affordable and affordable and not _skill_affordable:
		_glow = 1.0
	_glow = maxf(_glow - delta * 1.6, 0.0)
	if affordable != _skill_affordable or ratio != _cooldown_ratio or seconds != _cooldown_seconds or _glow != previous_glow:
		_skill_affordable = affordable
		_cooldown_ratio = ratio
		_cooldown_seconds = seconds
		queue_redraw()


func _ring_name() -> String:
	if radius >= 33.0:
		return "ring_attack"
	if radius >= 24.0:
		return "ring_skill"
	return "ring_small"


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var down: bool = is_down()
	var bg: Color = Color(0.1, 0.07, 0.06, (0.78 if down else 0.5) * alpha)
	var ring_name := _ring_name()
	var ring_tex: Texture2D = UiKit.tex(ring_name + ("_down" if down else ""))
	var ring_k: float = radius * 2.0 / ring_tex.get_width()
	var inner: float = radius - float(RINGS[ring_name]) * ring_k + 1.0
	if square:
		var sb: StyleBoxTexture = UiKit.nine_cached("button_pressed" if down else "button", 6)
		sb.modulate_color = Color(1, 1, 1, alpha)
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
	else:
		draw_circle(c, inner, bg, true, -1.0, true)

	var ratio: float = _cooldown_ratio
	if skill == null:
		ratio = cooldown_left / cooldown_total if cooldown_total > 0.0 else 0.0
	var disabled: bool = count == 0 or (skill != null and not _skill_affordable)
	var tex: Texture2D = skill.icon() if skill != null else null
	if tex != null:

		var k: float = maxf(0.5, floorf((radius * 2.0 - 8.0) / tex.get_width()))
		var icon_size: Vector2 = tex.get_size() * k
		draw_texture_rect(tex, Rect2((c - icon_size * 0.5).floor(), icon_size), false, Color(1, 1, 1, alpha if not disabled else alpha * 0.45))
	else:
		var txt := label_color
		if notify > 0:
			txt = TEXT_COLOR.lerp(Color(1.0, 0.86, 0.4), 0.5 + 0.5 * sin(_notify_t * 4.0))
		_text(c, label, label_size, Color(txt, alpha if not disabled else alpha * 0.45))
	if disabled and not square:
		draw_circle(c, inner, Color(0.3, 0.3, 0.3, 0.45 * alpha), true, -1.0, true)
	if ratio > 0.02:
		_pie(c, inner if not square else radius - 1.0, ratio, Color(0, 0, 0, 0.55 * alpha))
	if not square:
		draw_texture_rect(ring_tex, Rect2(c - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false, Color(1, 1, 1, alpha))
	if ratio > 0.02 and skill != null:
		_text(c, str(_cooldown_seconds), 14, Color(1, 1, 1, alpha))
	if key_hint != "":
		_text(c + Vector2(radius * 0.55, radius * 0.6), key_hint, 9, Color(TEXT_COLOR, 0.6 * alpha))
	if count >= 0:
		_text(c + Vector2(0, radius * 0.62), str(count), 10, Color(TEXT_COLOR, alpha))
	if _glow > 0.0:
		draw_arc(c, radius + 2.0, 0.0, TAU, 48, Color(1.0, 0.6, 0.2, _glow), 3.0, true)
	if notify > 0:
		_draw_notify(c)
	if held and drag_vec.length() > 4.0:
		draw_circle(c + drag_vec.limit_length(radius), 6.0, Color(accent, 0.9), true, -1.0, true)


func _draw_notify(c: Vector2) -> void:
	var k := 0.5 + 0.5 * sin(_notify_t * 4.0)
	var gold := Color(1.0, 0.82, 0.35)
	for i in 4:
		var a := (1.0 - i * 0.24) * (0.55 + 0.45 * k) * alpha
		if square:
			draw_rect(Rect2(Vector2(0.5, 0.5), size - Vector2.ONE).grow(float(i)), Color(gold.lightened(0.3 * (1.0 - k)), a), false, 1.0)
		else:
			draw_arc(c, radius + 1.5 + i, 0.0, TAU, 48, Color(gold, a), 1.0, true)
	if square:
		var sw := fmod(_notify_t, 2.5) / 0.6
		if sw < 1.0:
			var x0 := lerpf( - size.y, size.x, sw)
			for y in int(size.y):
				for d in 3:
					var x := x0 + (size.y - y) * 0.6 + d
					if x >= 2.0 and x < size.x - 2.0:
						draw_rect(Rect2(floorf(x), y, 1, 1), Color(1.0, 0.95, 0.75, (0.35 - d * 0.1) * alpha))

	var ph := fmod(_notify_t, 1.6)
	var hop := sin(ph / 0.3 * PI) * 2.0 if ph < 0.3 else 0.0
	var dot := Vector2(size.x - 2.0, 2.0 - hop).round()
	draw_circle(dot, 6.0, Color(0.05, 0.02, 0.02, alpha), true, -1.0, true)
	draw_circle(dot, 5.0, Color(0.86, 0.12, 0.1, alpha), true, -1.0, true)
	draw_circle(dot + Vector2(-1.5, -1.5), 1.5, Color(1.0, 0.55, 0.45, 0.8 * alpha), true, -1.0, true)
	var n := str(notify) if notify < 10 else "9+"
	var font: Font = ThemeDB.fallback_font
	var fs := 8
	var w := font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, (dot + Vector2( - w * 0.5, 3.0)).round(), n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, alpha))


func _text(center: Vector2, text: String, font_size: int, color: Color) -> void:
	if text == "":
		return
	var font: Font = ThemeDB.fallback_font
	var text_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var pos: Vector2 = center + Vector2( - text_size.x * 0.5, - text_size.y * 0.5 + font.get_ascent(font_size))
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 3, Color(0, 0, 0, 0.7 * color.a))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _pie(center: Vector2, pie_radius: float, ratio: float, color: Color) -> void:
	ratio = minf(ratio, 0.995)
	var points: PackedVector2Array = PackedVector2Array([center])
	var segments: int = 32
	for index in segments + 1:
		var angle: float = - PI / 2.0 + TAU * ratio * index / segments
		points.append(center + Vector2.from_angle(angle) * pie_radius)
	draw_colored_polygon(points, color)
