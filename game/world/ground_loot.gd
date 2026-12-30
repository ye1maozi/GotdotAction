class_name GroundLoot
extends Node2D


const MAGNET := 40.0
const PICK := 10.0
const TOSS_TIME := 0.35
const LEGEND_H := 120.0

signal legend_landed(g: GroundLoot)

var drop: Dictionary = {}
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _t := 0.0
var _clock := 0.0


func _init(d: Dictionary, from: Vector2, to: Vector2) -> void:
	drop = d
	_from = from
	_to = to
	position = from
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_to_group(&"loot")

	var q := int(d.get("item", {}).get("quality", -1)) if d.get("type") == "item" else -1
	if q >= 2:
		LightSource.attach(self, UiKit.QUALITY[q], 30.0, 0.7)


func auto_pickup() -> bool:
	return drop.type != "item"


func landed() -> bool:
	return _t >= TOSS_TIME


func age() -> float:
	return _clock


func item() -> Dictionary:
	return drop.get("item", {})


func quality() -> int:
	return int(item().get("quality", 0)) if drop.type == "item" else -1


func _process(delta: float) -> void:
	_clock += delta
	if _t < TOSS_TIME:
		_t = minf(_t + delta, TOSS_TIME)
		var k := _t / TOSS_TIME
		position = _from.lerp(_to, k) + Vector2(0, - sin(k * PI) * 18.0)
		if _t >= TOSS_TIME and drop.type == "item":
			if quality() == 3:
				legend_landed.emit(self)
			elif quality() >= 3:
				SceneFeedback.of(self).play(&"item_drop_legend", -3.0, 0.0)
			else:
				SceneFeedback.of(self).play(&"item_drop", -8.0)
	elif auto_pickup():
		var combat := Combat.of(self)
		var p := combat.player
		if p != null and not p.dead:
			var d := global_position.distance_to(p.global_position)
			if d < MAGNET:
				var nav := combat.streamed_map
				if nav == null or nav.level_at(global_position) == nav.level_at(p.global_position):
					global_position = global_position.move_toward(p.global_position, (MAGNET - d + 40.0) * 4.0 * delta)
	queue_redraw()


func _draw() -> void:
	var q := quality()
	if q == 3 and landed():
		_draw_legend()
	elif q >= 2 and landed():

		var col: Color = UiKit.QUALITY[q]
		var w := 2.0 if q == 2 else 4.0
		var h := 40.0 if q == 2 else 70.0
		var a := 0.35 + 0.1 * sin(_clock * 3.0)
		for i in 4:
			var f := 1.0 - i / 4.0
			draw_rect(Rect2( - w * 0.5, - h * f, w, h * f), Color(col, a * 0.35))
		draw_rect(Rect2( - w * 0.25, - h, w * 0.5, h), Color(col.lightened(0.4), a))
	var tex: Texture2D
	match String(drop.type):
		"gold": tex = Items.icon_named("gold")
		"potion": tex = Items.icon_named("potion")
		"material": tex = Items.icon({"id": String(drop.id), "icon": Items.material_kind(String(drop.id))})
		_: tex = Items.icon(item())
	if tex != null:
		draw_texture(tex, - tex.get_size() * 0.5 + Vector2(0, -4))


func _draw_legend() -> void:
	var col: Color = UiKit.QUALITY[3]
	var pulse := 0.5 + 0.5 * sin(_clock * 3.0)
	var h := LEGEND_H * (0.94 + 0.06 * pulse)
	var born := clampf((_clock - TOSS_TIME) / 0.3, 0.0, 1.0)
	h *= born
	for i in 4:
		var w := 16.0 - i * 3.5
		var f := 1.0 - i * 0.1
		draw_rect(Rect2( - w * 0.5, - h * f, w, h * f), Color(col, (0.13 + 0.06 * pulse) * (1.0 + i * 0.5)))
	draw_rect(Rect2(-2.0, - h, 4.0, h), Color(col.lightened(0.5), 0.6 + 0.25 * pulse))
	draw_rect(Rect2(-0.5, - h * 0.97, 1.0, h * 0.97), Color(1, 0.97, 0.88, 0.8))

	var r := 13.0 + 3.0 * pulse
	var pts := PackedVector2Array()
	for k in 25:
		var a := TAU * k / 24.0
		pts.append(Vector2(cos(a) * r, sin(a) * r * 0.4 - 1.0).round())
	draw_polyline(pts, Color(col.lightened(0.3), 0.6 + 0.3 * pulse), 1.0)

	for k in 9:
		var t := fmod(_clock * 0.55 + k * 0.111, 1.0)
		var y := - t * h
		var x := sin(_clock * 2.0 + k * 1.7) * (3.0 + k % 3)
		var a2 := (1.0 - t) * 0.9
		draw_rect(Rect2(Vector2(x, y).round(), Vector2(1, 1) if k % 3 else Vector2(2, 2)), Color(1.0, 0.85, 0.5, a2))
