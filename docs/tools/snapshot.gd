extends Node
# Run as an alternate scene in an isolated project. Never select a character.
func _ready() -> void:
	var data := {
		"classes":ClassDefs.LIST, "skills":{}, "regions":RegionDefs.REGIONS,
		"acts":RegionDefs.ACTS, "order":RegionDefs.ORDER, "sides":RegionDefs.SIDES,
		"quests":QuestDefs.QUESTS, "main":QuestDefs.ORDER, "side":QuestDefs.SIDES,
		"quest_items":QuestDefs.ITEMS, "monsters":MonsterDefs.DEFS,
		"chains":QuestDefs.CLASS_CHAINS, "actors":QuestDefs.TOWNSFOLK,
		"keepers":World.TOWN_KEEPERS, "stories":QuestDefs.STORIES,
		"chain_parts":QuestDefs.PART_CHAINS, "faces":DialogBox.FACES,
		"letters":QuestDefs.LETTERS, "diary":QuestDefs.PAGES, "bellows_to":QuestDefs.BELLOWS_TO,
		"variety":AbyssConfig.variety_table(), "shrine":Shrine.KINDS,
		"weapons":WeaponDefs.LIST, "gamble":GambleScreen.PARTS,
		"elite":MonsterAffixes.NAMES, "merc":MercDefs.KINDS, "doors":EchoGate.DOORS,
		"settings":SettingsScreen.PAGES, "recipes":AlchemyScreen.RECIPES,
		"stats":Items.STATS, "effects":Items.EFFECT_TEXT, "tiers":Tiers.LIST,
		"levels":[], "abyss":[], "powers":{}, "facilities":World.FACILITIES,
		"keys":Items.KEY_MATS, "slots":Items.SLOT_NAMES, "units":Items.UNIT_STATS,
		"weapon_examples":{}, "samples":{}, "set_deltas":{}, "skill_values":{}
	}
	for cls in ClassDefs.ids():
		var defs := ClassDefs.skills(cls)
		data.skills[cls] = {"pages":defs.PAGES, "ids":defs.PAGE_IDS, "list":defs.LIST, "scripts":{}}
		for key in defs.SCRIPTS:
			var script = defs.SCRIPTS[key]
			data.skills[cls].scripts[key] = script.resource_path if script is Resource else script
		for key in defs.LIST:
			var values := {}
			for k in defs.LIST[key].get("vals", {}):
				values[k] = [SkillDefs.value(key,k,1),SkillDefs.value(key,k,10),SkillDefs.value(key,k,20)]
			data.skill_values[key] = values
	for lv in range(1,71):
		data.levels.append([lv,Progression.player_base_life(lv),Progression.ref_hit(lv),Progression.monster_life(lv),Progression.white_avg(lv),Progression.spell_base(lv),Progression.monster_exp(lv,lv),Progression.exp_to_next(lv) if lv < 70 else 0,Progression.gold_unit(lv),MercDefs.hire_cost(lv),MercDefs.revive_cost(lv)])
	for i in range(101):
		data.abyss.append([i,AbyssConfig.level(i),AbyssConfig.life_mult(i),AbyssConfig.dmg_mult(i),Tiers.loot_step(4+i),Tiers.affix_count(4+i,"elite"),Tiers.affix_count(4+i,"champion")])
	for k in AbyssConfig.power_kinds():
		data.powers[k] = AbyssConfig.power_of(k)
	for b in Items.table("bases"):
		if b.has("dmg_min"):
			var examples := []
			for lv in [1,30,70]:
				examples.append([lv,Items.weapon_damage(b,lv),Items.spell_damage(b,lv)])
			data.weapon_examples[b.id] = examples
	var rng := RandomNumberGenerator.new()
	rng.seed = 18037
	for st in Items.table("sets"):
		var equipped := {}
		var ids := []
		data.set_deltas[st.id] = {}
		for piece in st.pieces:
			var it := Items.make(piece.base,4,70,rng,{"set_piece":piece.id})
			var slot := Items.slot_of(it)
			if slot == "ring":
				slot = "ring2" if equipped.has("ring1") else "ring1"
			ids.append([piece.id,slot,it.mods])
			equipped[slot] = it
			# Compare the same rolled pieces with and without their set identity.
			if equipped.size() >= 2:
				var plain := equipped.duplicate(true)
				for item in plain.values():
					item["set_piece"] = ""
				var before := StatBlock.compute(plain,70)
				var after := StatBlock.compute(equipped,70)
				var delta := {}
				for k in after.sum:
					var diff := float(after.sum[k]) - float(before.sum.get(k,0.0))
					if not is_zero_approx(diff):
						delta[k] = diff
				data.set_deltas[st.id][str(equipped.size())] = {"attrs":delta,"effects":after.effects}
		data.samples[st.id] = ids
	var f := FileAccess.open("res://snapshot.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	print("SNAPSHOT_OK")
	get_tree().quit()
