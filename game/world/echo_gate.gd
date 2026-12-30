class_name EchoGate
extends Node2D


const W := 34.0
const H := 44.0
const DOORS := [
	{"id": "blood", "name": "血之回响", "first": &"echo_blood", "boss": &"blood_queen", "frag": "key_frag_blood", "key": "key_blood",
		"heart": "key_heart_blood", "color": Color(0.9, 0.35, 0.35)},
	{"id": "bone", "name": "骨之回响", "first": &"echo_bone", "boss": &"bone_king", "frag": "key_frag_bone", "key": "key_bone",
		"heart": "key_heart_bone", "color": Color(0.85, 0.85, 0.72)},
	{"id": "fire", "name": "炉之回响", "first": &"echo_fire", "boss": &"furnace_lord", "frag": "key_frag_fire", "key": "key_fire",
		"heart": "key_heart_fire", "color": Color(1.0, 0.55, 0.2)},
	{"id": "gate", "name": "门之回响", "first": &"echo_gate", "boss": &"thousand_face", "frag": "key_frag_gate", "key": "key_gate",
		"heart": "key_heart_gate", "color": Color(0.7, 0.55, 1.0)},
	{"id": "beyond", "name": "门后", "first": &"echo_beyond", "boss": &"dark_god", "frag": "", "key": "key_beyond",
		"heart": "", "color": Color(0.95, 0.9, 1.0)},
]
const FRAGS_PER_KEY := 3
const KEY_ESSENCE := "ess_legend"
const MIST := Color(0.55, 0.45, 0.85)

var _t := 0.0
static var force_show := false


static func shown(session: CharacterSession) -> bool:
	return force_show or session.quests.done(&"walk_in")


static func door(id: String) -> Dictionary:
	for d in DOORS:
		if d.id == id:
			return d
	return {}


static func door_of_boss(kind: StringName) -> Dictionary:
	for d in DOORS:
		if d.boss == kind:
			return d
	return {}


func _ready() -> void:
	z_index = 0
	LightSource.attach(self, MIST, 70.0, 0.9, 0.2, Vector2(0, - H * 0.45))


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func rect() -> Rect2:
	return Rect2(global_position + Vector2( - W * 0.5, - H), Vector2(W, H + 4.0))


func stand() -> Vector2:
	return global_position + Vector2(0, 14)


func _draw() -> void:
	var stone := Color(0.36, 0.34, 0.4)
	var dark := Color(0.2, 0.18, 0.24)
	var hi := Color(0.52, 0.5, 0.58)
	var hw := W * 0.5

	draw_rect(Rect2( - hw + 6, - H + 10, W - 12, H - 10), Color(0.12, 0.08, 0.2))
	for i in 5:
		var r := 11.0 - i * 2.0
		var a := _t * (0.8 + i * 0.3)
		var c := MIST.lerp(Color(0.95, 0.9, 1.0), i / 5.0)
		c.a = 0.35 + i * 0.1
		draw_circle(Vector2(sin(a) * 1.5, - H * 0.45 + cos(a) * 1.0).round(), r * 0.9, c)

	draw_rect(Rect2( - hw, - H + 6, 6, H - 6), stone)
	draw_rect(Rect2(hw - 6, - H + 6, 6, H - 6), stone)
	draw_rect(Rect2( - hw, - H + 6, 1, H - 6), hi)
	draw_rect(Rect2(hw - 1, - H + 6, 1, H - 6), dark)
	draw_rect(Rect2( - hw - 1, - H, W + 2, 7), stone)
	draw_rect(Rect2( - hw - 1, - H, W + 2, 1), hi)
	draw_rect(Rect2( - hw - 1, - H + 6, W + 2, 1), dark)
	draw_rect(Rect2( - hw - 2, -2, W + 4, 3), dark)

	for i in 4:
		var col: Color = DOORS[i].color
		var x := - hw + 3.0 + i * (W - 6.0) / 3.0
		var y := - H + 2.0
		var glow := 0.75 + 0.25 * sin(_t * 3.0 + i)
		draw_rect(Rect2(x - 2, y + 3, 4, 3), col.darkened(0.35))
		draw_rect(Rect2(x - 2, y + 3, 4, 1), col * glow)
		draw_rect(Rect2(x - 2, y, 1, 3), col.darkened(0.2))
		draw_rect(Rect2(x - 1, y - 1, 2, 1), col.darkened(0.2))
