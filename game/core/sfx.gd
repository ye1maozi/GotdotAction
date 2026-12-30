class_name GameAudio
extends Node

var soundtrack := Music.new()


const DIR := "res://assets/sfx/"
const EXTS := ["wav", "ogg", "mp3"]
const VOICES := 16
const MAX_PER_NAME := 3
const MIN_GAP_MS := 35

var _players: Array[AudioStreamPlayer] = []
var _cache := {}
var _last_ms := {}
var _next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(soundtrack)
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


func play(sound: StringName, volume_db := 0.0, pitch_var := 0.08) -> void:
	var streams := _streams(sound)
	if streams.is_empty():
		return
	var now := Time.get_ticks_msec()
	if now - int(_last_ms.get(sound, -1000)) < MIN_GAP_MS:
		return
	var playing := 0
	for p in _players:
		if p.playing and p.get_meta(&"sound", &"") == sound:
			playing += 1
	if playing >= MAX_PER_NAME:
		return
	_last_ms[sound] = now
	var player := _free_player()
	player.stream = streams.pick_random()
	player.pitch_scale = 1.0 + randf_range( - pitch_var, pitch_var)
	player.volume_db = volume_db
	player.set_meta(&"sound", sound)
	player.play()


func has(sound: StringName) -> bool:
	return not _streams(sound).is_empty()


func _streams(sound: StringName) -> Array:
	if _cache.has(sound):
		return _cache[sound]
	var out: Array = []
	for i in range(0, 9):
		var suffix := "" if i == 0 else "_%d" % i
		for ext: String in EXTS:
			var path := DIR + String(sound) + suffix + "." + ext
			if ResourceLoader.exists(path):
				out.append(load(path))
				break
	_cache[sound] = out
	return out


func _free_player() -> AudioStreamPlayer:
	for p in _players:
		if not p.playing:
			return p
	_next = (_next + 1) % VOICES
	return _players[_next]
