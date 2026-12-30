class_name GameOptions
extends RefCounted


signal changed(key: StringName)

const DEFAULTS := {

	&"move_speed": 128.0,
	&"attack_speed_mult": 1.0,
	&"hit_stop_frames": 3,
	&"shake_mult": 1.0,
	&"knockback_mult": 1.0,
	&"skill_level": 1,
	&"infinite_rage": false,
	&"resource_cap_override": 0.0,
	&"god_mode": false,
	&"test_damage": 1.0,

	&"fx_intensity": 1.0,
	&"screen_flash": true,
	&"lighting": true,
	&"camera_kick": 1.0,
	&"sfx_volume": 1.0,

	&"walk_bob_px": 1.0,
	&"walk_lean_px": 1.0,
	&"walk_sway_px": 1.0,
	&"walk_feet_px": 1.0,
	&"step_rate": 4.0,
	&"breath_px": 1.0,

	&"button_scale": 1.0,
	&"button_alpha": 0.8,
	&"joystick_follow": false,
	&"left_hand": false,
}

var values: Dictionary = DEFAULTS.duplicate()


func f(key: StringName) -> float:
	return float(values[key])


func i(key: StringName) -> int:
	return int(values[key])


func b(key: StringName) -> bool:
	return bool(values[key])


func set_value(key: StringName, value: Variant) -> void:
	if values.get(key) == value:
		return
	values[key] = value
	changed.emit(key)


func reset() -> void:
	for key in DEFAULTS:
		set_value(key, DEFAULTS[key])


func to_json() -> String:
	var out := {}
	for key in values:
		out[String(key)] = values[key]
	return JSON.stringify(out, "  ", false)


# Only the application settings instance opts into user:// persistence.
var persistent := false
const PAGES := {
	"声音": [
		["master_volume", "总音量", "slider", 100, [0, 100]],
		["music_volume", "音乐", "slider", 70, [0, 100]],
		["sfx_volume", "音效", "slider", 100, [0, 100]],
	],
	"画面": [
		["fps", "帧率上限", "seg", 1, ["30", "60"]],
		["particles", "粒子效果", "seg", 1, ["低", "高"]],
		["shake", "屏幕震动", "seg", 2, ["关", "弱", "开"]],
		["screen_flash", "屏幕闪光", "seg", 0, ["开", "关"]],
		["lighting", "光照效果", "seg", 0, ["开", "关"]],
		["brightness", "画面亮度", "slider", 76, [40, 100]],
		["damage_numbers", "伤害数字", "seg", 0, ["全部", "只显示暴击", "关闭"]],
		["keep_awake", "游戏时屏幕常亮", "seg", 0, ["开", "关"]],
	],
	"操作": [
		["button_scale", "按键大小", "slider", 100, [80, 110]],
		["button_alpha", "按键透明度", "slider", 80, [30, 100]],
		["joystick_follow", "摇杆方式", "seg", 0, ["固定", "动态"]],
		["attack_preview", "攻击范围提示", "seg", 1, ["开", "关"]],
		["left_hand", "左手模式", "seg", 1, ["开", "关"]],
		["edit_layout", "自定义按键位置", "button", 0, null],
		["target_priority", "自动锁定优先级", "seg", 0, ["最近的敌人", "精英优先"]],
		["vibration", "触感震动", "seg", 0, ["开", "关"]],
	],
	"拾取与过滤": [
		["auto_pickup", "自动拾取装备", "seg", 0, ["开", "关"]],
		["pickup_lock", "捡到的装备自动上锁", "seg", 1, ["开", "关"]],

		["pickup_rule", "拾取规则", "seg", 1, ["开", "关"]],
		["pickup_quality", "规则：品质", "seg", 0, ["白装起", "绿装起", "蓝装起", "只要套装、暗金"]],
		["pickup_level", "规则：物品等级", "seg", 0, ["不限", "低 10 级内", "低 5 级内", "不低于我"]],
		["", "规则开着：品质、等级都够才自动捡；套装、暗金不看等级", "note", 0, null],
		["", "拾取键、点地上的装备不管规则，都能捡", "note", 0, null],
		["show_white", "显示白装", "seg", 0, ["开", "关"]],
		["show_blue", "显示绿装", "seg", 0, ["开", "关"]],
		["show_socketed", "显示带孔白装", "seg", 0, ["开", "关"]],
		["show_rare", "显示蓝装、套装、暗金", "fixed", 0, "始终显示"],
		["", "金币、药水、符文、宝石、精华始终自动拾取", "note", 0, null],
	],
	"游戏": [
		["skip_read", "跳过已读对话", "seg", 0, ["开", "关"]],
		["auto_potions", "回城自动补满药水", "seg", 0, ["开", "关"]],

		["monster_count", "怪物数量", "seg", 2, ["低", "中", "高"]],
		["", "高：小怪 3 倍、冠军 2 倍、精英 1.5 倍", "note", 0, null],
		["", "中：小怪、冠军 2 倍 · 改了下一张图生效", "note", 0, null],
		["", "怪多的每只经验少一点：整张图的经验 中 约多三成、高 约多九成", "note", 0, null],


		["tips", "新手提示", "seg", 0, ["开", "关"]],
		["reset_tips", "重置所有提示", "button", 0, null],
		["language", "语言", "fixed", 0, "简体中文"],
	],
	"关于": [],
}

var preferences := {}
var button_positions := {}
var layout_loaded := false
const CFG := "user://settings.cfg"
const SECTION := "settings"

func value(key: String) -> int:
	if preferences.has(key):
		return int(preferences[key])
	for page in PAGES.values():
		for e in page:
			if e[0] == key:
				return int(e[3])
	return 0


func auto_pickup_on() -> bool:
	return value("auto_pickup") == 0


const PICKUP_LEVEL_GAP := [-1, 10, 5, 0]
func pickup_wants(it: Dictionary, char_level: int) -> bool:
	if value("pickup_rule") != 0:
		return true
	var q := int(it.get("quality", 0))
	if mini(q, 3) < value("pickup_quality"):
		return false
	var gap := int(PICKUP_LEVEL_GAP[clampi(value("pickup_level"), 0, PICKUP_LEVEL_GAP.size() - 1)])
	if gap < 0 or q >= 3:
		return true
	return int(it.get("ilvl", 1)) >= mini(char_level - gap, Loot.ILVL_MAX)


func pickup_lock_on() -> bool:
	return value("pickup_lock") == 0


func load_all() -> void:
	persistent = true
	var cfg := ConfigFile.new()
	if cfg.load(CFG) == OK and cfg.has_section(SECTION):
		for k in cfg.get_section_keys(SECTION):
			preferences[k] = int(cfg.get_value(SECTION, k, 0))
	for page in PAGES.values():
		for e in page:
			if e[2] in ["slider", "seg"]:
				_apply(e[0], value(e[0]))


func save_all() -> void:
	if not persistent:
		return
	var cfg := ConfigFile.new()
	cfg.load(CFG)
	if cfg.has_section(SECTION):
		cfg.erase_section(SECTION)
	for k in preferences:
		cfg.set_value(SECTION, k, int(preferences[k]))
	cfg.save(CFG)


func vibrate(ms: int) -> void:
	if value("vibration") == 0 and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)


func _apply(key: String, v: int) -> void:
	match key:
		"master_volume": _bus_volume("Master", v)
		"music_volume": _bus_volume("Music", v)
		"fps": Engine.max_fps = 30 if v == 0 else 60
		"particles": set_value(&"fx_intensity", 0.5 if v == 0 else 1.0)
		"shake":
			var k: float = [0.0, 0.5, 1.0][clampi(v, 0, 2)]
			set_value(&"shake_mult", k)
			set_value(&"camera_kick", k)
		"keep_awake": DisplayServer.screen_set_keep_on(v == 0)
		"button_scale": set_value(&"button_scale", v / 100.0)
		"button_alpha": set_value(&"button_alpha", v / 100.0)
		"joystick_follow": set_value(&"joystick_follow", v == 1)
		"left_hand": set_value(&"left_hand", v == 0)
		"sfx_volume": set_value(&"sfx_volume", v / 100.0)
		"screen_flash": set_value(&"screen_flash", v == 0)
		"lighting": set_value(&"lighting", v == 0)


func _bus_volume(bus: String, v: int) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i < 0:
		return
	AudioServer.set_bus_mute(i, v <= 0)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 1) / 100.0))
