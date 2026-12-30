class_name DemonAvatars
extends RefCounted


const TABLE := {
	&"ember": {
		"who": "火焰恶魔的化身", "role": "", "color": Color(0.5, 0.2, 0.14),
		"boss": &"fire_demon",
		"greeting": "……坐吧。火不挑人。",
		"talks": [
			["……这堆火，我烧了很久了。", "久到忘了自己原来是什么样子。"],
			["你闻到了吗？松脂、湿木头……还有一点焦糊。", "那是我身上的味道。洗不掉的。"],
			["他们说我生下来就在火里。", "不对。我是后来自己走进去的。", "……故事长着呢，下回再说。"],
			["想打，就站起来。", "我们换个热一点的地方。"],
		],
		"region": &"act7_scorched",
	},
	&"tide": {
		"who": "水魔王的化身", "role": "", "color": Color(0.1, 0.28, 0.32),
		"boss": &"water_lord", "region": &"act7_shallows", "face_left": true,
		"greeting": "……别靠太近。我身上的水，火烤不干。",
		"talks": [
			["碗里的水，是从我第一次淹死的那条河里舀的。", "一直没洒。"],
			["你听见了吗？不是雨。", "是我头发上的水，滴了很多年了。"],
			["他们说水往低处流。", "所以我一直往下沉，沉到了这里。", "……故事长着呢，下回再说。"],
			["想打，就站起来。", "去浅滩。水涨起来以前，记得找块木头。"],
		],
	},
	&"war": {
		"who": "古代狂战士的化身", "role": "", "color": Color(0.3, 0.22, 0.12),
		"boss": &"ancient_berserker", "region": &"act7_battlefield",
		"greeting": "……坐。斧子不碰你，我也不碰。",
		"talks": [
			["这把斧子，跟了我比我的名字还久。", "名字早丢在哪片地里了。"],
			["我死过一回。在一片很大的战场上。", "倒下的时候，身边全是自己人。", "……然后我又站起来了。"],
			["我的魂离不开那片地。", "那里有四扇门，是我们那时候留下的。", "……故事长着呢，下回再说。"],
			["想打，就站起来。", "我发起狂来认不得人。到时候，跑进门里去。"],
		],
	},
	&"warlock": {
		"who": "邪恶术士的化身", "role": "", "color": Color(0.22, 0.12, 0.3),
		"boss": &"evil_warlock", "region": &"act7_altar", "face_left": true,
		"greeting": "……火不错。可惜照不亮我想看的东西。",
		"talks": [
			["这根杖顶上的光，原来是一个人的魂。", "……现在只剩一点亮了。"],
			["我在一座很老的祭坛上念过一句不该念的话。", "从那以后，石头都听我的。"],
			["我身边那两个，打倒了也不会走。", "它们会变成石头，等我叫醒。", "……故事长着呢，下回再说。"],
			["想打，就站起来。", "记住：我的光照到你，别让它停太久。"],
		],
	},
	&"frost": {
		"who": "冰魔的化身", "role": "", "color": Color(0.16, 0.24, 0.3),
		"boss": &"ice_demon", "region": &"act7_icelake", "face_left": true,
		"greeting": "……坐吧。我烤不暖，可我喜欢看火。",
		"talks": [
			["我在湖上凿了一辈子冰洞，钓了一辈子鱼。", "有一年冬天，冰没冻实。"],
			["湖底下的鱼，都还冻在那儿。", "一条一条，睁着眼睛。我每天都去数一遍。"],
			["风从北边来的时候，我就醒了。", "醒了，湖就跟着我一起冷下去。", "……故事长着呢，下回再说。"],
			["想打，就站起来。", "风来之前，找根冰柱躲在后面。"],
		],
	},
	&"plague": {
		"who": "瘟疫法师的化身", "role": "", "color": Color(0.16, 0.26, 0.12),
		"boss": &"plague_mage", "region": &"act7_plague", "face_left": true,
		"greeting": "……别靠太近。我身上的东西，会过人。",
		"talks": [
			["我原来是个郎中，背着药箱走村串户。", "那年河里的水变了颜色，一村一村的人倒下。"],
			["我想救他们。药不够，我就去翻古书。", "书上说，病是从死人身上来的，也能让死人替活人扛着。"],
			["后来他们都站起来了。", "不咳，不疼，也不再睡觉。……我治好他们了，对吧？", "……故事长着呢，下回再说。"],
			["想打，就站起来。", "我放瘟疫的时候，先让自己染上。染了病的人，就不怕病了。"],
		],
	},
	&"king": {
		"who": "堕落国王的化身", "role": "", "color": Color(0.24, 0.16, 0.3),
		"boss": &"fallen_king", "region": &"act7_bone_palace",
		"greeting": "……不必跪了。这里早就没有臣子了。",
		"talks": [
			["我有过一座宫殿，白石砌的。", "现在也是白的，只是换了一种白。"],
			["我怕死。怕得要命。", "所以我求了一样东西：不管倒下多少回，都能再站起来。"],
			["我的臣子替我挡过刀，挡过毒，挡过瘟疫。", "后来他们都堆在大殿里，一堆一堆的。我每天都去看他们。", "……故事长着呢，下回再说。"],
			["想打，就站起来。", "宫殿里的地刺，是我给自己装的。我身上有光的时候，只有它们扎得进来。"],
		],
	},
}


static func has(id: StringName) -> bool:
	return TABLE.has(id)


static func info(id: StringName) -> Dictionary:
	return TABLE.get(id, {})


static func of_region(region: StringName) -> StringName:
	for id: StringName in TABLE:
		if TABLE[id].get("region", &"") == region:
			return id
	return &""


static func talk(id: StringName, n: int) -> Array:
	var talks: Array = info(id).get("talks", [])
	if talks.is_empty():
		return ["……"]
	return talks[n % talks.size()]
