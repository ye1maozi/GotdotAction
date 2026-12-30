class_name ChainLightning
extends Spell


const DECOYS := 3

var _decoys: Array = []


func aims_by_drag() -> bool:
	return true


func aim_shape(aim_vec: Variant) -> Dictionary:
	return shape_target(val("range") * TILE, 0.0, val("range") * TILE * 0.4, 6.0, aim_vec)


func _release(aim_vec: Variant) -> void:
	var range_px := val("range") * TILE
	var dd := drag_dir(aim_vec)
	var first := target_in_dir(dd, range_px) if dd != Vector2.ZERO else player.current_target(range_px)
	player.combat.feedback.play(&"chain_lightning", -4.0, 0.1)
	if first == null:
		var tip := player.global_position + Vector2(0, -12) + (dd if dd != Vector2.ZERO else player.aim_dir()) * range_px * 0.4
		FxBolt.link(player.combat.feedback, player, Vector2(0, -12), tip, 0.14)
		FxArt.zaps(player.combat.feedback, tip, "light", 2, 6.0)
		return
	var starts: Array = [first]
	var extra := int(player.mstat("extra_proj")) + player.chain_rapid_extra()
	if extra > 0:
		var others := player.combat.in_circle(player.global_position, range_px)
		others.erase(first)
		others.sort_custom( func(a, b): return player.global_position.distance_to(a.global_position) < player.global_position.distance_to(b.global_position))
		for i in mini(extra, others.size()):
			starts.append(others[i])
	var done := {}
	for s in starts:
		_chain(s, done)
	player.combat.feedback.flash(FxSpell.main("light"), 0.06)
	player.combat.feedback.shake(0.2)
	player.combat.feedback.hit_stop(player.combat.options.i(&"hit_stop_frames"))


func _chain(first: Actor, done: Dictionary) -> void:
	var from: Node2D = player
	var off := Vector2(0, -12)
	var cur := first
	var left := int(val("jumps"))
	var jump := val("jump") * TILE
	var last: Actor = null
	while cur != null and left > 0:
		done[cur] = true
		last = cur
		FxBolt.link(player.combat.feedback, from, off, cur, 0.22)
		FxBolt.link(player.combat.feedback, from, off, cur, 0.14)
		FxArt.zaps(player.combat.feedback, cur.center(), "light", 2, 6.0, 0.06)
		FxArt.flash(player.combat.feedback, cur.global_position, "light", 40.0, 0.9, 0.25)
		var at := cur.global_position
		hit(cur, dmg())
		if not cur.dead and cur is Monster:
			(cur as Monster).shock(val("shock"))
		left -= 1
		from = cur
		off = Vector2(0, - cur.body_height * 0.5)
		var next: Actor = null
		var best := jump
		for e in player.combat.in_circle(at, jump):
			if done.has(e) or not player.combat.awake(e):
				continue
			var d := at.distance_to(e.global_position)
			if d <= best:
				best = d
				next = e
		cur = next
	if last != null and is_instance_valid(last):
		trigger(&"chain_end", last.global_position)


func _decoy(at: Vector2) -> void:
	_decoys = _decoys.filter( func(x): return is_instance_valid(x) and not x.is_queued_for_deletion())
	while _decoys.size() >= DECOYS:
		(_decoys.pop_front() as Node).queue_free()
	var d := MirrorDecoy.new()
	d.skill = self
	d.texture = player.body.texture
	d.offset = player.body.offset
	d.flip = player.facing < 0
	player.combat.add_ground(d, at)
	_decoys.append(d)


func zap(e: Actor, mult: float) -> void:
	hit(e, dmg() * mult)
	if not e.dead and e is Monster:
		(e as Monster).shock(val("shock"))


func register_effects(rules: Triggers) -> void:
	rules.register(&"chain_end", "chain_decoy", player.effect_level, _decoy.unbind(2))
