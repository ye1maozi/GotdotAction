class_name BonePalace
extends Node


const PILES := {"pile_a": preload("res://assets/tiles/bone_palace/pile_a.png"), "pile_b": preload("res://assets/tiles/bone_palace/pile_b.png")}
const PILE_PAD := 2.0


var stage: Node2D
var actors: Node2D
var piles: Array[Rect2] = []
var traps: Array = []
var king
var _sprites: Array = []
var _built := false


static func attach(p_stage: Node2D, p_actors: Node2D) -> BonePalace:
	var b := BonePalace.new()
	b.name = "BonePalace"
	b.stage = p_stage
	b.actors = p_actors
	p_stage.add_child(b)
	return b


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null:
		ctx.bone_palace = self
	if not _built:
		_built = true
		_build.call_deferred()


func _exit_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null and ctx.bone_palace == self:
		ctx.bone_palace = null
	for s in _sprites:
		if is_instance_valid(s):
			s.queue_free()
	_sprites.clear()
	for t in traps:
		if is_instance_valid(t):
			t.free_rows()


func _build() -> void:
	if not is_instance_valid(stage) or not is_instance_valid(actors):
		return
	var md = stage.get(&"map_data")
	if not md is Dictionary:
		return
	var o := stage.global_position
	for p: Array in md.get("piles", []):
		var r := Rect2(o + Vector2(float(p[0]), float(p[1])), Vector2(float(p[2]), float(p[3])))
		piles.append(r)
		var s := Sprite2D.new()
		s.texture = PILES.get(String(p[4]), PILES["pile_a"])
		s.centered = false
		s.position = Vector2(r.get_center().x, r.end.y)
		s.offset = Vector2( - r.size.x * 0.5, - s.texture.get_height() + 4.0)
		actors.add_child(s)
		_sprites.append(s)
	var holes: Array = md.get("holes", [])
	for p: Array in md.get("plates", []):
		var t := SpikeTrap.new()
		t.position = Vector2(float(p[0]), float(p[1]))
		t.holes = holes
		t.on_fire = _fired
		stage.add_child(t)
		t.setup(actors)
		traps.append(t)
	var d: Dictionary = MonsterDefs.DEFS.get(&"fallen_king", {})
	for t in traps:
		t.delay = float(d.get("spike_delay", 2.0))
		t.up_time = float(d.get("spike_up", 2.0))
		t.rest = float(d.get("spike_rest", 0.5))
	arm(true)


func arm(on: bool) -> void:
	for t in traps:
		if is_instance_valid(t):
			t.set_armed(on)


func _fired(r: Rect2) -> void:
	var k = _king()
	for f in Combat.of(self).friends():
		if f.dead or not r.grow(f.radius * 0.5).has_point(f.global_position):
			continue
		if f is Player:
			_kill(f)
		elif k != null:
			k.spike_hit(f)
	if k != null:
		k.spikes_fired(r)


func _king():
	if king != null and is_instance_valid(king) and not king.dead:
		return king
	king = null
	if is_instance_valid(actors):
		for n in actors.get_children():
			if n.has_method(&"spikes_fired") and not n.dead:
				king = n
				break
	return king


func _kill(p: Player) -> void:
	if p.invulnerable:
		return
	Combat.of(self).damage_text(p.global_position + Vector2(0, - p.body_height - 10), "秒杀", Color(1.0, 0.35, 0.3))
	SceneFeedback.of(self).vignette(Color(0.6, 0.05, 0.05), 0.6)
	SceneFeedback.of(self).flash(Color(1.0, 0.85, 0.85), 0.3)
	CrashTrail.note("被地刺扎死")
	if p._ignores_damage():
		return
	p.death_cause = "被地刺扎死"
	p.life = 0.0
	p.die()


func blocked(pos: Vector2) -> bool:
	for r in piles:
		if r.grow(PILE_PAD).has_point(pos):
			return true
	return false


func pile_centers() -> Array:
	var out: Array = []
	for r in piles:
		out.append(r.get_center())
	return out
