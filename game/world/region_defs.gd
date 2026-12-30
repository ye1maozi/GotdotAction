class_name RegionDefs


const CATACOMB_PACKS := [
	[35, [[&"skeleton", 3, 3], [&"corpse", 2, 3]]],
	[25, [[&"bat", 4, 6]]],
	[25, [[&"skeleton_archer", 2, 3], [&"corpse", 2, 2]], 1],
	[15, [[&"zombie", 3, 3]]],
	[20, [[&"crypt_ghoul", 3, 4]], 1],
	[15, [[&"corpse", 2, 2], [&"bloated_corpse", 1, 2]], 2],
]
const CATACOMB_DEEP_ELITE := [[&"brute", 1, 1], [&"skeleton_archer", 2, 3], [&"corpse", 1, 2]]
const MONASTERY_PACKS := [
	[35, [[&"zealot", 5, 7], [&"nun", 1, 1]]],
	[25, [[&"blood_knight", 2, 3]], 1],
	[25, [[&"nun", 2, 2], [&"zealot", 3, 3]], 1],
	[15, [[&"skeleton", 3, 3]]],
	[15, [[&"bone_guard", 2, 3], [&"skeleton_archer", 1, 2]], 1],
	[15, [[&"hex_nun", 1, 1], [&"zealot", 4, 5]], 2],
]
const MONASTERY_2_PACKS := [
	[30, [[&"zealot", 5, 7], [&"nun", 1, 1]]],
	[25, [[&"blood_knight", 2, 3]], 1],
	[20, [[&"nun", 2, 2], [&"zealot", 3, 3]], 1],
	[10, [[&"skeleton", 3, 3]]],
	[25, [[&"martyr", 3, 4], [&"zealot", 2, 3]]],
	[20, [[&"martyr", 4, 5]], 1],
	[20, [[&"hex_nun", 1, 2], [&"zealot", 3, 4]], 1],
	[15, [[&"blood_paladin", 2, 2]], 2],
]
const MONASTERY_2_DEEP_ELITE := [[&"nun_matron", 1, 1], [&"blood_paladin", 1, 2], [&"hex_nun", 1, 1]]
const MONASTERY_DEEP_ELITE := [[&"nun_matron", 1, 1], [&"blood_knight", 2, 2], [&"nun", 1, 1]]
const WILDS_BREAKABLES := {common = [[&"crate", 3], [&"clay_pot", 3]], specials = [[&"loot_pile", 3], [&"dead_traveler", 2], [&"chest", 2]],
	clusters = 12, special = 7}
const GRAVEYARD_BREAKABLES := {common = [[&"urn_niche", 4], [&"grave_vase", 2]], specials = [[&"coffin", 3], [&"fresh_grave", 3], [&"chest", 2]],
	clusters = 12, special = 7}
const CATACOMB_BREAKABLES := {common = [[&"ash_urn", 3], [&"bone_heap", 2]], specials = [[&"sarcophagus_sealed", 3], [&"chest", 2]], clusters = 10, special = 5}
const TOMB_BREAKABLES := {common = [[&"ash_urn", 3], [&"bone_heap", 3]], specials = [[&"sarcophagus_sealed", 6], [&"chest", 1]], clusters = 8, special = 7}
const MONASTERY_BREAKABLES := {common = [[&"barrel", 3], [&"offering_box", 1]], specials = [[&"reliquary", 2], [&"nun_coffin", 3], [&"chest", 2]],
	clusters = 12, special = 6}
const FLATS_BREAKABLES := {common = [[&"fish_basket", 3], [&"silt_jar", 3]], specials = [[&"sunk_cargo", 3], [&"drowned_sailor", 2], [&"chest", 2]],
	clusters = 12, special = 7}
const CITY_BREAKABLES := {common = [[&"amphora", 3], [&"market_crate", 3]], specials = [[&"looted_cart", 3], [&"drowned_sailor", 2], [&"chest", 2]],
	clusters = 12, special = 7}
const DRAIN_BREAKABLES := {common = [[&"rusty_barrel", 3], [&"slime_pot", 3]], specials = [[&"sewer_hoard", 3], [&"chest", 2]], clusters = 10, special = 5}
const PALACE_BREAKABLES := {common = [[&"royal_vase", 3], [&"ossuary_jar", 2]], specials = [[&"royal_coffin", 3], [&"royal_reliquary", 1], [&"chest", 2]], clusters = 10, special = 6}

const LAST_ACT_BOSS := &"dark_god"


const ASH_BREAKABLES := {common = [[&"cinder_urn", 3], [&"ore_basket", 3]], specials = [[&"burnt_wagon", 3], [&"dead_miner", 2], [&"chest", 2]],
	clusters = 12, special = 7}
const MINE_BREAKABLES := {common = [[&"miner_crate", 3], [&"oil_keg", 3]], specials = [[&"ore_vein", 3], [&"dead_miner", 2], [&"chest", 2]], clusters = 10, special = 5}
const FOUNDRY_BREAKABLES := {common = [[&"slag_bucket", 3], [&"mold_box", 3]], specials = [[&"foundry_safe", 3], [&"chest", 2]], clusters = 10, special = 6}

const CLIFF_BREAKABLES := {common = [[&"camp_urn", 3], [&"camp_crate", 3]], specials = [[&"fallen_pack", 3], [&"dead_watcher", 2], [&"chest", 2]],
	clusters = 12, special = 7}
const VOID_BREAKABLES := {common = [[&"void_urn", 3], [&"ash_jar", 3]], specials = [[&"watcher_coffin", 3], [&"watcher_relic", 2], [&"chest", 2]], clusters = 10, special = 6}
const KNIGHT_PACK := [[&"abyss_knight", 1, 1], [&"shade", 2, 2]]
const PRIEST_PACK := [[&"whisper_priest", 1, 1], [&"hollow_watcher", 2, 3]]
const MIXED_A := [[&"iron_knight", 1, 1], [&"bone_rider", 1, 1]]
const MIXED_B := [[&"sunken_colossus", 1, 1], [&"hollow_watcher", 1, 1]]
const OVERSEER_PACK := [[&"slag_overseer", 1, 1], [&"lava_imp", 4, 6]]
const GIANT_PACK := [[&"lava_giant", 1, 1], [&"slag_golem", 2, 2]]
const IRON_PACK := [[&"iron_knight", 1, 1], [&"hell_hound", 2, 3]]

const LOT_PACK := [[&"lot_caller", 1, 1], [&"salt_corpse", 2, 3]]
const WAILER_PACK := [[&"wailer", 1, 1], [&"tide_drowned", 3, 4]]
const GUARD_PACK := [[&"barnacle_guard", 1, 1], [&"tide_drowned", 2, 3]]


const SERGEANT_PACK := [[&"drowned_sergeant", 1, 1], [&"drowned", 3, 4]]
const SERGEANT_BOW_PACK := [[&"drowned_sergeant", 1, 1], [&"bone_crossbow", 3, 4]]
const COLOSSUS_PACK := [[&"sunken_colossus", 1, 1], [&"bloat_toad", 2, 2]]
const WARDEN_PACK := [[&"bone_warden", 1, 1], [&"bone_rider", 2, 2]]
const ECHO_AMBIENT := Color(0.6, 0.64, 0.8)
const ECHO_TINT := Color(0.86, 0.9, 1.0)
const ECHO_ACT := 3

const REGIONS := {
	&"town": {
		title = "灰石村", tiles = "town", kind = "town", template = "town/greystone",
		next = &"wilds", ambient = Color(0.82, 0.7, 0.58),
	},


	&"hearth": {
		title = "炉边驿", tiles = "hearth", kind = "town", template = "town/hearth",
		next = &"snow_line", ambient = Color(0.6, 0.66, 0.82),
	},
	&"snow_line": {
		title = "雪线", tiles = "snowline", kind = "outdoor", size = "s", level = [43, 44],
		frost = true, frost_tutorial = true,
		packs = [[50, [[&"frozen_traveler", 2, 3]]], [35, [[&"snow_wolf", 3, 4]]], [20, [[&"frozen_traveler", 1, 2], [&"snow_wolf", 2, 3]], 1]],
		elite = [[&"frozen_traveler", 3, 3]], elites = [0, 0], next = &"kiln_slope",
		unique = {kind = &"frozen_traveler", name = "「最后一个下车的人」", affixes = [&"tough", &"cold"], minions = [[&"snow_wolf", 2, 2]], scale = 1.4, life = 6.0},
		ambient = Color(0.68, 0.74, 0.9),
		breakables = WILDS_BREAKABLES,
	},
	&"kiln_slope": {
		title = "炭窑坡", tiles = "kilnslope", kind = "outdoor", size = "m", level = [44, 45],
		frost = true, kilns = 3,
		packs = [[40, [[&"frozen_traveler", 2, 3]]], [30, [[&"crow_flock", 2, 3]], 1], [30, [[&"fire_taker", 2, 2], [&"frozen_traveler", 1, 1]]]],
		elite = [[&"frozen_traveler", 3, 3]], elites = [0, 0], next = &"frozen_mill",
		unique = {kind = &"frozen_traveler", name = "「窑边冻住的樵夫」", affixes = [&"tough", &"swift"], minions = [[&"crow_flock", 2, 2]], scale = 1.4, life = 6.0},
		ambient = Color(0.66, 0.68, 0.8),
		breakables = WILDS_BREAKABLES,
	},
	&"frozen_mill": {
		title = "冻河磨坊", tiles = "frozenriver", kind = "outdoor", size = "m", level = [45, 46],
		frost = true, springs = 4,
		packs = [[40, [[&"icicle_thrower", 2, 3]]], [30, [[&"snow_wolf", 3, 4]]], [30, [[&"fire_taker", 2, 2], [&"icicle_thrower", 1, 1]], 1]],
		elite = [[&"frozen_traveler", 3, 3]], elites = [0, 0], next = &"frozen_lake",
		unique = {kind = &"fire_taker", name = "「取火人头目」", affixes = [&"tough", &"cold"], minions = [[&"fire_taker", 3, 3]], scale = 1.5, life = 6.0,
			tint = Color(1.25, 1.05, 0.6), def = {lit = true, flee = false}},
		ambient = Color(0.66, 0.74, 0.92),
		breakables = WILDS_BREAKABLES,
	},
	&"frozen_lake": {
		title = "冻湖", tiles = "frozenlake", kind = "outdoor", size = "m", level = [46, 47],
		frost = true, ice_lake = true, ice_from = 0.4, cracks = 6,
		packs = [[40, [[&"pack_mule", 2, 3]]], [35, [[&"icicle_thrower", 2, 3]]], [30, [[&"pack_mule", 1, 2], [&"icicle_thrower", 1, 2]], 1]],
		elite = [[&"caravan_leader", 1, 1], [&"pack_mule", 2, 2]], elites = [1, 1], boss = &"kamen", next = &"wolf_road",
		unique = {kind = &"frozen_traveler", name = "「账房先生」", affixes = [&"tough", &"cold"], minions = [[&"icicle_thrower", 2, 3]], scale = 1.4, life = 6.0,
			tint = Color(1.1, 1.05, 0.85)},
		ambient = Color(0.62, 0.7, 0.9),
		breakables = WILDS_BREAKABLES,
	},
	&"wolf_road": {
		title = "狼道", tiles = "wolfroad", kind = "outdoor", size = "m", level = [47, 48],
		frost = true, wolf_night = true,
		packs = [[45, [[&"snow_wolf", 4, 5]]], [30, [[&"crow_flock", 2, 3]]], [30, [[&"snow_wolf", 3, 4], [&"crow_flock", 1, 1]], 1]],
		elite = [[&"fire_douser", 1, 1], [&"snow_wolf", 3, 4]], elites = [1, 1], boss = &"whitethroat", next = &"wind_gap",
		unique = {kind = &"snow_wolf", name = "「独眼」", affixes = [&"tough", &"swift"], minions = [[&"snow_wolf", 4, 5]], scale = 1.6, life = 6.0,
			tint = Color(0.85, 0.85, 0.9)},
		ambient = Color(0.6, 0.66, 0.84),
		breakables = WILDS_BREAKABLES,
	},
	&"wind_gap": {
		title = "风口", tiles = "windgap", kind = "outdoor", size = "l", level = [48, 49],
		frost = true, storm_k = 0.5, storm_again = 0.35, fire_every = 2, pillar_cover = 5, coffins = 3, cabin = true,
		packs = [[30, [[&"frozen_traveler", 2, 3], [&"snow_wolf", 2, 3]]], [25, [[&"icicle_thrower", 2, 3], [&"crow_flock", 1, 2]]],
			[25, [[&"pack_mule", 1, 2], [&"frozen_traveler", 1, 2]]], [20, [[&"fire_taker", 2, 2], [&"snow_wolf", 2, 2]], 1]],
		elite = [[&"frozen_traveler", 3, 3]], elites = [0, 0], next = &"ice_falls", side = &"ice_cave",
		unique = {kind = &"icicle_thrower", name = "「守风口的人」", affixes = [&"tough", &"cold"], minions = [[&"frozen_traveler", 2, 3]], scale = 1.5, life = 6.0},
		ambient = Color(0.66, 0.72, 0.9),
		breakables = WILDS_BREAKABLES,
	},
	&"ice_falls": {
		title = "冰瀑栈道", tiles = "icefall", kind = "outdoor", size = "m", level = [49, 50],
		frost = true, fire_every = 2, ice_people = 5,
		packs = [[35, [[&"icicle_thrower", 2, 3]]], [30, [[&"crow_flock", 2, 3]], 1], [35, [[&"fire_taker", 1, 2], [&"frozen_traveler", 1, 2]]]],
		elite = [[&"frozen_traveler", 3, 3]], elites = [0, 0], next = &"snow_hollow",
		unique = {kind = &"fire_taker", name = "「提空灯笼的人」", affixes = [&"tough", &"swift"], minions = [[&"fire_taker", 2, 3]], scale = 1.5, life = 6.0},
		ambient = Color(0.6, 0.74, 0.92),
		breakables = WILDS_BREAKABLES,
	},
	&"snow_hollow": {
		title = "半山雪坳", tiles = "snowhollow", kind = "outdoor", size = "s", level = [50, 51],
		frost = true, cold_ramp = 1.5, fire_until = 0.7, shelter_window = true,
		gate_quest = &"the_dawn", gate_taken = true, gate_text = "避风屋的门从里面顶住了 · 回炉边驿找格里沙",
		packs = [[45, [[&"frozen_traveler", 3, 4]]], [35, [[&"snow_wolf", 3, 5]]], [30, [[&"frozen_traveler", 2, 2], [&"snow_wolf", 2, 3]], 1]],
		elite = [[&"frozen_traveler", 3, 3]], elites = [0, 0], next = &"shelter",
		unique = {kind = &"frozen_traveler", name = "「往回走的人」", affixes = [&"tough", &"cold"], minions = [[&"snow_wolf", 3, 3]], scale = 1.5, life = 6.0},
		ambient = Color(0.52, 0.58, 0.8),
		breakables = WILDS_BREAKABLES,
	},
	&"shelter": {
		title = "避风屋", tiles = "snowhollow", kind = "fixed", template = "fixed/shelter", level = [52, 52], waypoint = false,
		frost = true, frost_fixed = true, storm_off = true, pillar_marks = true, shelter_room = Rect2i(9, 2, 15, 11),
		boss = &"vasily", next = &"",
		ambient = Color(0.5, 0.56, 0.78),
	},


	&"ice_cave": {
		title = "冰洞温泉", tiles = "icecave", kind = "outdoor", size = "s", level = [49, 50], waypoint = false,
		icicles = true, cave_springs = 7,
		packs = [[50, [[&"icicle_thrower", 2, 3]]], [40, [[&"crow_flock", 2, 3]]], [25, [[&"icicle_thrower", 1, 2], [&"crow_flock", 1, 2]], 1]],
		elite = [[&"icicle_thrower", 3, 3]], elites = [1, 1], back = &"wind_gap", great_chest = &"great_chest",
		ambient = Color(0.62, 0.66, 0.8), tint = Color(0.96, 0.98, 1.04),
		deco = ["boulder", "rock"],
		breakables = WILDS_BREAKABLES,
	},


	&"night_tavern": {
		title = "长夜酒馆", tiles = "nighttavern", kind = "town", template = "town/night_tavern",
		ambient = Color(0.36, 0.36, 0.54), dark_night = true,
	},


	&"act7_scorched": {
		title = "焦土", kind = "stage", waypoint = false, stage = "scorched_land", stage_boss = &"fire_demon", music = &"act7_fire_demon",
		level = [55, 55], day = true, ambient = Color(1, 1, 1), player_at = Vector2(0.4, 0.5), boss_at = Vector2(0.6, 0.5),
	},
	&"act7_shallows": {
		title = "浅水滩", kind = "stage", waypoint = false, stage = "basin", stage_boss = &"water_lord", music = &"act7_water_lord", shallows = true,
		level = [56, 56], day = true, ambient = Color(1, 1, 1), start_spot = "spawn", boss_spot = "center",
	},
	&"act7_battlefield": {
		title = "古战场", kind = "stage", waypoint = false, stage = "ancient_field", stage_boss = &"ancient_berserker", music = &"act7_berserker", portals = true,
		level = [57, 57], day = true, ambient = Color(0.92, 0.86, 0.8), start_spot = "spawn", boss_spot = "center",
	},
	&"act7_altar": {
		title = "献祭坛", kind = "stage", waypoint = false, stage = "sacrifice_altar", stage_boss = &"evil_warlock", music = &"act7_warlock",
		level = [58, 58], ambient = Color(0.7, 0.62, 0.85), start_spot = "spawn", boss_spot = "center",
	},
	&"act7_icelake": {
		title = "冰湖", kind = "stage", waypoint = false, stage = "ice_lake", stage_boss = &"ice_demon", music = &"act7_ice_demon", snow = true,
		level = [59, 59], day = true, ambient = Color(0.84, 0.9, 1.0), start_spot = "spawn", boss_spot = "center",
	},
	&"act7_plague": {
		title = "瘟疫之地", kind = "stage", waypoint = false, stage = "plague_land", stage_boss = &"plague_mage", music = &"act7_plague_mage", plague = true,
		level = [60, 60], day = true, ambient = Color(0.82, 0.92, 0.78), start_spot = "spawn", boss_spot = "center",
	},
	&"act7_bone_palace": {
		title = "白骨王宫", kind = "stage", waypoint = false, stage = "bone_palace", stage_boss = &"fallen_king", music = &"act7_fallen_king", bone_palace = true,
		level = [61, 61], ambient = Color(0.74, 0.76, 0.92), start_spot = "spawn", boss_spot = "center",
	},


	&"roofs": {
		title = "屋脊巷", tiles = "roofs", kind = "town", template = "town/roofs", day = true,
		next = &"reef_beach", ambient = Color(0.9, 0.92, 0.94),
	},
	&"reef_beach": {
		title = "礁石滩", tiles = "reef", blocks = "outdoor_flats", kind = "outdoor", size = "s", level = [31, 32], day = true,
		tide = true, tide_tutorial = true, stranded = [&"tide_crab", 6], stranded_chest = true,
		packs = [[60, [[&"tide_crab", 4, 6]]], [40, [[&"tide_crab", 3, 4], [&"gull_flock", 1, 1]]], [30, [[&"gull_flock", 2, 2]], 1]],
		elite = [[&"tide_crab", 3, 3]], elites = [0, 0], next = &"pier_docks",
		unique = {kind = &"tide_crab", name = "「搁浅的老蟹王」", affixes = [&"tough", &"cold"], minions = [[&"tide_crab", 5, 6]], scale = 1.9, life = 6.0},
		ambient = Color(0.88, 0.9, 0.92),
		deco = ["mooring_post", "net_heap", "beached_boat", "beached_boat_b", "wreck_ribs"],
		breakables = FLATS_BREAKABLES,
	},
	&"pier_docks": {
		title = "栈桥码头", tiles = "harbor", blocks = "outdoor_canals", kind = "outdoor", size = "m", level = [32, 33], day = true,
		tide = true, pontoons = 0.4,
		packs = [[40, [[&"salt_corpse", 2, 3], [&"barnacle_spitter", 1, 2]]], [30, [[&"barnacle_spitter", 3, 4]]], [30, [[&"gull_flock", 2, 3]], 1],
			[20, [[&"salt_corpse", 3, 4]], 1]],
		elite = LOT_PACK, elites = [1, 1], next = &"fish_market", side = &"lighthouse_1",
		unique = {kind = &"lot_caller", name = "「金签」", affixes = [&"swift", &"cold"], minions = [[&"salt_corpse", 3, 3]], scale = 1.0, life = 1.0,
			tint = Color(1.25, 1.05, 0.55)},
		ambient = Color(0.86, 0.88, 0.9),
		breakables = FLATS_BREAKABLES,
	},
	&"fish_market": {
		title = "渔市", tiles = "fishmarket", blocks = "outdoor_streets", kind = "outdoor", size = "m", level = [33, 34], day = true,
		tide = true, tide_waves = true,
		packs = [[40, [[&"tide_drowned", 3, 4]]], [30, [[&"fishmonger", 1, 1], [&"tide_drowned", 2, 3]]], [20, [[&"tide_crab", 4, 6]]],
			[20, [[&"fishmonger", 1, 1], [&"tide_crab", 3, 4]], 1]],
		elite = WAILER_PACK, elites = [1, 2], next = &"salt_works",
		unique = {kind = &"fishmonger", name = "「鱼市的老板」", affixes = [&"tough", &"swift"], minions = [[&"tide_drowned", 4, 4]], scale = 1.4, life = 6.0},
		ambient = Color(0.84, 0.86, 0.88),
		breakables = FLATS_BREAKABLES,
	},
	&"salt_works": {
		title = "盐场", tiles = "saltpans", blocks = "outdoor_flats", kind = "outdoor", size = "m", level = [34, 35], day = true,
		tide_front = true,
		packs = [[45, [[&"salt_corpse", 3, 4]]], [30, [[&"tide_crab", 4, 6]]], [25, [[&"salt_corpse", 2, 3], [&"tide_crab", 2, 3]], 1],
			[15, [[&"salt_corpse", 4, 5]], 1]],
		elite = LOT_PACK, elites = [1, 1], boss = &"salt_hag", next = &"lower_canals",
		unique = {kind = &"salt_corpse", name = "「第一个被腌的人」", affixes = [&"tough", &"cold"], minions = [[&"salt_corpse", 4, 4]], scale = 1.5, life = 6.0},
		ambient = Color(0.92, 0.92, 0.9),
		deco = ["mooring_post", "net_heap", "wreck_ribs"],
		breakables = FLATS_BREAKABLES,
	},
	&"lower_canals": {
		title = "下城水巷", tiles = "lowcanal", blocks = "outdoor_canals", kind = "outdoor", size = "m", level = [35, 36], day = true,
		tide = true, ferries = 0.4, jellies = 8,
		packs = [[40, [[&"tide_drowned", 3, 4]]], [30, [[&"barnacle_spitter", 2, 3]]], [30, [[&"tide_drowned", 2, 3], [&"barnacle_spitter", 1, 2]], 1],
			[15, [[&"gull_flock", 2, 2]], 1]],
		elite = LOT_PACK, elites = [1, 1], next = &"tide_bell",
		unique = {kind = &"barnacle_guard", name = "「水闸看守」", affixes = [&"tough", &"cold"], minions = [[&"tide_drowned", 4, 5]], scale = 1.0, life = 1.0},
		ambient = Color(0.84, 0.86, 0.9),
		breakables = FLATS_BREAKABLES,
	},
	&"tide_bell": {
		title = "潮钟楼", tiles = "belltower", blocks = "outdoor_streets", kind = "outdoor", size = "s", level = [36, 36], waypoint = false, day = true,
		tide = true, bells = true,
		packs = [[50, [[&"tide_drowned", 3, 4]]], [35, [[&"gull_flock", 2, 3]]], [25, [[&"tide_drowned", 2, 2], [&"gull_flock", 1, 2]], 1]],
		elite = GUARD_PACK, elites = [1, 1], boss = &"tide_caller", next = &"ship_graveyard",
		gate_quest = &"taken_ones", gate_taken = true, gate_text = "回屋脊巷，娜妲在等你",
		ambient = Color(0.86, 0.86, 0.9),
		breakables = FLATS_BREAKABLES,
	},


	&"ship_graveyard": {
		title = "沉船墓地", tiles = "wreckshore", blocks = "outdoor_flats", kind = "outdoor", size = "m", level = [37, 38], day = true,
		tide = true, tide_depth = 5, cabins = true, jellies = 6,
		packs = [[40, [[&"barnacle_spitter", 2, 3]]], [35, [[&"tide_crab", 4, 6]]], [25, [[&"barnacle_spitter", 1, 2], [&"tide_crab", 2, 3]], 1],
			[15, [[&"tide_drowned", 3, 4]], 1]],
		elite = GUARD_PACK, elites = [1, 1], next = &"causeway",
		unique = {kind = &"tide_drowned", name = "「运签船长」", affixes = [&"tough", &"swift"], minions = [[&"tide_drowned", 4, 4]], scale = 1.5, life = 6.0,
			tint = Color(0.85, 0.9, 1.05)},
		ambient = Color(0.84, 0.86, 0.88),
		deco = ["wreck_ribs", "beached_boat", "beached_boat_b", "net_heap", "mooring_post"],
		breakables = FLATS_BREAKABLES,
	},
	&"causeway": {
		title = "献祭长堤", tiles = "causeway", blocks = "outdoor_flats", kind = "outdoor", size = "m", level = [38, 39], day = true,
		layout = [Vector2i(8, 2), [7, 7], [1, 1]], tide = true,
		packs = [[45, [[&"tide_drowned", 3, 4]]], [35, [[&"salt_corpse", 2, 3]]], [25, [[&"tide_drowned", 2, 3], [&"salt_corpse", 1, 2]], 1]],
		elite = WAILER_PACK, elites = [1, 1], next = &"seabed_city",
		gate_quest = &"older_city", gate_taken = true, gate_text = "回屋脊巷找哈康",
		ambient = Color(0.82, 0.85, 0.9),
		deco = ["mooring_post"],
		breakables = FLATS_BREAKABLES,
	},
	&"seabed_city": {
		title = "海床老城", tiles = "seabed", blocks = "outdoor_streets", kind = "outdoor", size = "l", level = [39, 40], day = true,
		tide = true, currents = 0.5,
		packs = [[30, [[&"tide_drowned", 3, 4]]], [25, [[&"salt_corpse", 2, 3], [&"barnacle_spitter", 1, 2]]], [20, [[&"tide_crab", 4, 6]]],
			[20, [[&"fishmonger", 1, 1], [&"tide_drowned", 2, 3]], 1], [15, [[&"gull_flock", 2, 2]], 1]],
		elite = GUARD_PACK, elites = [1, 2], next = &"manor_1",
		unique = {kind = &"barnacle_guard", name = "「老城的守潮人」", affixes = [&"tough", &"cold"], minions = [[&"salt_corpse", 3, 4]], scale = 1.1, life = 1.5},
		ambient = Color(0.8, 0.86, 0.86),
		breakables = CITY_BREAKABLES,
	},
	&"tide_altar": {
		title = "潮汐祭台", tiles = "causeway", kind = "fixed", template = "fixed/tide_altar", level = [42, 42], waypoint = false, day = true,
		boss = &"tide_lord", next = &"",
		ambient = Color(0.76, 0.8, 0.88),
	},
	&"manor_1": {
		title = "城主府 一楼", tiles = "manor", blocks = "dungeon_halls", kind = "dungeon", size = "s", level = [40, 41], day = true,
		tide = true, floor = 1,
		packs = [[45, [[&"salt_corpse", 2, 3]]], [35, [[&"tide_drowned", 3, 4]]], [25, [[&"fishmonger", 1, 1], [&"salt_corpse", 2, 2]], 1]],
		elite = GUARD_PACK, elites = [0, 0], next = &"manor_2",
		ambient = Color(0.74, 0.76, 0.82),
		breakables = PALACE_BREAKABLES,
	},
	&"manor_2": {
		title = "城主府 二楼", tiles = "manor", blocks = "dungeon_halls", kind = "dungeon", size = "s", level = [40, 41], day = true,
		tide = true, floor = 2,
		packs = [[45, [[&"tide_drowned", 3, 4]]], [35, [[&"salt_corpse", 2, 3]]], [25, [[&"fishmonger", 1, 1], [&"tide_drowned", 2, 2]], 1]],
		elite = WAILER_PACK, elites = [1, 1], next = &"manor_3",
		ambient = Color(0.74, 0.76, 0.82),
		breakables = PALACE_BREAKABLES,
	},
	&"manor_3": {
		title = "城主府 三楼", tiles = "manor", blocks = "dungeon_halls", kind = "dungeon", size = "s", level = [41, 41], day = true,
		tide = true, floor = 3,
		packs = [[45, [[&"salt_corpse", 2, 3]]], [35, [[&"tide_drowned", 3, 4]]], [25, [[&"fishmonger", 1, 1], [&"salt_corpse", 2, 2]], 1]],
		elite = GUARD_PACK, elites = [0, 0], next = &"tide_altar",
		gate_quest = &"ebb", gate_taken = true, gate_text = "回屋脊巷，米拉要去长堤尽头",
		unique = {kind = &"fishmonger", name = "「老管家」", affixes = [&"tough", &"swift"], minions = [[&"salt_corpse", 3, 3]], scale = 1.3, life = 6.0,
			tint = Color(0.9, 0.9, 1.0)},
		ambient = Color(0.72, 0.74, 0.8),
		breakables = PALACE_BREAKABLES,
	},


	&"wangmen": {
		title = "望门堡", tiles = "wangmen", kind = "town", template = "town/wangmen",
		next = &"cliff_road", ambient = Color(0.62, 0.58, 0.72),
	},
	&"cliff_road": {
		title = "断崖栈道", tiles = "abyss_cliff", blocks = "outdoor_flats", kind = "outdoor", size = "m", level = [28, 29],
		packs = [[45, [[&"shade", 2, 3]]], [35, [[&"abyss_hunter", 3, 5]]], [20, [[&"shade", 2, 2], [&"abyss_hunter", 2, 3]], 1]],
		elite = KNIGHT_PACK, elites = [2, 3], next = &"old_field",
		unique = {kind = &"abyss_knight", name = "「巡崖的人」", affixes = [&"swift", &"lightning"], minions = [[&"abyss_hunter", 4, 4]], scale = 1.0, life = 1.0},
		ambient = Color(0.66, 0.62, 0.78), torches = 10, torch_prop = "soul_lamp", torch_at = "open",
		breakables = CLIFF_BREAKABLES,
	},
	&"old_field": {
		title = "古战场", tiles = "abyss_cliff", blocks = "outdoor_flats", kind = "outdoor", size = "m", level = [28, 29],
		packs = [[35, [[&"hollow_watcher", 2, 2]]], [25, MIXED_A], [20, MIXED_B], [20, [[&"hollow_watcher", 1, 1], [&"shade", 1, 2]], 1]],
		elite = PRIEST_PACK, elites = [3, 4], boss = &"thousand_face", next = &"whisper_hall", side = &"watcher_tomb",
		unique = {kind = &"lava_giant", name = "「不肯倒下的旗手」", affixes = [&"tough", &"lightning"], minions = [[&"hollow_watcher", 3, 3]], scale = 1.0, life = 1.0},
		ambient = Color(0.7, 0.64, 0.72), torches = 10, torch_prop = "soul_lamp", torch_at = "open", tint = Color(1.0, 0.94, 0.86),
		deco = ["broken_sword", "broken_sword_b", "war_banner", "war_banner_b", "boulder"],
		breakables = CLIFF_BREAKABLES,
	},
	&"whisper_hall": {
		title = "低语回廊", tiles = "void_hall", blocks = "dungeon_halls", kind = "dungeon", size = "l", level = [29, 30],
		packs = [[35, [[&"whisperer", 2, 3], [&"hollow_watcher", 2, 2]]], [30, [[&"shade", 2, 3]]], [20, [[&"rift_worm", 3, 4]]], [15, [[&"whisperer", 3, 3]], 1]],
		elite = KNIGHT_PACK, elites = [2, 3], next = &"gate_front",
		gate_quest = &"walk_in", gate_taken = true, gate_text = "回廊尽头的门关着 · 读完碑文，回望门堡",
		unique = {kind = &"whisperer", name = "「说话的人」", affixes = [&"teleport", &"lightning"], minions = [[&"whisperer", 3, 3]], scale = 1.4, life = 5.0},
		ambient = Color(0.62, 0.58, 0.76), torches = 5, torch_prop = "candelabra",
		breakables = VOID_BREAKABLES,
	},
	&"gate_front": {
		title = "门前", tiles = "void_hall", blocks = "dungeon_halls", kind = "dungeon", size = "m", level = [30, 31],
		packs = [[30, [[&"abyss_hunter", 3, 4], [&"rift_worm", 1, 2]]], [30, [[&"whisperer", 2, 2], [&"shade", 2, 2]]], [20, MIXED_A], [20, MIXED_B]],
		elite = PRIEST_PACK, elites = [2, 2], next = &"gate_inside",
		ambient = Color(0.6, 0.56, 0.74), torches = 5, torch_prop = "candelabra", tint = Color(0.9, 0.86, 0.96),
		breakables = VOID_BREAKABLES,
	},
	&"gate_inside": {
		title = "门里", tiles = "void_hall", kind = "fixed", template = "fixed/gate_inside", level = [30, 30], waypoint = false,
		boss = &"dark_god",
		ambient = Color(0.66, 0.6, 0.8), torches = 6, torch_prop = "candelabra", tint = Color(0.94, 0.9, 1.0),
	},

	&"lighthouse_1": {
		title = "灯塔 塔脚礁石", tiles = "reef", blocks = "outdoor_flats", kind = "outdoor", size = "s", level = [33, 34], waypoint = false, day = true,
		tide = true, jellies = 4,
		packs = [[45, [[&"gull_flock", 2, 3]]], [35, [[&"barnacle_spitter", 2, 3]]], [25, [[&"tide_drowned", 3, 4]], 1]],
		elite = GUARD_PACK, elites = [1, 1], next = &"lighthouse_2",
		ambient = Color(0.84, 0.88, 0.92), tint = Color(0.92, 0.95, 1.0),
		deco = ["mooring_post", "wreck_ribs"],
		breakables = FLATS_BREAKABLES,
	},
	&"lighthouse_2": {
		title = "灯塔 塔身", tiles = "manor", blocks = "dungeon_halls", kind = "dungeon", size = "s", level = [34, 34], waypoint = false,
		beacon = true,
		packs = [[45, [[&"tide_drowned", 3, 4]]], [35, [[&"barnacle_spitter", 2, 3]]], [25, [[&"tide_drowned", 2, 2], [&"barnacle_spitter", 1, 1]], 1]],
		elite = GUARD_PACK, elites = [1, 1], next = &"lighthouse_3",
		ambient = Color(0.42, 0.45, 0.55), tint = Color(0.8, 0.86, 0.95),
		breakables = PALACE_BREAKABLES,
	},
	&"lighthouse_3": {
		title = "灯塔 灯室", tiles = "manor", blocks = "dungeon_halls", kind = "dungeon", size = "s", level = [35, 35], waypoint = false,
		beacon = true,
		packs = [[45, [[&"tide_drowned", 3, 4]]], [35, [[&"salt_corpse", 2, 3]]], [25, [[&"barnacle_spitter", 2, 2], [&"tide_drowned", 1, 2]], 1]],
		elite = LOT_PACK, elites = [1, 1], back = &"pier_docks", great_chest = &"tower_chest",
		unique = {kind = &"tide_drowned", name = "「守塔人的影子」", affixes = [&"swift"], minions = [[&"tide_drowned", 3, 3]], scale = 1.4, life = 6.0,
			tint = Color(0.6, 0.62, 0.75), flee_light = true},
		ambient = Color(0.4, 0.43, 0.54), tint = Color(0.8, 0.86, 0.95),
		breakables = PALACE_BREAKABLES,
	},

	&"watcher_tomb": {
		title = "守门人的墓", tiles = "void_hall", blocks = "dungeon_halls", kind = "dungeon", size = "s", level = [29, 30], waypoint = false,
		packs = [[60, [[&"hollow_watcher", 3, 4]]], [40, [[&"shade", 2, 2], [&"hollow_watcher", 1, 2]]]],
		elite = PRIEST_PACK, elites = [1, 1], back = &"old_field", great_chest = &"great_chest",
		unique = {kind = &"hollow_watcher", name = "「第一任守门人」", affixes = [&"tough", &"cold"], minions = [[&"hollow_watcher", 3, 3]], scale = 1.6, life = 6.0},
		ambient = Color(0.68, 0.64, 0.68), torches = 6, torch_prop = "candelabra", tint = Color(1.04, 0.98, 0.9),
		deco = ["watcher_statue", "column_broken", "bone_pile"],
		breakables = VOID_BREAKABLES,
	},


	&"xuantie": {
		title = "悬铁镇", tiles = "xuantie", kind = "town", template = "town/xuantie", ash = true,
		next = &"ash_slope", ambient = Color(0.76, 0.6, 0.54),
	},
	&"ash_slope": {
		title = "灰雪坡", tiles = "scorched", blocks = "outdoor_flats", kind = "outdoor", size = "m", level = [24, 25], ash = true,
		packs = [[45, [[&"lava_imp", 5, 7]]], [30, [[&"ember_bat", 4, 6]]], [25, [[&"lava_imp", 3, 4], [&"ember_bat", 2, 3]], 1]],
		elite = OVERSEER_PACK, elites = [2, 3], next = &"burn_rift",
		ambient = Color(0.8, 0.68, 0.62), torches = 10, torch_prop = "lava_vent", torch_at = "open",
		breakables = ASH_BREAKABLES,
		unique = {kind = &"slag_overseer", name = "「灰雪里的工头」", affixes = [&"swift", &"fire"], minions = [[&"lava_imp", 6, 7]], scale = 1.0, life = 1.0},
	},
	&"burn_rift": {
		title = "灼喉裂谷", tiles = "scorched", blocks = "outdoor_flats", kind = "outdoor", size = "s", level = [24, 25], ash = true,
		packs = [[100, [[&"lava_worm", 3, 5]]]],
		elite = OVERSEER_PACK, elites = [0, 0], boss = &"burn_throat", next = &"old_mine",
		ambient = Color(0.72, 0.58, 0.54), torches = 11, torch_prop = "lava_vent", torch_at = "open", tint = Color(0.86, 0.82, 0.82),
		breakables = ASH_BREAKABLES,
	},
	&"old_mine": {
		title = "旧矿道", tiles = "mine", blocks = "dungeon_drains", kind = "dungeon", size = "m", level = [25, 26],
		packs = [[40, [[&"slag_golem", 3, 4]]], [30, [[&"blast_miner", 3, 4]]], [30, [[&"lava_worm", 2, 3], [&"blast_miner", 1, 2]], 1]],
		elite = GIANT_PACK, elites = [2, 3], next = &"slag_sea", side = &"tag_vault",
		ambient = Color(0.7, 0.6, 0.52), torches = 5,
		breakables = MINE_BREAKABLES,
		unique = {kind = &"blast_miner", name = "「最后一班的矿工」", affixes = [&"swift", &"tough"], minions = [[&"blast_miner", 3, 3]], scale = 1.5, life = 5.0},
	},
	&"slag_sea": {
		title = "熔渣海", tiles = "scorched", blocks = "outdoor_flats", kind = "outdoor", size = "l", level = [25, 26], ash = true,
		packs = [[35, [[&"hell_hound", 3, 4]]], [30, [[&"flame_archer", 3, 4]]], [20, [[&"flame_caster", 2, 2], [&"flame_archer", 1, 2]], 1], [15, [[&"flame_caster", 1, 1], [&"hell_hound", 2, 3]], 1]],
		elite = IRON_PACK, elites = [3, 4], next = &"foundry_yard", side = &"obsidian_cave",
		ambient = Color(0.84, 0.64, 0.56), torches = 10, torch_prop = "lava_vent", torch_at = "open", tint = Color(1.04, 0.94, 0.9),
		breakables = ASH_BREAKABLES,
		unique = {kind = &"hell_hound", name = "「黑烟」", affixes = [&"swift", &"berserk"], minions = [[&"hell_hound", 4, 5]], scale = 1.6, life = 6.0},
	},
	&"foundry_yard": {
		title = "铸造厂外场", tiles = "foundry", blocks = "outdoor_streets", kind = "outdoor", size = "m", level = [26, 27], ash = true,
		packs = [[40, [[&"flame_archer", 2, 3], [&"slag_golem", 2, 2]]], [35, [[&"slag_golem", 3, 4], [&"stoker_priest", 1, 1]]], [25, [[&"flame_archer", 4, 5]], 1]],
		elite = OVERSEER_PACK, elites = [2, 3], boss = &"anvil_boss", next = &"foundry_hall",
		ambient = Color(0.74, 0.62, 0.56), torches = 10, torch_prop = "street_lamp", torch_at = "open",
		breakables = FOUNDRY_BREAKABLES,
	},
	&"foundry_hall": {
		title = "铸造大厅", tiles = "foundry", blocks = "dungeon_halls", kind = "dungeon", size = "m", level = [27, 28],
		packs = [[35, [[&"slag_golem", 3, 4], [&"stoker_priest", 1, 1]]], [30, [[&"hell_hound", 3, 4]]], [20, [[&"slag_golem", 2, 2], [&"hell_hound", 2, 2]], 1], [15, [[&"stoker_priest", 2, 2], [&"flame_archer", 2, 3]], 2]],
		elite = GIANT_PACK, elites = [3, 4], next = &"furnace_heart",
		gate_quest = &"furnace_lord", gate_taken = true, gate_text = "通往炉心的路还关着 · 打开三道风门，回悬铁镇见过塔克和赫尔达",
		ambient = Color(0.74, 0.6, 0.54), torches = 5, torch_prop = "candelabra",
		breakables = FOUNDRY_BREAKABLES,
		unique = {kind = &"lava_giant", name = "「老熔炉」", affixes = [&"tough", &"fire"], minions = [[&"slag_golem", 3, 3]], scale = 1.0, life = 1.0},
	},
	&"furnace_heart": {
		title = "炉心", tiles = "foundry", blocks = "dungeon_halls", kind = "dungeon", size = "l", level = [27, 28],
		packs = [[40, [[&"slag_golem", 3, 4], [&"blast_miner", 1, 2]]], [30, [[&"ember_bat", 5, 6]]], [30, [[&"blast_miner", 3, 4], [&"ember_bat", 2, 3]], 1]],
		elite = IRON_PACK, elites = [2, 3], next = &"fire_sanctum",
		ambient = Color(0.84, 0.56, 0.46), torches = 5, torch_prop = "candelabra", tint = Color(1.1, 0.88, 0.8),
		breakables = FOUNDRY_BREAKABLES,
		unique = {kind = &"iron_knight", name = "「守炉门的人」", affixes = [&"tough", &"lightning"], minions = [[&"hell_hound", 3, 3]], scale = 1.0, life = 1.0},
	},
	&"fire_sanctum": {
		title = "火之圣所", tiles = "foundry", kind = "fixed", template = "fixed/fire_sanctum", level = [28, 28], waypoint = false,
		boss = &"furnace_lord",
		ambient = Color(0.82, 0.58, 0.48), torches = 6, torch_prop = "candelabra", tint = Color(1.08, 0.9, 0.82),
	},

	&"tag_vault": {
		title = "名牌窖", tiles = "mine", blocks = "dungeon_drains", kind = "dungeon", size = "s", level = [25, 26], waypoint = false,
		packs = [[60, [[&"slag_golem", 3, 4]]], [40, [[&"blast_miner", 2, 3], [&"lava_worm", 1, 2]]]],
		elite = GIANT_PACK, elites = [1, 1], back = &"old_mine", great_chest = &"great_chest",
		ambient = Color(0.66, 0.6, 0.56), torches = 6, tint = Color(0.9, 0.86, 0.8),
		deco = ["tag_board", "tag_board_b", "ore_cart", "boulder"],
		breakables = MINE_BREAKABLES,
		unique = {kind = &"stoker_priest", name = "「记名牌的人」", affixes = [&"leech", &"tough"], minions = [[&"slag_golem", 3, 3]], scale = 1.4, life = 4.0},
	},
	&"obsidian_cave": {
		title = "黑曜洞窟", tiles = "scorched", blocks = "outdoor_flats", kind = "outdoor", size = "s", level = [26, 27], waypoint = false,
		packs = [[60, [[&"lava_worm", 3, 4]]], [40, [[&"hell_hound", 2, 3], [&"ember_bat", 2, 3]]]],
		elite = IRON_PACK, elites = [1, 1], back = &"slag_sea", great_chest = &"great_chest",
		ambient = Color(0.66, 0.56, 0.72), torches = 11, torch_prop = "lava_vent", torch_at = "open", tint = Color(0.78, 0.72, 0.92),
		deco = ["obsidian", "obsidian_b", "ash_rock"],
		breakables = ASH_BREAKABLES,
		unique = {kind = &"lava_worm", name = "「黑曜之牙」", affixes = [&"swift", &"cold"], minions = [[&"lava_worm", 3, 3]], scale = 1.6, life = 6.0},
	},


	&"duanqiao": {
		title = "断桥渡", tiles = "duanqiao", kind = "town", template = "town/duanqiao",
		next = &"mud_flats", ambient = Color(0.5, 0.62, 0.78),
	},
	&"mud_flats": {
		title = "淤泥河滩", tiles = "mud_flats", blocks = "outdoor_flats", kind = "outdoor", size = "m", level = [19, 20],
		packs = [[40, [[&"mud_imp", 5, 7]]], [30, [[&"lurker", 3, 4]]], [20, [[&"bloat_toad", 2, 3], [&"mud_imp", 2, 3]], 1], [20, [[&"lurker", 2, 3], [&"bloat_toad", 1, 2]], 1]],
		elite = SERGEANT_PACK, elites = [2, 3], next = &"hook_ditch", side = &"wreck_yard",
		unique = {kind = &"lurker", name = "「老水鬼」", affixes = [&"swift", &"cold"], minions = [[&"lurker", 3, 4]], scale = 1.5, life = 6.0},
		ambient = Color(0.68, 0.78, 0.88), torches = 10, torch_prop = "lantern_post", torch_at = "open",
		breakables = FLATS_BREAKABLES,
	},
	&"hook_ditch": {
		title = "溺钩泥沟", tiles = "mud_flats", blocks = "outdoor_flats", kind = "outdoor", size = "s", level = [20, 21],
		packs = [[100, [[&"lurker", 3, 5]]]],
		elite = SERGEANT_PACK, elites = [0, 0], boss = &"drown_hook", next = &"outer_city",
		ambient = Color(0.6, 0.7, 0.82), torches = 11, torch_prop = "lantern_post", torch_at = "open", tint = Color(0.82, 0.88, 0.92),
		breakables = FLATS_BREAKABLES,
	},
	&"outer_city": {
		title = "外城废街", tiles = "sunken_city", blocks = "outdoor_streets", kind = "outdoor", size = "l", level = [20, 21],
		packs = [[35, [[&"drowned", 3, 4], [&"bone_crossbow", 1, 2]]], [25, [[&"bone_crossbow", 3, 4]]], [25, [[&"rot_flies", 4, 5]], 1], [15, [[&"drowned", 2, 3], [&"rot_flies", 2, 3]], 1]],
		elite = SERGEANT_PACK, elites = [3, 4], next = &"old_sluice",
		unique = {kind = &"drowned_sergeant", name = "「巡夜官」", affixes = [&"cold", &"tough"], minions = [[&"drowned", 4, 5], [&"bone_crossbow", 2, 2]], scale = 1.0, life = 1.0},
		ambient = Color(0.66, 0.74, 0.88), torches = 10, torch_prop = "street_lamp", torch_at = "open",
		breakables = CITY_BREAKABLES,
	},
	&"old_sluice": {
		title = "旧闸房", tiles = "waterway", blocks = "dungeon_drains", kind = "dungeon", size = "m", level = [21, 22],
		packs = [[40, [[&"drowned", 3, 4]]], [30, [[&"bone_rider", 2, 2]]], [30, [[&"drowned", 2, 3], [&"bone_rider", 1, 1]], 1]],
		elite = SERGEANT_PACK, elites = [1, 2], boss = &"iron_jaw", next = &"canal_ward", drained_by = "sluice_1",
		ambient = Color(0.64, 0.7, 0.68), torches = 5,
		breakables = DRAIN_BREAKABLES,
	},
	&"canal_ward": {
		title = "运河区", tiles = "canal", blocks = "outdoor_canals", kind = "outdoor", size = "m", level = [21, 22],
		packs = [[35, [[&"bone_crossbow", 2, 3], [&"lurker", 2, 3]]], [30, [[&"lurker", 3, 5]]], [20, [[&"bog_witch", 2, 2], [&"bone_crossbow", 1, 2]], 1], [15, [[&"bog_witch", 1, 1], [&"lurker", 3, 4]], 1]],
		elite = SERGEANT_BOW_PACK, elites = [2, 3], next = &"royal_drains", side = &"ice_cellar", drained_by = "sluice_2",
		unique = {kind = &"drowned", name = "「渔王」", affixes = [&"cold", &"berserk"], minions = [[&"lurker", 3, 4], [&"bone_crossbow", 2, 2]], scale = 1.8, life = 5.0},
		ambient = Color(0.62, 0.78, 0.88), torches = 10, torch_prop = "street_lamp", torch_at = "open",
		breakables = CITY_BREAKABLES,
	},
	&"royal_drains": {
		title = "王城水道", tiles = "waterway", blocks = "dungeon_drains", kind = "dungeon", size = "m", level = [22, 23],
		packs = [[35, [[&"drowned", 3, 4]]], [25, [[&"rot_flies", 5, 6]]], [25, [[&"bloat_toad", 2, 3], [&"drowned", 1, 2]], 1], [15, [[&"bloat_toad", 3, 4]], 1]],
		elite = COLOSSUS_PACK, elites = [3, 4], next = &"inner_city", drained_by = "sluice_3",
		gate_quest = &"open_sluices", gate_met = true, gate_text = "水道尽头还泡在水下 · 要把三道水闸都打开",
		unique = {kind = &"sunken_colossus", name = "「守闸的老兵」", affixes = [&"tough", &"lightning"], minions = [[&"bloat_toad", 3, 3]], scale = 1.0, life = 1.0},
		ambient = Color(0.64, 0.7, 0.7), torches = 5,
		breakables = DRAIN_BREAKABLES,
	},
	&"inner_city": {
		title = "内城", tiles = "sunken_city", blocks = "outdoor_streets", kind = "outdoor", size = "l", level = [23, 24], tint = Color(0.98, 0.9, 0.8),
		packs = [[35, [[&"bone_crossbow", 3, 4], [&"bone_scribe", 1, 1]]], [30, [[&"bone_rider", 2, 3]]], [20, [[&"bone_rider", 2, 2], [&"bone_scribe", 1, 1]], 1], [15, [[&"bone_crossbow", 4, 5]], 1]],
		elite = SERGEANT_BOW_PACK, elites = [2, 3], next = &"palace", side = &"royal_library",
		unique = {kind = &"bone_warden", name = "「最后的卫兵」", affixes = [&"tough", &"cold"], minions = [[&"royal_guard", 3, 3]], scale = 1.0, life = 1.0},
		ambient = Color(0.74, 0.72, 0.7), torches = 10, torch_prop = "street_lamp", torch_at = "open",
		breakables = CITY_BREAKABLES,
	},
	&"palace": {
		title = "王宫", tiles = "palace", blocks = "dungeon_halls", kind = "dungeon", size = "m", level = [23, 24],
		packs = [[35, [[&"royal_guard", 3, 4], [&"bone_scribe", 1, 1]]], [30, [[&"bone_rider", 2, 3]]], [20, [[&"royal_guard", 2, 2], [&"bone_rider", 1, 2]], 1], [15, [[&"royal_guard", 4, 4], [&"bone_scribe", 1, 1]], 2]],
		elite = WARDEN_PACK, elites = [3, 4], next = &"bone_sanctum",
		gate_quest = &"royal_writ", gate_text = "骨门紧闭 · 门上的凹槽，刚好是一枚王印的形状",
		unique = {kind = &"bone_scribe", name = "「首席书记官」", affixes = [&"teleport", &"leech"], minions = [[&"royal_guard", 4, 4]], scale = 1.4, life = 5.0},
		ambient = Color(0.62, 0.62, 0.76), torches = 5, torch_prop = "candelabra",
		breakables = PALACE_BREAKABLES,
	},
	&"bone_sanctum": {
		title = "骨之圣所", tiles = "palace", kind = "fixed", template = "fixed/bone_sanctum", level = [24, 24], waypoint = false,
		boss = &"bone_king",
		ambient = Color(0.58, 0.62, 0.78), torches = 6, torch_prop = "candelabra",
	},


	&"wilds": {
		title = "血色荒野", tiles = "wilds", kind = "outdoor", size = "m", level = [1, 5],
		packs = [
			[45, [[&"imp", 5, 8]]],
			[30, [[&"imp", 5, 8], [&"imp_shaman", 1, 1]]],
			[25, [[&"hound", 2, 3]], 1],
		],
		elite = [[&"imp_overseer", 1, 1], [&"imp", 5, 8]],
		deep_elite = [[&"imp_overseer", 1, 1], [&"imp", 6, 8], [&"imp_shaman", 1, 1]],
		elites = [2, 3], next = &"tusk_den", side = &"imp_burrow",
		unique = {kind = &"imp_overseer", name = "「疤脸」格鲁克", affixes = [&"swift", &"fire"], minions = [[&"imp", 6, 8], [&"imp_shaman", 1, 1]], scale = 1.0, life = 1.0},
		ambient = Color(0.72, 0.56, 0.48), torches = 9, torch_prop = "brazier", torch_at = "open",
		breakables = WILDS_BREAKABLES,
	},
	&"tusk_den": {
		title = "獠牙巢穴", tiles = "wilds", kind = "outdoor", size = "s", level = [7, 8],
		packs = [[100, [[&"imp", 6, 9]]]],
		elite = [[&"imp_overseer", 1, 1], [&"imp", 5, 8]],
		elites = [0, 0], boss = &"tusk", next = &"bone_hills",
		ambient = Color(0.58, 0.42, 0.36), torches = 6, torch_prop = "brazier", torch_at = "open",
		tint = Color(0.85, 0.78, 0.74),
		breakables = {common = [[&"crate", 3], [&"clay_pot", 3]], specials = [[&"loot_pile", 2]], clusters = 4, special = 2},
	},
	&"bone_hills": {
		title = "枯骨丘陵", tiles = "bone_hills", kind = "outdoor", size = "m", level = [8, 11],
		packs = [
			[30, [[&"hound", 3, 4]]],
			[30, [[&"zombie", 2, 4]]],
			[25, [[&"imp", 5, 7], [&"imp_shaman", 1, 1]]],
			[15, [[&"zombie", 2, 2], [&"hound", 2, 2]], 1],
			[20, [[&"red_imp", 4, 6], [&"imp", 2, 3]], 1],
			[20, [[&"bone_jackal", 4, 6]], 1],
			[15, [[&"imp", 4, 5], [&"red_imp", 2, 2], [&"blood_shaman", 1, 1]], 2],
		],
		elite = [[&"imp_overseer", 1, 1], [&"imp", 4, 6]],
		deep_elite = [[&"imp_overseer", 1, 1], [&"hound", 3, 3], [&"imp", 3, 4]],
		elites = [3, 4], next = &"graveyard", side = &"robber_tunnel",
		unique = {kind = &"bone_jackal", name = "「老白牙」", affixes = [&"swift", &"berserk"], minions = [[&"bone_jackal", 4, 5]], scale = 1.4, life = 8.0},
		ambient = Color(0.66, 0.64, 0.6), torches = 11, torch_prop = "brazier", torch_at = "open",
		breakables = WILDS_BREAKABLES,
	},
	&"graveyard": {
		title = "墓地", tiles = "graveyard", kind = "outdoor", size = "m", level = [11, 12],
		packs = [
			[35, [[&"skeleton", 3, 5], [&"skeleton_archer", 2, 3]]],
			[25, [[&"zombie", 3, 4]]],
			[25, [[&"skeleton", 3, 3], [&"undead_priest", 1, 1]], 1],
			[15, [[&"hound", 2, 3]]],
			[15, [[&"skeleton", 2, 3], [&"burning_archer", 2, 2]], 2],
		],
		elite = [[&"skeleton_captain", 1, 1], [&"skeleton", 2, 3], [&"skeleton_archer", 2, 3]],
		deep_elite = [[&"skeleton_captain", 1, 1], [&"skeleton", 3, 3], [&"undead_priest", 1, 1], [&"skeleton_archer", 2, 2]],
		elites = [2, 3], next = &"gravedigger_yard", side = &"old_tomb_1",
		unique = {kind = &"skeleton_captain", name = "「守墓人」马洛", affixes = [&"cold", &"tough"], minions = [[&"skeleton", 3, 3], [&"burning_archer", 2, 2]], scale = 1.0, life = 1.0},
		ambient = Color(0.5, 0.6, 0.7), torches = 8, torch_prop = "grave_lantern", torch_at = "open",
		breakables = GRAVEYARD_BREAKABLES,
	},
	&"gravedigger_yard": {
		title = "掘墓人墓园", tiles = "graveyard", kind = "outdoor", size = "s", level = [13, 14],
		packs = [[60, [[&"skeleton", 3, 4]]], [40, [[&"skeleton", 2, 3], [&"skeleton_archer", 1, 2]]]],
		elite = [[&"skeleton_captain", 1, 1], [&"skeleton", 2, 3]],
		elites = [0, 0], boss = &"gravedigger", next = &"fog_marsh",
		ambient = Color(0.42, 0.5, 0.62), torches = 6, torch_prop = "grave_lantern", torch_at = "open",
		breakables = {common = [[&"urn_niche", 4], [&"grave_vase", 2]], specials = [[&"fresh_grave", 2]], clusters = 4, special = 2},
	},
	&"fog_marsh": {
		title = "灰雾沼泽", tiles = "fog_marsh", kind = "outdoor", size = "l", level = [13, 15],
		packs = [
			[30, [[&"zombie", 3, 5]]],
			[30, [[&"corpse", 2, 3], [&"bog_zombie", 1, 2]]],
			[20, [[&"plague_hound", 3, 4]]],
			[15, [[&"corpse", 3, 4]], 1],
			[20, [[&"bog_zombie", 3, 4]], 1],
			[15, [[&"bog_zombie", 2, 3], [&"zombie", 2, 2], [&"bone_witch", 1, 1]], 2],
		],
		elite = [[&"brute", 1, 1], [&"zombie", 2, 3]],
		deep_elite = [[&"brute", 1, 1], [&"corpse", 2, 3], [&"zombie", 2, 2]],
		elites = [3, 4], next = &"catacombs_1", side = &"sunken_chapel",
		unique = {kind = &"bog_zombie", name = "「烂泥婆婆」", affixes = [&"tough", &"cold"], minions = [[&"bog_zombie", 3, 4]], scale = 1.6, life = 4.0},
		ambient = Color(0.5, 0.62, 0.5), torches = 10, torch_prop = "grave_lantern", torch_at = "open",
		breakables = GRAVEYARD_BREAKABLES,
	},
	&"catacombs_1": {
		title = "地下墓穴 第 1 层", tiles = "catacombs", kind = "dungeon", size = "m", level = [15, 16],
		packs = CATACOMB_PACKS,
		elite = [[&"brute", 1, 1]], deep_elite = CATACOMB_DEEP_ELITE,
		elites = [1, 2], next = &"catacombs_2", ambient = Color(0.55, 0.5, 0.6), torches = 4,
		breakables = CATACOMB_BREAKABLES,
	},
	&"catacombs_2": {
		title = "地下墓穴 第 2 层", tiles = "catacombs", kind = "dungeon", size = "m", level = [15, 16],
		packs = CATACOMB_PACKS,
		elite = [[&"brute", 1, 1]], deep_elite = CATACOMB_DEEP_ELITE,
		elites = [2, 2], next = &"catacombs_3", side = &"bat_pit_1",
		unique = {kind = &"brute", name = "「掘洞者」", affixes = [&"berserk", &"swift"], minions = [[&"crypt_ghoul", 3, 4]], scale = 1.0, life = 1.0}, ambient = Color(0.55, 0.5, 0.6), torches = 4,
		breakables = CATACOMB_BREAKABLES,
	},
	&"catacombs_3": {
		title = "地下墓穴 第 3 层", tiles = "catacombs", kind = "dungeon", size = "m", level = [16, 17],
		packs = [
			[30, [[&"skeleton", 2, 3], [&"frost_skeleton", 1, 2], [&"corpse", 2, 2]]],
			[20, [[&"bat", 3, 4], [&"vampire_bat", 2, 2]]],
			[25, [[&"skeleton_archer", 2, 3], [&"frost_skeleton", 2, 2]], 1],
			[15, [[&"zombie", 3, 3]]],
			[20, [[&"frost_skeleton", 3, 4]], 2],
			[15, [[&"burning_archer", 2, 3], [&"skeleton", 2, 2]], 1],
			[15, [[&"crypt_ghoul", 3, 3], [&"bloated_corpse", 1, 2]], 1],
		],
		elite = [[&"brute", 1, 1]], deep_elite = CATACOMB_DEEP_ELITE,
		elites = [2, 3], boss = &"rot_mother", quest = &"notes", next = &"cloister",
		ambient = Color(0.52, 0.47, 0.58), torches = 4,
		breakables = CATACOMB_BREAKABLES,
	},
	&"cloister": {
		title = "修道院外庭", tiles = "cloister", kind = "outdoor", size = "m", level = [17, 18],
		packs = [
			[35, [[&"zealot", 4, 6]]],
			[25, [[&"zealot", 3, 4], [&"nun", 1, 1]], 1],
			[25, [[&"skeleton", 3, 4], [&"skeleton_archer", 1, 2]]],
			[15, [[&"zombie", 3, 3]]],
			[20, [[&"bone_guard", 2, 3], [&"skeleton_archer", 1, 2]], 1],
		],
		elite = [[&"nun_matron", 1, 1], [&"zealot", 3, 3]],
		deep_elite = [[&"nun_matron", 1, 1], [&"blood_knight", 1, 1], [&"zealot", 3, 3]],
		elites = [2, 3], next = &"monastery", side = &"bell_tower_1",
		unique = {kind = &"nun_matron", name = "「鞭刑官」", affixes = [&"fire", &"teleport"], minions = [[&"zealot", 4, 5]], scale = 1.0, life = 1.0},
		ambient = Color(0.62, 0.48, 0.46), torches = 9, torch_prop = "grave_lantern", torch_at = "open",
		breakables = GRAVEYARD_BREAKABLES,
	},
	&"monastery": {
		title = "修道院 第 1 层", tiles = "monastery", kind = "dungeon", size = "m", level = [18, 19],
		packs = MONASTERY_PACKS,
		elite = [[&"nun_matron", 1, 1], [&"zealot", 3, 3], [&"nun", 1, 1]], deep_elite = MONASTERY_DEEP_ELITE,
		elites = [2, 3], next = &"monastery_2", sigil_guards = 2,
		unique = {kind = &"blood_knight", name = "「黑骑士」奥朗", affixes = [&"tough", &"lightning"], minions = [[&"blood_knight", 2, 2]], scale = 1.4, life = 4.0, tint = Color(0.45, 0.45, 0.55)},
		ambient = Color(0.62, 0.47, 0.47), torches = 5, torch_prop = "candelabra",
		breakables = MONASTERY_BREAKABLES,
	},
	&"monastery_2": {
		title = "修道院 第 2 层", tiles = "monastery", kind = "dungeon", size = "l", level = [19, 20],
		packs = MONASTERY_2_PACKS,
		elite = [[&"nun_matron", 1, 1], [&"zealot", 3, 3], [&"nun", 1, 1]], deep_elite = MONASTERY_2_DEEP_ELITE,
		elites = [2, 3], next = &"sanctum", sigil_guards = 1, gate_quest = &"sigil", gate_met = true,
		ambient = Color(0.6, 0.45, 0.45), torches = 5, torch_prop = "candelabra",
		breakables = MONASTERY_BREAKABLES,
	},
	&"sanctum": {
		title = "圣堂", tiles = "monastery", kind = "fixed", template = "fixed/sanctum", level = [19, 19], waypoint = false,
		boss = &"blood_queen",
		ambient = Color(0.6, 0.45, 0.46), torches = 4, torch_prop = "candelabra",
	},


	&"imp_burrow": {
		title = "小鬼地洞", tiles = "catacombs", kind = "dungeon", size = "s", level = [5, 7], waypoint = false,
		packs = [[60, [[&"imp", 5, 7]]], [40, [[&"imp", 4, 6], [&"imp_shaman", 1, 1]]], [25, [[&"red_imp", 3, 4]], 2], [20, [[&"red_imp", 3, 4], [&"blood_shaman", 1, 1]], 1]],
		elite = [[&"imp_overseer", 1, 1], [&"imp", 4, 6]],
		elites = [1, 1], back = &"wilds", great_chest = &"great_chest",
		unique = {kind = &"blood_shaman", name = "「鼠王」", affixes = [&"fire"], minions = [[&"red_imp", 5, 6]], scale = 1.4, life = 4.0},
		ambient = Color(0.66, 0.5, 0.4), torches = 4, tint = Color(1.0, 0.88, 0.78),
		breakables = CATACOMB_BREAKABLES,
	},
	&"robber_tunnel": {
		title = "盗墓贼地道", tiles = "catacombs", kind = "dungeon", size = "s", level = [11, 12], waypoint = false,
		packs = [[50, [[&"corpse", 2, 3]]], [50, [[&"bat", 4, 6]]], [30, [[&"crypt_ghoul", 2, 3]]], [25, [[&"bone_jackal", 3, 4]], 1]],
		elite = [[&"brute", 1, 1]],
		elites = [1, 1], back = &"bone_hills", great_chest = &"great_chest",
		ambient = Color(0.56, 0.5, 0.48), torches = 4, tint = Color(0.92, 0.88, 0.84),
		breakables = CATACOMB_BREAKABLES,
	},
	&"old_tomb_1": {
		title = "古老陵墓 第 1 层", tiles = "catacombs", kind = "dungeon", size = "s", level = [12, 13], waypoint = false,
		packs = [[50, [[&"skeleton", 3, 5]]], [50, [[&"skeleton", 2, 3], [&"skeleton_archer", 2, 2]]], [20, [[&"skeleton", 3, 3], [&"bone_witch", 1, 1]], 1]],
		elite = [[&"skeleton_captain", 1, 1], [&"skeleton", 2, 3]],
		elites = [1, 1], next = &"old_tomb_2",
		ambient = Color(0.5, 0.52, 0.6), torches = 4,
		breakables = TOMB_BREAKABLES,
	},
	&"watch_crypt": {
		title = "守夜人墓室", tiles = "catacombs", kind = "fixed", template = "fixed/watch_crypt", level = [11, 12],
		waypoint = false, back = &"graveyard", boss = &"watch_warden", side_return_portal = true,
		fixed_packs = {
			"guards": [&"skeleton", &"skeleton", &"skeleton_archer"],
			"watch": [&"skeleton", &"skeleton", &"skeleton", &"skeleton_archer"],
		},
		ambient = Color(0.64, 0.66, 0.74), tint = Color(0.89, 0.91, 1.0),
	},
	&"old_tomb_2": {
		title = "古老陵墓 第 2 层", tiles = "catacombs", kind = "dungeon", size = "s", level = [13, 14], waypoint = false,
		packs = [[40, [[&"skeleton", 3, 5]]], [40, [[&"skeleton", 2, 3], [&"burning_archer", 2, 2]]], [30, [[&"skeleton", 3, 3], [&"bone_witch", 1, 1]]]],
		elite = [[&"skeleton_captain", 1, 1], [&"skeleton", 2, 3], [&"skeleton_archer", 2, 2]],
		elites = [1, 2], back = &"graveyard", great_chest = &"great_chest",
		unique = {kind = &"skeleton_captain", name = "「沉睡的领主」", affixes = [&"lightning", &"leech"], minions = [[&"skeleton", 2, 2], [&"bone_witch", 1, 1]], scale = 1.2, life = 1.5, tint = Color(0.75, 0.8, 0.95)},
		ambient = Color(0.48, 0.5, 0.58), torches = 4,
		breakables = TOMB_BREAKABLES,
	},
	&"sunken_chapel": {
		title = "沉没礼拜堂", tiles = "monastery", kind = "dungeon", size = "s", level = [15, 16], waypoint = false,
		packs = [[40, [[&"bog_zombie", 3, 4]]], [30, [[&"zombie", 2, 3], [&"nun", 1, 1]], 1], [30, [[&"corpse", 2, 3], [&"bog_zombie", 1, 1]]]],
		elite = [[&"nun_matron", 1, 1], [&"zombie", 2, 3]],
		elites = [1, 1], back = &"fog_marsh", great_chest = &"great_chest",
		ambient = Color(0.5, 0.58, 0.52), torches = 5, torch_prop = "candelabra", tint = Color(0.8, 0.9, 0.82),
		breakables = MONASTERY_BREAKABLES,
	},

	&"wreck_yard": {
		title = "沉船墓场", tiles = "mud_flats", blocks = "outdoor_flats", kind = "outdoor", size = "s", level = [20, 21], waypoint = false,
		packs = [[60, [[&"lurker", 3, 4]]], [40, [[&"drowned", 2, 3], [&"bloat_toad", 1, 2]]]],
		elite = SERGEANT_PACK, elites = [1, 1], back = &"mud_flats", great_chest = &"great_chest",
		unique = {kind = &"drowned_sergeant", name = "「沉船的大副」", affixes = [&"swift", &"tough"], minions = [[&"drowned", 3, 3]], scale = 1.0, life = 1.0},
		ambient = Color(0.62, 0.72, 0.86), torches = 11, torch_prop = "lantern_post", torch_at = "open", tint = Color(0.86, 0.9, 0.98),
		deco = ["wreck_ribs", "wreck_ribs_b", "beached_boat", "beached_boat_b", "mooring_post", "net_heap"],
		breakables = FLATS_BREAKABLES,
	},
	&"ice_cellar": {
		title = "渔王冰窖", tiles = "waterway", blocks = "dungeon_drains", kind = "dungeon", size = "s", level = [22, 23], waypoint = false,
		packs = [[60, [[&"drowned", 3, 4]]], [40, [[&"rot_flies", 4, 6]]]],
		elite = COLOSSUS_PACK, elites = [1, 1], back = &"canal_ward", great_chest = &"great_chest",
		unique = {kind = &"sunken_colossus", name = "「冻住的守卫」", affixes = [&"cold", &"tough"], minions = [[&"drowned", 3, 3]], scale = 1.0, life = 1.0, tint = Color(0.8, 0.92, 1.05)},
		ambient = Color(0.58, 0.72, 0.88), torches = 6, tint = Color(0.78, 0.92, 1.1),
		deco = ["ice_cluster", "ice_cluster_b", "frozen_fish", "sluice_wheel"],
		breakables = DRAIN_BREAKABLES,
	},
	&"royal_library": {
		title = "王立图书馆", tiles = "palace", blocks = "dungeon_halls", kind = "dungeon", size = "s", level = [23, 24], waypoint = false,
		packs = [[60, [[&"royal_guard", 3, 4], [&"bone_scribe", 1, 1]]], [40, [[&"bone_scribe", 2, 2], [&"bone_crossbow", 2, 3]]]],
		elite = [[&"bone_warden", 1, 1], [&"royal_guard", 2, 3]], elites = [1, 1], back = &"inner_city", great_chest = &"great_chest",
		unique = {kind = &"bone_scribe", name = "「藏书官」", affixes = [&"leech", &"cold"], minions = [[&"royal_guard", 3, 3], [&"bone_crossbow", 2, 2]], scale = 1.4, life = 4.0},
		ambient = Color(0.68, 0.62, 0.58), torches = 5, torch_prop = "candelabra", tint = Color(0.98, 0.88, 0.76),
		deco = ["bookshelf", "bookshelf_b", "book_pile", "lectern"],
		breakables = PALACE_BREAKABLES,
	},
	&"bat_pit_1": {
		title = "蝙蝠深坑 第 1 层", tiles = "catacombs", kind = "dungeon", size = "s", level = [16, 17], waypoint = false,
		packs = [[60, [[&"bat", 5, 8]]], [30, [[&"bat", 3, 4], [&"corpse", 2, 2]]], [25, [[&"vampire_bat", 4, 6]], 1]],
		elite = [[&"brute", 1, 1]],
		elites = [1, 1], next = &"bat_pit_2",
		ambient = Color(0.46, 0.42, 0.52), torches = 5, tint = Color(0.86, 0.84, 0.9),
		breakables = CATACOMB_BREAKABLES,
	},
	&"bat_pit_2": {
		title = "蝙蝠深坑 第 2 层", tiles = "catacombs", kind = "dungeon", size = "s", level = [16, 17], waypoint = false,
		packs = [[40, [[&"vampire_bat", 5, 8]]], [30, [[&"bat", 3, 4], [&"vampire_bat", 2, 3]]], [30, [[&"vampire_bat", 3, 4], [&"corpse", 2, 2]], 1], [20, [[&"bloated_corpse", 2, 3]], 1]],
		elite = [[&"brute", 1, 1]],
		elites = [2, 2], back = &"catacombs_2", great_chest = &"great_chest",
		ambient = Color(0.44, 0.4, 0.5), torches = 5, tint = Color(0.84, 0.82, 0.88),
		breakables = CATACOMB_BREAKABLES,
	},
	&"bell_tower_1": {
		title = "废弃钟楼 第 1 层", tiles = "monastery", kind = "dungeon", size = "s", level = [17, 18], waypoint = false,
		packs = [[50, [[&"blood_knight", 2, 2]]], [50, [[&"zealot", 3, 4]]], [20, [[&"martyr", 3, 3]], 1]],
		elite = [[&"nun_matron", 1, 1], [&"blood_knight", 1, 1], [&"zealot", 2, 2]],
		elites = [1, 1], next = &"bell_tower_2",
		ambient = Color(0.6, 0.5, 0.48), torches = 5, torch_prop = "candelabra",
		breakables = MONASTERY_BREAKABLES,
	},
	&"bell_tower_2": {
		title = "废弃钟楼 第 2 层", tiles = "monastery", kind = "dungeon", size = "s", level = [17, 18], waypoint = false,
		packs = [[50, [[&"blood_knight", 2, 3]]], [50, [[&"zealot", 3, 4], [&"nun", 1, 1]]], [25, [[&"martyr", 3, 4]], 1], [20, [[&"hex_nun", 1, 1], [&"zealot", 3, 3]], 1]],
		elite = [[&"nun_matron", 1, 1], [&"blood_knight", 1, 1], [&"zealot", 2, 2]],
		elites = [1, 1], next = &"bell_tower_3",
		ambient = Color(0.6, 0.5, 0.48), torches = 5, torch_prop = "candelabra",
		breakables = MONASTERY_BREAKABLES,
	},
	&"bell_tower_3": {
		title = "废弃钟楼 第 3 层", tiles = "monastery", kind = "dungeon", size = "s", level = [18, 19], waypoint = false,
		packs = [[50, [[&"blood_knight", 2, 3]]], [40, [[&"nun", 2, 2], [&"zealot", 2, 3]]], [30, [[&"martyr", 3, 4], [&"zealot", 1, 2]], 1], [25, [[&"blood_paladin", 1, 2], [&"hex_nun", 1, 1]], 1]],
		elite = [[&"nun_matron", 1, 1], [&"blood_paladin", 1, 2], [&"hex_nun", 1, 1]],
		elites = [1, 2], back = &"cloister", great_chest = &"tower_chest",
		unique = {kind = &"blood_paladin", name = "「敲钟人」", affixes = [&"berserk", &"lightning"], minions = [[&"hex_nun", 1, 1], [&"martyr", 3, 3]], scale = 1.4, life = 3.0},
		ambient = Color(0.62, 0.5, 0.48), torches = 5, torch_prop = "candelabra",
		breakables = MONASTERY_BREAKABLES,
	},


	&"echo_blood": {
		title = "血之回响", tiles = "monastery", kind = "dungeon", size = "l", level = [78, 78], echo = true, door = "blood", waypoint = false,
		packs = [[30, [[&"zealot", 5, 7], [&"nun", 1, 1]]], [25, [[&"blood_knight", 2, 3]], 1], [25, [[&"martyr", 3, 4], [&"zealot", 2, 3]]],
			[20, [[&"royal_guard", 2, 3], [&"bone_scribe", 1, 1]]], [15, [[&"blood_paladin", 2, 2]], 1], [15, [[&"hex_nun", 1, 2], [&"zealot", 3, 4]], 2]],
		elite = [[&"nun_matron", 1, 1], [&"zealot", 3, 3], [&"nun", 1, 1]], deep_elite = MONASTERY_2_DEEP_ELITE, elites = [3, 4],
		next = &"echo_blood_core", ambient = ECHO_AMBIENT, torches = 5, torch_prop = "candelabra", tint = ECHO_TINT,
		breakables = MONASTERY_BREAKABLES,
	},
	&"echo_blood_core": {
		title = "圣堂的回响", tiles = "monastery", kind = "fixed", template = "fixed/sanctum", level = [78, 78], echo = true, door = "blood",
		waypoint = false, boss = &"blood_queen", ambient = ECHO_AMBIENT, torches = 4, torch_prop = "candelabra", tint = ECHO_TINT,
	},
	&"echo_bone": {
		title = "骨之回响", tiles = "palace", blocks = "dungeon_halls", kind = "dungeon", size = "l", level = [78, 78], echo = true, door = "bone",
		waypoint = false,
		packs = [[30, [[&"royal_guard", 3, 4], [&"bone_scribe", 1, 1]]], [25, [[&"bone_rider", 2, 3]]], [25, [[&"drowned", 3, 4], [&"drowned_sergeant", 1, 1]]],
			[20, [[&"royal_guard", 2, 2], [&"bone_rider", 1, 2]], 1], [15, [[&"royal_guard", 4, 4], [&"bone_scribe", 1, 1]], 2]],
		elite = WARDEN_PACK, elites = [3, 4], next = &"echo_bone_core", ambient = ECHO_AMBIENT, torches = 5, torch_prop = "candelabra",
		tint = ECHO_TINT, breakables = PALACE_BREAKABLES,
	},
	&"echo_bone_core": {
		title = "骨之圣所的回响", tiles = "palace", kind = "fixed", template = "fixed/bone_sanctum", level = [78, 78], echo = true, door = "bone",
		waypoint = false, boss = &"bone_king", ambient = ECHO_AMBIENT, torches = 6, torch_prop = "candelabra", tint = ECHO_TINT,
	},
	&"echo_fire": {
		title = "炉之回响", tiles = "foundry", blocks = "dungeon_halls", kind = "dungeon", size = "l", level = [78, 78], echo = true, door = "fire",
		waypoint = false,
		packs = [[30, [[&"slag_golem", 3, 4], [&"stoker_priest", 1, 1]]], [25, [[&"hell_hound", 3, 4]]], [25, [[&"shade", 2, 3], [&"slag_golem", 1, 2]]],
			[20, [[&"slag_golem", 2, 2], [&"hell_hound", 2, 2]], 1], [15, [[&"stoker_priest", 2, 2], [&"flame_archer", 2, 3]], 2]],
		elite = GIANT_PACK, elites = [3, 4], next = &"echo_fire_core", ambient = ECHO_AMBIENT, torches = 5, torch_prop = "candelabra",
		tint = ECHO_TINT, breakables = FOUNDRY_BREAKABLES,
	},
	&"echo_fire_core": {
		title = "火之圣所的回响", tiles = "foundry", kind = "fixed", template = "fixed/fire_sanctum", level = [78, 78], echo = true, door = "fire",
		waypoint = false, boss = &"furnace_lord", ambient = ECHO_AMBIENT, torches = 6, torch_prop = "candelabra", tint = ECHO_TINT,
	},
	&"echo_gate": {
		title = "门之回响", tiles = "abyss_cliff", blocks = "outdoor_flats", kind = "outdoor", size = "l", level = [78, 78], echo = true, door = "gate",
		waypoint = false,
		packs = [[35, [[&"hollow_watcher", 2, 2]]], [25, MIXED_A], [20, MIXED_B], [20, [[&"abyss_hunter", 3, 4], [&"shade", 1, 2]], 1]],
		elite = PRIEST_PACK, elites = [3, 4], boss = &"thousand_face", ambient = ECHO_AMBIENT, torches = 10, torch_prop = "soul_lamp",
		torch_at = "open", tint = ECHO_TINT, deco = ["broken_sword", "broken_sword_b", "war_banner", "war_banner_b", "boulder"],
		breakables = CLIFF_BREAKABLES,
	},
	&"echo_beyond": {
		title = "门后", tiles = "void_hall", kind = "fixed", template = "fixed/gate_inside", level = [78, 78], echo = true, door = "beyond",
		waypoint = false, boss = &"dark_god", ambient = ECHO_AMBIENT, torches = 6, torch_prop = "candelabra", tint = ECHO_TINT,
	},
}


const ACTS := [
	{"name": "第一幕", "town": &"town", "order": [&"town", &"wilds", &"tusk_den", &"bone_hills", &"graveyard", &"gravedigger_yard", &"fog_marsh",
		&"catacombs_1", &"catacombs_2", &"catacombs_3", &"cloister", &"monastery", &"monastery_2", &"sanctum"]},
	{"name": "第二幕", "town": &"duanqiao", "unlock_quest": &"queen", "order": [&"duanqiao", &"mud_flats", &"hook_ditch", &"outer_city", &"old_sluice",
		&"canal_ward", &"royal_drains", &"inner_city", &"palace", &"bone_sanctum"]},
	{"name": "第三幕", "town": &"xuantie", "unlock_quest": &"bone_king", "order": [&"xuantie", &"ash_slope", &"burn_rift", &"old_mine", &"slag_sea",
		&"foundry_yard", &"foundry_hall", &"furnace_heart", &"fire_sanctum"]},
	{"name": "第四幕", "town": &"wangmen", "unlock_quest": &"furnace_lord", "order": [&"wangmen", &"cliff_road", &"old_field", &"whisper_hall", &"gate_front", &"gate_inside"]},


	{"name": "第五幕", "town": &"roofs", "unlock_quest": &"walk_in", "anthology": true, "entry": &"reef_beach",
		"intro": [["船夫", "潮城？……那里没人了。"], ["船夫", "三十年没有船进过港。我只送你到礁石滩。"],
			["船夫", "潮来之前，别站在低的地方。"]],
		"order": [&"roofs", &"reef_beach", &"pier_docks", &"fish_market", &"salt_works", &"lower_canals", &"tide_bell",
			&"ship_graveyard", &"causeway", &"seabed_city", &"manor_1", &"manor_2", &"manor_3", &"tide_altar"]},

	{"name": "第六幕", "town": &"hearth", "unlock_quest": &"walk_in", "anthology": true, "entry": &"snow_line",
		"intro": [["雪橇夫", "霜门关？……那是瓦西里的山。英雄的山。"], ["雪橇夫", "我只送你到雪线。离火远了，就别停下来。"]],
		"order": [&"hearth", &"snow_line", &"kiln_slope", &"frozen_mill", &"frozen_lake", &"wolf_road", &"wind_gap", &"ice_falls", &"snow_hollow", &"shelter"]},


	{"name": "第七幕", "town": &"night_tavern", "unlock_quest": &"walk_in", "anthology": true, "entry": &"night_tavern",
		"order": [&"night_tavern", &"act7_scorched", &"act7_shallows", &"act7_battlefield", &"act7_altar", &"act7_icelake", &"act7_plague", &"act7_bone_palace"]},
]

const WALK_ROUTE: Array[StringName] = [&"town", &"wilds", &"tusk_den", &"bone_hills", &"graveyard",
	&"gravedigger_yard", &"fog_marsh", &"cloister"]
const ORDER: Array[StringName] = [&"town", &"wilds", &"tusk_den", &"bone_hills", &"graveyard", &"gravedigger_yard", &"fog_marsh",
	&"catacombs_1", &"catacombs_2", &"catacombs_3", &"cloister", &"monastery", &"monastery_2", &"sanctum",
	&"duanqiao", &"mud_flats", &"hook_ditch", &"outer_city", &"old_sluice", &"canal_ward", &"royal_drains", &"inner_city", &"palace", &"bone_sanctum",
	&"xuantie", &"ash_slope", &"burn_rift", &"old_mine", &"slag_sea", &"foundry_yard", &"foundry_hall", &"furnace_heart", &"fire_sanctum",
	&"wangmen", &"cliff_road", &"old_field", &"whisper_hall", &"gate_front", &"gate_inside",
	&"roofs", &"reef_beach", &"pier_docks", &"fish_market", &"salt_works", &"lower_canals", &"tide_bell",
	&"ship_graveyard", &"causeway", &"seabed_city", &"manor_1", &"manor_2", &"manor_3", &"tide_altar",
	&"hearth", &"snow_line", &"kiln_slope", &"frozen_mill", &"frozen_lake", &"wolf_road", &"wind_gap", &"ice_falls", &"snow_hollow", &"shelter",
	&"night_tavern", &"act7_scorched", &"act7_shallows", &"act7_battlefield", &"act7_altar", &"act7_icelake", &"act7_plague", &"act7_bone_palace"]

const SIDES: Array[StringName] = [&"imp_burrow", &"robber_tunnel", &"old_tomb_1", &"old_tomb_2", &"watch_crypt", &"sunken_chapel",
	&"bat_pit_1", &"bat_pit_2", &"bell_tower_1", &"bell_tower_2", &"bell_tower_3",
	&"wreck_yard", &"ice_cellar", &"royal_library", &"tag_vault", &"obsidian_cave", &"watcher_tomb",
	&"lighthouse_1", &"lighthouse_2", &"lighthouse_3", &"ice_cave"]


static func late_acts_label() -> String:
	var names: Array[String] = []
	for a: Dictionary in ACTS:
		if a.get("anthology", false) and not a.get("wip", false):
			names.append(String(a.name))
	if names.is_empty():
		return ""
	if names.size() == 1:
		return "「%s」" % names[0]
	return "「%s～%s」" % [names[0].trim_suffix("幕"), names[-1].trim_prefix("第")]


static func is_anthology(id: StringName) -> bool:
	return bool(ACTS[act_of(id)].get("anthology", false))


static func act_is_anthology(act: int) -> bool:
	return act >= 0 and act < ACTS.size() and bool(ACTS[act].get("anthology", false))


static func is_stage(id: StringName) -> bool:
	return get_def(id).get("kind", "") == "stage"


static func is_town(id: StringName) -> bool:
	return get_def(id).get("kind", "") == "town"


static func act_of(id: StringName) -> int:
	if is_echo(id):
		return ECHO_ACT
	var main := side_home(id) if is_side(id) else id
	for i in ACTS.size():
		if main in ACTS[i].order:
			return i
	return 0


static func town_of(id: StringName) -> StringName:
	return ACTS[act_of(id)].town


static func load_town(c: Dictionary) -> StringName:
	var act := clampi(int(c.get("act", 1)) - 1, 0, ACTS.size() - 1)
	if ACTS[act].get("wip", false) and not c.get("temp", false):
		return &"town"
	return ACTS[act].town


static func act_town(act: int) -> StringName:
	return ACTS[clampi(act, 0, ACTS.size() - 1)].town


static func act_name(act: int) -> String:
	return ACTS[clampi(act, 0, ACTS.size() - 1)].name


static func has_waypoint(id: StringName) -> bool:
	return bool(get_def(id).get("waypoint", true))


static func in_list(id: StringName) -> bool:
	return not is_side(id) and not is_echo(id) and not is_stage(id)


static func is_echo(id: StringName) -> bool:
	return bool(get_def(id).get("echo", false))


static func is_side(id: StringName) -> bool:
	return id in SIDES


static func side_home(id: StringName) -> StringName:
	var cur := id
	for i in 8:
		var d := get_def(cur)
		if d.has("back"):
			return d.back
		cur = d.get("next", &"")
	return &""


static func get_def(id: StringName) -> Dictionary:
	return REGIONS.get(id, {})


static func level_range(id: StringName, tier := 0) -> Array:
	var lv: Array = get_def(id).get("level", [])
	if lv.is_empty():
		return []
	if is_echo(id):
		return [int(lv[0]), int(lv[1])]
	var t := Tiers.eff(tier, id)
	if t > 0:
		return [Tiers.level(t), Tiers.level(t)]
	return [int(lv[0]), int(lv[1])]


static func map_seed(id: StringName) -> int:
	return int(get_def(id).get("seed", hash(String(id)) % 1000000))
