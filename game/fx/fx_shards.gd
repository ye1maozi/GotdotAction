class_name FxShards
extends Node2D


class Shard:
	var src := Rect2()
	var pos := Vector2.ZERO
	var z := 0.0
	var vel := Vector2.ZERO
	var vz := 0.0
	var bounced := false
	var from := Vector3.ZERO
	var to := Vector3.ZERO

const GRAVITY := 520.0
const LIFE := 0.9

static var _images := {}

var texture: Texture2D
var tint := Color.WHITE
var flip := 1.0
var assemble_time := 0.0
var _shards: Array = []
var _t := 0.0


static func image_of(tex: Texture2D) -> Image:
	if not _images.has(tex):
		_images[tex] = tex.get_image()
	return _images[tex]


static func assemble(scene_fx: SceneFeedback, actor: Actor, duration: float, tint := Color.WHITE) -> void:
	var fx := FxShards.new()
	fx.texture = actor.body.texture
	fx.tint = tint
	fx.flip = actor.visual.scale.x
	fx.assemble_time = duration
	var img := image_of(fx.texture)
	var size := img.get_size()
	var cell := 4 if size.y <= 32 else 5
	for y in range(0, size.y, cell):
		for x in range(0, size.x, cell):
			if img.get_pixel(mini(x + cell / 2, size.x - 1), mini(y + cell / 2, size.y - 1)).a <= 0.5:
				continue
			var s := Shard.new()
			s.src = Rect2(x, y, cell, cell)
			var local := actor.body.offset + Vector2(x, y)
			var a := randf() * TAU
			var r := randf_range(4.0, actor.radius + 12.0)
			s.from = Vector3(cos(a) * r, sin(a) * r * 0.5, 0.0)
			s.to = Vector3(local.x * fx.flip, 0.0, - local.y)
			s.pos = Vector2(s.from.x, s.from.y)
			fx._shards.append(s)
	FxLib.place(scene_fx, fx, actor.global_position)


static func burst(scene_fx: SceneFeedback, actor: Actor, dir: Vector2, power := 1.0, tint := Color.WHITE) -> void:
	var away := dir if dir.length() > 0.1 else Vector2( - actor.facing, 0)
	burst_texture(scene_fx, actor.body.texture, actor.global_position, actor.body.offset, actor.visual.scale.x,
		actor.visual.position.y, away, power, tint)


static func burst_texture(scene_fx: SceneFeedback, tex: Texture2D, at: Vector2, origin: Vector2, flip: float, lift: float, dir: Vector2, power := 1.0, tint := Color.WHITE) -> void:
	var fx := FxShards.new()
	fx.texture = tex
	fx.tint = tint
	fx.flip = flip
	var img := image_of(fx.texture)
	var size := img.get_size()
	var cell := 4 if size.y <= 32 else 5
	var away := dir.normalized() if dir.length() > 0.1 else Vector2(-1, 0)
	var budget := int(60 * scene_fx.options.f(&"fx_intensity"))
	var cells: Array = []
	for y in range(0, size.y, cell):
		for x in range(0, size.x, cell):
			var cx := mini(x + cell / 2, size.x - 1)
			var cy := mini(y + cell / 2, size.y - 1)
			if img.get_pixel(cx, cy).a > 0.5:
				cells.append(Vector2i(x, y))
	cells.shuffle()
	for c: Vector2i in cells.slice(0, budget):
		var s := Shard.new()
		s.src = Rect2(c.x, c.y, cell, cell)
		var local := origin + Vector2(c)
		s.pos = Vector2(local.x * fx.flip, 0.0)
		s.z = - local.y - lift
		var spread := Vector2.from_angle(away.angle() + randf_range(-1.1, 1.1))
		var height_bias := s.z / maxf(size.y, 1.0)
		s.vel = (spread * randf_range(50.0, 130.0) + away * 40.0) * power
		s.vz = randf_range(60.0, 150.0) * (0.6 + height_bias) * power
		fx._shards.append(s)
	FxLib.place(scene_fx, fx, at)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if assemble_time > 0.0:
		_tick_assemble()
		return
	if _t >= LIFE:
		queue_free()
		return
	for s: Shard in _shards:
		s.vz -= GRAVITY * delta
		s.z += s.vz * delta
		if s.z <= 0.0:
			s.z = 0.0
			if not s.bounced and s.vz < -40.0:
				s.bounced = true
				s.vz = - s.vz * 0.35
				s.vel *= 0.5
			else:
				s.vz = 0.0
				s.vel *= exp(-10.0 * delta)
		s.pos += s.vel * delta
	queue_redraw()


func _tick_assemble() -> void:
	if _t >= assemble_time:
		queue_free()
		return
	var u := _t / assemble_time
	u = u * u
	for s: Shard in _shards:
		var p := s.from.lerp(s.to, u)
		s.pos = Vector2(p.x, p.y)
		s.z = p.z + sin(u * PI) * 10.0
	queue_redraw()


func _draw() -> void:

	var dark := _t > LIFE * 0.55
	if assemble_time > 0.0:
		dark = _t < assemble_time * 0.4
	elif _t > LIFE * 0.8 and int(_t * 30.0) % 2 == 0:
		return
	var c := tint.darkened(0.45) if dark else tint
	for s: Shard in _shards:
		var p := (s.pos + Vector2(0, - s.z)).round()

		draw_texture_rect_region(texture, Rect2(p, Vector2(s.src.size.x * flip, s.src.size.y)), s.src, c)
