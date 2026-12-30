class_name Music
extends Node


const DIR := "res://assets/music/"
const TRACK_INDEX := DIR + "tracks.json"
const EXTS := ["ogg", "mp3"]
const BUS := "Music"
const FADE := 1.5
const BASE_DB := -6.0


var _a: AudioStreamPlayer
var _b: AudioStreamPlayer
var _current := &""
var _track_sources: Dictionary = {}


func _ready() -> void:
	if FileAccess.file_exists(TRACK_INDEX):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(TRACK_INDEX))
		if data is Dictionary:
			_track_sources = data
	process_mode = Node.PROCESS_MODE_ALWAYS
	if AudioServer.get_bus_index(BUS) < 0:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, BUS)
		AudioServer.set_bus_send(i, "Master")
	_a = _player()
	_b = _player()


func _player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = BUS
	p.volume_db = -80.0
	add_child(p)
	return p


func play(track: StringName) -> void:
	_play(track)


func current() -> StringName:
	return _current


func _play(name: StringName) -> void:
	if name == _current:
		return
	var stream := _load(name)
	if name != &"" and stream == null:
		return
	_current = name
	var old := _a
	_a = _b
	_b = old
	_fade(_b, -80.0, true)
	if stream != null:
		_a.stream = stream
		_a.volume_db = -40.0
		_a.play()
		_fade(_a, BASE_DB, false)


func _fade(p: AudioStreamPlayer, to_db: float, stop_after: bool) -> void:
	if p.has_meta(&"tween"):
		var old: Tween = p.get_meta(&"tween")
		if old.is_valid():
			old.kill()
	if not p.playing:
		return
	var tw := create_tween()
	tw.tween_property(p, "volume_db", to_db, FADE)
	if stop_after:
		tw.tween_callback(p.stop)
	p.set_meta(&"tween", tw)


func _load(name: StringName) -> AudioStream:
	if name == &"":
		return null
	var cue := String(_track_sources.get(String(name), String(name)))
	for ext: String in EXTS:
		var path := DIR + cue + "." + ext
		if ResourceLoader.exists(path):
			var s: AudioStream = load(path)
			if "loop" in s:
				s.loop = true
			return s
	return null
