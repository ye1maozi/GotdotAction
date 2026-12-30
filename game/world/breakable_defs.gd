class_name BreakableDefs


const KINDS := {

	&"crate": {"name": "破木箱", "hits": 1, "outcomes": [
		[88, {"loot": "pot"}], [12, {"spawn": [&"imp", 1, 2], "toast": "箱子里藏着小鬼！"}]]},
	&"clay_pot": {"name": "陶罐", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"imp", 1, 1], "toast": "罐子里蹲着一只小鬼！"}]]},
	&"loot_pile": {"name": "小鬼的赃物堆", "hits": 2, "special": true, "outcomes": [
		[60, {"loot": "chest"}], [40, {"loot": "pot", "spawn": [&"imp", 3, 5], "toast": "埋伏！小鬼从赃物堆后面跳出来了"}]]},
	&"dead_traveler": {"name": "旅人的尸体", "hits": 1, "special": true, "outcomes": [[100, {"loot": "chest"}]]},

	&"urn_niche": {"name": "骨灰龛", "hits": 1, "outcomes": [
		[85, {"loot": "pot"}], [15, {"spawn": [&"skeleton", 1, 1], "rise": true}]]},
	&"grave_vase": {"name": "墓前花瓶", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"skeleton", 1, 1], "rise": true}]]},
	&"coffin": {"name": "棺材", "hits": 2, "special": true, "outcomes": [
		[50, {"loot": "chest"}], [50, {"loot": "pot", "spawn": [&"zombie", 1, 1], "toast": "棺材里的东西醒了！"}]]},
	&"fresh_grave": {"name": "新坟", "hits": 2, "special": true, "outcomes": [
		[50, {"loot": "chest"}], [50, {"spawn": [&"skeleton", 2, 2], "rise": true, "toast": "白骨从土里爬了出来！"}]]},

	&"ash_urn": {"name": "骨灰坛", "hits": 1, "outcomes": [
		[90, {"loot": "pot"}], [10, {"spawn": [&"bat", 2, 3]}]]},
	&"bone_heap": {"name": "骨堆", "hits": 1, "outcomes": [
		[75, {"loot": "pot"}], [25, {"spawn": [&"skeleton", 1, 2], "rise": true}]]},
	&"sarcophagus_sealed": {"name": "封着的石棺", "hits": 3, "special": true, "outcomes": [
		[55, {"loot": "relic"}], [45, {"loot": "chest", "spawn": [&"zombie", 1, 2], "toast": "封条断了——里面的东西爬了出来！"}]]},

	&"barrel": {"name": "木桶", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"zealot", 1, 2], "toast": "桶后面躲着狂信徒！"}]]},
	&"offering_box": {"name": "供奉箱", "hits": 1, "outcomes": [[100, {"gold": 3}]]},
	&"reliquary": {"name": "圣物匣", "hits": 3, "special": true, "outcomes": [
		[70, {"loot": "relic"}], [30, {"loot": "relic", "spawn": [&"zealot", 3, 4], "toast": "圣物的守卫赶来了！"}]]},
	&"nun_coffin": {"name": "修女的灵柩", "hits": 2, "special": true, "outcomes": [
		[50, {"loot": "chest"}], [50, {"loot": "pot", "spawn": [&"nun", 1, 1], "toast": "灵柩里的修女睁开了眼睛"}]]},


	&"fish_basket": {"name": "鱼篓", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"mud_imp", 1, 1], "toast": "鱼篓里钻出了东西！"}]]},
	&"silt_jar": {"name": "泥罐", "hits": 1, "outcomes": [
		[88, {"loot": "pot"}], [12, {"spawn": [&"mud_imp", 1, 2], "toast": "罐子里钻出了东西！"}]]},
	&"sunk_cargo": {"name": "沉船的货", "hits": 2, "special": true, "outcomes": [
		[65, {"loot": "chest"}], [35, {"loot": "pot", "spawn": [&"bloat_toad", 1, 2], "toast": "货堆底下的东西爬了出来"}]]},
	&"drowned_sailor": {"name": "淹死的水手", "hits": 1, "special": true, "outcomes": [[100, {"loot": "chest"}]]},

	&"amphora": {"name": "双耳陶罐", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"bone_crossbow", 1, 1], "rise": true}]]},
	&"market_crate": {"name": "集市的货箱", "hits": 1, "outcomes": [
		[90, {"loot": "pot"}], [10, {"spawn": [&"bone_crossbow", 1, 1], "rise": true}]]},
	&"looted_cart": {"name": "翻倒的货车", "hits": 2, "special": true, "outcomes": [
		[60, {"loot": "chest"}], [40, {"loot": "pot", "spawn": [&"bone_crossbow", 2, 3], "rise": true, "toast": "翻倒的货车下面，白骨站了起来"}]]},

	&"rusty_barrel": {"name": "锈桶", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"rot_flies", 1, 2]}]]},
	&"slime_pot": {"name": "长霉的陶罐", "hits": 1, "outcomes": [
		[88, {"loot": "pot"}], [12, {"spawn": [&"rot_flies", 2, 3]}]]},
	&"sewer_hoard": {"name": "冲到一起的杂物", "hits": 2, "special": true, "outcomes": [
		[60, {"loot": "chest"}], [40, {"loot": "pot", "spawn": [&"bloat_toad", 2, 2], "toast": "杂物堆里有东西在动"}]]},

	&"royal_vase": {"name": "王室花瓶", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"royal_guard", 1, 1], "rise": true}]]},
	&"ossuary_jar": {"name": "骨灰瓮", "hits": 1, "outcomes": [
		[80, {"loot": "pot"}], [20, {"spawn": [&"royal_guard", 1, 2], "rise": true}]]},
	&"royal_coffin": {"name": "王族的石棺", "hits": 3, "special": true, "outcomes": [
		[55, {"loot": "relic"}], [45, {"loot": "chest", "spawn": [&"royal_guard", 2, 2], "toast": "王族的卫士还在站岗"}]]},
	&"royal_reliquary": {"name": "王室圣物匣", "hits": 3, "special": true, "outcomes": [
		[75, {"loot": "relic"}], [25, {"loot": "relic", "spawn": [&"royal_guard", 2, 3], "toast": "它的守卫赶来了！"}]]},


	&"cinder_urn": {"name": "灰罐", "hits": 1, "outcomes": [
		[88, {"loot": "pot"}], [12, {"spawn": [&"lava_imp", 1, 2], "toast": "灰里钻出了东西！"}]]},
	&"ore_basket": {"name": "矿筐", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"lava_imp", 1, 1], "toast": "矿石底下钻出了东西！"}]]},
	&"burnt_wagon": {"name": "烧毁的矿车", "hits": 2, "special": true, "outcomes": [
		[60, {"loot": "chest"}], [40, {"loot": "pot", "spawn": [&"lava_imp", 3, 4], "toast": "车底下的东西爬了出来"}]]},
	&"dead_miner": {"name": "矿工的遗体", "hits": 1, "special": true, "outcomes": [[100, {"loot": "chest"}]]},

	&"miner_crate": {"name": "矿工的木箱", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"blast_miner", 1, 1], "toast": "箱子后面跳出一个矿工！"}]]},
	&"oil_keg": {"name": "灯油桶", "hits": 1, "outcomes": [
		[90, {"loot": "pot"}], [10, {"spawn": [&"blast_miner", 1, 1]}]]},
	&"ore_vein": {"name": "矿脉", "hits": 3, "special": true, "outcomes": [
		[70, {"loot": "chest"}], [30, {"loot": "pot", "spawn": [&"slag_golem", 2, 2], "toast": "矿脉后面是空的，有东西在里面"}]]},

	&"slag_bucket": {"name": "渣桶", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"lava_imp", 1, 2], "toast": "渣里钻出了东西！"}]]},
	&"mold_box": {"name": "铸模箱", "hits": 1, "outcomes": [
		[88, {"loot": "pot"}], [12, {"spawn": [&"flame_archer", 1, 1], "rise": true}]]},
	&"foundry_safe": {"name": "铸造厂的铁柜", "hits": 3, "special": true, "outcomes": [
		[60, {"loot": "relic"}], [40, {"loot": "chest", "spawn": [&"flame_archer", 2, 2], "toast": "守柜子的还没走"}]]},


	&"camp_urn": {"name": "营地的陶罐", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"abyss_hunter", 1, 1], "toast": "罐子后面扑出一只深渊猎手！"}]]},
	&"camp_crate": {"name": "军需箱", "hits": 1, "outcomes": [
		[88, {"loot": "pot"}], [12, {"spawn": [&"abyss_hunter", 1, 2], "toast": "箱子里藏着深渊猎手！"}]]},
	&"fallen_pack": {"name": "倒在路边的行囊", "hits": 2, "special": true, "outcomes": [[100, {"loot": "chest"}]]},
	&"dead_watcher": {"name": "守门人的遗体", "hits": 1, "special": true, "outcomes": [[100, {"loot": "chest"}]]},

	&"void_urn": {"name": "黑陶罐", "hits": 1, "outcomes": [
		[88, {"loot": "pot"}], [12, {"spawn": [&"shade", 1, 1], "toast": "黑罐子里飘出一道虚影"}]]},
	&"ash_jar": {"name": "骨灰罐", "hits": 1, "outcomes": [
		[92, {"loot": "pot"}], [8, {"spawn": [&"shade", 1, 1]}]]},
	&"watcher_coffin": {"name": "守门人的石棺", "hits": 3, "special": true, "outcomes": [
		[55, {"loot": "relic"}], [45, {"loot": "chest", "spawn": [&"hollow_watcher", 1, 1], "toast": "石棺里的守门人站了起来"}]]},
	&"watcher_relic": {"name": "守门人的圣物匣", "hits": 3, "special": true, "outcomes": [
		[75, {"loot": "relic"}], [25, {"loot": "relic", "spawn": [&"shade", 2, 3], "toast": "虚影围了过来！"}]]},

	&"scenery": {"name": "景物", "hits": 1, "outcomes": [[60, {}], [40, {"loot": "pot"}]]},

	&"chest": {"name": "宝箱", "hits": 2, "special": true, "outcomes": [[100, {"loot": "chest"}]]},

	&"great_chest": {"name": "大宝箱", "hits": 3, "special": true, "sprite": "chest", "outcomes": [[100, {"loot": "relic", "gold": 3}]]},
	&"tower_chest": {"name": "钟楼宝箱", "hits": 3, "special": true, "sprite": "chest", "outcomes": [[100, {"loot": "relic", "gold": 3, "rare": true}]]},
}


static func get_def(kind: StringName) -> Dictionary:
	return KINDS.get(kind, {})


static func roll(kind: StringName, rng: RandomNumberGenerator) -> Dictionary:
	var list: Array = get_def(kind).get("outcomes", [])
	var total := 0
	for o in list:
		total += int(o[0])
	var r := rng.randi_range(1, maxi(total, 1))
	for o in list:
		r -= int(o[0])
		if r <= 0:
			return o[1]
	return {}
