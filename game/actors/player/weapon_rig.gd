class_name WeaponRig
extends Node2D


const SHIELD_TEX := preload("res://assets/placeholder/weapons/shield.png")
const SHIELD_POS := Vector2(5, -13)
const SHIELDS := {
	"shield": [SHIELD_TEX, Vector2(5, -13)],
	"tower_shield": [preload("res://assets/placeholder/weapons/tower_shield.png"), Vector2(5, -14)],
	"orb": [preload("res://assets/placeholder/weapons/orb.png"), Vector2(-7, -18)],
	"skull": [preload("res://assets/placeholder/weapons/skull.png"), Vector2(5, -12)],
}

var actor: Actor
var hand := Vector2(8, -11)
var sprite: Sprite2D
var shield: Sprite2D
var shield_art := "shield"
var shield_tier := 1
var _tier_cache := {}
var two_handed := false
var idle_angle := -55.0
var angle := -55.0
var hand_offset := Vector2.ZERO
var pose_hand := Vector2.ZERO
var pose_body := Vector2.ZERO
var spinning := false
var spin_speed := 1080.0

var _spin_world := 0.0
var _keys: Array = []
var _t := 0.0
var _clock := 0.0


func setup(p_actor: Actor, p_hand: Vector2, with_shield := true) -> void:
	actor = p_actor
	hand = p_hand
	if with_shield:
		shield = Sprite2D.new()
		shield.texture = SHIELD_TEX
		shield.position = SHIELD_POS
		actor.bob.add_child(shield)
	actor.bob.add_child(self)
	sprite = Sprite2D.new()
	sprite.centered = false
	add_child(sprite)


func set_weapon(def: Dictionary) -> void:
	sprite.texture = load(def["tex"])
	sprite.offset = - def["grip"]
	two_handed = def["two_handed"]
	idle_angle = -115.0 if two_handed else -55.0
	_update_shield()
	angle = idle_angle
	_keys = []


func set_shield(art: String, tier := 1) -> void:
	shield_art = art
	shield_tier = tier
	_update_shield()


func _tiered(tex: Texture2D, tier: int) -> Texture2D:
	if tier <= 1:
		return tex
	var key := "%s#%d" % [tex.resource_path, tier]
	if not _tier_cache.has(key):
		var p := tex.resource_path.replace(".png", "_%d.png" % tier)
		_tier_cache[key] = load(p) if ResourceLoader.exists(p) else tex
	return _tier_cache[key]


func _update_shield() -> void:
	if shield == null:
		return
	shield.visible = not two_handed and SHIELDS.has(shield_art)
	if SHIELDS.has(shield_art):
		shield.texture = _tiered(SHIELDS[shield_art][0], shield_tier)
		shield.position = SHIELDS[shield_art][1] + pose_body


func set_pose_offset(hand_px: Vector2, body_px: Vector2) -> void:
	pose_hand = hand_px
	pose_body = body_px
	_update_shield()


func set_part(texture: Texture2D, grip: Vector2, idle: float) -> void:
	sprite.texture = texture
	sprite.offset = - grip
	idle_angle = idle
	angle = idle
	_keys = []


func play(keys: Array) -> void:
	_keys = [[0.0, angle, hand_offset]] + keys
	_t = 0.0
	spinning = false


func start_spin() -> void:
	spinning = true
	_keys = []
	_spin_world = -90.0


func stop_spin() -> void:
	spinning = false
	angle = wrapf(angle, -180.0, 180.0)


func _process(delta: float) -> void:
	_clock += delta
	if spinning:


		_spin_world = fmod(_spin_world + spin_speed * delta, 360.0)
		var right := cos(deg_to_rad(_spin_world)) >= 0.0
		actor.set_facing(1.0 if right else -1.0)
		angle = _spin_world if right else 180.0 - _spin_world
		hand_offset = Vector2(-7, 1)
	elif not _keys.is_empty():
		_t += delta
		var last: Array = _keys[_keys.size() - 1]
		if _t >= float(last[0]):
			angle = last[1]
			hand_offset = last[2]
			_keys = []
		else:
			for i in range(1, _keys.size()):
				var k: Array = _keys[i]
				if _t <= float(k[0]):
					var prev: Array = _keys[i - 1]
					var span: float = float(k[0]) - float(prev[0])
					var u: float = (_t - float(prev[0])) / maxf(span, 0.001)
					u = 1.0 - (1.0 - u) * (1.0 - u)
					angle = lerpf(prev[1], k[1], u)
					var from_off: Vector2 = prev[2]
					hand_offset = from_off.lerp(k[2], u)
					break
	else:
		var stride := actor.anim.stride
		if stride > 1:
			if (Engine.get_process_frames() + actor.anim.offset) % stride != 0:
				return
			delta *= stride
		var walk := sin(actor.anim.phase) * 6.0 * clampf(actor.anim.move_ratio, 0.0, 1.0)
		var breath := sin(_clock * 2.0) * 2.0
		angle = move_toward(angle, idle_angle + walk + breath, 500.0 * delta)
		hand_offset = hand_offset.move_toward(Vector2.ZERO, 40.0 * delta)
	position = (hand + hand_offset + pose_hand).round()
	rotation_degrees = angle
