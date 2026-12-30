class_name QuestDefs


const ORDER: Array[StringName] = [&"tusk", &"gravedigger", &"notes", &"sigil", &"queen",
	&"boat_knock", &"old_keeper", &"open_sluices", &"royal_writ", &"bone_king",
	&"broken_cable", &"tag_wall", &"anvil_foreman", &"lot_day", &"furnace_lord",
	&"lost_watchers", &"three_steles", &"fourth_seal", &"walk_in",
	&"landing", &"the_roll", &"salt_hag", &"late_bell", &"taken_ones", &"older_city", &"ebb",
	&"uphill", &"embers", &"the_ledger", &"wolf_pass", &"hunter_cabin", &"the_window", &"the_dawn"]
const SIDES: Array[StringName] = [&"apprentice", &"ledger", &"oath", &"nun", &"bats", &"bell", &"diary", &"relic",
	&"last_cargo", &"ice_child", &"burnt_annals", &"last_guard", &"letters",
	&"stand_in", &"obsidian_song", &"stubborn_dog", &"bellows",
	&"last_sluice", &"watcher_roll", &"last_bell",
	&"cloth_strip", &"bottles", &"keeper_log", &"boat",
	&"ice_people", &"guide_bell", &"snare", &"signposts"]


const SAIL_NPC := &"rowan"
const SAIL_LINES := {
	&"duanqiao": [
		"沉没的王城？那首歌我唱了半辈子，可从没亲眼见过。",
		"河口有条老渡船，每个月去一趟断桥渡。走吧，我带你去。",
		"……我也想知道，歌词写得对不对。"],
	&"xuantie": [
		"第三重封印在上游的火山里。河走到头有吊笼，能一直上到半山腰。",
		"那里有个镇子叫悬铁镇，吊在峡谷上。听说镇上的人，从来不提炉子里烧的是什么。",
		"我跟你去。这一回我不写歌，只听。"],
	&"wangmen": [
		"最后一重封印在北边，大地裂开的地方。千年前诸国在那里修了一座哨堡，叫望门堡。",
		"赫尔曼说，它只等我们自己走进去。我想不明白这句话。",
		"我跟你去。那首歌，我想写完。"],
}

const QUESTS := {

	&"tusk": {
		"title": "荒野里的哭声", "kind": "main", "giver": &"lia", "turn_in": &"bella", "region": &"tusk_den",
		"goal": "击杀「獠牙」，找到贝拉的丈夫",
		"need": [["boss", &"tusk", 1], ["item", "ring", 1]],
		"offer": [
			"你……是你把小鬼赶走的？谢谢你。我叫莉娅，是北边修道院的见习修女，也是唯一逃出来的人。",
			"会长塞拉菲娜在封印前祈祷时听到了“低语”。从那以后，她就变了。",
			"井边哭的那位是贝拉。她丈夫丹被小鬼拖进了荒野尽头的巢穴……巢穴里有个大家伙在指挥它们。求你，去看看。"],
		"active": ["穿过血色荒野，就是獠牙的巢穴。小心，它一吼，整个巢穴的小鬼都会扑上来。"],
		"ready_giver": ["你找到丹了？……去井边吧，贝拉在等。"],
		"ready": [
			"这是……丹的戒指。",
			"他说去荒野砍柴，天黑前就回来。……至少，我知道他在哪了。",
			"村里人凑了一把武器给你，请收下。格雷戈说墓地那边也不太平。"],
	},
	&"gravedigger": {
		"title": "不安的亡者", "kind": "main", "giver": &"gregor", "turn_in": &"gregor", "region": &"gravedigger_yard",
		"goal": "击杀「掘墓人」，取回它身上的钥匙串",
		"need": [["boss", &"gravedigger", 1], ["item", "keys", 1]],
		"offer": [
			"你就是那个干掉獠牙的外乡人？好身手。",
			"墓地里有个亡灵祭司，能让死掉的东西爬起来。我们管它叫“掘墓人”。……它戴着奥德的钥匙串，奥德是村里的老守墓人，我的老朋友。",
			"不先干掉它，你永远杀不完。找到它，点它一下，盯着它打。完事了，把钥匙串带回来给我。"],
		"active": ["掘墓人在墓地最深处。骷髅打碎了还会被它拼起来，先杀它。"],
		"ready": [
			"奥德的钥匙……他守了一辈子墓地，最后却被那些东西变成了这样。谢谢你让他安息。",
			"钥匙串上挂着个小铁盒，是他替修道院保管的两块符文：烬和霆。",
			"按顺序把它们镶进一把有两个孔的武器，就能得到符文之语「余烬」。玛拉那里正好有一把，去看看吧。"],
	},
	&"notes": {
		"title": "炼金师的笔记", "kind": "main", "giver": &"eileen", "turn_in": &"eileen", "region": &"catacombs_3",
		"goal": "在密室里找到艾琳的笔记",
		"need": [["item", "notes", 1]],
		"offer": [
			"你就是大家说的那个外乡人？我是艾琳，村里的炼金师。",
			"我的笔记落在地下墓穴第三层了。那天我逃得太急……",
			"没有它，我只能帮你把装备拆成材料、合成符文。找回来，我能做的就多了。"],
		"active": ["笔记在地下墓穴第三层的一间密室里。那一层还有个……很大的东西，小心。"],
		"ready": [
			"我的笔记！上面的字都还在。",
			"现在我能帮你打孔、重铸、附魔，还能把宝石升级。",
			"先试试打孔吧：把一件没有孔的装备放进来。"],
	},
	&"sigil": {
		"title": "破碎的圣徽", "kind": "main", "giver": &"lia", "turn_in": &"", "region": [&"monastery", &"monastery_2"],
		"goal": "从圣徽护卫身上收集圣徽碎片",
		"need": [["item", "sigil", 3]],
		"offer": [
			"笔记找回来了？太好了……接下来，就是修道院了。",
			"修道院的大门被会长用圣徽封住了。圣徽碎成了三块，被她最信任的三位修女长带在身上。",
			"她们曾经是我的老师。……如果她们已经不是她们了，请让她们解脱。"],
		"active": ["三块碎片都在修女长身上，她们身边总有狂信徒跟着。小地图上紫色的点就是她们。"],
		"done_toast": "圣徽拼好了 · 修道院深处的大门打开了",
	},
	&"queen": {
		"title": "血之女王", "kind": "main", "giver": &"", "turn_in": &"", "region": &"sanctum",
		"goal": "击败血之女王",
		"need": [["boss", &"blood_queen", 1]],
	},


	&"boat_knock": {
		"title": "夜里的敲船声", "kind": "main", "act": 1, "giver": &"osha", "turn_in": &"osha", "region": &"hook_ditch",
		"goal": "击杀「溺钩」，带回渡口的铜铃",
		"need": [["boss", &"drown_hook", 1], ["item", "ferry_bell", 1]],
		"offer": [
			"你就是跟洛温一起来的外乡人？断桥渡不养闲人。",
			"这几夜总有东西敲船底。敲完，人和船就一起没了。连渡口的铜铃都被它拖走了，那是我们夜里唯一的警报。",
			"河滩尽头有条泥沟，它就在那里，我们叫它溺钩。水边看见冒泡就躲开。把它杀了，把铃带回来。"],
		"active": ["溺钩的老窝在河滩尽头的泥沟里。水面冒泡的时候，别站在水边。"],
		"ready": [
			"这口铃……是它。四十年前从王城捞上来的，就这么一口。",
			"你要进王城？王宫泡在水下，只有放掉水才进得去。",
			"东南码头修船的老贝恩，当年是管水闸的。去找他吧。这把武器你拿着，是捞上来的东西里最好的一把。"],
		"reward": {"weapon": 1, "gold": 40, "exp": 50},
	},
	&"old_keeper": {
		"title": "老闸工", "kind": "main", "act": 1, "giver": &"bain", "turn_in": &"bain", "region": &"old_sluice",
		"goal": "击杀「铁颚」，拿到闸钥匙",
		"need": [["boss", &"iron_jaw", 1], ["item", "sluice_key", 1]],
		"offer": [
			"……奥莎让你来的？水闸的事，我不想说。",
			"（他沉默了很久）要放水，得有闸钥匙。钥匙在外城尽头的旧闸房里，有个闸门守卫看着。我们叫它铁颚。",
			"它四十年没离开过那扇门。别的……别问。"],
		"active": ["铁颚砸完地要喘一阵，那时候打它。它放水的时候别站在红线上。"],
		"ready": [
			"……这把钥匙。四十年了，还是这么沉。",
			"你比我想的走得远。这点东西，是我这把老骨头能教你的全部了。",
			"（贝恩教了你一招，你觉得自己能多学一样本事了）"],
		"reward": {"skill": 1},
	},
	&"open_sluices": {
		"title": "放水", "kind": "main", "act": 1, "giver": &"bain", "turn_in": &"osha", "region": [&"old_sluice", &"canal_ward", &"royal_drains"],
		"goal": "打开这里的水闸（有精英守着）",
		"steps": [[&"old_sluice", "sluice_1"], [&"canal_ward", "sluice_2"], [&"royal_drains", "sluice_3"]],
		"need": [["item", "sluice", 3]],
		"offer": [
			"三道闸都开了，水才退得下去。第一道就在旧闸房，第二道在运河区，第三道在王城水道。",
			"钥匙插进去，转到底。转闸的时候，整座城都听得见。守闸的东西也听得见。",
			"……我劝你别去。可你不会听的。"],
		"active": ["三道闸都开了，王城水道的尽头才通内城。"],
		"ready_giver": ["……水退了。我听见了。", "去告诉奥莎吧。她等这一天，等了四十年。"],
		"ready": [
			"水退了！四十年了，我第一次又看见了王城的屋顶。",
			"内城露出来了。陛下是和城一起沉下去的，我想知道他最后待在什么地方。",
			"这是断桥渡传了几代的水符，你拿着，它能替你挡一挡。"],
		"reward": {"res": 10},
		"done_toast": "水退了 · 内城露出来了",
	},
	&"royal_writ": {
		"title": "盖着王印的手令", "kind": "main", "act": 1, "giver": &"osha", "turn_in": &"bain", "region": &"inner_city",
		"goal": "在内城的王室档案室里，找到打开骨门的线索",
		"need": [["item", "royal_writ", 1]],
		"offer": [
			"王宫深处有一道骨门，歌里都唱过：只有国王的东西才打得开。",
			"内城有王室的档案室，放水以后才露出来。那里也许记着怎么开门。",
			"去看看。我想知道那天夜里，王宫里的人都在做什么。"],
		"active": ["档案室在内城的尽头。放了四十年的东西，别指望它还干净。"],
		"ready_giver": ["这是什么……盖着国王的印？“三闸齐开”？", "……不可能。这是假的。当年是贝恩守的闸，你去问他。去啊！"],
		"ready": [
			"……你找到了。我知道总有一天会有人找到。",
			"那天夜里是我转的闸。手令上盖着王印，我以为是上游决堤要泄洪。天亮以后，全城都没了。",
			"四十年，我没敢告诉任何人。这枚王印是跟手令一起送来的。拿着它，骨门才会开。"],
		"reward": {"item": "royal_seal"},
		"done_toast": "贝恩说出了真相",
	},
	&"bone_king": {
		"title": "骸骨君王", "kind": "main", "act": 1, "giver": &"osha", "turn_in": &"", "region": [&"palace", &"bone_sanctum"],
		"goal": "穿过骨门，击败骸骨君王",
		"need": [["boss", &"bone_king", 1]],
		"offer": [
			"……我听见了。整个渡口都听见了。",
			"我恨了四十年的天灾，原来是一道手令。他们都说，他是和城一起沉下去的。",
			"去王宫。把他从那张椅子上拉下来。"],
		"active": ["骨门在王宫的最深处。王印你带着。"],
		"reward": {"skill": 1},
	},


	&"broken_cable": {
		"title": "断了的吊索", "kind": "main", "act": 2, "giver": &"helda", "turn_in": &"helda", "region": &"burn_rift",
		"goal": "击杀「灼喉」，带回吊索的铁钩",
		"need": [["boss", &"burn_throat", 1], ["item", "cable_hook", 1]],
		"offer": [
			"外乡人。悬铁镇不赶人，也不留闲人。",
			"通矿区的吊索断了，是被地底下的东西咬断的。它连铁钩一起吞了。我们叫它灼喉。",
			"灰雪坡走到头就是裂谷。地面鼓起来的时候，别站着。把它杀了，把铁钩带回来。"],
		"active": ["灼喉在灰雪坡尽头的裂谷里。地面鼓起来，它就在你脚下。"],
		"ready": [
			"这只铁钩……吊了我们三代人下矿。",
			"吊索能接上了。矿上的人说，你是这些年第一个从裂谷走回来的外乡人。",
			"这把武器是铸工们打的，你拿着。"],
		"reward": {"weapon": 1, "gold": 80, "exp": 125},
	},
	&"tag_wall": {
		"title": "一面墙的名牌", "kind": "main", "act": 2, "giver": &"helda", "turn_in": &"helda", "region": &"old_mine",
		"goal": "在矿道深处，找到失踪的矿工",
		"need": [["item", "copper_tag", 1]],
		"offer": [
			"吊索接上以后，有人想起旧矿道里还有一队人没上来。",
			"那条矿道废了很多年了。下面的炉渣会自己站起来走路，越往里越烫，带够能挡火的东西。",
			"去看看。不管找到什么，都带回来给我。"],
		"active": ["旧矿道的最深处。里面的火比外面烈，看看你的火抗。"],
		"ready": [
			"……你到底还是走到那面墙跟前了。",
			"是矿难。都是矿难。你手上这块，你留着吧。",
			"别问了。这是镇上的一点心意，火里用得上。"],
		"reward": {"res": 10},
	},
	&"anvil_foreman": {
		"title": "铸造厂的监工", "kind": "main", "act": 2, "giver": &"brun", "turn_in": &"helda", "region": &"foundry_yard",
		"goal": "击杀「铁砧」，拿到炉门的钥匙",
		"need": [["boss", &"anvil_boss", 1], ["item", "furnace_key", 1]],
		"offer": [
			"你是从裂谷走回来的那个外乡人。有件事，镇上的人不好开口。",
			"铸造厂有个监工，我们叫他铁砧。他守着炉门，不让任何人靠近。只有每个月那一天除外。",
			"炉门的钥匙在他腰上。这事是我托你的，别跟赫尔达说是我说的。"],
		"active": ["过了熔渣海就是铸造厂外场。看地上，亮的那一条别站。"],
		"ready_giver": ["你拿到了？别给我看。拿去给赫尔达。", "（他低头清点矿灯，手有点抖）"],
		"ready": [
			"……炉门的钥匙。",
			"铁砧死了，这把钥匙就没人管了。我守了一辈子的规矩，今天第一次不知道该怎么办。",
			"这点本事你学去吧。今天……你先别走。"],
		"reward": {"skill": 1},
	},
	&"lot_day": {

		"title": "抽签日", "kind": "main", "act": 2, "giver": &"helda", "turn_in": &"tuck", "region": &"foundry_hall",
		"goal": "打开这里的三道风门（有精英守着）",
		"need": [["item", "damper", 3]],
		"offer": [
			"你一直想问那面墙。",
			"今天是抽签日。站到平台上来，别说话。",
			"看完了，你就都知道了。"],
		"active": ["三道风门是上炉的人自己开的。你要是走在他前面……我什么也没看见。"],
		"ready_giver": ["风声变了。我听得出来。", "……去看看那孩子吧。"],
		"ready": [
			"风门开了？你……你去开的？",
			"我都准备好了。工服我妈缝好了，锤子也擦了。我才不怕。",
			"……这个你拿着吧。我敲了这么多年矿石，就敲出这一颗好的。"],
		"reward": {"life": 20},
	},
	&"furnace_lord": {
		"title": "熔炉之主", "kind": "main", "act": 2, "giver": &"helda", "turn_in": &"", "region": [&"furnace_heart", &"fire_sanctum"],
		"goal": "打开炉门，击败熔炉之主",
		"need": [["boss", &"furnace_lord", 1]],
		"offer": [
			"那孩子把东西都给你了？……你决定了。",
			"我娘是第一个走进去的。我爹站在炉门口，再也没有走开。六十年了，他和炉子长在了一起。",
			"炉子一灭，镇子就要冷下去。这些我都知道。去吧。我这辈子抽了七百多根签，够了。"],
		"active": ["炉门的钥匙在你手上。"],
		"reward": {"skill": 1},
	},


	&"lost_watchers": {
		"title": "不见了的守门人", "kind": "main", "act": 3, "giver": &"sern", "turn_in": &"sern", "region": &"old_field",
		"goal": "击杀「千面」，带回守门人的徽章",
		"need": [["boss", &"thousand_face", 1], ["item", "watcher_badge", 1]],
		"offer": [
			"你就是从南边一路打过来的人。我叫瑟恩，望门堡最后一个守门人。",
			"前几个月这里还有十一个人。夜里一个一个不见了，早上铺盖还是热的。",
			"古战场上有东西戴着他们的脸。过了断崖栈道就是。杀了它，把他们的徽章带回来。"],
		"active": ["它会分成好几个。发虚的是假的，别打错。"],
		"ready": [
			"……十一枚。一枚都没少。",
			"南边的人来了不少，都说是跟着你的脚印来的。望门堡好久没这么挤了。",
			"这把武器是他们留下的，你拿着。"],
		"reward": {"weapon": 1, "gold": 150, "exp": 300},
	},
	&"three_steles": {
		"title": "三块碑文", "kind": "main", "act": 3, "giver": &"sern", "turn_in": &"lia", "region": &"whisper_hall",
		"goal": "读完回廊里的三块碑文",
		"need": [["item", "stele", 3]],
		"offer": [
			"门后面的回廊里有三块碑，是千年前立的。",
			"莉娅修女说，她带来的旧书里缺的那几页，就刻在那里。",
			"去读完它们。读完了，别先告诉我。告诉她。"],
		"active": ["低语回廊在古战场后面。碑上的字会动，盯着看。"],
		"ready_giver": ["你读完了？别告诉我。去找她。"],
		"ready": [
			"三块都在这里了？让我对一对……",
			"……不。这不对。这不可能是这个意思。",
			"（她把书合上，手在发抖）让我想一想。你先收下这个。"],
		"reward": {"res": 10},
	},
	&"fourth_seal": {

		"title": "第四重封印", "kind": "main", "act": 3, "giver": &"lia", "turn_in": &"sern", "region": &"wangmen",
		"goal": "去找瑟恩",
		"need": [["flag", "truth", 1]],
		"offer": [
			"我对了三遍。碑上说的，和塞拉菲娜最后那句话是一回事。",
			"把大家都叫来吧。这件事，不该只告诉你一个人。",
			"……对不起。"],
		"ready": [
			"你不进去，低语也会一直往外漫。早晚有人替你走进去。塔克，或者奥莎。",
			"你进去，也许正是它要的。我守了一辈子门，不知道哪个是对的。",
			"这是守门人最后一招。学了它，你就不算外人了。"],
		"reward": {"skill": 1},
	},
	&"walk_in": {
		"title": "走进去", "kind": "main", "act": 3, "giver": &"sern", "turn_in": &"", "region": [&"gate_front", &"gate_inside"],
		"goal": "走进门里，击败暗黑之神",
		"need": [["boss", &"dark_god", 1]],
		"offer": [
			"回廊尽头的路我开了。",
			"千年了，门里面没有人回来过。",
			"……我在这儿等。守门人就是干这个的。"],
		"active": ["门就在回廊后面。"],
		"reward": {"skill": 1},
	},


	&"landing": {
		"title": "上岸", "kind": "main", "act": 4, "giver": &"", "turn_in": &"hakon", "region": &"reef_beach",
		"where": "传送点里选第五幕",
		"goal": "从礁石滩上岸，走到通往屋脊巷的石阶",
		"need": [["flag", "landed", 1]],
		"ready": [
			"……外乡人？老鲁把你放在礁石滩的？",
			"我叫哈康，港务长。港早就没了，这个名字还留着。",
			"潮城三十年没来过人。你来得不是时候。……也许正是时候。"],
		"reward": {"gold": 500},
	},
	&"the_roll": {
		"title": "名册", "kind": "main", "act": 4, "giver": &"hakon", "turn_in": &"hakon", "region": [&"pier_docks", &"fish_market"],
		"goal": "拿到献祭名单和城主的名册",
		"steps": [[&"pier_docks", "lot_list"], [&"fish_market", "tide_roll"]],
		"need": [["item", "lot_list", 1], ["item", "tide_roll", 1]],
		"offer": [
			"下城淹了以后，城主的名册就不见了。三十年的名字，都在那本册子里。",
			"码头的公告板上还贴着历年的名单。名册在渔市尽头，城主的账房里。",
			"都给我拿回来。……我想再看一眼最后一页。"],
		"active": ["潮来的时候别站在低处。码头的浮桥倒是涨潮才走得了。"],
		"ready": [
			"……是这本。每个名字，我都抄过两遍。",
			"最后一页。最后一行写着“米拉”，后面是空的。",
			"她没有走到长堤。那一夜，钟晚了。"],
		"reward": {"gold": 800},
		"done_toast": "名册的最后一行，后面是空的",
	},
	&"salt_hag": {
		"title": "盐婆", "kind": "main", "act": 4, "giver": &"sag", "turn_in": &"hakon", "region": &"salt_works",
		"goal": "在盐场打败盐婆",
		"need": [["boss", &"salt_hag", 1]],
		"offer": [
			"盐场我管了四十年。后来不开工了，那口大锅还一直是热的。",
			"每年献的人，她都腌好了，一排排站在池子里。她说是“留给海”。",
			"……我知道，一直没说。浪来了就站到盐垛上，浪淹不到盐。"],
		"active": ["潮头来之前，找最近的盐垛站上去。"],
		"ready_giver": ["……完了？去跟哈康说吧。池子里那些人，我一个都不敢认。"],
		"ready": [
			"盐婆死了？……三十年，她一个名字都没漏过。",
			"池子里站着的人，名册上都有。一行一行，都在那儿。",
			"下城还有一个人。钟楼上那个。"],
		"reward": {"gold": 1000},
	},
	&"late_bell": {
		"title": "钟晚了", "kind": "main", "act": 4, "giver": &"hakon", "turn_in": &"hakon", "region": [&"lower_canals", &"tide_bell"],
		"goal": "穿过下城水巷，在潮钟楼打败报潮人，带回钟锤",
		"steps": [[&"tide_bell", "bell_clapper"]],
		"need": [["boss", &"tide_caller", 1], ["item", "bell_clapper", 1]],
		"offer": [
			"那一夜，钟晚了一刻。潮先到了，长堤上的人一个都没回来。",
			"报潮人叫埃里克。他还在钟楼上，三十年没下来过。",
			"下城的街都成了河，过河要坐船。把他的钟锤带回来。"],
		"active": ["下城水巷有渡船。船上站稳了就行，别想在船上跳。"],
		"ready": [
			"……是这把。他敲了一辈子钟，从来没晚过。",
			"那一年献的是他儿子。他想让城主也尝一尝等潮的滋味。",
			"他只想晚一下。潮不等人。"],
		"reward": {"gold": 1200},
		"done_toast": "钟是他晚敲的",
	},

	&"taken_ones": {
		"title": "被带走的人", "kind": "main", "act": 4, "giver": &"nada", "turn_in": &"hakon", "region": [&"ship_graveyard", &"causeway"],
		"goal": "穿过沉船墓地，走到献祭长堤的尽头；路上木桩上的人，潮来之前解开",
		"need": [["flag", "causeway_end", 1]],
		"offer": [
			"昨夜潮上了屋顶。东头那几家，人都没了。",
			"潮带走的人不会马上死。海要他们绑在长堤上，等。……我等过一回。",
			"潮来之前，把他们解下来。能救几个是几个。"],
		"active": ["沉船墓地的泥滩很长，潮来了就钻进船舱。……长堤上的人撑不了几轮。"],
		"ready_giver": ["回来的人说，是你解的绳子。", "……去跟哈康说吧。"],
		"ready": [
			"最后一根木桩是空的？……绳子还系着结？",
			"那是米拉的桩。名册上最后一行。",
			"三十年了，我一直以为海把她收走了。"],
		"reward": {"gold": 1400},
		"done_toast": "最后一根木桩是空的",
	},
	&"older_city": {
		"title": "更老的城", "kind": "main", "act": 4, "giver": &"hakon", "turn_in": &"mira", "region": [&"seabed_city", &"manor_1", &"manor_2", &"manor_3"],
		"goal": "去海床老城看那块老名碑，再进城主府，找到书房里的暗格",
		"steps": [[&"seabed_city", "old_stele"], [&"manor_3", "shuttle"]],
		"need": [["flag", "old_stele", 1], ["item", "shuttle", 1]],
		"offer": [
			"今早潮退得出奇地远。海床露出来了，底下还有一座城。",
			"老人说过，城主府里有个暗格。那一夜他把女儿藏在那里。",
			"去看看。……要是她还在，我得知道。"],
		"active": ["城主府三层，一层一层往上走。上了楼，下面就淹了。"],
		"ready_giver": ["暗格是空的？……", "那根梭子，你拿给补网的那个人看看。"],
		"ready": [
			"……这根梭子是我的。我在暗格里补了一夜的网，等钟响。",
			"钟没响，潮先来了。我听见名册上念到我的名字，就自己推开门，走到了长堤上。",
			"……我叫米拉。三十年了，头一回说出来。"],
		"reward": {"gold": 1600},
		"done_toast": "补网的女人叫米拉",
	},

	&"ebb": {
		"title": "退潮", "kind": "main", "act": 4, "giver": &"mira", "turn_in": &"", "region": &"tide_altar",
		"goal": "跟米拉去长堤尽头的潮汐祭台，打败潮主",
		"need": [["boss", &"tide_lord", 1]],
		"offer": [
			"他还在长堤尽头，替这座城还债。",
			"三十年了，他每天念一遍名册。念到最后一行，就停住。",
			"……我去见他。你跟我来。"],
		"active": ["祭台在长堤尽头外面。他念到谁，谁站的那块就要淹。"],
		"reward": {"skill": 1},
		"done_toast": "潮退了",
	},


	&"uphill": {
		"title": "上山", "kind": "main", "act": 5, "giver": &"", "turn_in": &"yefim", "region": &"snow_line",
		"where": "传送点里选第六幕",
		"goal": "顶着风雪走过雪线，到炉边驿",
		"need": [["flag", "uphill", 1]],
		"ready": [
			"……雪线上走上来的？这年头还有人往山上走。",
			"我叫叶菲姆，管这间驿站。火塘边坐吧。墙上那位是瓦西里，英雄。",
			"二十年前他背着一个孩子从山上下来。……今年冬天，他又上山了。"],
		"reward": {"gold": 500},
	},
	&"embers": {
		"title": "火种", "kind": "main", "act": 5, "giver": &"yefim", "turn_in": &"savely", "region": [&"kiln_slope", &"frozen_mill"],
		"goal": "夺回老萨韦利的窑火（取火人头目的灯笼里）",
		"steps": [[&"kiln_slope", "kiln_empty"], [&"frozen_mill", "kiln_fire"]],
		"need": [["item", "kiln_fire", 1]],
		"offer": [
			"取火人每夜都来。驿站的火塘，是我们拿命守着的。",
			"山脚的炭窑全灭了，老萨韦利的窑火也让它们抢走了。",
			"去把火种夺回来。窑火在谁手里，你找灯笼最亮的那个。"],
		"active": ["取火人提着灯笼往山上跑。别让它们把你点的火也拿走。"],
		"ready_giver": ["窑火拿回来了？给老萨韦利送去，他在西边的窑口。"],
		"ready": [
			"……是我的窑火。三十年没灭过一回，就那几夜灭了。",
			"我回窑上去。驿站的炭，以后我来烧。",
			"……那年冬天，商队的柴也是我卖的。这事以后再说吧。"],
		"reward": {"gold": 800},
		"done_toast": "老萨韦利回窑上去了",
	},
	&"the_ledger": {
		"title": "商队的账", "kind": "main", "act": 5, "giver": &"fyodor", "turn_in": &"yefim", "region": &"frozen_lake",
		"goal": "在冻湖打败卡缅，拿回商队的账本",
		"steps": [[&"frozen_lake", "caravan_ledger"]],
		"need": [["boss", &"kamen", 1], ["item", "caravan_ledger", 1]],
		"offer": [
			"那年冬天的商队，货是从我这儿过的。账本在卡缅手里，他是头领。",
			"他冻在湖心的货车上，二十年了，还抱着钱箱。",
			"把账本拿回来。……我想知道那一夜，到底少了谁。"],
		"active": ["湖面上滑，脚底下别停。冰缝冒寒气的地方，绕着走。"],
		"ready_giver": ["账本拿到了？给叶菲姆看吧。这种事，该他先知道。"],
		"ready": [
			"……最后一页。“向导带走一个孩子。”",
			"不对。他是去拿柴的。瓦西里是去拿柴的。",
			"……把账本收起来。别让格里沙看见。"],
		"reward": {"gold": 1000},
		"done_toast": "叶菲姆把账本锁进了柜子",
	},
	&"wolf_pass": {
		"title": "狼道", "kind": "main", "act": 5, "giver": &"matvey", "turn_in": &"matvey", "region": &"wolf_road",
		"goal": "在狼道打败狼王白喉",
		"need": [["boss", &"whitethroat", 1]],
		"offer": [
			"上山只有狼道一条路。今年冬天，狼多得不对劲。",
			"领头的那只，喉咙底下一片白。二十年前它就跟着商队了。",
			"它怕火。在暗处你打不着它——先把火点起来。"],
		"active": ["光圈别缩小了。光圈一小，狼就扑进来。"],
		"ready": [
			"白喉死了？……那条路，二十年没人走通过。",
			"我在风口上有间小屋。那年冬天，屋里堆满了柴。",
			"……他要是去拿柴，就该去我那儿。你去看看吧。"],
		"reward": {"gold": 1000},
		"done_toast": "狼道通了",
	},
	&"hunter_cabin": {
		"title": "猎人小屋", "kind": "main", "act": 5, "giver": &"matvey", "turn_in": &"yefim", "region": &"wind_gap",
		"goal": "在风口找到马特维的猎人小屋，带一根柴回去给叶菲姆",
		"steps": [[&"wind_gap", "cabin_firewood"]],
		"need": [["item", "cabin_firewood", 1]],
		"offer": [
			"小屋在风口最里头，门朝着下山的路。",
			"那年冬天封山前，我把柴码满了才走的。",
			"……你去看看，柴还在不在。"],
		"active": ["风口的风一阵接一阵。冰柱后头躲着走，一根跳一根。", "门要是冻住了，在门边生堆火。"],
		"ready_giver": ["柴还在？……我就知道。拿给叶菲姆看吧。"],
		"ready": [
			"……这是马特维小屋的柴。他的柴都劈成这么长。",
			"满的？一根都没少？",
			"（他把柴放在画像底下，很久没有说话）"],
		"reward": {"gold": 1200},
		"done_toast": "叶菲姆把那根柴放在了画像底下",
	},
	&"the_window": {
		"title": "窗口", "kind": "main", "act": 5, "giver": &"yefim", "turn_in": &"grisha", "region": [&"ice_falls", &"snow_hollow"],
		"goal": "过冰瀑栈道、半山雪坳，到避风屋的窗口看一眼",
		"need": [["flag", "shelter_window", 1]],
		"offer": [
			"柴一根没少……那他那一夜去了哪儿？",
			"避风屋在半山，过了冰瀑就是。二十年没人走到过。",
			"……去看一眼。看完了回来，跟守火塘的说说。他……该知道。"],
		"active": ["越往上越冷，火堆越少。最后那段，一堆火都没有。"],
		"ready_giver": ["你看见了？……别跟我说。去跟守火塘的说。"],
		"ready": [
			"……那个女人，两只手空着，朝着门。",
			"那一夜，她把孩子塞进向导怀里，说“你走得快，带上他”。",
			"我在他背上醒过来，经过一间黑着的小屋，他没停。他一路在哭。",
			"我叫格里沙。……那是我娘。"],
		"reward": {"gold": 1400},
		"done_toast": "守火塘的男人叫格里沙",
	},
	&"the_dawn": {
		"title": "天亮", "kind": "main", "act": 5, "giver": &"grisha", "turn_in": &"", "region": &"shelter",
		"where": "半山雪坳的尽头",
		"goal": "跟格里沙上山，在避风屋打败向导",
		"need": [["boss", &"vasily", 1]],
		"offer": [
			"他欠那间屋子一捆柴。二十年了。",
			"（他把画像底下那捆柴背到了背上）",
			"他欠的柴，我替他送一次。走吧。"],
		"active": ["避风屋的门从里面顶着。他在里面。"],
		"reward": {"gold": 2000},
		"done_toast": "天亮了",
	},


	&"apprentice": {
		"title": "走失的学徒", "kind": "side", "giver": &"mara", "turn_in": &"mara", "requires": 0,
		"region": &"imp_burrow", "where": "血色荒野里的地洞",
		"goal": "找到被关起来的提姆，砸开笼子",
		"need": [["flag", "apprentice", 1]],
		"offer": [
			"……你要去荒野？那帮我个忙。",
			"我的学徒提姆前几天去采药，再也没回来。有人看见小鬼把一个孩子拖进了荒野里的地洞。",
			"把他带回来。我给你的东西，以后都算便宜点。"],
		"active": ["地洞就在血色荒野里，洞口很好认。提姆那孩子胆小，别吓着他。"],
		"ready": [
			"提姆跑回来的时候浑身是泥，一进门就哭。……谢谢你。",
			"说话算话：以后我这里的东西，都给你便宜一成。",
			"别告诉别人。"],
		"reward": {"discount": 10},
	},
	&"ledger": {
		"title": "盗墓贼的账本", "kind": "side", "giver": &"hob", "turn_in": &"hob", "requires": 1,
		"region": &"robber_tunnel", "where": "枯骨丘陵里的地道",
		"goal": "找到盗墓贼的尸体，拿回他的账本",
		"need": [["item", "ledger", 1]],
		"offer": [
			"喂，你要往丘陵那边去？",
			"前阵子有个外乡人老往丘陵里跑，说是挖到了一条老地道，里面全是好东西。后来就再没见他回来过。",
			"他欠我三个月的饭钱。要是他死在里面了，把他那本账本拿回来——我想知道他到底挖到了什么。"],
		"active": ["地道在枯骨丘陵里。那家伙走路一瘸一拐的，应该走不了太深。"],
		"ready": [
			"……古老陵墓，最深处，一口他撬不开的石棺。这家伙到死都惦记着它。",
			"墓地边上那座古老陵墓，你要是去，就替他把那口石棺撬开吧。",
			"饭钱就算了。这点钱你拿着。"],
		"reward": {"gold": 20, "exp": 8},
	},
	&"oath": {
		"title": "老兵的誓言", "kind": "side", "giver": &"gregor", "turn_in": &"gregor", "requires": 1,
		"region": &"old_tomb_1", "where": "墓地里的古老陵墓",
		"goal": "找到沃伦队长的遗骨，带回他的佩剑",
		"need": [["item", "oath_sword", 1]],
		"offer": [
			"墓地边上那座古老陵墓，葬着我年轻时的队长，沃伦。",
			"那年在北边的山口，他替我挡了一刀。我答应过他，要把他的剑带回他老家。……我一直没敢进去。",
			"要是你路过，帮我找找他。他的剑上刻着一只鹰。"],
		"active": ["陵墓第一层，最里面那几间墓室。他的遗骨旁边应该还立着那把剑。"],
		"ready": [
			"……是这把。鹰还在。",
			"他要是知道是个外乡人替他拿回来的，准会笑。",
			"你拿着吧。比挂在我这老头子墙上强。"],
		"reward": {"unique": "u_oathblade"},
	},
	&"nun": {
		"title": "第一个逃走的修女", "kind": "side", "giver": &"lia", "turn_in": &"lia", "requires": 2,
		"region": &"sunken_chapel", "where": "灰雾沼泽里的礼拜堂",
		"goal": "找到安娜修女",
		"need": [["flag", "nun", 1]],
		"offer": [
			"出事的那天晚上，安娜修女比我先逃出来。她往沼泽那边去了。",
			"沼泽里有一座半沉在水里的老礼拜堂，她以前常去那里祈祷。",
			"如果她……如果她还在那里，请替我看看她。"],
		"active": ["礼拜堂在灰雾沼泽里。安娜修女随身带着会长的日记，她说那是唯一的证据。"],
		"ready": [
			"……安娜修女。她到最后都抱着这本日记。",
			"会长的日记被撕成了好几页。剩下的，也许还散在修道院附近。",
			"这是修女会的祝福，愿它护着你。"],
		"reward": {"life": 20},
	},
	&"bats": {
		"title": "清剿蝙蝠窝", "kind": "side", "giver": &"bran", "turn_in": &"bran", "requires": 2,
		"region": &"bat_pit_2", "where": "地下墓穴第 2 层的深坑",
		"goal": "清光深坑最底层的怪",
		"need": [["flag", "bats", 1]],
		"offer": [
			"每天晚上都有一大群蝙蝠从墓穴那边飞过来，昨天又咬伤了两头羊。",
			"格雷戈说它们的窝在墓穴第二层的一个深坑里。",
			"一只不留，全清掉。这事办成了，我把私藏的东西给你。"],
		"active": ["深坑有两层，窝在最底下那层。一只都别放跑。"],
		"ready": [
			"昨晚一只都没来！羊圈终于安静了。",
			"这是我从老兵那里学来的东西……你比我用得上。",
			"（布兰教了你一招，你觉得自己能多学一样本事了）"],
		"reward": {"skill": 1},
	},
	&"bell": {
		"title": "沉默的钟", "kind": "side", "giver": &"rowan", "turn_in": &"rowan", "requires": 3,
		"region": &"bell_tower_3", "where": "修道院外庭的钟楼",
		"goal": "爬到钟楼顶层，敲响修道院的钟",
		"need": [["flag", "bell", 1]],
		"offer": [
			"修道院的钟，每天黄昏都会响。钟声一响，修女们就开始祈祷。",
			"三个月前，钟停了。从那天起，我写的歌都只剩一半。",
			"去钟楼顶上，替我敲一下。我想知道，她们还听不听得见。"],
		"active": ["钟楼在修道院外庭，一共三层。小心那个“敲钟人”，听说他还守在上面。"],
		"ready": [
			"我听见了。整个村子都听见了。",
			"你说……钟声里出现了会长的影子？",
			"我会把它写进歌里。这是我的谢礼：修女会留下的护身符咒。"],
		"reward": {"res": 5},
	},


	&"last_cargo": {
		"title": "最后一箱货", "kind": "side", "act": 1, "giver": &"sal", "turn_in": &"sal", "requires": 5,
		"region": &"wreck_yard", "where": "淤泥河滩的支路",
		"goal": "找到萨尔家沉船上的货箱",
		"need": [["item", "family_box", 1]],
		"offer": [
			"我爹的老船沉在河滩那头的沉船墓场。船上有一箱货，我捞了一辈子都没捞上来。",
			"别人捞的是钱。我就想要那一箱。",
			"帮我拖回来。以后我这儿的东西，给你便宜点。"],
		"active": ["老船在沉船墓场最里头。箱子钉得很死，他当年把它当命。"],
		"ready": [
			"这……不是货。是我娘的针线盒，我小时候的鞋，全家的旧东西。",
			"他那趟不是去跑船。他是把家当都装上，想接我们走。",
			"……钱你拿着。以后来买东西，算你便宜。"],
		"reward": {"gold": 75, "exp": 75, "discount": 10, "shop": "萨尔"},
	},
	&"ice_child": {
		"title": "冰窖里的孩子", "kind": "side", "act": 1, "giver": &"lin", "turn_in": &"lin", "requires": 6,
		"region": &"ice_cellar", "where": "运河区的冰窖",
		"goal": "找到小鳔，把他从冰里弄出来",
		"need": [["flag", "biao", 1]],
		"offer": [
			"你见过一个这么高的孩子吗？叫小鳔，成天说要钓一条比船还大的鱼。",
			"有人说运河区的冰窖里全是冻住的大鱼。这孩子三天没回来了。",
			"我撑不进去，那地方太深。你要是路过……求你了。"],
		"active": ["冰窖在运河区。是当年渔王存鱼的地方，门从外面能开，从里面开不了。"],
		"ready": [
			"这孩子跑回来的时候，嘴唇都是紫的，手里还抓着一根鱼线。",
			"我骂了他一顿，又抱着他哭了一场。",
			"谢谢你。这是我们船家祖传的药方，喝了身子骨硬朗。"],
		"reward": {"life": 20},
	},
	&"burnt_annals": {
		"title": "烧毁的城志", "kind": "side", "act": 1, "giver": &"rowan", "turn_in": &"rowan", "requires": 8,
		"region": &"royal_library", "where": "内城的王立图书馆",
		"goal": "在图书馆里找到被烧过的城志",
		"need": [["item", "annals", 1]],
		"offer": [
			"我唱了半辈子沉没的王城，今天才亲眼看见它。没有一句歌词是对的。",
			"王立图书馆里有一部城志，记着那年的事。听说有人放火烧过它。",
			"帮我找回来。这一回，我想把真的写进歌里。"],
		"active": ["图书馆在内城。书架都烧过，找那部最厚的。"],
		"ready": [
			"……烧掉的正好是那个月。有人不想让这一页留下来。",
			"留下的够了。我知道这首歌该怎么写了。",
			"这是我能给你的：唱遍四方攒下的一点运气。"],
		"reward": {"res": 5},
	},
	&"last_guard": {
		"title": "最后的卫兵", "kind": "side", "act": 1, "giver": &"cam", "turn_in": &"cam", "requires": 8,
		"region": &"inner_city", "where": "",
		"goal": "让内城的「最后的卫兵」安息",
		"need": [["flag", "last_guard", 1]],
		"offer": [
			"内城露出来了？……那我的队长还在那儿。",
			"有人看见过他。水退的时候他就站在城门口，还在站岗。成了骨头也不肯走。",
			"替我告诉他：换岗了。让他歇歇。"],
		"active": ["他守的是内城最深处。他不认得你，他只认得军令。"],
		"ready": [
			"……他把枪交给你了？",
			"这杆枪是王城卫队的，不该再跟着我生锈。你拿着。",
			"第三营……解散。"],
		"reward": {"unique": "u_citadel_lance"},
	},


	&"stand_in": {
		"title": "替班的人", "kind": "side", "act": 2, "giver": &"brun", "turn_in": &"brun", "requires": 14,
		"region": &"tag_vault", "where": "旧矿道的支路",
		"goal": "找到老布伦弟弟的矿灯",
		"need": [["item", "brother_lamp", 1]],
		"offer": [
			"你看过抽签了，也就不用我瞒你了。",
			"我弟弟当年替人上了炉。那时候上炉的人，都把矿灯留在旧矿道的窖子里。",
			"把他的灯带回来。灯上刻着一个“布”字。"],
		"active": ["窖子在旧矿道的支路上。一层一层全是名牌，别往墙上看。"],
		"ready": [
			"……是这盏。灯油都烧干了。",
			"他替的那个人，是我。那个月的签，抽中的是我。",
			"以后在我这儿买东西，算你便宜。别谢我，我欠的比这多。"],
		"reward": {"gold": 125, "exp": 150, "discount": 10, "shop": "老布伦"},
	},
	&"obsidian_song": {
		"title": "黑曜石的歌", "kind": "side", "act": 2, "giver": &"rowan", "turn_in": &"rowan", "requires": 12,
		"region": &"obsidian_cave", "where": "熔渣海的支路",
		"goal": "找到洞底那块会响的黑曜石，听一听",
		"need": [["flag", "obsidian_song", 1]],
		"offer": [
			"我不写歌了，可我还在听。",
			"老矿工说熔渣海下面有个洞，风吹过黑曜石的时候，它会唱。听过的人都不肯说唱的是什么。",
			"替我去听听。回来告诉我，它唱的是哪一句。"],
		"active": ["黑曜洞窟在熔渣海的支路上。别怕，那只是风。"],
		"ready": [
			"没有词？只有一个调子，一直往下走？",
			"……我听过这个调子。悬铁镇的人哄孩子睡觉时哼的，就是这个。",
			"这是我这些年攒下的一点运气，你拿着。"],
		"reward": {"res": 5},
	},
	&"stubborn_dog": {
		"title": "不肯走的狗", "kind": "side", "act": 2, "giver": &"cole", "turn_in": &"cole", "requires": 11,
		"region": &"slag_sea", "where": "",
		"goal": "找到守在熔渣海的老狗，把它带回来",
		"need": [["flag", "dog", 1]],
		"offer": [
			"熔渣海那边有条老狗。矿工的狗，主人出事的时候它就在边上。",
			"我给它送了两年吃的。现在那条路，我走不过去了。",
			"你要是路过，替我把它带回来。这根绳子它认得。"],
		"active": ["它就趴在主人出事的地方，一步都不挪。把绳子给它看。"],
		"ready": [
			"你这老东西。肯回来了？",
			"（老狗闻了闻科尔的手，在他脚边趴下，尾巴动了一下）",
			"这是守桥人的一点东西，你拿着。吃得饱，扛得住。"],
		"reward": {"life": 20},
	},


	&"last_sluice": {
		"title": "最后一道闸", "kind": "side", "act": 3, "giver": &"bain", "turn_in": &"bain", "requires": 16,
		"region": &"gate_front", "where": "",
		"goal": "把门前的轮盘转到底",
		"need": [["flag", "gate_wheel", 1]],
		"offer": [
			"你别笑。门前头有一套机关，和水闸一个样。",
			"四十年前我转错了一回。这一回我知道该转哪一道，可我这双腿走不到那儿了。",
			"替我转一下。转到底。"],
		"active": ["门前的轮盘。往左转，转到底，别听它说什么。"],
		"ready": [
			"……转到底了？",
			"听见了吗？低语小了一点。就一点。",
			"（他把手放在胸口）这回转对了。"],
		"reward": {"life": 20},
	},
	&"watcher_roll": {
		"title": "守门人的名册", "kind": "side", "act": 3, "giver": &"sern", "turn_in": &"sern", "requires": 16,
		"region": &"watcher_tomb", "where": "古战场的支路",
		"goal": "找回守门人的名册",
		"need": [["item", "roster", 1]],
		"offer": [
			"守门人的墓在古战场底下。一千年的名字，都记在一本名册上。",
			"我是最后一个，总得有人把名字接着写完。",
			"把它拿回来。"],
		"active": ["名册在墓的最深处。第一任守门人还守着它。"],
		"ready": [
			"……第一页的字已经看不清了。",
			"（他翻到最后一页，写下十一个名字，想了想，又多写了一行）",
			"这个你拿着。守门人的东西。"],
		"reward": {"gold": 200, "exp": 375, "res": 5},
	},


	&"diary": {
		"title": "塞拉菲娜的日记", "kind": "chain", "giver": &"", "turn_in": &"lia",
		"goal": "找回塞拉菲娜日记的每一页",
		"need": [["item", "diary", 4]],
		"ready": [
			"四页都在这里了……这是会长的字。",
			"她不是一下子变的。她听见那个声音，以为是神在回答她；她用修女们的血加固封印，以为自己在救所有人。",
			"……我会替她祈祷。这串念珠是她以前常戴的，现在给你。"],
		"reward": {"unique": "u_silverrosary"},
	},
	&"letters": {

		"title": "未寄出的信", "kind": "chain", "act": 1, "giver": &"", "turn_in": &"",
		"goal": "把水底的信交给收信人",
		"need": [["flag", "letters_done", 1]],
		"reward": {"unique": "u_postman_bell"},
		"done_toast": "四封信都送到了",
	},
	&"bellows": {

		"title": "老风箱", "kind": "chain", "act": 2, "giver": &"", "turn_in": &"",
		"goal": "把风箱零件交给薇拉",
		"need": [["flag", "bellows_done", 1]],
		"reward": {"unique": "u_jim_lamp"},
		"done_toast": "风箱转起来了",
	},
	&"last_bell": {

		"title": "最后的钟", "kind": "chain", "act": 3, "giver": &"", "turn_in": &"",
		"goal": "把铜交给薇拉",
		"need": [["flag", "bell_cast", 1]],
		"reward": {"unique": "u_bell_tongue"},
		"done_toast": "钟铸好了",
	},
	&"signposts": {


		"title": "路标", "kind": "chain", "act": 5, "giver": &"", "turn_in": &"",
		"goal": "把路标交给叶菲姆",
		"need": [["flag", "signposts_done", 1]],
		"reward": {"unique": "u_pass_boots"},
		"done_toast": "四根路标都立起来了",
	},
	&"boat": {

		"title": "一条船", "kind": "chain", "act": 4, "giver": &"", "turn_in": &"",
		"goal": "把船的零件交给老鲁",
		"need": [["flag", "boat_done", 1]],
		"reward": {"unique": "u_lu_compass"},
		"done_toast": "船好了",
	},

	&"cloth_strip": {
		"title": "系布条的人", "kind": "side", "giver": &"nada", "turn_in": &"nada", "requires": 24,
		"region": &"causeway", "where": "献祭长堤（岔出去的那座平台）",
		"goal": "找到娜妲丈夫的木桩，把她系的布条带回来",
		"need": [["item", "cloth_strip", 1]],
		"offer": [
			"长堤上岔出去的那座平台，有一根木桩。",
			"十年前我在上面系了一根布条。他……是替我上去的。",
			"布条要是还在，帮我拿回来。"],
		"active": ["岔出去的那座平台。布条是红的，你会看见的。"],
		"ready": [
			"……还是红的。",
			"那一年名册上写的是我。他把我的名字划了，写上他自己的。",
			"本来是我。"],
		"reward": {"gold": 800},
	},
	&"bottles": {
		"title": "瓶子里的信", "kind": "side", "giver": &"kailo", "turn_in": &"kailo", "requires": 20,
		"region": [&"fish_market", &"lower_canals", &"ship_graveyard"], "where": "渔市、下城水巷、沉船墓地（退潮时的湿沙上）",
		"goal": "找到三个搁浅的瓶子（退潮时才捡得到）",
		"need": [["item", "bottle", 3]],
		"offer": [
			"我在等一个装着信的瓶子。",
			"潮退的时候，湿沙上会搁浅几个瓶子。渔市、水巷、沉船墓地那边都有。",
			"涨潮前捡回来。别把自己搭进去。"],
		"active": ["退潮的时候去湿沙上找。瓶子是绿的。"],
		"ready": [
			"三个。……最后这一封，你看了吗？",
			"是小海写给他爹的。写在被抽中的前一天。",
			"我会交给罗莎。她该看。"],
		"reward": {"gold": 900},
	},
	&"guide_bell": {
		"title": "向导的铃", "kind": "side", "giver": &"olga", "turn_in": &"olga", "requires": 29,
		"region": &"frozen_lake", "where": "冻湖（下山那条路的路边）",
		"goal": "在冻湖下山的路边找到瓦西里的铜铃，带给奥莉加",
		"need": [["item", "guide_bell", 1]],
		"offer": [
			"他领路的时候腰上挂一只铜铃。风再大，跟在后面的人听着铃声就不会走散。",
			"那一夜以后，铃没了。他们说是掉在去猎人小屋的路上了。",
			"……你要是路过冻湖，帮我找找。我想再听一下。"],
		"active": ["冻湖。铃是铜的，绳子是我搓的，红的。"],
		"ready": [
			"……在下山的路边找到的？",
			"（她把铃握在手里，没有摇）",
			"那一夜他是背着一个孩子回来的。大家都说，他去拿柴，路上救了一个孩子。",
			"他把孩子放在火塘边，一句话也没说。天亮的时候，他就说了一句：“我没回去。”",
			"我听见了。这二十年，我一直装作没听见。"],
		"reward": {"gold": 1000},
	},
	&"snare": {
		"title": "猎人的套索", "kind": "side", "giver": &"matvey", "turn_in": &"matvey", "requires": 31,
		"region": &"ice_cave", "where": "冰洞温泉（风口的岔路尽头）",
		"goal": "在冰洞温泉边找到马特维的套索，带给他",
		"need": [["item", "snare", 1]],
		"offer": [
			"风口岔路尽头有个冰洞，里面有温泉，暖和得很。",
			"那年冬天我在温泉边下了几个套子。后来……我再没进去过。",
			"套子要是还在，替我拿一个回来。别的就让它烂在那儿。"],
		"active": ["冰洞顶上挂着冰凌，会往下掉。站在热气里，就砸不着你。"],
		"ready": [
			"……还挂着。二十年，套子是空的。",
			"那一夜我就在温泉洞里避风。从洞口往下看，看见他背着一个孩子下山。",
			"他从我的小屋门口走过去，没停。一路在哭。",
			"我在洞里看着，没出去喊他，也没上山去避风屋。",
			"……那一屋子人，我也欠着。"],
		"reward": {"gold": 1000},
	},
	&"ice_people": {
		"title": "冰里的人", "kind": "side", "giver": &"dasha", "turn_in": &"dasha", "requires": 31,
		"region": &"ice_falls", "where": "冰瀑栈道",
		"goal": "在冰瀑栈道点着冰里的人身边的火，守住，把人救出来",
		"need": [["item", "ice_saved", 5]],
		"offer": [
			"冰瀑边上冻着人。我凿过，凿不开。",
			"可我看见冰里有人在眨眼睛。……他们还活着。",
			"火。得用火。你去点着他们身边的火，守住了，冰自己就化了。"],
		"active": ["越往上冰越厚，取火人来得越多。守住了才化得开。"],
		"ready": [
			"都下山了？驿站的炕上躺满了人。",
			"……最上面那个，是我哥吧。他跟你说什么了？",
			"……骡子都赶到了。他就记着这个。"],
		"reward": {"gold": 1000},
	},
	&"keeper_log": {
		"title": "守塔人的日志", "kind": "side", "giver": &"lu", "turn_in": &"hakon", "requires": 21,
		"region": &"lighthouse_2", "where": "灯塔（栈桥码头的岔路尽头）",
		"goal": "去灯塔找守塔人的日志，交给哈康",
		"need": [["item", "keeper_log", 1]],
		"offer": [
			"码头外头的灯塔，你看见了吧？守塔的老头那一夜也在。",
			"他记日志，一天不落。那一夜他记了什么，没人知道。",
			"找到了交给哈康。名册的最后一页，该他来写。"],
		"active": ["灯塔要退潮才走得到塔脚。"],
		"ready_giver": ["日志找到了？给哈康。"],
		"ready": [
			"……“钟楼上的灯一直亮着，钟一直没响。”",
			"他看见了。他什么都看见了。",
			"我把这一页誊进名册。最后一页。"],
		"reward": {"gold": 1000},
	},
	&"relic": {

		"title": "职业长线", "kind": "chain", "giver": &"", "turn_in": &"",
		"goal": "",
		"need": [["item", "relic", CHAIN_PIECES]],
	},
}


const ITEMS := {
	"notes": {"name": "艾琳的笔记", "toast": "找到了艾琳的笔记", "icon": "notes"},
	"sigil": {"name": "圣徽碎片", "toast": "", "icon": "sigil"},
	"ring": {"name": "丹的婚戒", "toast": "丹的尸体旁边，泥里埋着一枚婚戒", "icon": "ring"},
	"keys": {"name": "奥德的钥匙串", "toast": "掘墓人身上掉下一串旧钥匙", "icon": "keys"},
	"ledger": {"name": "盗墓贼的账本", "toast": "盗墓贼怀里揣着一本沾血的账本", "icon": "ledger"},
	"oath_sword": {"name": "沃伦队长的佩剑", "toast": "遗骨旁立着一把剑，剑柄上刻着一只鹰", "icon": "oath_sword"},
	"diary": {"name": "塞拉菲娜的日记", "toast": "", "icon": "diary"},
	"relic": {"name": "", "toast": ""},

	"ferry_bell": {"name": "渡口的铜铃", "toast": "溺钩的铁链上，挂着断桥渡的铜铃", "icon": "ferry_bell"},
	"sluice_key": {"name": "闸钥匙", "toast": "铁颚倒下了，闸钥匙掉在地上", "icon": "sluice_key"},
	"sluice": {"name": "", "toast": ""},
	"royal_writ": {"name": "开闸手令", "toast": "铁箱里压着一道手令：“三闸齐开。”下面盖着国王的印", "icon": "royal_writ"},
	"royal_seal": {"name": "王印", "toast": "", "icon": "royal_seal"},
	"family_box": {"name": "萨尔家的旧箱子", "toast": "货箱撬开了：里面不是货", "icon": "family_box"},
	"annals": {"name": "烧焦的城志", "toast": "书架上搁着半部城志，那一个月被烧掉了", "icon": "annals"},
	"letter": {"name": "未寄出的信", "toast": "", "icon": "letter"},

	"cable_hook": {"name": "吊索的铁钩", "toast": "灼喉肚子里滚出一只烧黑的大铁钩", "icon": "cable_hook"},
	"copper_tag": {"name": "铜名牌", "toast": "没有矿工。只有一面墙的铜名牌，从地面一直挂到看不见的地方", "icon": "copper_tag"},
	"furnace_key": {"name": "炉门的钥匙", "toast": "铁砧腰上掉下一把烧黑的大钥匙", "icon": "furnace_key"},
	"damper": {"name": "", "toast": ""},
	"brother_lamp": {"name": "老矿灯", "toast": "焦骨怀里抱着一盏矿灯，灯上刻着一个“布”字", "icon": "brother_lamp"},
	"bellows_part": {"name": "风箱零件", "toast": "", "icon": "bellows_part"},

	"watcher_badge": {"name": "守门人的徽章", "toast": "千面塌下去，地上滚落一把铜徽章", "icon": "watcher_badge"},
	"stele": {"name": "", "toast": ""},
	"roster": {"name": "守门人的名册", "toast": "石台上摊着一本厚册子，一千年的名字", "icon": "roster"},
	"bell_copper": {"name": "铜", "toast": "", "icon": "bell_copper"},

	"lot_list": {"name": "献祭名单", "toast": "公告板上最新的那张名单：最后一行是“米拉”", "icon": "lot_list"},
	"tide_roll": {"name": "城主的名册", "toast": "账房桌上摊着名册，翻到了最后一页", "icon": "tide_roll"},
	"cloth_strip": {"name": "红布条", "toast": "木桩上系着一根红布条，十年了，还是红的", "icon": "cloth_strip"},
	"bottle": {"name": "瓶子里的信", "toast": "", "icon": "bottle"},
	"keeper_log": {"name": "守塔人的日志", "toast": "", "icon": "keeper_log"},

	"kiln_fire": {"name": "老萨韦利的窑火", "toast": "头目的灯笼还热着：里面是老萨韦利的窑火", "icon": "kiln_fire"},
	"caravan_ledger": {"name": "商队的账本", "toast": "钱箱底下压着账本：最后一页的字被冻得发脆", "icon": "caravan_ledger"},
	"cabin_firewood": {"name": "一根柴", "toast": "柴劈得整整齐齐，上面落着二十年的灰", "icon": "cabin_firewood"},
	"ice_saved": {"name": "", "toast": ""},
	"signpost": {"name": "路标", "toast": "", "icon": "signpost"},
	"guide_bell": {"name": "向导的铜铃", "toast": "", "icon": "guide_bell", "read": [
		"一只铜铃，半埋在下山那条路边的雪里。", "系铃的红绳冻得发硬，铃舌还在。"]},
	"snare": {"name": "马特维的套索", "toast": "", "icon": "snare", "read": [
		"温泉边的石头上挂着一个套索，铁丝锈了，绳子还结实。", "套子是空的。旁边一圈脚印都没有。"]},
	"boat_part": {"name": "船的零件", "toast": "", "icon": "boat_part"},
	"shuttle": {"name": "补网的梭子", "toast": "暗格是空的，只有一根补网的梭子，磨得发亮", "icon": "shuttle"},
	"bell_clapper": {"name": "报潮人的钟锤", "toast": "钟锤的木柄上刻着一个名字：小海", "icon": "bell_clapper"},
}


const PAGES := [
	{"region": &"sunken_chapel", "where": "沉没礼拜堂（安娜修女身上）", "lines": [
		"……钟声停了。我在封印前守了三天三夜，它还在松动。",
		"姐妹们都在问我该怎么办。我不知道。神啊，请告诉我。"]},
	{"region": &"old_tomb_2", "where": "古老陵墓第 2 层（盗墓贼没撬开的石棺）", "lines": [
		"第四夜，我听见了回答。那声音很温柔，它说它理解我。",
		"它说封印需要力量。它说，血就是力量。"]},
	{"region": &"bell_tower_3", "where": "废弃钟楼顶层（敲钟以后）", "lines": [
		"我让姐妹们献出了血。封印稳住了，我却再也敲不响那口钟。",
		"每次走近钟楼，耳边的声音就会大起来。它不喜欢钟声。"]},
	{"region": &"monastery_2", "where": "修道院第 2 层（一条支路尽头）", "lines": [
		"不够。还不够。门必须打开，她们必须明白。",
		"（后面的字迹已经认不出是谁写的了）"]},
]


const CHAIN_PIECES := 4
const CLASS_CHAINS := {
	"berserker": {
		"title": "霜鬃部族的圣物", "goal": "找回被掠走的部族圣物", "item": "霜鬃圣物", "icon": "relic", "final": "u_frostmane_crown",
		"who": "先祖之灵", "role": "霜鬃部族", "color": Color(0.55, 0.65, 0.8),
		"pieces": [
			{"name": "霜鬃战角", "region": &"cloister", "from": "「鞭刑官」", "lines": [
				"（先祖之灵）……战角。部族出征前，由族长吹响它。",
				"（先祖之灵）还有三件，霜鬃之子。它们在更南的地方等你。"],
				"mods": {"life_max": 15.0, "phys_pct": 5.0}},
			{"name": "霜鬃战旗", "region": &"canal_ward", "from": "「渔王」", "lines": [
				"（先祖之灵）……战旗。它插在哪里，部族就在哪里。",
				"（先祖之灵）沉城的人把它当战利品挂了四十年。带它走，霜鬃之子。"],
				"mods": {"life_max": 20.0, "phys_pct": 5.0}},
			{"name": "霜鬃战鼓", "region": &"slag_sea", "from": "「黑烟」", "lines": [
				"（先祖之灵）……战鼓。鼓声一响，全部族的心跳都合在一起。",
				"（先祖之灵）它在火里烧了这么久，还是没有裂。还差最后一件，霜鬃之子。"],
				"mods": {"life_max": 25.0, "phys_pct": 5.0}},
			{"name": "霜鬃战冠", "region": &"old_field", "from": "「不肯倒下的旗手」", "lines": [
				"（先祖之灵）……战冠。最后一任族长戴着它，走进了这片战场。",
				"（先祖之灵）四件都回来了，霜鬃之子。部族的路走到这里，剩下的路是你的。"],
				"mods": {"life_max": 30.0, "phys_pct": 5.0}},
		],
	},


	"mage": {
		"title": "导师的刻印石板", "goal": "找回导师沿路留下的刻印石板", "item": "刻印石板", "icon": "tablet", "final": "u_mentor_astrolabe",
		"who": "导师的刻印", "role": "导师留下的石板", "color": Color(0.45, 0.6, 0.85),
		"pieces": [
			{"name": "第一块石板", "region": &"cloister", "from": "「鞭刑官」", "lines": [
				"（石板上刻着导师的字）第一把锁，在这片修道院底下。修女们拿血去补，补得越多，裂得越快。",
				"（下面一行小字）学院教过我们：封印要靠人守。没人教过，守的人会变成什么样。"],
				"mods": {"resource_max": 8.0, "spell_dmg": 5.0}},
			{"name": "第二块石板", "region": &"canal_ward", "from": "「渔王」", "lines": [
				"（导师的字）第二把锁，沉在水里。四十年前开闸的人，以为淹掉一座城就能把它泡住。",
				"（小字）每块石板背面刻着一角星图，四块拼起来，是四把锁的位置。你算得比我细，替我算完。"],
				"mods": {"resource_max": 10.0, "spell_dmg": 5.0}},
			{"name": "第三块石板", "region": &"slag_sea", "from": "「黑烟」", "lines": [
				"（导师的字）第三把锁在炉子里。这里的人每个月送一个人进去，账算得一清二楚。",
				"（小字）我在这里住了一个冬天，想把他们的账算错一次。没算成。你要是路过，替我看看那面墙。"],
				"mods": {"resource_max": 12.0, "spell_dmg": 5.0}},
			{"name": "第四块石板", "region": &"old_field", "from": "「不肯倒下的旗手」", "lines": [
				"（导师的字）最后一把锁，就在这片战场后面。刻到这里，手已经不太听使唤了。",
				"（小字）星图拼齐了。你读到这一行，说明学院错了，我也没白走。谢谢你信我。剩下的路是你的。"],
				"mods": {"resource_max": 15.0, "spell_dmg": 5.0}},
		],
	},


	"necro": {
		"title": "守夜人的骨铃", "goal": "找回守夜人的四枚骨铃", "item": "骨铃", "icon": "bone_bell", "final": "u_vigil_skull",
		"who": "骨铃", "role": "守夜人的骨铃", "color": Color(0.6, 0.8, 0.65),
		"pieces": [
			{"name": "门铃", "region": &"cloister", "from": "「鞭刑官」", "lines": [
				"（铃身刻着一行小字）第一枚，挂在墓园门口。夜里有人来，它就响。",
				"（没有风，它自己响了一声）这片修道院底下，也有东西睡不着。"],
				"mods": {"resource_max": 8.0, "minion_life": 5.0}},
			{"name": "送铃", "region": &"canal_ward", "from": "「渔王」", "lines": [
				"（第二枚，泡得发绿）第二枚，挂在坟头。下葬那天摇三下，送人走。",
				"（它在水里泡了四十年）一整座城的人，没有一个是被送走的。铃一出水就响个不停，像在补那三下。"],
				"mods": {"resource_max": 10.0, "minion_life": 5.0}},
			{"name": "归铃", "region": &"slag_sea", "from": "「黑烟」", "lines": [
				"（第三枚，烧得发黑）第三枚，揣在守夜人怀里。人要是死在半路，铃会自己往家走。",
				"（铃身烫手）炉子里走进去那么多人，没有一个是被送进去的，都是自己走进去的。"],
				"mods": {"resource_max": 12.0, "minion_life": 5.0}},
			{"name": "传铃", "region": &"old_field", "from": "「不肯倒下的旗手」", "lines": [
				"（第四枚，最小）第四枚，给下一个守夜人。上一个人把它交出去，就可以睡了。",
				"（四枚铃挨在一起，一起响了一声）你把它们都找回来了。剩下的夜，换你来守。"],
				"mods": {"resource_max": 15.0, "minion_life": 5.0}},
		],
	},
}


const LETTERS := [
	{"region": &"mud_flats", "where": "淤泥河滩（支路尽头）", "to": &"shell", "title": "写给一位姑娘", "read": [
		"船靠岸那天，我就去你家提亲。戒指放在信里了，别笑，是银的。",
		"你要是答应，就在窗口挂一串贝壳。"],
		"give": ["这是……他的字。", "四十年了，我还在串贝壳。你说傻不傻。", "（她把一枚发黑的银戒，穿进了贝壳串）"]},
	{"region": &"outer_city", "where": "外城废街（支路尽头）", "to": &"sal", "title": "写给儿子", "read": [
		"船留给你了。别学我一辈子跑船。",
		"捞东西的活儿太苦，上岸吧，找个安稳营生。"],
		"give": ["老头子……到头来还是这句话。", "我跑了一辈子船，他写这个的时候，我才十岁。", "……招牌还在舱底。该挂起来了。"]},
	{"region": &"canal_ward", "where": "运河区（支路尽头）", "to": &"osha", "title": "写给妹妹", "read": [
		"小莎，这几天城里多了好多王室卫兵，都守在水闸那边，问什么也不说。",
		"你带弟弟先去姑妈家住几天，听话。"],
		"give": ["姐姐的字……", "王室卫兵守着水闸？洪水来之前？", "……我不知道这是什么意思。我不想知道。"]},
	{"region": &"inner_city", "where": "内城（支路尽头）", "to": &"bain", "title": "写给丈夫", "read": [
		"你今晚别去上工了。我眼皮一直跳。",
		"孩子发烧，你在家陪陪我们。就这一晚。"],
		"give": ["……", "她让我别去的。", "（贝恩把信贴在胸口，哭得说不出话）"]},
]


const BELLOWS_TO := &"vera"
const BELLOWS := [
	{"region": &"ash_slope", "where": "灰雪坡（支路尽头）", "name": "风箱的铜皮", "read": [
		"铜皮上缠着一张发黄的图纸，字写得歪歪扭扭：",
		"“山肚子里全是热气，烧水就能取暖，用不着炉子。这块铜皮是风箱的脸。”"],
		"give": ["这是什么？……吉姆的破铜皮？", "图纸上画的东西，居然算得通。给我，我先把架子立起来。"]},
	{"region": &"old_mine", "where": "旧矿道（支路尽头）", "name": "铁管接头", "read": [
		"图纸的第二张：",
		"“管子走东平台，接到地缝上。我求了炉长三回。他说，煤都没了，哪来的铁管。”"],
		"give": ["接头还是好的。这么多年了。", "我让人把管子铺到东平台。你看着吧，那边会冒白汽。"]},
	{"region": &"slag_sea", "where": "熔渣海（支路尽头）", "name": "绞盘齿轮", "read": [
		"图纸的第三张：",
		"“吊笼一动，东西才运得上去。绞盘在熔渣海的老坑口，那时候还没被淹。”"],
		"give": ["这个绞盘一装上，吊笼就能动了。", "镇上的人开始问我在修什么。我说，我也不知道。"]},
	{"region": &"foundry_yard", "where": "铸造厂外场（支路尽头）", "name": "风箱主轴", "read": [
		"图纸的最后一张，只写了一行：",
		"“要是当年有这东西，我家那口子就不用去抽那根签了。”"],
		"give": ["最后一件。", "……它转起来了。你听。这么多年，镇上第一次有不是炉子的声音。", "有人在平台上说：也许，不用抽签了。"]},
]


const LOT_DAY := [
	{"npc": &"helda", "sfx": &"lot_shake", "lines": [
		"炉子烧的从来不是煤。六十年前，山里的煤就挖完了。",
		"一个人走进去，全镇能活一个月。那面墙上的名牌，就是这么来的。",
		"没有人骗过谁。大家都算过账。（她摇了摇签筒，抽出一根，看了很久）"]},
	{"npc": &"helda", "lines": ["……塔克。"]},
	{"npc": &"tuck", "lines": ["……是我？", "好。我敲得动矿石了。", "没事的，妈。"]},
	{"npc": &"ela", "lines": ["（她没有哭。她低下头，把工服上最后一针缝完）"]},
	{"npc": &"helda", "lines": [
		"明天一早上炉。上炉的路要过铸造大厅的三道风门，风门是上炉的人自己开的。",
		"（她看了你一眼，把炉门的钥匙推回你手里）",
		"都回去吧。"]},
]

const LOT_SPOTS := {&"helda": Vector2i(24, 15), &"tuck": Vector2i(22, 15), &"ela": Vector2i(21, 14), &"brun": Vector2i(26, 15),
	&"vera": Vector2i(27, 14), &"knocker": Vector2i(26, 13), &"cole": Vector2i(23, 13), &"jim": Vector2i(20, 15), &"rowan": Vector2i(19, 13)}


const COPPERS := [
	{"region": &"cliff_road", "where": "断崖栈道（支路尽头）", "name": "守门人的铜号", "read": [
		"铜号上刻着一行字：",
		"“号响三声，门还关着。”"],
		"give": ["这是号？……能熔。", "塞拉菲娜的日记里写过，它不喜欢钟声。我们铸一口。", "贝恩说架子他来搭。"]},
	{"region": &"old_field", "where": "古战场（支路尽头）", "name": "诸国的军旗杆头", "read": [
		"旗杆头是铜的，旗早烂了。",
		"六个国家的徽记，被人用剑一起刮掉了。"],
		"give": ["六个国家的铜，化在一个炉子里。", "塔克在帮我拉风箱。他力气见长。"]},
	{"region": &"whisper_hall", "where": "低语回廊（支路尽头）", "name": "封印上的铜钉", "read": [
		"一根铜钉从墙上掉下来，还在嗡嗡地响。"],
		"give": ["最后一份。", "……你听。它还没挂起来就在响了。", "你走的时候，我们会一直敲。敲到你回来。"]},
]


const BOAT_PARTS := [
	{"region": &"ship_graveyard", "where": "沉船墓地（船舱里）", "name": "一段完好的龙骨", "spot": "cabin", "read": [
		"龙骨泡了三十年，还是直的。",
		"上面烙着一个记号：一个圈，中间一道。"],
		"give": ["……这是我的船。我撑了二十年的那条。", "运签船。每个月一趟，把人送到长堤尽头。", "龙骨还是直的。……就从它开始。"]},
	{"region": &"fish_market", "where": "渔市（岔路尽头）", "name": "一卷没烂的帆", "spot": "fork", "read": [
		"帆卷得很紧，外面一层烂了，里面还是白的。",
		"有人把它藏在鱼摊底下，三十年没打开过。"],
		"give": ["帆是好帆。谁藏的？……", "小锚，过来帮我拉一下。你看，这么大。"]},
	{"region": &"causeway", "where": "献祭长堤（岔出去的平台）", "name": "绑人的缆绳", "spot": "fork", "read": [
		"缆绳一圈一圈缠在木桩上，打的是船上的结。",
		"解下来，还很结实。"],
		"give": ["这个结，是我教他们打的。", "……拆了，编成船上的绳子。", "绑过人的绳子，以后绑帆。"]},
	{"region": &"lighthouse_3", "where": "灯塔（顶层的灯室）", "name": "守塔人的罗盘", "spot": "great", "read": [
		"罗盘的针一直指着海外面。",
		"盖子里面刻着一行字：给出海的人。"],
		"give": ["守塔人说过，等有船出海，就把罗盘送给第一个船长。", "……那就是我了。", "船好了。想走的人，可以走了。"]},
]

const BOTTLES := {
	&"fish_market": ["瓶子里的纸湿透了，字还认得：", "“今天的鱼不够分。我把我那条给了隔壁的孩子。别告诉我娘。”"],
	&"lower_canals": ["“水巷的船夫说，他只收死人的钱。", "我问他，活人坐船要多少。他不说话。”"],
	&"ship_graveyard": ["“爹：明天抽签。我听见他们念了我的名字。", "你别敲钟。你一敲，大家就都知道了。", "……小海。”"],
}

const KEEPER_LOG := ["日志最后一页：", "“大潮夜。钟楼上的灯一直亮着，钟一直没响。", "潮先到了。我点亮了灯，可是没有人往这边看。”"]


const SIGNPOSTS := [
	{"region": &"kiln_slope", "where": "炭窑坡（岔路尽头）", "name": "第一根路标", "spot": "fork", "read": [
		"一根木柱倒在雪里，顶上钉着一块箭头板。",
		"板上刻着两个字：往上。刀口很深，是年轻人的手劲。"],
		"give": ["……这是他立的。我小时候，翻山的人都摸一下这根柱子再走。",
			"立在门口吧。让人看见。"]},
	{"region": &"frozen_lake", "where": "冻湖（商队的货车底下）", "name": "第二根路标", "spot": "arena", "read": [
		"货车底下压着一根路标，被车轮压断了一截。",
		"箭头板上刻着：绕湖走，别踩冰。"],
		"give": ["绕湖走，别踩冰。……卡缅要是看了这一句，商队就不会在湖上。",
			"费多尔，把你的货担收拾收拾吧。开春也许用得上。"]},
	{"region": &"wind_gap", "where": "风口（一根大冰柱后面）", "name": "第三根路标", "spot": "pillar", "read": [
		"大冰柱背风那面，冻着一根路标。",
		"板上刻着：起风了躲到这后面来。下面一排小刀痕，是数着躲过几阵。"],
		"give": ["他数过。……一道，两道，十一道。", "第三根。山口那边的人，应该看得见了。"]},
	{"region": &"ice_cave", "where": "冰洞温泉（最里面）", "name": "瓦西里刻的最后一根路标", "spot": "great", "read": [
		"温泉最里面立着一根新一点的路标，木头还没有发黑。",
		"板上刻着：这里暖和。等天亮。",
		"下面还有一行，刻得歪歪扭扭：对不起。"],
		"give": ["……这一根是那一夜以后刻的。", "他回来过。他在洞里等过天亮。",
			"（叶菲姆把路标立在门口，站了很久。小帕沙跑过来，站在路标底下朝山上看）"]},
]


const PART_CHAINS := {
	&"bellows": {"list": BELLOWS, "item": "bellows_part", "key": "bellows_parts", "flag": "bellows_", "done": "bellows_done",
		"who": "吉姆的图纸", "color": Color(0.5, 0.42, 0.3)},
	&"last_bell": {"list": COPPERS, "item": "bell_copper", "key": "bell_parts", "flag": "bell_part_", "done": "bell_cast",
		"who": "铸钟的铜", "color": Color(0.6, 0.42, 0.2)},
	&"boat": {"list": BOAT_PARTS, "item": "boat_part", "key": "boat_parts", "flag": "boat_", "done": "boat_done",
		"who": "一条船", "color": Color(0.42, 0.38, 0.24), "to": &"lu"},
	&"signposts": {"list": SIGNPOSTS, "item": "signpost", "key": "signpost_parts", "flag": "signpost_", "done": "signposts_done",
		"who": "路标", "color": Color(0.42, 0.34, 0.26), "to": &"yefim"},
}


const STELES := [
	["第一重是血。第二重是骨。第三重是火。", "守它们的人活着，它们就在。"],
	["守护者不是看门的人。守护者就是门闩。", "门闩断一根，门松一分。"],
	["第四重封印，不在地上。", "它只防一件事：别让任何人走进去。"],
]


const TRUTH_DAY := [
	{"npc": &"lia", "lines": [
		"封印不是锁在门上的。三位守护者活着，封印就在。",
		"它从来没想让他们打开门。它要的，是有人来杀掉他们。"]},
	{"npc": &"sern", "lines": [
		"我知道。守门人都知道。",
		"我看着你一路打过来，一个字也没说。因为不杀，他们也回不来了。"]},
	{"npc": &"lia", "lines": [
		"第四重封印，是没有人走进去。",
		"现在三重都破了。门开着，它出不来，它在等。等一个走得到这里的人。",
		"（没有人看你）"]},
	{"npc": &"rowan", "lines": [
		"我写了半辈子的歌，最后一句一直写不出来。",
		"……现在我知道那一句是谁了。"]},
]
const TRUTH_SPOTS := {&"lia": Vector2i(18, 12), &"sern": Vector2i(21, 12), &"rowan": Vector2i(16, 11), &"bain": Vector2i(22, 10),
	&"vera": Vector2i(16, 9), &"tuck": Vector2i(22, 8)}


const ENDING_IN := ["（门塌了。）", "（什么也看不见。脚下不是地，头上不是天。）"]
const ENDING_BELL := "（很远的地方，有钟声。一下，又一下。）"
const ENDING_SONG := "（很远的地方，有人在唱歌。跑调了，可是一直没有停。）"
const ENDING_WALK := "（你朝着声音走。）"
const ENDING_TOWN := [
	{"npc": &"sern", "lines": ["……你回来了。", "千年了，这是第一个。"]},
	{"npc": &"lia", "lines": ["门关上了。低语……听不见了。"]},
	{"npc": &"bain", "lines": ["（他什么也没说，冲你点了点头）"]},
	{"npc": &"rowan", "lines": ["写好了。你们都坐下。", "这一回，是一整首。"]},
]


const SONG := [
	[{}, "～修女在钟声里歌唱～"],
	[{}, "～血落在封印上，她以为那是光～"],
	[{"flag": "bell"}, "～钟又响了，影子回了家～"],
	[{}, ""],
	[{}, "～王城沉在水底～"],
	[{}, "～国王说站好，他们站了四十年～"],
	[{"flag": "letters_done"}, "～四封信，走了四十年才到～"],
	[{}, ""],
	[{}, "～灰雪落在铁上～"],
	[{}, "～一个人走进去，全镇过了冬～"],
	[{"flag": "bellows_done"}, "～风箱转起来，不用再抽签～"],
	[{}, ""],
	[{}, "～门开着，没有人推～"],
	[{}, "～有人走进去，有人在外面等～"],
	[{"flag": "bell_cast"}, "～这口钟，是大家一起铸的～"],
	[{}, "～外面的人舍不得，所以你回来了～"],
]


const QUEEN_LAST := {"who": "塞拉菲娜", "role": "银誓修女会长", "color": Color(0.7, 0.15, 0.2), "lines": [
	"……那个声音……终于安静了……",
	"我想守住封印……却成了打开它的钥匙……",
	"第二重封印……在沉没的王城……它已经在等你了。"]}
const QUEEN_ECHO := "……你读过我的日记了……告诉莉娅……钟声……很好听……"


const KING_LAST := {"who": "阿尔班三世", "role": "骸骨君王", "color": Color(0.35, 0.6, 0.7), "lines": [
	"……站好……所有人都站好……封印还没有破……",
	"我的子民……他们都还在……替我站岗……",
	"第三重封印……在焦土熔炉……那里的炉火……从来没有熄过……"]}
const KING_ECHO := "……那些信……我下令……不许送……"


const FURNACE_LAST := {"who": "赫尔曼", "role": "熔炉之主", "color": Color(0.75, 0.35, 0.12), "lines": [
	"……别让它灭……她还在里面……",
	"我数过……每一个名字……我都数过……",
	"最后一重封印……在深渊之门……它不用谁打开……它只等你们自己走进去……"]}

const EMPTY_STAKE := ["最后一根木桩是空的。", "绳子还系着，结是从里面松开的。", "木头上刻着一个名字：米拉。"]

const OLD_STELE := ["碑上的名字刻了一层又一层，最底下那层已经认不出来了。", "碑脚下也立着一根木桩，绳子烂在了泥里。",
	"这座城也献过人。它也淹了。"]

const HIDDEN_NOOK := ["暗格的门是从里面推开的。", "里面是空的，只有一根补网的梭子。"]


const VASILY_LAST := {"who": "瓦西里", "role": "雪原的向导", "color": Color(0.42, 0.36, 0.3), "lines": [
	"柴……柴就在前面……天亮就回来……",
	"我背不动……只背得动一个……"]}
const VASILY_LAST_GRISHA := "（他看见格里沙）……你长这么大了……"

const ACT6_ENDING := ["格里沙把那捆柴放进火塘，点着了。", "屋里的人一个挨一个，慢慢化成了雪，散了。",
	"风雪停了。那一夜之后，霜门关第一次下起了雨。", "格里沙回到驿站，当着所有人把画像摘了下来，把那一夜的事说了。",
	"有人骂，有人哭。叶菲姆一句话也没说。"]
const ACT6_ENDING_SIGNS := "开春了，四根路标都立着。第一支商队翻过了霜门关，领路的是格里沙。"
const ACT6_ENDING_STAY := "开春了，山口化了冻，可是没人敢走。炉边驿还是最后一站。"

const ICE_BROTHER := ["……骡子……骡子都赶到了。", "告诉达莎……我没往回走。"]

const WINDOW_SCENE := ["窗上的霜很厚。你擦开一块往里看。", "一屋子的人围着一堆冷灰坐着，肩挨着肩，都冻住了。",
	"火塘边空着一个位置。", "门口坐着一个女人，两只手空空的，朝着门伸着。", "屋里亮着一点橙光：一盏灯，挂在空位子上头。"]
const CABIN_INSIDE := ["门轴冻得发脆，一推就开了。", "屋里的柴码得满满的，从地上一直码到房梁。",
	"一根都没少。……那一夜，没有人来过这里。", "你抽了一根，揣进怀里。"]

const ODWIN_LAST := {"who": "潮主奥德温", "role": "潮城的城主", "color": Color(0.3, 0.42, 0.55), "lines": [
	"名册……还没有还完……",
	"是我……是我没有献……",
	"（看见米拉）……你站在那里……那块是干的……"]}

const ACT5_ENDING := [
	"潮停在半腰，退下去，再也没有涨过屋顶。水里的人散了。",
	"米拉把名册扔进了海里。",
	"屋脊巷的人第一次下到下城，在水退出来的泥里，找自己家的门。"]
const ACT5_ENDING_BOAT := "龙骨上烙着老鲁的记号。愿意走的人坐船走了，剩下的人留下来，开始修海堤。"
const ACT5_ENDING_STAY := "没有船。所有人都留在屋顶上，在潮退了的城边上，继续过。"

const HAG_LAST := {"who": "盐婆", "role": "盐场", "color": Color(0.82, 0.82, 0.76), "lines": [
	"……腌好了……都腌好了……",
	"海要的……我一个都没少给……",
	"……锅……别让锅凉了……"]}

const KAMEN_LAST := {"who": "卡缅", "role": "商队头领", "color": Color(0.5, 0.42, 0.3), "lines": [
	"……账……都记着……一个子儿都没少……",
	"向导……带走了一个……账上记着……",
	"……箱子……别让他们拿走箱子……"]}

const ERIC_LAST := {"who": "埃里克", "role": "报潮人", "color": Color(0.32, 0.4, 0.55), "lines": [
	"……就晚了一下……我只想晚一下……",
	"他也该……尝尝……",
	"（松开钟锤）……我儿子叫小海……"]}
const FURNACE_ECHO := "……风箱的声音……那张图……吉姆拿来过三回……我没有看……"


const BELL_PHANTOM := {"who": "塞拉菲娜的幻影", "role": "钟声里的影子", "color": Color(0.75, 0.75, 0.9), "lines": [
	"……钟声……我好久没听见了……",
	"如果有人读到我的日记……别让莉娅看到最后一页。"]}


const TOWNSFOLK := {
	&"bella": {"who": "贝拉", "role": "村民", "color": Color(0.5, 0.42, 0.5)},
	&"tim": {"who": "提姆", "role": "玛拉的学徒", "color": Color(0.45, 0.4, 0.3), "show_if": {"flag": "apprentice"}},
	&"pip": {"who": "小皮普", "role": "村里的孩子", "color": Color(0.6, 0.5, 0.35)},
	&"rowan": {"who": "洛温", "role": "吟游诗人", "color": Color(0.35, 0.45, 0.35)},
	&"bran": {"who": "布兰", "role": "守卫", "color": Color(0.5, 0.4, 0.3)},
	&"tomas": {"who": "托马", "role": "守卫", "color": Color(0.4, 0.4, 0.45)},
	&"hob": {"who": "老霍布", "role": "农夫", "color": Color(0.45, 0.38, 0.22)},

	&"osha": {"who": "奥莎", "role": "断桥渡的长老", "color": Color(0.25, 0.4, 0.5)},
	&"bain": {"who": "贝恩", "role": "老闸工", "color": Color(0.4, 0.4, 0.35)},
	&"cam": {"who": "卡姆", "role": "老兵", "color": Color(0.3, 0.4, 0.5)},
	&"lin": {"who": "琳", "role": "船娘", "color": Color(0.3, 0.5, 0.55)},
	&"biao": {"who": "小鳔", "role": "渔家孩子", "color": Color(0.5, 0.45, 0.3), "show_if": {"flag": "biao"}},
	&"tos": {"who": "托斯", "role": "守夜人", "color": Color(0.3, 0.35, 0.45)},

	&"helda": {"who": "赫尔达", "role": "老炉长", "color": Color(0.5, 0.3, 0.2)},
	&"tuck": {"who": "塔克", "role": "矿工家的少年", "color": Color(0.45, 0.38, 0.3)},
	&"ela": {"who": "艾拉", "role": "矿工遗孀", "color": Color(0.4, 0.36, 0.34)},
	&"cole": {"who": "科尔", "role": "守桥人", "color": Color(0.36, 0.36, 0.4)},
	&"jim": {"who": "吉姆", "role": "老矿工", "color": Color(0.42, 0.34, 0.26)},
	&"dog": {"who": "老狗", "role": "矿工的狗", "color": Color(0.45, 0.36, 0.26), "show_if": {"flag": "dog"}},

	&"sern": {"who": "瑟恩", "role": "最后的守门人", "color": Color(0.32, 0.3, 0.42)},
	&"vera": {"who": "薇拉", "role": "铸工", "color": Color(0.55, 0.32, 0.2)},

	&"hakon": {"who": "哈康", "role": "港务长", "color": Color(0.24, 0.3, 0.42)},
	&"mira": {"who": "补网的女人", "role": "补网", "color": Color(0.5, 0.3, 0.26), "who_done": [&"older_city", "米拉"]},
	&"nada": {"who": "娜妲", "role": "寡妇", "color": Color(0.22, 0.22, 0.26)},
	&"anchor": {"who": "小锚", "role": "孩子", "color": Color(0.36, 0.44, 0.56)},
	&"lu": {"who": "老鲁", "role": "船夫", "color": Color(0.42, 0.38, 0.24)},
	&"rosa": {"who": "罗莎", "role": "报潮人的妻子", "color": Color(0.26, 0.38, 0.32)},

	&"yefim": {"who": "叶菲姆", "role": "驿站管事", "color": Color(0.42, 0.34, 0.26)},
	&"grisha": {"who": "守火塘的男人", "role": "守火塘", "color": Color(0.5, 0.3, 0.2), "who_done": [&"the_window", "格里沙"]},
	&"olga": {"who": "奥莉加", "role": "向导的妻子", "color": Color(0.3, 0.3, 0.38)},
	&"matvey": {"who": "马特维", "role": "老猎人", "color": Color(0.36, 0.4, 0.3)},
	&"pasha": {"who": "小帕沙", "role": "孩子", "color": Color(0.44, 0.4, 0.5)},

	&"reg": {"who": "老雷格", "role": "佣兵队长", "color": Color(0.5, 0.24, 0.2)},

	&"wend": {"who": "温德", "role": "深渊记录员", "color": Color(0.3, 0.25, 0.38)},
}


const GATE_FOLK := {&"lia": 15, &"rowan": 15, &"bain": 16, &"vera": 16, &"tuck": 16, &"jim": 16, &"tim": 16, &"biao": 16, &"dog": 16}


const IDLE := {
	&"wend": {0: ["望门堡墙上的名字，都是我家刻的。", "石板不会忘。人会。"]},

	&"yefim": {
		0: ["炉边驿。翻山的人，都在这儿喝最后一碗热汤。", "墙上那位是瓦西里。他从没丢过一个人。"],
		28: ["窑烧起来了。今晚的火塘，能多添两根柴。"],
		29: ["账本的事，别再提了。", "他是去拿柴的。"],
		31: ["画像底下那根柴，谁也别动。"],
		33: ["墙上那块浅印子，我不打算刷。", "……让翻山的人看看。"],
	},
	&"grisha": {
		0: ["火塘不能灭。……灭了，画像就看不清了。", "（他往火里添了一根柴，没抬头）"],
		28: ["炭窑的烟又冒起来了。小时候我就看着那股烟。"],
		31: ["（画像前的酒杯空着。他没有去添）"],
		32: ["火塘我还守着。……不是为了画像了。", "娘那时候说，你走得快，带上他。"],
		33: ["火塘我还守着。现在它就是个火塘。"],
	},
	&"olga": {
		0: ["他上山拿柴去了。他说过，天亮就回来。", "二十年了，我一直给他留着门。"],
		32: ["（她在画像底下坐了一夜，一句话也没说）"],
	},
	&"matvey": {
		0: ["狼道上的狼，今年冬天多得不对劲。", "我在山上有间小屋。……很久没去了。"],
		30: ["白喉那张皮，我不要。让它在山上烂了吧。", "风口的小屋……你去了就知道了。"],
		31: ["我那间小屋……门你给带上了吧？", "二十年，我一直知道。说了，就是说他撒谎。"],
	},
	&"pasha": {
		0: ["你见过瓦西里吗？他背着我爸爸的爸爸……不对，背着一个孩子下山的！", "长大了我也要当向导。"],
	},
	&"fyodor": {
		0: ["封山了，货过不去。你要什么，挑吧。", "翻山的人留下的东西，我都收着。"],
		29: ["账我对过了。少了一个孩子，多了一个英雄。", "……这话你别跟叶菲姆说。"],
	},
	&"dasha": {
		0: ["冰里冻着什么都有。凿开看运气。", "我哥当年给商队赶骡子。……冰里没有他。还没有。"],
	},
	&"savely": {
		0: ["窑火让它们抢走了。三十年，头一回灭。", "没有炭，驿站的火塘撑不了几夜。"],
		28: ["窑又烧起来了。炭的事，你别问。"],
	},

	&"hakon": {
		0: ["港务长。港没了，名字还在。", "潮城的钟，三十年前晚了一刻。"],
		21: ["最后一行后面是空的。我抄了两遍，都是空的。"],
		22: ["钟楼上的灯，三十年没灭过。"],
		23: ["钟锤我收着。……这城里，没人再报潮了。"],
		24: ["空的。他的女儿那一夜就不在桩上。"],
		25: ["老城的街口也立着木桩。……我们献了三十年，什么都没换来。"],
	},
	&"mira": {
		0: ["……网破了，得补。", "你从海那边来？……海那边还有城吗？"],
		21: ["哈康又在翻那本册子了。别问我。"],
		24: ["长堤上的人回来了？……", "（她手里的梭子停了一下）"],
		25: ["我该去见他了。", "他还在长堤尽头等着还债。"],
	},
	&"koban": {0: ["下城捞上来的，样样都有主。认得出来的拿走，不收钱。", "……认不出来的，才卖。"]},
	&"kailo": {0: ["砸一个？海里捞上来的瓶子，封着口。", "我在等一个装着信的瓶子。"]},
	&"sag": {
		0: ["盐场三十年没开工了。锅还是热的。", "盐腌的东西不会烂。……别问腌的是什么。"],
		22: ["锅凉了。……三十年了，头一回。"],
	},
	&"nada": {
		0: ["……", "屋顶边上那些布条，是我系的。一天一根。"],
		24: ["回来的人在哭。……没回来的，我给他们也系一根。"],
	},
	&"anchor": {0: ["你从下面来的？下面是什么样的？", "我没下过屋顶。娘说潮会把人拉走。"]},
	&"lu": {0: ["礁石滩那边，潮来之前要站高。我跟你说过。", "有一天我要把船开进港。"]},
	&"rosa": {
		0: ["你看见钟楼了吗？他还在上面。", "……潮该来了。他每次都比潮早一刻敲钟。"],
		23: ["……", "那一夜的酒，是我拿上去的。"],
	},
	&"reg": {
		0: ["东家，要人吗？", "别问册子。"],
		9: ["两份价。你说我当年怎么就那么得意。"],
		18: ["人我给你备好了。"],
		19: ["天亮了。我老了，不习惯。"],
	},

	&"helda": {
		0: ["悬铁镇不留闲人，也不赶外乡人。", "炉子在山里。你听得见它喘气吗？"],
		12: ["别再问那面墙了。"],
		13: ["……", "三道风门，是上炉的人自己开的。"],
		14: ["这个月的签，我还没放回去。"],
		15: ["灰停了。我活了这么大，第一次看见天是这个颜色。", "签筒我收起来了。"],
	},
	&"tuck": {
		0: ["我敲得动矿石了！下个月我就能下矿！"],
		13: ["明天一早。我都准备好了。", "别跟我妈说我手抖。"],
		14: ["你真要去？……路上小心。"],
		15: ["我……不用去了？", "我又开始敲了。这回想敲多久敲多久。"],
		16: ["听说你在这儿，我就跟来了。我妈也知道。", "我帮薇拉姐拉风箱。"],
		18: ["你是去打它的，对吧？", "我不怕。……我就是问问。"],
		19: ["我又开始敲了。"],
	},
	&"brun": {
		0: ["矿灯、镐、工服，要什么自己挑。", "这儿的东西都实在，不实在的早烧了。"],
		12: ["别问名牌。买东西。"],
		13: ["……今天不做生意也行。"],
		15: ["灯油不涨了。也没人下矿了。"],
	},
	&"knocker": {
		0: ["一筐矿石，敲开看运气。", "这条胳膊？矿里留下的。不亏。"],
		13: ["今天不赌。", "缺胳膊的人不进签筒。你说，这条胳膊是亏了还是赚了？"],
		15: ["一筐矿石，敲开看运气。这回赌的只是石头了。"],
	},
	&"vera": {
		0: ["坩埚里的东西别碰，烫。", "矿石、宝石，都能在这儿变成更好的东西。"],
		13: ["今天炉子烧得特别旺。我不想看。"],
		15: ["坩埚还有点余温。省着用。"],
		16: ["望门堡的铁都是一千年前的。好铁。", "要铸东西，来找我。"],
		19: ["钟我留在这儿了。它比我们活得长。"],
	},
	&"ela": {
		0: ["灰大，进屋坐坐吧。", "他爹也是矿工。走得早。"],
		12: ["别问了。喝口热水吧。"],
		13: ["（她一针一针地缝那件工服，没有抬头）"],
		14: ["他今天吃了两碗。", "风门是你开的？……他还是会去的。"],
		15: ["他在家。他在家。", "（她把那件工服叠起来，压在箱子最底下）"],
	},
	&"cole": {
		0: ["过桥看铁索，别看脚下。", "下面的东西最近总在拱。"],
		11: ["吊索接上了，铁索也不晃了。"],
		13: ["今天没人过桥。"],
		15: ["灰不落了，铁索上干干净净。"],
	},
	&"jim": {
		0: ["地里有热气，用不着……嘿嘿，没人信我。", "我年轻时画过一张图。零件散了，灰雪坡一件，矿道一件……"],
		13: ["我早说过！……没人听。没人听。"],
		15: ["图！我的图！嘿嘿。"],
		16: ["这地方地缝更大！热气更足！嘿嘿。"],
	},
	&"dog": {0: ["（老狗趴着，尾巴轻轻动了一下）"]},

	&"sern": {
		0: ["门还关着。这就够了。", "你听见了吗？那不是风。"],
		16: ["望门堡好久没这么挤了。"],
		17: ["你读完了。别告诉我。"],
		18: ["……我在这儿等。"],
		19: ["门关上了。守门人可以歇歇了。", "我想去看看海。"],
	},

	&"osha": {
		0: ["断桥渡不大，但这里的人都还活着。", "四十年了。那天夜里的水声，我到现在还听得见。"],
		6: ["铃回来了，人心就定了。"],
		7: ["老贝恩肯开口了？他从来不提那几道闸。"],
		8: ["内城的路通了。我想知道陛下最后待在什么地方。"],
		9: ["别跟我提国王。"],
		10: ["河灯放下去了。今年，一盏都没有沉。"],
	},
	&"bain": {
		0: ["……修船呢。", "别问我水闸的事。"],
		7: ["钥匙沉吧？……那就对了。"],
		8: ["水退了。我听见了。", "别让我看那座城。"],
		9: ["……你走吧。别跟我说话。"],
		10: ["……（他看着水面，什么也没说）"],
		16: ["奥莎让我来的。她说，这回别转错了。"],
		19: ["……转对了。"],
	},
	&"sal": {
		0: ["水底下什么都有，就是没有活人。来看看货。", "捞上来的东西都是干净的——洗过了。"],
		8: ["水一退，内城的好东西都露出来了。可惜我这把老骨头下不去。"],
		9: ["我捞了一辈子的东西，都是那天夜里沉下去的。"],
		10: ["今年的河灯我也放了一盏。别告诉别人。"],
	},
	&"nora": {
		0: ["这水有毒，喝一口够你躺三天。解药我这儿有。"],
		8: ["水退了，毒反倒更重。烂在底下四十年的东西都翻上来了。"],
		9: ["我不问对错，我只管治病。可这一回，我没有药。"],
	},
	&"shell": {
		0: ["来，摸一个，水底捞上来的东西，开出什么全看命。", "四十年前我也有个未婚夫。呵呵，不说了。"],
		9: ["我早说过，贝壳听得见水底的声音。"],
	},
	&"cam": {
		0: ["王城卫队，第三营。就剩我一个了。", "这杆枪锈了。人也锈了。"],
		9: ["我站了一辈子岗。站的是这种人的岗。"],
		10: ["换岗了。……都换岗了。"],
	},
	&"lin": {
		0: ["要去河滩？沿栈桥一直往北。", "我撑了十年船，水里的东西我比你清楚：看见冒泡就跑。"],
		6: ["过了泥沟就是外城废街。旧闸房在外城的尽头。"],
		7: ["运河区的桥都断了，走岸边。第二道闸在最里头，第三道在王城水道。"],
		8: ["内城从王城水道的尽头进。退了水的王城，我也没见过。"],
		9: ["王宫就在内城后面，骨门在最里面。"],
		10: ["水干净多了。"],
	},
	&"biao": {0: ["我钓到过一只骨头手！真的！", "冰窖里真的有大鱼！冻得比我还硬！"]},
	&"tos": {
		0: ["今晚水面太静了。", "我守着灯。灯灭了，就喊人。"],
		6: ["铃回来了。今晚我能眯一会儿。"],
		9: ["我守了一辈子夜，守的是什么呢。"],
	},
	&"lia": {
		1: ["格雷戈在村子东北边守夜，他知道墓地的事。"],
		2: ["艾琳好像在找你，她的笔记丢了。"],
		4: ["越往深处，敌人的火焰、冰霜和雷电就越凶。注意你的抗性。",
			"塞拉菲娜就在圣堂里。不管她变成了什么，她都曾经是我们的会长。"],
		5: ["会长她……最后说了什么？", "沉没的王城……第二重封印。",
			"你要去沉没的王城？……愿银誓之光与你同在。"],
		15: ["我把修女会的旧书都带来了。有几页被人撕了。", "我走了很远的路。你走得更远。"],
		17: ["……让我想一想。"],
		18: ["不管你怎么决定，我都替你祈祷。"],
		19: ["钟声……她听见了吧。"],
	},
	&"gregor": {
		0: ["出了村口就是血色荒野，小鬼成群结队的。", "要是被一大群围住，别站着挨打——用重击把它们砸开。"],
		2: ["地下墓穴里的东西比墓地还难缠，带够药水。"],
		4: ["修道院的钟已经三个月没响过了。……去吧，外乡人。"],
		5: ["会长倒下了？……好。今晚我替奥德和沃伦多喝一杯。"],
	},
	&"mara": {
		0: ["又来了？药水、底材，要什么自己挑。", "钱不够就把背包里的破烂卖给我，价钱嘛……别指望太多。"],
		2: ["听说你要一把两个孔的家伙？我给你留了一把，就在货架上。"],
	},
	&"eileen": {
		0: ["符文、宝石、精华，都能在这里变成更好的东西。"],
		3: ["打孔、重铸、附魔，随时来找我。材料不够就去墓穴里多转转。"],
	},
	&"kuber": {
		0: ["来试试手气？金币换装备，开出什么全看命。"],
	},
	&"bella": {
		0: ["他说去荒野砍柴，天黑前就回来……"],
		1: ["我会好好活下去的。丹也希望这样。"],
	},
	&"tim": {
		0: ["那些小鬼一直在念叨“修道院”“修道院”……它们是从那边来的吗？",
			"玛拉师傅说，等我能自己扛动一箱药水，就教我算账。"],
	},
	&"pip": {
		0: ["你好高！你是从雪山上来的吗？"],
		2: ["晚上有好多蝙蝠从墓穴那边飞过来！布兰说它们咬羊！"],
		3: ["我看见钟楼上有人影！真的！洛温不信我。"],
		5: ["坏女王被打败了！我长大也要像你一样厉害！"],
	},
	&"rowan": {
		0: ["坐下听首歌吗？可惜我的歌都只写了一半。"],
		5: ["你知道沉没的王城吗？传说那里的国王，和城一起沉到了水底……",
			"等你回来，我再把后半段唱给你听。"],
		8: ["我唱了半辈子的城，今天才亲眼看见。"],
		9: ["……那首歌，我不唱了。"],
		10: ["等我想好了，再唱给你听。"],
		11: ["我问塔克，你们为什么不走。他说，走去哪儿？"],
		12: ["灰雪落在本子上，字就看不清了。"],
		13: ["以前我以为，最坏的是瞒着。"],
		14: ["全镇都知道。全镇都去了。我一个字也写不下去。"],
		15: ["这一回写好了，只有一句：灰停了。"],
		16: ["到这儿，歌就差最后一段了。"],
		18: ["最后一句我知道是谁了。你得回来，我才写得完。"],
		19: ["你听过了。这回一个字都没错。"],
	},
	&"bran": {
		0: ["村口我守着，放心出去。", "荒野里的小鬼越来越多了。"],
		1: ["獠牙死了？好样的。这几天总算能睡个整觉。"],
		4: ["修道院那边……你真要进去？"],
	},
	&"tomas": {
		0: ["出了村往北就是血色荒野。小心别被围住。"],
		1: ["墓地在丘陵后面。那边的死人不肯安分。"],
		2: ["地下墓穴的入口在沼泽那头。听说下面有个很大的东西。"],
		3: ["过了墓穴，就是修道院的外庭了。"],
		5: ["往南的路通了。听说你要去沉没的王城？"],
	},
	&"hob": {
		0: ["今年的收成全毁了，地里全是小鬼的脚印。"],
		3: ["那个外乡人的事，谢谢你。……唉，挖什么不好，挖死人的东西。"],
	},
}


const IDLE_IF := {
	&"helda": [
		[{"stage": 15, "not_flag": "bellows_done"}, ["柴不够烧一个冬天。可是不会有人再走进去了。"]],
		[{"stage": 15, "flag": "bellows_done"}, ["风箱在转。镇子是暖的，炉子是冷的。我还没习惯。"]],
	],
	&"tuck": [
		[{"stage": 15, "before": 16, "not_flag": "bellows_done"}, ["今天轮到我砍柴。我不冷！"]],
		[{"stage": 15, "before": 16, "flag": "bellows_done"}, ["吉姆说要收我当徒弟。修风箱，不下矿。"]],
	],
	&"vera": [
		[{"stage": 15, "before": 16, "flag": "bellows_done"}, ["风箱比炉子省心。不用喂。"]],
	],
	&"jim": [
		[{"stage": 15, "before": 16, "not_flag": "bellows_done"}, ["图！我的图！零件还差几件呢，嘿嘿。"]],
		[{"stage": 15, "before": 16, "flag": "bellows_done"}, ["……转起来了。你看见没有。转起来了。"]],
	],
}


const STORIES := {

	&"wend": [
		{"id": "slate", "if": {"tier_open": 4}, "lines": [
			"我叫温德。望门堡刻碑的。",
			"三十九代守门人，一千一百多个名字，都是我家刻的。我爷爷刻，我爹刻，我刻。一个都没刻错。",
			"刻了一辈子死人的名字。",
			"你从深渊里上来，是活着上来的。……我想刻一回活人的。",
			"你下到第几层，我就刻到第几层。石板背着走，你在哪下去，我在哪等。"]},
		{"id": "wall", "if": {"abyss": 3}, "lines": [
			"堡里那面墙你看见过吧。从下往上刻，最上面一排是瑟恩的爹。",
			"最上面那一排，还空着十一格。",
			"瑟恩不让刻。他说，没有尸首就不刻。",
			"我每年去把那十一格擦一遍。空着的地方，也会落灰。"]},
		{"id": "ina", "if": {"abyss": 10}, "lines": [
			"我有个女儿，叫伊娜。",
			"该她接这把凿子了。她说：“我不想一辈子刻死人的名字。”",
			"那年她十九，背着包往南走了。我没送。我在墙底下刻一个老守门人的生卒，刻了一整天。",
			"二十二年了。没有信。",
			"……她说得对。刻了一辈子，我刻得最好的，是死人。"]},
		{"id": "blank", "if": {"abyss": 20}, "lines": [
			"包袱里还有一块石板，你看见了，是空的。",
			"给伊娜留的。她回来那天，我刻两个字：回来了。",
			"我先练过了，在废石头上练了好几百遍。“回”字最难，四个角要方。",
			"手开始抖了。前年刻的守门人，“瑟”字最后一笔歪了一点。瑟恩没说，我自己看得出来。",
			"得趁手还稳。……你往下走，我练字。"]},
		{"id": "full", "if": {"abyss": 30}, "lines": [
			"第三十层。",
			"石板刻满了。我从没刻满过一块活人的石板。",
			"下面还有没有，我不知道。你也不用告诉我。",
			"……昨天我把那块空的拿出来，先刻了一个“回”字。",
			"剩下一个字，等她。"]},
	],

	&"yefim": [
		{"id": "portrait", "lines": [
			"墙上的画像，是我挂的。冬至那天，全驿站的人给他敬一碗酒，也是我办的。",
			"翻山的人走之前，都要摸一下画像的框子。摸过了，脚底下就有劲。",
			"驿站要一个英雄。……有他在墙上，人才敢往山上走。"]},
		{"id": "door", "if": {"stage": 29}, "lines": [
			"那一夜，门是我开的。他倒在门槛上，背上捆着一个孩子。",
			"我把他拖进来。他的衣裳……是干的。",
			"拼过命的人，衣裳不是那样的。我那时候就觉得不对。",
			"可是孩子活着。孩子活着，就够了。"]},
		{"id": "hero", "if": {"stage": 31}, "lines": [
			"柴一根没少。我心里早就知道了。",
			"二十年，我把画像擦得干干净净，蜡烛一根没断过。",
			"我不是在敬他。我是在压着那一夜。……压得越亮，越没人去掀。"]},
		{"id": "mark", "if": {"stage": 33}, "lines": [
			"画像摘了。墙上那一块，比别处白。",
			"有人说刷一刷就看不出来了。我不刷。",
			"翻山的人该知道，这里挂过什么，又为什么摘了。"]},
		{"id": "spring", "if": {"stage": 33, "flag": "signposts_done"}, "lines": [
			"四根路标都立回去了。",
			"开春头一支商队，说好了让格里沙领路。他说，走在最前面，腰上不挂铃。",
			"……他说，要回头看得见后面每一个人。"]},
	],
	&"grisha": [
		{"id": "hearth", "lines": [
			"火塘我守了快二十年。打我记事起，就是我添柴。",
			"叶菲姆说，这火是给山上的人留的。灭了，山上的人就找不着路。",
			"……我不知道山上还有谁。我就是添柴。"]},
		{"id": "wipe", "if": {"stage": 29}, "lines": [
			"画像是我擦的。每天一遍。",
			"他在驿站的那些年，从来不看我。我一进屋，他就出去劈柴。",
			"别人都说他是不好意思。……我那时候也是这么想的。"]},
		{"id": "name", "if": {"stage": 32}, "lines": [
			"我叫格里沙。这个名字，是我娘起的。",
			"二十年我没跟人说。他救了我，驿站也要一个救人的英雄。",
			"我一说，两样就都没了。",
			"……可那一屋子人，没有人替他们说。"]},
		{"id": "carried", "if": {"stage": 33}, "lines": [
			"他最后看见我，说：你长这么大了。",
			"我背上的那捆柴，是我这辈子背过最轻的东西。",
			"火塘我还守着。现在，它就只是一个火塘。"]},
		{"id": "lead", "if": {"stage": 33, "flag": "signposts_done"}, "lines": [
			"开春我领路。叶菲姆跟你说了吧。",
			"他立的路标，我一根一根摸过。往上、绕湖走、起风了躲到这后面来。",
			"他会领路。……他只是那一夜没有回头。我会回头的。"]},
	],
	&"olga": [
		{"id": "door", "lines": [
			"我给他留着门。门闩不插，二十年了。",
			"他说过，天亮就回来。他领路的时候，从来没误过一回天亮。",
			"夜里风一吹，门就响。……我就起来看一眼。"]},
		{"id": "toast", "if": {"stage": 29}, "lines": [
			"冬至那碗酒，他自己从来不喝。",
			"每年他都端起来，倒在门外的雪里，说：给山上的。",
			"我以为他是在敬山神。"]},
		{"id": "night", "if": {"stage": 32}, "lines": [
			"格里沙说完那一夜，我在画像底下坐了一宿。",
			"我想的不是他。我想的是那间屋子里，等着他回去的那些人。",
			"……他们等了二十年。我也等了二十年。我们等的是同一个人。"]},
		{"id": "bell", "if": {"q": &"guide_bell", "is": "done"}, "lines": [
			"铃我挂在门口了。绳子换了一根新的。",
			"风一吹，它就响。以前我一听见门响就起来。",
			"现在听见铃响，我就知道，是风。"]},
		{"id": "latch", "if": {"stage": 33}, "lines": [
			"今晚我把门闩插上了。",
			"……插上的时候，手不抖。我还以为会抖。"]},
	],
	&"matvey": [
		{"id": "wolves", "lines": [
			"我打了一辈子猎。狼道上的狼，我认得每一窝。",
			"今年冬天的狼不对。它们不躲火，跟着人走。",
			"二十年前那个冬天，它们也是这样。"]},
		{"id": "whitethroat", "if": {"stage": 30}, "lines": [
			"白喉那年还是只半大的狼。它跟在商队后面，跟了三天。",
			"后来商队没了，它就在山上住下了。冻湖边上，避风屋底下，哪儿都有它的脚印。",
			"……它在等商队出来。跟我一样，等了二十年。"]},
		{"id": "cabin", "if": {"stage": 31}, "lines": [
			"那间小屋是我盖的，给翻山的人避风。每年封山前，我把柴码满了才下山。",
			"那年开春我上去，门是冻着的，柴是满的。",
			"我在门口站了一会儿，把门又带上了。二十年没跟人说。"]},
		{"id": "cave", "if": {"q": &"snare", "is": "done"}, "lines": [
			"那一夜我要是从洞里出去喊一声，他就会停下。",
			"他停下了，我们两个人背着柴上山，也许还来得及。",
			"……也许来不及。我一直拿这个“也许”当被子盖。"]},
		{"id": "open", "if": {"stage": 33}, "lines": [
			"开春我上山去，把小屋的门敞开，柴码好。",
			"门就不关了。谁都能进去。"]},
	],
	&"pasha": [
		{"id": "story", "lines": [
			"我给你讲瓦西里的故事！那一夜风雪可大了，他一个人去拿柴，路上救了一个孩子……",
			"……然后他背着孩子打跑了一百只狼！",
			"叶菲姆说没有一百只。可是我觉得有。"]},
		{"id": "bell", "if": {"stage": 29}, "lines": [
			"我在练当向导。你看，这是我的铃。",
			"（腰上拴着一只锅盖，一走就哐哐响）",
			"向导走在前面，后面的人听着铃，就不会丢。一个都不会丢。"]},
		{"id": "ask", "if": {"stage": 33}, "lines": [
			"大人们都在说他。有人哭，有人骂。",
			"……他不是英雄吗？",
			"（他把腰上的锅盖解了下来，又拴了回去）"]},
		{"id": "post", "if": {"stage": 33, "flag": "signposts_done"}, "lines": [
			"格里沙说，等我长大了，跟着商队走一趟，就教我认路标。",
			"他说，当向导，最要紧的不是走得快。",
			"是回头。我记住了。"]},
	],
	&"fyodor": [
		{"id": "goods", "lines": [
			"我原来跑山两边的货。这边的皮子过去，那边的盐过来。",
			"封山以后，我就困在这边了。货担子挂在墙上，二十年没下来过。",
			"翻山的人留下的东西，我收着，也卖。……总得有人记着他们带过什么。"]},
		{"id": "debt", "if": {"stage": 29}, "lines": [
			"我欠卡缅一笔钱。那趟货，是赊他的。",
			"商队回不来的消息传下山，我头一个念头是：不用还了。",
			"……那天晚上我喝醉了。醒过来，我一辈子都记得那个念头。"]},
		{"id": "pack", "if": {"flag": "signposts_done"}, "lines": [
			"货担子我取下来了。皮带子霉了，换一根就成。",
			"开春翻过去，我把那笔钱还给卡缅家里。他有个闺女，在山那边。",
			"……她要是不收，我就站在门口不走。"]},
	],
	&"dasha": [
		{"id": "ice", "lines": [
			"冰里冻着什么都有。靴子、钱袋、锅、骡子的铃铛。",
			"我力气大，一凿子下去就是一道缝。凿开看运气。",
			"我在找一样东西。……还没凿到。"]},
		{"id": "brother", "if": {"stage": 29}, "lines": [
			"我哥那年十七，给商队赶骡子。赶到山那边，工钱够给娘买一头奶羊。",
			"费多尔给我看了账本。上面有他：“赶骡人，工钱付一半，余款到了再付。”",
			"没到。……一半的工钱，娘拿去买了一口锅。"]},
		{"id": "mules", "if": {"q": &"ice_people", "is": "done"}, "lines": [
			"他说，骡子都赶到了。他说他没往回走。",
			"他是想让我知道，他没丢下骡子。",
			"……傻子。我不要骡子。我要他往回走。"]},
		{"id": "chisel", "if": {"stage": 33}, "lines": [
			"凿子我还用。冰里还冻着别人家的东西。",
			"凿出来认得出主人的，我就送去。认不出来的，摆在门口。",
			"总有人认得的。"]},
	],
	&"savely": [
		{"id": "kiln", "lines": [
			"窑火三十年没灭过。我爹点的，我接着烧。",
			"炭要闷着烧。火大了成灰，火小了不透。",
			"……人也一样。"]},
		{"id": "half", "if": {"stage": 28}, "lines": [
			"那年冬天，商队的柴是我卖的。",
			"他们说要十捆。我收了十捆的钱，装了五捆。底下五捆，是空架子。",
			"雪那么大，谁会翻开看。……我想，到了山那边，谁还记得我。"]},
		{"id": "fetch", "if": {"stage": 31}, "lines": [
			"柴要是够，他们就不用在避风屋里等。",
			"向导也就不用下山去“拿柴”。",
			"……那句谎话，有一半是我的。"]},
		{"id": "load", "if": {"stage": 33}, "lines": [
			"我烧了一窑最好的炭，背上山去了。",
			"屋里已经没有人了。我还是把炭码在火塘边上。",
			"十捆。一捆都不少。"]},
	],

	&"hakon": [
		{"id": "table", "lines": [
			"潮汐表。每天一张，三十年，一天没落下。",
			"港里没有船了。表还是要写。潮几点来、几点退，写清楚，贴在钟楼底下。",
			"没有人看。……写的时候，我就觉得城还在。"]},
		{"id": "copy", "if": {"stage": 21}, "lines": [
			"名册上的字，都是我抄的。",
			"每逢大潮，城主念一个名字，我抄一个名字。三十年，一百二十多个。",
			"抄得多了，就记住了。谁家的门朝东，谁家的孩子几岁。抄的时候不能抖，抖了字就难看。"]},
		{"id": "last_line", "if": {"stage": 24}, "lines": [
			"最后一行，“米拉”，也是我抄的。",
			"那天我写到“米”字，手就停不下来地抖。最后一笔，是第二天早上补的。",
			"她小时候，字是我教的。……我自己的字，我认得出来。"]},
		{"id": "stop", "if": {"stage": 26}, "lines": [
			"潮汐表我写到今天。",
			"潮停在半腰，不涨了。明天的表，不用写了。",
			"……我还是会去钟楼底下站一会儿。站惯了。"]},
	],
	&"mira": [
		{"id": "nets", "lines": [
			"网破了，就得补。",
			"没有船。补好了也没人用。……手闲着，人就会想事。",
			"你从海那边来？海那边的网，也是这么补的吗？"]},
		{"id": "lord", "if": {"stage": 22}, "lines": [
			"城主？……他是个好人吧。每一个名字，他都去那家门口站一会儿。",
			"站一会儿有什么用。",
			"（梭子停了一下，又接着动）"]},
		{"id": "nook", "if": {"stage": 25}, "lines": [
			"暗格里很黑。我带了一张网进去，摸着补。",
			"一个结，一个结。补到第三百个结，听见外面念我的名字。",
			"我想，名字念过了，桩是空的，他要怎么办。……我就推开门，自己走了出去。"]},
		{"id": "roll", "if": {"stage": 26}, "lines": [
			"名册我扔进海里了。",
			"它漂了一会儿，没沉。潮把它带走了。",
			"……这张网补好了。你说，会有船吗？"]},
	],
	&"nada": [
		{"id": "strips", "lines": [
			"屋顶边上那些布条，是我系的。一天一根。",
			"小锚帮我数过，数到一千就数乱了。",
			"风一吹，都朝海那边飘。"]},
		{"id": "knot", "if": {"stage": 22}, "lines": [
			"他会打结。打的是船上的结，老鲁教的。",
			"绑东西，解不开；要解，一拉就开。",
			"他说，结要打得让该解的人解得开。"]},
		{"id": "back", "if": {"stage": 24}, "lines": [
			"回来的人在哭。抱着家里人，哭得说不出话。",
			"没回来的，我也给他们系了一根。",
			"今天系了好几根。手有点抖。"]},
	],
	&"anchor": [
		{"id": "down", "lines": [
			"你从下面上来的？下面是什么样的？有路吗？有树吗？",
			"娘说潮会把人拉走。可是你没被拉走。",
			"真的吗？下面的房子都还在？"]},
		{"id": "map", "if": {"stage": 23}, "lines": [
			"给你看，我画的下城。这是钟楼，这是渔市，这是城主府。",
			"都是听大人说的。……你走过，你说，哪里画错了？",
			"啊，渔市在河那边？我再改。"]},
		{"id": "mud", "if": {"stage": 26}, "lines": [
			"我下去了！踩到泥了！",
			"泥是凉的，会往脚指头缝里钻。",
			"我的地图画错了好多。……没关系，我现在可以照着走一遍了。"]},
	],
	&"lu": [
		{"id": "tide", "lines": [
			"潮来之前，要站高。这话我跟每个人都说。",
			"我撑了一辈子船。看潮，比看天准。",
			"有一天我要把船开进港。……先得有船。"]},
		{"id": "lot_boat", "if": {"stage": 22}, "lines": [
			"运签船，是我撑的。",
			"每逢大潮，一船一个人，送到长堤尽头。我撑船，他们坐着，一路都不说话。",
			"二十年。我记得每一个人坐在哪个位子上。"]},
		{"id": "seats", "if": {"stage": 24}, "lines": [
			"你去过沉船墓地了，看见那条船了吧。",
			"座位上的日期，是我刻的。一个人一个座位，刻一个日期。",
			"……刻满了，我就不撑了。船也搁浅了。"]},
		{"id": "anchor_up", "if": {"flag": "boat_done"}, "lines": [
			"船好了。龙骨是我的那条，帆是渔市的，绳子是长堤上的，罗盘是守塔人的。",
			"这一回，船上的人想去哪儿，就去哪儿。",
			"起锚的时候，我带上小锚。答应过他的。"]},
	],
	&"rosa": [
		{"id": "tower", "lines": [
			"他每次都比潮早一刻敲钟。一刻，不多不少。",
			"全城的人听见钟就上楼。他说，晚一点都不行。",
			"……潮该来了。"]},
		{"id": "wine", "if": {"stage": 23}, "lines": [
			"那一夜的酒，是我拿上去的。",
			"他说他想晚一点敲。我知道他想干什么。我把酒给他，下了楼，没回头。",
			"我也想让城主尝一尝。……我也有份。"]},
		{"id": "letter", "if": {"q": &"bottles", "is": "done"}, "lines": [
			"凯洛把瓶子给我了。是小海的字。",
			"“你别敲钟。你一敲，大家就都知道了。”",
			"他不想让他爹难做。……他到最后，还在替他爹想。"]},
	],
	&"koban": [
		{"id": "owned", "lines": [
			"下城捞上来的东西，样样都有主。",
			"认得出来的，拿走，不收钱。认不出来的，才卖。",
			"讲价？讲吧。卖的那些，主人不会来跟我讲价了。"]},
		{"id": "box", "if": {"stage": 22}, "lines": [
			"我床底下有一只箱子。装的都是认不出主人的东西。",
			"一只鞋，一个顶针，一串钥匙。……我翻过名册，大概知道是谁的。",
			"知道了，也没人可以还。"]},
		{"id": "portrait", "if": {"stage": 25}, "lines": [
			"城主府里捞出来一幅画。一家三口。",
			"母亲的脸泡掉了。城主和小姑娘还看得清。",
			"我拿给米拉看了。她看了很久，说，留着吧。"]},
	],
	&"kailo": [
		{"id": "bottles", "lines": [
			"砸一个？海里捞上来的瓶子，封着口。",
			"里面有的是信，有的是沙，有的是别人赌输了的东西。",
			"我在等一个装着信的瓶子。……砸你的吧。"]},
		{"id": "brother", "if": {"stage": 22}, "lines": [
			"我哥坐船出海了。淹城的前一年。",
			"他说，到了地方就写信，装在瓶子里漂回来。",
			"三十年。海那么大，漂得慢。"]},
		{"id": "schedule", "if": {"stage": 24}, "lines": [
			"老鲁跟我说了。那一年，运签船改了船期。",
			"出海的船，那个月没走。我哥……上的是哪条船，我其实知道。",
			"……砸一个？我请你。"]},
	],
	&"sag": [
		{"id": "salt", "lines": [
			"盐腌的东西不会烂。熬盐、腌鱼，四十年。",
			"卤水要看火候。火大了苦，火小了不结。",
			"盐场的锅还是热的。……我不去看它。"]},
		{"id": "sister", "if": {"stage": 22}, "lines": [
			"盐婆是我姐姐。",
			"献祭开始以后，她说，海要的人，不能烂着给。她就把他们腌在池子里。",
			"我劝过。她说，我们是熬盐的，只会这个。"]},
		{"id": "first", "if": {"heard": "sag:sister"}, "lines": [
			"第一个被腌的人，是我抬进池子的。",
			"那时候我想，她说得对，总比烂在桩上好。",
			"锅凉了。……三十年了，我头一回睡着。"]},
	],

	&"reg": [
		{"id": "rules", "lines": [
			"要人？坐。雇人之前先听规矩，我这儿的规矩比价钱贵。",
			"一，钱先付。二，我的人只听东家一个人的，别人喊破嗓子也没用。",
			"三，人倒在外头了，回来告诉我一声。我让人去抬，抬人的钱另算。",
			"别嫌贵。我这把年纪，吃不了几口饭。这钱有去处。",
			"至于什么去处，那是第四条规矩：东家别问。"]},
		{"id": "red", "lines": [
			"看我这身红？早洗褪了。原来比这红。",
			"四十多年前拉队伍的时候，穷，买不起军服。就在集上买了一匹染坏的红布，便宜。",
			"六十三个人，一人撕一条，系在胳膊上。别人管我们叫红带子。",
			"后来有钱了，也没人肯换。打起来一抬头，看见一片红，就知道自己不是一个人。",
			"现在我雇出去的人，我也给一条。他们不知道是什么意思，就知道不系不给工钱。"]},
		{"id": "book", "if": {"stage": 1}, "lines": [
			"别盯着这本册子看。不是账本。……也算是账本。",
			"花名册。红带子六十三个人，一个不少，全在上头。",
			"每个名字后面划了一道一道的，一年一道。有的已经划到四十了。",
			"队伍呢？散了。四十年前就散了。当兵的，挣够了就回家，很平常。",
			"东家还有事吗？没事我算账了。"]},
		{"id": "hands", "if": {"stage": 3}, "lines": [
			"这条腿？下雨前一天准疼，比神婆灵。所以我现在只管雇，不上阵。",
			"挑人的时候我只看一样：手。",
			"手上没茧的不要。手上全是茧、一点都不抖的，也不要。",
			"一点都不抖，那是还没怕过。没怕过的人，第一次怕的时候就把你扔下跑了。",
			"要挑手有点抖、还肯站着的。我送出去的都是这种。你用着就知道了。"]},
		{"id": "north", "if": {"stage": 5}, "lines": [
			"灰石村这边的事办完了，我也该往北走了。",
			"别多想，不是跟着你。这条路我走了四十年：灰石村、断桥渡、悬铁镇、望门堡，一年一趟。",
			"册子上的人，家都散在这条路上。我顺路去看看。",
			"都是些老人了。去了也没什么事，喝口水，放点东西就走。",
			"你要往北，正好。这世道，一路上有个花钱雇人的，我也饿不着。"]},
		{"id": "wall", "if": {"stage": 6}, "lines": [
			"东家，你见过一辈子谈得最好的一笔生意长什么样吗？我见过。",
			"四十年前，王城。第三营下午要调走，外城墙空了，城防官要人顶一夜。",
			"他开价一份，我张嘴就要两份。他连还价都没还，当场签字。",
			"我回去跟弟兄们说，干一夜，拿两个月的钱。他们把我抛起来，差点把我摔死。",
			"交接的时候，第三营一个十九岁的小兵把岗牌递给我，说：叔，东头台阶有一级是松的，夜里留神。",
			"多好的一笔生意啊。……今天不说了，我腿疼。"]},
		{"id": "counting", "if": {"stage": 9}, "lines": [
			"你听说了？闸是有人奉命开的。整个断桥渡都在说这个。",
			"那你就知道他为什么连价都不还了。那一夜顶的不是敌人，是水。花两份钱，买六十三个人站在墙上，别让外城看出不对。",
			"傍晚我去内城领钱。尾款要队长亲自领，这是规矩。我定的规矩。",
			"我在账房数钱。数了两遍，六十三份，一个子儿不少。账房先生一直看窗外，他跟我说：今晚别回墙上了。",
			"我骂他想赖账。等我走到桥上，水已经下来了。外城的墙，一眨眼就没了。",
			"我抱着钱袋往内城上爬，腿就是那时候砸的。有人从我身边冲过去，冲我喊。我没松手。……我说的是钱袋。"]},
		{"id": "letters", "if": {"stage": 10}, "lines": [
			"第二年我去报丧。六十三家，一家一家去。头一家是伦尼家。",
			"他妈在门口晒豆子。看见我，站起来，手在围裙上擦了又擦。",
			"我这张嘴能跟城防官要两份价，那天张不开。我说：伦尼托我捎钱回来。他在南边，升了。",
			"她问胖了没有。我说胖了。回去我就坐下来，替伦尼写了第一封信。",
			"四十年了。六十三家，一年一封，连信带钱。名字后面那一道一道，划的就是这个。",
			"断桥渡那些没寄出去的信，我听说了。送那些信的人，送的是真的。我写的，都是假的。"]},
		{"id": "south", "if": {"stage": 13}, "lines": [
			"悬铁镇有一面墙，挂名牌的。我去看了，站了半天。",
			"那些人家里知道。知道了，能哭一场，哭完过日子。我也说不清哪个好。",
			"册子上第四十一号是这儿的人，叫奥托。他家去年来了回信，是他弟弟托人写的。",
			"信上说：哥，南边还招人吗？这个月的签快轮到我家了。让我也去南边吧。",
			"我坐了一宿，回了四个字：南边不招。",
			"四十年，两千多封假信。就这四个字，我写的时候手抖了。"]},
		{"id": "renny", "if": {"stage": 18}, "lines": [
			"今年的信送完了。伦尼他妈走了，九十一。",
			"邻居把我叫住，交给我一只匣子。四十封信，一封没拆。",
			"伦尼不会写字。走的那年，连自己的名字都是我手把手教的。她是他妈，她能不知道？",
			"她托邻居带了句话：告诉那个写信的，字写得不错。钱不用再寄了。你也该回家了。",
			"四十年。她就这么看着我演。每年还给我倒水。",
			"……东家，外头要塌了是不是？我这把年纪也不怕塌。你去吧，人我给你备好。"]},
		{"id": "settled", "if": {"stage": 19}, "lines": [
			"今年开始，我不写了。还活着的那几家，我一家一家去说。晚了四十年，该挨的骂我挨。",
			"册子没烧。前些天我拿去断桥渡，给一个老兵看。他每天早上点名，嗓子还在。",
			"他一个一个念，念一个，自己答一声：在。六十三个，念得比我好。",
			"最后一页我给你留了一行，东家。不欠什么，我就是写上。",
			"总得有人知道，这世上有人雇了我的人，又把人带回来了。"]},
	],

	&"lia": [
		{"id": "bread", "if": {"before": 15}, "lines": [
			"以前每到第七天，修道院都烤一炉面包，送到灰石村来。",
			"提篮子的是我。从修道院走下来要走一上午，篮子比我还沉。",
			"我认得村里的每一扇门。霍布家的门要先敲两下再踢一下，贝拉家的门从来不锁。",
			"皮普每回都在村口等，面包还没放下，他先把最上面那块掰走了。",
			"……三个月了，没有人再提着篮子下山。我想，村里人大概也还在等。"]},
		{"id": "came_down", "if": {"before": 15}, "lines": [
			"我是从修道院逃下来的。那天夜里的事……我现在还不想说。",
			"走到灰石村的时候，我跑丢了一只鞋。玛拉什么也没问，把店后面的储藏间腾给了我。",
			"格雷戈在我门口守了三夜。他不说，我也知道。",
			"姐妹们教过我：受了人的恩，要记在心里，不要挂在嘴上。",
			"所以我只跟你说。……别告诉他们我说过。"]},
		{"id": "sack", "if": {"stage": 1}, "lines": [
			"你知道我是怎么到修道院的吗？",
			"十七年前的冬天，有人把我塞在一只粮袋里，放在修道院门口。",
			"第二天早上，会长出门扫雪，差一点一脚踩上去。",
			"她说我那时候不哭，就睁着眼睛看她。所以她给我起名叫莉娅，在古话里是“看着”的意思。",
			"我没有姓。修道院就是我的姓。"]},
		{"id": "bell", "if": {"stage": 2}, "lines": [
			"我最想做的事，是当敲钟人。",
			"敲钟的是玛尔塔修女，她的胳膊比格雷戈还粗。我每天跟在她后面，帮她数钟声。",
			"黄昏敲七下，第七下要最重。她说，那一下是敲给地底下听的。",
			"她答应我，等我能一个人拉动钟绳，就让我敲。",
			"……我那时候，还差一点点。"]},
		{"id": "seraphina", "if": {"stage": 3}, "lines": [
			"会长以前不是那样的。",
			"冬天她把自己的毯子给新来的修女，自己裹着祭披睡。",
			"她教我认字，用的是封印下面的旧碑文。她说，认得这些字的人，就不会怕它们。",
			"银誓的意思是：发过的誓，要像银子一样，越擦越亮。",
			"我到现在都不明白，那样的人怎么会变。"]},
		{"id": "oath", "if": {"stage": 3}, "lines": [
			"修女会是一千年前建起来的。修道院底下压着一样东西，我们叫它血之封印。",
			"每一任会长接任的那天，都要跪在封印前发誓：只要她还活着，封印就在。",
			"我一直以为，那只是一句誓词。"]},
		{"id": "night", "if": {"stage": 4}, "lines": [
			"那天夜里我是怎么跑出来的，我一直没告诉别人。",
			"钟没有响。姐妹们站在院子里，一动不动，像在听什么。我什么也没听见。",
			"我躲在柴房里，一直躲到半夜。后来，侧门开了。",
			"开门的是会长。她两只手上全是血，看着我，只说了一个字：跑。",
			"我就跑。跑丢了一只鞋，一直跑到灰石村。",
			"……我不知道那是不是我做的梦。如果不是梦，她那时候还认得我。"]},
		{"id": "rope", "if": {"stage": 5}, "lines": [
			"会长倒下的时候……有没有说起我？",
			"……没关系，你不用骗我。",
			"我打算回修道院，把钟楼收拾干净。玛尔塔修女不在了，总得有人敲。",
			"面包我也接着烤。每到第七天，我还提着篮子下山。",
			"我现在，大概能一个人拉动钟绳了。"]},
		{"id": "books", "if": {"stage": 15}, "lines": [
			"你也到了这里。……我就知道你会到。",
			"修道院烧剩的书，我都背来了。十七本，压得我肩膀到现在还疼。",
			"有几页被人撕掉了。撕得很整齐，像是很早很早以前就撕了。",
			"我想知道，是谁不想让我们看见那几页。"]},
		{"id": "knew", "if": {"stage": 18}, "lines": [
			"我在想会长。",
			"她发过誓：只要她活着，封印就在。她是不是一直都知道，活着本身就是封印？",
			"如果她知道……那她堕落的时候，心里想的是什么？",
			"……对不起。你要去的地方，不该带着我的问题去。"]},
		{"id": "seventh", "if": {"stage": 19}, "lines": [
			"钟声……你听见了吗？那是我拉的绳。一个人拉动的。",
			"玛尔塔修女要是看见，准会说我拉得太急。",
			"我要回修道院了。以后每天黄昏，我都敲七下。",
			"第七下最重。……现在我知道，那一下是敲给谁听的了。"]},
	],
	&"gregor": [
		{"id": "tusk", "if": {"q": &"tusk", "is": "active"}, "lines": [
			"獠牙？荒野里的小鬼怕它，比怕我们还怕。",
			"它一吼，整窝的小鬼都扑上来。先清小的，别让人围住。",
			"……打仗都是这个道理：别让人围住。"]},
		{"id": "intro", "lines": [
			"格雷戈。当过兵，现在守夜。",
			"白天？白天我睡不着。晚上也睡不着。干脆守夜，还能拿份工钱。",
			"这村子的晚上我守了二十年。哪棵树后头藏着什么，我闭着眼都知道。"]},
		{"id": "lamps", "lines": [
			"守夜的人，知道每家的灯什么时候灭。",
			"贝拉家的最晚。织机响到半夜，咔嗒，咔嗒。",
			"艾琳那盏，有时候亮到天亮。看什么书，我不问。",
			"霍布不点灯。半夜蹲在地头，跟那棵枯树说话。我装没看见。",
			"我自己？不点。守夜的人点了灯，就看不见黑的地方了。"]},
		{"id": "pass", "if": {"stage": 1}, "lines": [
			"我年轻时在北边的山口当兵，跟着沃伦队长。",
			"那年冬天，山上下来一群东西。不是人，也不是狼。",
			"队长替我挡了一刀，我活下来了。村里人都这么说。",
			"他们说得对。他是替我挡了一刀。",
			"……别的，下回再说。"]},
		{"id": "ode", "if": {"stage": 2}, "lines": [
			"奥德是我在这村子里唯一的朋友。",
			"每年山口出事的那一夜，我俩在墓地门口喝一坛酒。他敬他的死人，我敬我的。",
			"他说，死人比活人好伺候。你给他们扫干净，他们就安安静静地躺着。",
			"……谁知道最后不安静的，是他自己。",
			"谢谢你让他歇了。今年那坛酒，我一个人喝。"]},
		{"id": "fled", "if": {"stage": 3}, "lines": [
			"上回说到山口。",
			"那东西扑过来的时候，队长挡在我前面，回头喊：格雷戈，回来，守住！",
			"我没回去。我跑了。跑下山，跑了一整夜。",
			"第二天他们找到队长，都说他是替我挡的刀。我没吭声。一辈子都没吭声。",
			"所以我守夜。这村子的每一个晚上，都是我欠他的。"]},
		{"id": "slept", "if": {"q": &"oath", "is": "done"}, "lines": [
			"那把剑……你替我送到了。",
			"昨晚我在长椅上坐着，坐着坐着就睡着了。醒来，天都亮了。",
			"四十年，头一回。",
			"昨晚哪家的灯先灭的，我头一回不知道。",
			"布兰那小子说我打呼噜。……让他说去吧。"]},
	],
	&"mara": [
		{"id": "tusk", "if": {"q": &"tusk", "is": "active"}, "lines": [
			"丹每次砍柴回来，都在我这儿换一小袋盐。",
			"他还欠我两个铜板。……算了，不提了。"]},
		{"id": "notes", "if": {"q": &"notes", "is": "active"}, "lines": [
			"艾琳是从大城里来的，脾气倔。",
			"她的东西，一张纸都不肯丢。那本笔记要是找不回来，她能难受一整年。"]},
		{"id": "intro", "lines": [
			"我是玛拉。买东西找我，卖东西也找我，价钱你别想跟我磨。",
			"灰石村以前是采石的。修道院的墙、钟楼，都是我们的石头砌的。",
			"商队三个月没来了，你是这三个月里头一个外乡人。……先说好，赊账不行。"]},
		{"id": "scale", "lines": [
			"看见这杆秤没有？铜的，秤星是银的。全村就这一杆准的。",
			"这是我爹的。南边城里的布庄，用了三十年。",
			"我走的那天什么都没拿。走得太急，回过神来，手里攥着的就是这玩意儿。",
			"后来才明白，没拿错。人到了哪儿都得过日子，过日子就得有个准。",
			"为什么走得那么急？……行了行了，下回再说。先称你的东西。"]},
		{"id": "ledger", "if": {"stage": 1}, "lines": [
			"看见这本账了吗？",
			"霍布欠我三袋种子，贝拉欠我一卷线，格雷戈欠我二十年的酒钱，丹欠我两个铜板。",
			"全村人都欠我的。我一笔都没去要过。",
			"……行了行了，别这么看着我。",
			"账记着，是让他们知道自己还欠着。欠着，就得好好活着，好好还。"]},
		{"id": "quarry", "if": {"stage": 2}, "lines": [
			"我不是这儿的人。我家在南边的大城里，卖布的。",
			"十九岁那年，我跟一个进城送石头的采石匠跑了。我爹说，我要是走出这个门，就别回来。",
			"我就没回去。那杆秤，就是那天出门时攥在手里的。",
			"他死在采石场塌方那天。和布兰的哥哥一起。",
			"城里人问我，守着这么个破村子干什么。……他埋在这儿，我能去哪。"]},
		{"id": "tim", "if": {"flag": "apprentice"}, "lines": [
			"提姆那孩子，是我在路边捡的。商队把他落下了，他坐在一块石头上，一声不吭。",
			"他不是我儿子。我也没让他叫过我娘。",
			"可他被拖走的那几天，我把店门关了，坐在门口等，一夜一夜地等。",
			"……这事你别跟他说。"]},
		{"id": "debts", "if": {"stage": 5}, "lines": [
			"会长倒了，修道院空了。",
			"村子靠修道院活了几百年：卖石头，卖粮食，卖蜡烛。以后靠什么，我还没想好。",
			"不过我想好了一件事：这本账，我打算一笔一笔去要了。",
			"活着的人，总得还点什么。"]},
	],
	&"eileen": [
		{"id": "gravedigger", "if": {"q": &"gravedigger", "is": "active"}, "lines": [
			"能让死人站起来的不是法术。我在书上读过，是低语。",
			"听见低语的人，会以为那是自己的念头。这才是最可怕的。"]},
		{"id": "intro", "lines": [
			"艾琳，炼金师。别碰架子上的瓶子，第三排那瓶碰一下能烧穿你的手。",
			"我在城里的学院待了十年，拿过两次院长奖。然后我辞了职，来到这个连路牌都没有的村子。",
			"为什么？为了修道院的书库。那是这一带最好的书库。……以前是。"]},
		{"id": "awards", "lines": [
			"我说过我拿过两次院长奖。你没问为什么，我自己说。",
			"第一次，是因为我算出了一种火药的配比。比旧的省三成料，响两倍。",
			"第二次，是因为我证明了第一次那个配比，放到第三年会自己炸。",
			"学院把两块奖牌都发给了我。他们说，这叫严谨。",
			"我管这叫运气。那三年里，仓库没着火。"]},
		{"id": "water", "if": {"before": 15}, "lines": [
			"这个村子有十一口井。我一口都不用。",
			"我每天去北边的溪里打水，来回一千二百步。冬天手冻裂了，玛拉给了我一罐羊油。",
			"你想问为什么。大部分人都会问。",
			"……井水里有石灰，配药不准。这是一个原因。",
			"另一个原因，我还没想好怎么说。"]},
		{"id": "runes", "if": {"stage": 2}, "lines": [
			"你知道你镶在武器上的符文，是从哪儿来的吗？",
			"修女会的书上说，是一千年前从封印上拓下来的字。拆开来，每个字都有一点力量。",
			"也就是说，你每打一个孔、镶一块符文，用的都是封印的碎片。",
			"我不知道这算不算亵渎。我只知道它很好用。"]},
		{"id": "sister", "if": {"stage": 3}, "lines": [
			"你帮我找回来的那本笔记，一半不是我写的。",
			"是我妹妹说过的话。她从六岁起就说能听见声音，从地底下传上来的，很温柔的声音。",
			"医生说是疯病。我不信。我把她说的每一句都记下来，想找出规律。",
			"去年冬天，她说那个声音叫她下去。第二天早上，我们在井里找到了她。",
			"所以村里那十一口井，我一口都不用。石灰什么的，是说给别人听的。",
			"我下到墓穴第三层，是想找一块刻着封印文字的碑，看看能不能和她说的话对上。"]},
		{"id": "same", "if": {"stage": 5}, "lines": [
			"会长的日记，我读过了。“它说它理解我。”“它说，封印需要力量。”",
			"我妹妹也这么说过。一字不差。",
			"封印破了一重。书上说一共有四重。剩下三重在哪儿，书上没写。也许写了，被人撕掉了。",
			"……我晚上开始塞着耳朵睡了。别笑。"]},
		{"id": "closer", "if": {"stage": 15}, "lines": [
			"你还记得我说，晚上塞着耳朵睡吗？",
			"塞着也听见了。很小声，像有人在隔壁屋说话。",
			"所以我来了。离它近一点，至少能听清楚它在说什么。",
			"别担心，我还分得清哪句是我自己的念头。……大概。"]},
		{"id": "book", "if": {"stage": 19}, "lines": [
			"声音停了。我把耳朵里的布拿出来，外面只有风。",
			"我妹妹要是还活着，今年该二十二岁了。",
			"我想回城里，把她的话整理出来。不当疯话，当一本书。",
			"这一回不为院长奖。我拿过两块，没有一块是给她的。",
			"书名我想好了：《她听见的》。"]},
	],
	&"kuber": [
		{"id": "gravedigger", "if": {"q": &"gravedigger", "is": "active"}, "lines": [
			"我跟老奥德赌过一回。他输了哈哈笑，赢了也哈哈笑。",
			"这么个人，变成了那种东西。……这一把，谁也赢不了。"]},
		{"id": "intro", "lines": [
			"库伯，人家叫我独眼库伯。这只眼睛？赌输的。",
			"那一把我押了一只眼睛，对面押了一座城堡。你猜谁赢了？",
			"……嘿，城堡要是在我手里，我还坐在这儿？"]},
		{"id": "wolf", "if": {"stage": 1}, "lines": [
			"上回说眼睛是赌输的？那是骗你的。",
			"是被狼叼走的。北边的雪狼，有这么大，一口下来，连眉毛都没给我留。",
			"你不信？那你说是怎么没的。……对，你也不知道，嘿嘿。"]},
		{"id": "south", "if": {"stage": 2}, "lines": [
			"我走过的地方，比你吃过的盐还多。",
			"往南走，有座王城沉在水里。渡口的人在水底捞了四十年的东西。",
			"再往南，有个镇子吊在火山口上。那儿的人，每个月抽一次签。",
			"抽什么签？……我没敢问。有些赌局，看一眼就知道庄家是谁。"]},
		{"id": "no_water", "lines": [
			"我这人，什么都赌。明天谁先出门、狗朝哪边叫、霍布的地今年能不能长出麦子。",
			"就一样不赌：水。",
			"下不下雨、河涨不涨、井里的水够不够喝，这种局我不坐。谁请我也不坐。",
			"为什么？嘿，赌徒总得有一样忌讳。不然输光了，连个说法都没有。",
			"……你看，我这不就给自己找了个说法。"]},
		{"id": "flood", "if": {"stage": 4}, "lines": [
			"眼睛的事，我跟你说句实话。就这一回。",
			"四十年前我十二岁，住在南边那座王城里。有一天夜里，水从城门灌进来。",
			"我抱着一块门板漂了一整夜。漂过来的木头戳在脸上，我连疼都顾不上。",
			"天亮的时候，城没了。我和我姐姐在断桥那边爬上了岸。",
			"所以我什么都赌，就是不赌水。……行了，这把不赌了。"]},
		{"id": "sister", "if": {"stage": 5}, "lines": [
			"你要往南去了？",
			"渡口那儿，有个卖贝壳的老太太。她是我姐姐。",
			"我十五岁那年跟人跑了出来，四十年没回去。她大概以为我淹死了。",
			"别跟她赌钱，她比我狠。……要是她问起来，就说我还活着。别的，别说。"]},
		{"id": "asked", "if": {"heard": "shell:alive"}, "lines": [
			"她……真这么说的？窗口那个位置，给我留着？",
			"她骂我兔崽子了吧。四十年了，还是这三个字。",
			"……你等着。等我把这桌赌完，就收拾东西。",
			"这回不是吹牛。"]},
	],
	&"bella": [
		{"id": "loom", "lines": [
			"这台织机是我娘留下的。她织了一辈子布，手指头都是歪的。",
			"她教我：织布的人不能心急，一急，线就断。",
			"我急了一辈子，线断了好多回。……我还欠玛拉一卷线呢。",
			"丹说他喜欢听织机的声音。咔嗒，咔嗒，像屋里一直有人在走。",
			"所以我晚上也织。……丹，你听得见吗。"]},
		{"id": "flowers", "if": {"stage": 1}, "lines": [
			"丹是个闷葫芦，一年说不了几句话。",
			"可每次从荒野回来，他都在门口放一把野花，也不说是给谁的。",
			"我们家门口，就只住着我一个人。……你说他还能给谁。",
			"丹，你说是不是。"]},
		{"id": "proposal", "if": {"stage": 2}, "lines": [
			"是我向他求的婚，你信吗？",
			"那年我的织机坏了，他来修。一句话没说，修了一整个下午。",
			"修好了，他站在门口，半天不走。我就问他：你是不是想娶我？",
			"他点了三下头。……不是一下，是三下。",
			"全村都笑我，说我是自己把自己嫁出去的。我不管。"]},
		{"id": "queen", "if": {"q": &"queen", "is": "active"}, "lines": [
			"你要去修道院了？",
			"丹那时候也说，天黑前就回来。",
			"……你一定要回来。"]},
		{"id": "cloth", "if": {"stage": 3}, "lines": [
			"我在织一块布。灰的，厚的，本来要给丹做冬衣。",
			"现在织到一半了。",
			"玛拉说，织完了就给他做身寿衣，好好下葬。",
			"夜里织机一响，咔嗒，咔嗒，我就当是他在屋里走。",
			"可我织着织着，就想把它织长一点，再长一点。好像织不完，他就还没走。"]},
		{"id": "coat", "if": {"stage": 5}, "lines": [
			"我把门口那块地翻了，种上了花。",
			"丹要是看见了，准会说：种那个干什么，又不能吃。",
			"然后他会蹲下来，帮我把土拍实。一句话都不说。",
			"……那块布我织完了。没做寿衣，做了件冬衣。我自己穿。"]},
	],
	&"tim": [
		{"id": "cage", "if": {"flag": "apprentice"}, "lines": [
			"那些小鬼把我关在笼子里，一直在念叨。",
			"我听了三天，听懂了几个词：修道院，门，开了。",
			"它们一说这几个词就嘎嘎笑，像在过节。",
			"我才不怕呢！……好吧，我哭了一小会儿。就一小会儿！"]},
		{"id": "ledger", "if": {"flag": "apprentice", "before": 16}, "lines": [
			"我现在是玛拉师傅的学徒了！正式的！",
			"学徒要干的活可多了：扫地、搬箱子、记谁来过、记谁欠钱。",
			"欠钱那本我偷偷翻过，格雷戈欠得最多！二十年的酒钱！真的！",
			"……你别跟师傅说我翻过。她说那本账谁也不许看。",
			"其实我也欠她的，一条命。这笔她没记，我自己记着。"]},
		{"id": "caravan", "if": {"stage": 2, "flag": "apprentice"}, "lines": [
			"跟你说个秘密，你不许告诉玛拉师傅。",
			"我那天不是去采药。我是想顺着车辙印往南走，追上商队。",
			"我想问问他们，那年为什么把我落在路边。",
			"结果走了半天就迷路了，还被小鬼抓了。……你别笑！"]},
		{"id": "wall", "if": {"stage": 3, "flag": "apprentice"}, "lines": [
			"地洞里有一面墙，上面画着一扇门，门上挂着四把锁。",
			"小鬼们每天都对着那面墙磕头，磕完了，就去咬第一把锁画着的地方。",
			"我偷偷拿木炭画下来了。你要看吗？……画得不太好。"]},
		{"id": "stay", "if": {"stage": 5, "flag": "apprentice"}, "lines": [
			"玛拉师傅以为我没看见。",
			"我跑回来那天，她在柜台后面哭了，还假装是被灰迷了眼。",
			"我决定了，先不去追商队了。",
			"我欠她的那笔还没还呢。账上没记，我也得还。",
			"等我能自己扛动一箱药水，等她老得扛不动了……再说吧。"]},
		{"id": "caught_up", "if": {"stage": 16, "flag": "apprentice"}, "lines": [
			"我追上商队了！真的！萨尔大叔的货队，我跟着来的！",
			"路上我问了一个老赶车的，那年为什么把我落在路边。",
			"他说，我那时候发高烧，他们以为我活不过那一夜，给我留了一袋饼、一条毯子。",
			"……原来他们没有不要我。",
			"玛拉师傅知道了，骂了我三天。骂完了，往我包里塞了一包盐。"]},
	],
	&"pip": [
		{"id": "intro", "lines": [
			"你好高！你是从哪儿来的？北边？南边？天上？",
			"我叫皮普！我长大要当守卫！",
			"布兰说守卫要会憋尿，站岗的时候不能跑开。我在练！已经能憋到太阳落山了！"]},
		{"id": "scarecrow", "lines": [
			"布兰给我削了一把木头剑！你看！是不是很厉害！",
			"我每天拿它砍霍布爷爷的稻草人！一天砍一百下！",
			"霍布爷爷追着我骂，说那个稻草人是照着他爹扎的！",
			"稻草人还有爸爸吗？……我觉得他在骗我。",
			"对了！我奶奶在织一条新的红围巾。织得可慢了。我问是给谁的，她不说。"]},
		{"id": "fort", "if": {"stage": 1}, "lines": [
			"洛温给我讲过一个故事！",
			"北边很远很远的地方有一座堡，堡里的人一千年都没睡觉，一直盯着一扇门。",
			"你说他们困不困？",
			"我觉得他们肯定偷偷睡过。我奶奶守夜也偷偷睡。"]},
		{"id": "sigil", "if": {"q": &"sigil", "is": "active"}, "lines": [
			"修女长会飞吗？",
			"莉娅姐姐说，她们以前会偷偷给我们糖吃。"]},
		{"id": "father", "if": {"stage": 3}, "lines": [
			"我爸爸也是守卫！他戴一条红围巾，是我奶奶织的。",
			"他以前就站在布兰现在站的那个地方！站得可直了！",
			"三个月前，他去修道院送信，一直没回来。",
			"奶奶说他迷路了。修道院那么大，迷路很正常的。",
			"奶奶又在织一条新的红围巾了。她不说给谁，可我知道！",
			"等我当上守卫，我就去修道院找他。我认得他的围巾。"]},
		{"id": "scarf", "if": {"stage": 5}, "lines": [
			"你去过修道院了。",
			"你有没有看见……一条红围巾？",
			"……没有啊。",
			"那他肯定是走到更远的地方去了。等我长大了，我去更远的地方找。"]},
	],
	&"rowan": [
		{"id": "intro", "lines": [
			"我是洛温，弹琴的，也写歌。不过我的歌都只写了一半。",
			"你要是不急着走，坐下听一首。不收钱。……收也行，看你给多少。"]},
		{"id": "stone_song", "lines": [
			"我给灰石村也写过一首歌。想听吗？当然，只有一半。",
			"～石头砌的墙，石头砌的井，石头砌的钟楼，敲给石头听。～",
			"下半首本来想写这儿的人。写了好几回，都撕了。",
			"玛拉嫌我把她写得像一把算盘。格雷戈嫌我把他写得话太多——他明明一句话都没说。",
			"……人比石头难写。石头不会在你写完以后，变成另一个样子。"]},
		{"id": "mother", "if": {"stage": 1}, "lines": [
			"我是在酒馆里长大的。我娘是那儿唱歌的。",
			"她哄我睡觉的时候，总唱一首很老的歌：",
			"～四把锁，四个守锁的人。人在，锁就在。～",
			"我问她，后面呢？她说，后面没人记得了。",
			"她死以后，我就背着琴出了门。我想把那首歌找全。"]},
		{"id": "bell", "if": {"stage": 2}, "lines": [
			"我在每个酒馆里收一句歌词。有的讲国王，有的讲火，有的讲一扇门。",
			"五年前我走到这儿，正赶上黄昏，修道院的钟响了七下。",
			"第七下特别重，像有人在地底下应了一声。",
			"我就住下了。每天黄昏，跟着钟声写一句。",
			"三个月前钟停了。我的歌，也就停在了一半。"]},
		{"id": "same", "if": {"stage": 4}, "lines": [
			"我越来越觉得，我收来的那些歌，唱的是同一件事。",
			"国王的歌、火的歌、门的歌，里面都有一个守着什么东西、不肯走的人。",
			"我娘那首歌的下半首，也许就散在这些歌里。",
			"要是能找全……我大概就能写完了。"]},
		{"id": "south", "if": {"stage": 5}, "lines": [
			"沉没的王城那首歌，我唱了二十年，从没去过那儿。",
			"唱歌的人都有个毛病：不敢去看自己唱过的地方，怕和歌里的不一样。",
			"……你要往南去？那我跟你一起。这一回，我想看看真的。"]},
		{"id": "real_city", "if": {"stage": 8}, "lines": [
			"我唱了二十年的王城，今天才亲眼看见。",
			"歌里说城门是金的，其实是铜的，长满了绿锈。歌里说国王和城一起沉下去，像个英雄。",
			"没有一句是对的。",
			"我娘要是在，大概会笑我：唱歌的人，就是替没去过的人做梦。"]},
		{"id": "second_lock", "if": {"stage": 10}, "lines": [
			"我在王立图书馆烧剩的书里，找到半张歌纸。",
			"～第二把锁沉在水里，守锁的人坐在王座上，等着有人来。～",
			"等谁？我一直以为，是等人来救他。",
			"……现在我不确定了。"]},
		{"id": "why_stay", "if": {"stage": 11}, "lines": [
			"我问塔克：你们为什么不走？",
			"他说：走去哪儿？",
			"我这辈子一直在走，从来没想过，有人是走不了的。不是脚走不了，是心。",
			"我开始有点羡慕他们了。……这话别跟他们说。"]},
		{"id": "third_lock", "if": {"stage": 13}, "lines": [
			"铸造厂的墙上刻着一句话，被烟熏黑了，我擦了半天：",
			"～第三把锁在火里，守锁的人数着名字。～",
			"赫尔曼一直在数名字。……他守的是锁，还是名字？"]},
		{"id": "mother_lie", "if": {"stage": 14}, "lines": [
			"我娘是病死的。死前那几天，她还在哼那首歌。",
			"唱到“人在，锁就在”，她笑了一下，说：这句是骗小孩的，你别信。",
			"我一直不明白她为什么这么说。",
			"……现在有点明白了。我不想明白。"]},
		{"id": "found", "if": {"stage": 16}, "lines": [
			"下半首我找全了。一句在灰石村，一句在水底，一句在火里，最后一句刻在这座堡的墙上。",
			"～四把锁，四个守锁的人。人在，锁就在。～",
			"～锁断了，门开着。门里的东西不出来，它在等第五个人。～",
			"第五个人。……我唱了一辈子，从没往下想过这一句。"]},
		{"id": "fifth", "if": {"stage": 18}, "lines": [
			"最后一句是谁，我知道了。",
			"你别这么看我。我是写歌的，不是写预言的。",
			"可歌总得有个结尾。我答应你：这首歌的结尾，我等你回来再写。",
			"你要是不回来……它就永远只有一半。"]},
		{"id": "whole", "if": {"stage": 19}, "lines": [
			"你听过了。这一回，一个字都没写错。",
			"我娘说那句是骗小孩的。她错了一半：人在，锁就在，是真的。",
			"可她没说，锁断了以后，还有人会回来。",
			"给灰石村的那半首，我也写完了：～石头砌的钟楼，会有人回去敲。～",
			"我想回南边，去她坟前唱一遍。……完整的一遍。"]},
	],
	&"bran": [
		{"id": "tusk", "if": {"q": &"tusk", "is": "active"}, "lines": [
			"獠牙的巢穴在荒野尽头。我追过一回，追到一半就回来了。",
			"不是怕。……好吧，是怕。"]},
		{"id": "intro", "lines": [
			"我是布兰，守村口的。格雷戈是我师父。",
			"他说守夜最难的不是不睡，是一直盯着黑的地方，还不能先眨眼。",
			"我到现在，还是会先眨眼。"]},
		{"id": "dark", "lines": [
			"跟你说实话，我怕黑。",
			"一个守夜的怕黑，说出去要被人笑话。所以我只跟你说。",
			"站岗的时候我会小声哼歌。师父说，哼歌等于告诉敌人你站在哪儿。",
			"我说那正好，它们知道我在这儿，就不来了。师父骂了我一顿。第二天夜里，我听见他也在哼。",
			"……好吧，可能是我听错了。"]},
		{"id": "post", "lines": [
			"我站的这个位置，以前是皮普他爸站的。",
			"他站得比我直。下雨也不披蓑衣，说披了就听不见脚步声。",
			"皮普天天来，站在我旁边，学他爸那样挺着胸。",
			"他问过我好几回，他爸什么时候回来。我说不知道。",
			"我是真不知道。……别的你去问他吧，我说不好。"]},
		{"id": "quarry", "if": {"stage": 2}, "lines": [
			"我以前不是守卫，是采石的。",
			"塌方那天，本来该我下井。头天晚上我喝多了，睡过了头。",
			"我哥替我下去了。玛拉的男人也在下面。",
			"从那以后我就不敢再睡过头。所以我来守夜，怕黑也守。",
			"……玛拉从来没怪过我。这比怪我还难受。"]},
		{"id": "apple", "if": {"stage": 4}, "lines": [
			"我小时候往修道院送过石头。",
			"修女们给了我一个苹果，又红又大。我舍不得吃，揣在怀里揣了三天。",
			"现在想起来，那天的钟声特别响。",
			"听说修道院里那棵苹果树还在。等事情过去了，我想去摘一个。"]},
	],
	&"tomas": [
		{"id": "intro", "lines": [
			"托马，守卫，新来的。",
			"布兰说新来的要多站岗。我查过守备条例，上面没有这一条。他就是想偷懒。"]},
		{"id": "rules", "lines": [
			"守备条例一共四十二条，我都背下来了。",
			"第九条：守卫不得在岗上饮酒。第十七条：守卫不得在岗上进食。",
			"布兰在岗上吃了三年苹果干。格雷戈在岗上喝了二十年的酒。",
			"我跟他们讲条例，他们问我：条例是谁写的？那人来过灰石村吗？",
			"……我答不上来。我头一回觉得，书上写的，也许不全对。"]},
		{"id": "road", "if": {"stage": 1}, "lines": [
			"你知道这条路有多老吗？",
			"我在城里的书上读过：一千年前，诸国的军队就是从这条路往北走的。",
			"去打一场仗，打一个没有名字的东西。",
			"书上写他们赢了。可书上没写，有多少人走回来。"]},
		{"id": "book", "if": {"stage": 3}, "lines": [
			"我在城里念过两年书。家里供不起了，当兵管饭，我就来了。",
			"他们说灰石村最偏、最清闲，适合新兵。……结果你都看见了。",
			"我在写一本书，记这个村子发生的每一件事：獠牙、掘墓人、修道院……",
			"书上写的不全对，那我就自己写一本对的。",
			"等写完了，我想把它放进修道院的书库。总得有人记着。",
			"别告诉布兰。他会拿去垫桌脚。"]},
		{"id": "copy", "if": {"stage": 5}, "lines": [
			"修道院的书库烧了一半。我去看过了。",
			"剩下的那一半，我想一本一本抄下来。",
			"你的事我也写进去了。名字那一栏，写的是“外乡人”。",
			"你要是想让我写别的，告诉我。"]},
	],
	&"hob": [
		{"id": "intro", "lines": [
			"我是霍布，种地的。",
			"这块地我爷爷种过，我爹种过。今年种出来的，全是石头。",
			"你看什么？这是麦子。……去年是。"]},
		{"id": "sky", "lines": [
			"你会看天吗？我会。",
			"燕子贴着地飞，要下雨。月亮长了毛，要起风。鸡半夜上了房，要出事。",
			"我爷爷教的。他看了一辈子天，一回都没看错过。",
			"就是没看出来，他自己哪天走。",
			"……行了，你走吧。我要看云了。"]},
		{"id": "stones", "if": {"stage": 1}, "lines": [
			"你看这些石头，翻过来，底下全是黑的。",
			"地里冒寒气，冬天还没到，霜就下来了。羊不肯进圈，狗夜里对着修道院叫。",
			"地底下有东西醒了。我们种地的，最先知道。"]},
		{"id": "wife", "if": {"stage": 3}, "lines": [
			"我老婆前年跟着商队走了，去了城里。",
			"她说这地方只长石头和死人，她不想跟着石头一起老。",
			"她说得对。可我不走。我爷爷埋在地头那棵枯树底下。",
			"我半夜去跟他说说话。格雷戈每回都看见，每回都装没看见。",
			"我走了，谁给他除草。"]},
		{"id": "soil", "if": {"stage": 5}, "lines": [
			"今早我翻地，石头底下又是黄土了。",
			"明年……也许能种。",
			"要是哪天商队又来了，你帮我捎句话给城里一个叫玛莎的女人。",
			"就说，地能种了。……别的不用说。"]},
	],

	&"osha": [
		{"id": "bridge", "lines": [
			"断桥渡是四十年前搭起来的。水退不下去，活下来的人就爬上这座断桥，在桥墩上搭屋子。",
			"第一年冬天，桥上住了三百一十二个人。开春的时候，剩下一百九十个。",
			"我那年十岁。没熬过冬天的人，每一个的名字我都记得。",
			"断桥渡不养闲人，不是我心狠。是那年冬天教我的。"]},
		{"id": "knots", "lines": [
			"过来。手伸出来，我教你打个结。",
			"这叫死扣。越拽越紧，水冲不开，人也扯不开。",
			"断桥渡的孩子会走路以后，第一件事就是学这个。我亲手教的，四十年没断过。",
			"船要拴，屋子要绑，孩子过桥的时候，腰上也要拴一根。",
			"……学会了？行。断桥渡不养闲人，可也不丢下一个人。"]},
		{"id": "lanterns", "if": {"stage": 6}, "lines": [
			"每年的今天，我们放河灯。一盏灯，一个名字。",
			"四十年了，灯一年比一年多。记得名字的人一年比一年少，得把他们的也放上。",
			"我自己放三盏。一盏给我娘，一盏给我姐姐，一盏……",
			"……第三盏，下回再说。"]},
		{"id": "brother", "if": {"stage": 7}, "lines": [
			"第三盏灯，是给我弟弟的。",
			"水进城那天夜里，我拉着他的手跑。他才五岁，跑不动，我就拖着他。",
			"到断桥底下的时候，水已经到我脖子了。他的手越来越滑。",
			"我松手了。",
			"所以渡口的孩子，我都教他们打死结。手会滑，结不会。",
			"四十年，我每天都在想，那时候要是再攥紧一点。"]},
		{"id": "disaster", "if": {"stage": 8}, "lines": [
			"你知道我为什么一直说那是天灾吗？",
			"因为恨水，不累。水不会回答你，也不会求你原谅。",
			"你可以恨它一辈子，第二天照样去河里打水。",
			"……我有时候想，要是哪天发现那不是天灾，我该怎么办。"]},
		{"id": "hate", "if": {"stage": 9}, "lines": [
			"现在我知道了。",
			"恨一个人，比恨水累多了。尤其这个人，你认识了四十年。",
			"贝恩修船的手艺是全渡口最好的。我女儿出嫁的那条船，就是他修的。",
			"我不知道该怎么办。我只知道，我不想放一盏写着他名字的灯。"]},
		{"id": "dock", "if": {"stage": 10}, "lines": [
			"你看见了，我现在每天跟他坐在那边的码头上。",
			"谁也不说话。他修他的船，我做我的灯。",
			"今年的河灯，有一盏是他做的。上面写的不是名字，就两个字：对不起。",
			"我替他放下去了。……它也没有沉。"]},
	],
	&"bain": [
		{"id": "boat", "lines": [
			"……修船呢。",
			"这条船四十年没下过水。我每年刷一遍漆，换几块板。",
			"别人问我修它干什么。我说，万一哪天要走呢。",
			"……其实我知道，它哪儿也去不了。我也是。"]},
		{"id": "name", "if": {"before": 16}, "lines": [
			"……这条船，船头本来有名字。",
			"我刮过三回，刷了四十层漆。一下雨，字又透出来。",
			"两个字。……你别念出来。",
			"有的东西，刮得掉漆，刮不掉木头。",
			"……行了，我要上漆了。"]},
		{"id": "family", "if": {"stage": 7}, "lines": [
			"我以前有个家。在内城，水闸边上，一个小院子。",
			"我老婆叫米拉，手巧，会做河鱼汤。女儿叫小禾，那年四岁，最爱揪我的胡子。",
			"船头那两个字，就是她的名字。",
			"那天小禾发烧，米拉让我别去上工。",
			"我去了。",
			"……别问了。"]},
		{"id": "sluice", "if": {"stage": 8}, "lines": [
			"三道闸，是我这辈子最得意的东西。",
			"每一道都要两个人转一刻钟，我一个人就转得动。我师父说，我天生是管闸的手。",
			"闸开一寸，水走一尺。开多少、开多久，管闸的人心里都有一本账。",
			"那天夜里，我那本账……没算。手令上说三闸齐开，我就开了。",
			"……我说多了。你走吧。"]},
		{"id": "forty", "if": {"stage": 9}, "lines": [
			"这四十年，我是怎么过来的，你想知道吗？",
			"每天早上醒过来，我都想跳进河里。每天都没跳。",
			"不是怕死。是我觉得，跳下去太便宜我了。",
			"我就修船。修那些再也不会下水的船，一条一条地修。",
			"……我配不上一盏灯。"]},
		{"id": "osha", "if": {"stage": 10}, "lines": [
			"奥莎坐过来的那天，我以为她是来推我下水的。",
			"她什么也没说，就坐在我旁边，做她的灯。",
			"做完了，她递给我一盏空白的。",
			"我写了两个字。写了一下午。"]},
		{"id": "gate", "if": {"stage": 16}, "lines": [
			"奥莎让我来的。她说：你这辈子就会转闸，去帮那孩子转一道对的。",
			"门前那套机关我看过了。和王城的水闸，是同一个人设计的，一模一样。",
			"一千年前的人，也是拿闸来关门的。",
			"这一回我知道该转哪一道。我只是……这双腿走不到那儿了。"]},
		{"id": "right", "if": {"q": &"last_sluice", "is": "done"}, "lines": [
			"转到底了？",
			"四十年前我转错了一道。今天，总算有一道是对的。",
			"等这事完了，我想回断桥渡，把那条船推下水。",
			"它该走一走了。我也是。"]},
	],
	&"sal": [
		{"id": "salvage", "lines": [
			"萨尔，打捞的。水底下什么都有，就是没有活人。",
			"银勺子、铜灯、门环、小孩的木马……捞上来，洗干净，摆上货架。",
			"有人说我发死人财。他说得对。",
			"可东西捞上来，总比烂在水底下强。它们都还想被人用一用。"]},
		{"id": "hook", "if": {"before": 15}, "lines": [
			"看见这根长钩没有？我站在桥上捞，四十年，脚没沾过一回船板。",
			"别人笑我：打捞的不下水，跟屠户不见血一样。",
			"我就是不上船。船这东西，走了就不一定回得来。",
			"……谁说的？我家老头子说的。他自己倒是上了一辈子。",
			"行了，看货。今天的铜灯擦得亮，便宜卖你。"]},
		{"id": "names", "if": {"stage": 6}, "lines": [
			"后面那个大木箱，里面的东西我不卖。",
			"都是刻了名字的：刻了名字的戒指、绣了名字的手帕、写了名字的信。",
			"我等着主人家来认。四十年，来认的不到十个。",
			"有时候我半夜打开箱子，一个一个念那些名字。念着念着就睡着了。"]},
		{"id": "father", "if": {"stage": 7}, "lines": [
			"我爹是跑船的，一年回不了两趟家。",
			"他回来就喝酒，喝完就睡。我十岁之前，跟他说过的话加起来不到一百句。",
			"有一句我记了一辈子：船走了，不一定回得来。",
			"出事那天，他的船正好在城里。是第一批沉下去的。",
			"我一直以为，他是运货运到一半，被水吞了。"]},
		{"id": "box", "if": {"q": &"last_cargo", "is": "done"}, "lines": [
			"那口箱子，我每天晚上都打开看一遍。",
			"我娘的针线盒，我小时候那双鞋，我姐的发绳，还有他自己的烟袋。",
			"他那天不是去运货。他是把全家的东西装上船，想趁水还没涨，把我们接走。",
			"他晚了一步。……就一步。",
			"我恨了他四十年，恨他从来不着家。原来他最后一趟，是往家跑。"]},
		{"id": "sign", "if": {"flag": "letter_1"}, "lines": [
			"招牌挂起来了，你看见了吧？“萨记渡船”。老头子的字，真难看。",
			"他让我上岸，别学他跑船。我也算听了：捞了一辈子东西，一回船都没跑过。",
			"可我想好了。等水再退一点，我把他的老船捞上来，修好。",
			"带人过河。不收钱。"]},
		{"id": "writ", "if": {"stage": 9}, "lines": [
			"我捞了四十年，捞上来的全是那天夜里沉下去的东西。",
			"我一直以为，我捞的是一场天灾留下的东西。",
			"原来我捞的，是一道手令。一张盖着印的纸，换了一城的人。",
			"这几天我一件都没卖。不想卖。"]},
		{"id": "follow", "if": {"stage": 16}, "lines": [
			"我把店关了，顺着你的脚印来的。一路上的人都说，往北走就能找着你。",
			"这回我带的货，不是从水底下捞的。是断桥渡的人凑的：干粮、药、几把好刀。",
			"奥莎说，这一回，我们不能光在后面等着。",
			"价钱照旧，别想跟我磨。……打折，打折行了吧。"]},
	],
	&"nora": [
		{"id": "water", "lines": [
			"诺拉，治病的。这水有毒，喝一口够你躺三天。",
			"沉下去的城在水底下烂了四十年，什么东西都泡成了毒。",
			"我拿河滩上一种水草熬药。苦，可是能活。",
			"张嘴。……不是让你说话，是让我看看舌头。"]},
		{"id": "warm_hands", "lines": [
			"先别动。我把手焐热了再碰你。",
			"接生的人，手要暖。孩子出来第一下碰到的，得是暖的。",
			"所以我屋里的炉子一年到头不灭。夏天也不灭，热得渡口的人都不愿进来。",
			"我自己怕冷。……泡过一回冷水，就怕一辈子。",
			"好了，张嘴。"]},
		{"id": "births", "if": {"stage": 6}, "lines": [
			"断桥渡的孩子，一大半是我接生的。",
			"琳是我接的，托斯是我接的，小鳔也是。小鳔生下来不哭，我拍了三下，他才哭。",
			"四十年，我接了一百一十七个孩子。",
			"今年开春，渡口活着的人，头一回比死了的多。……我数过。"]},
		{"id": "night", "if": {"stage": 8}, "lines": [
			"出事那年，我二十岁，肚子里有一个。",
			"水进城的时候，我在冷水里泡了半夜。爬上断桥的时候，孩子没了。",
			"我以为我这辈子都碰不了孩子了。",
			"后来渡口有人要生，没人会接，他们硬把我拖过去。我就接了。",
			"接住第一个的时候，我哭得比那孩子还响。",
			"从那天起，我屋里的炉子就没灭过。"]},
		{"id": "nomedicine", "if": {"stage": 9}, "lines": [
			"我不问对错，我只管治病。四十年都是这么过来的。",
			"可这回，渡口的人病的不是身子。",
			"贝恩三天没吃东西，奥莎一夜一夜不睡，有人往贝恩的门上泼泥。",
			"这个，我没有药。……你有吗？"]},
		{"id": "name", "if": {"stage": 10}, "lines": [
			"昨天我又接了一个，是个女孩。",
			"她娘问我叫什么好。我说，叫“水退”吧。",
			"她娘笑了，说哪有叫这个的。……可她真就这么叫了。"]},
	],
	&"shell": [
		{"id": "shells", "lines": [
			"来，摸一个。水底捞上来的贝壳，开出什么全看命。",
			"你知道贝壳为什么能听见水底的声音吗？",
			"因为它们本来就是淹死的人的耳朵。……嘿嘿，骗你的。",
			"可我天天把它贴在耳朵上，真能听见点什么。"]},
		{"id": "count", "lines": [
			"窗口那串贝壳，你别碰。",
			"我每天早上数一遍。数来数去，都差一个。",
			"差一个，就是差一个。凑不上，也不能拿别的凑。",
			"嘿嘿，你别问差的是哪个。说了你也不信。",
			"来，摸一个。说不定你摸出来的就是它。"]},
		{"id": "fiance", "if": {"stage": 6}, "lines": [
			"四十年前，我也有个未婚夫。",
			"他在船上干活，每回靠岸都给我带一个贝壳。他说，攒够一百个，就来提亲。",
			"那年我攒到了九十九个。",
			"所以我天天数。差的那一个，谁也凑不上。",
			"……窗口那串贝壳，我挂了四十年。一个都没少。"]},
		{"id": "brother", "if": {"stage": 7}, "lines": [
			"我还有个弟弟。出事那年他十二岁，我俩抱着一块门板，在断桥底下爬上来的。",
			"他被木头戳瞎了一只眼，夜里疼得睡不着，我就给他讲贝壳的故事。",
			"他十五岁那年，跟着一条过路的船跑了。一句话都没留。",
			"四十年了。……他大概，也在哪条河里了吧。"]},
		{"id": "alive", "if": {"heard": "kuber:sister"}, "lines": [
			"你说什么？北边的村子里，有个独眼的赌鬼？",
			"他……他说我是他姐姐？",
			"那个兔崽子。四十年。四十年他连封信都不捎。",
			"……他赌钱，输得多还是赢得多？",
			"算了，别告诉我。你告诉他：贝壳串还挂着，他要是回来，窗口那个位置给他留着。"]},
		{"id": "ring", "if": {"flag": "letter_0"}, "lines": [
			"信里那枚戒指，我穿进贝壳串了。第一百个。",
			"四十年，我一直以为是他不要我了。原来他写了信，信沉在水底下了。",
			"我想把贝壳串摘下来。……算了，再挂一天。",
			"再挂一天。"]},
	],
	&"cam": [
		{"id": "third", "lines": [
			"王城卫队，第三营。就剩我一个了。",
			"第三营三百人，守外城的城墙。我那年十九岁，营里最年轻的一个。",
			"每天早上点名，队长喊一个名字，我们喊一声“在”。",
			"现在每天早上，我还是会自己喊一遍。三百个名字，喊完天就亮了。"]},
		{"id": "salute", "lines": [
			"别站我前面。挡着内城那边了。",
			"每天早上点完名，我朝那边敬一个礼。四十年，一天没落下。",
			"为什么朝内城？……那边还有人站着岗。",
			"你别笑。当兵的都知道：没人来换岗，站岗的人是不会走的。",
			"第三营就剩我一个了。可礼不能不敬。"]},
		{"id": "captain", "if": {"stage": 6}, "lines": [
			"我们队长叫托尔，个子不高，嗓门比铜锣还响。",
			"他从来不骂人，就是罚你站岗。罚你站一夜，第二天他陪你再站一夜。",
			"他说，当兵的什么都可以没有，不能没有岗。",
			"……他是这么说的，也是这么做的。"]},
		{"id": "order", "if": {"stage": 8}, "lines": [
			"出事那天下午，第三营接到命令：去守三道水闸，任何人不许靠近。",
			"我们不知道为什么。军令就是军令。",
			"天黑以后，来了个闸工模样的人，手里拿着一张纸。队长看了，放他进去了。",
			"然后，我听见了闸开的声音。",
			"……我一直以为，那是上游决了堤，在泄洪。"]},
		{"id": "guarded", "if": {"stage": 9}, "lines": [
			"我站了一辈子岗。",
			"那天夜里我守着水闸，不让任何人靠近。我守得很好，一个人都没放过去。",
			"贝恩转闸的时候，我就站在他身后。",
			"我守的是一道手令。……我守的，是一城人的死。"]},
		{"id": "red_bands", "if": {"stage": 9, "heard": "reg:wall"}, "lines": [
			"那天下午来接我们墙的，是一队佣兵。胳膊上系着红布条，吵吵闹闹的，像去赶集。",
			"我把岗牌交给他们队长，一个大嗓门的汉子。我跟他说：叔，东头台阶有一级是松的。",
			"他拍了我一巴掌，说：小子，命长。",
			"……后来我才明白。我们是被调去守闸的，他们是被调来等水的。",
			"那个老雷格来过断桥渡。他没认出我，我也没说。四十年了，我一直想问他一句：那一级台阶，有人踩空了吗。"]},
		{"id": "dismissed", "if": {"q": &"last_guard", "is": "done"}, "lines": [
			"队长把枪交给你了？",
			"他一直站在那儿，等有人告诉他换岗。四十年，没有人去。",
			"我该去的。我不敢。……谢谢你替我去了。",
			"明天早上，我不用再朝内城敬礼了。",
			"我把我的枪擦干净，挂到墙上了。第三营，解散。我也不站了。"]},
	],
	&"lin": [
		{"id": "boat", "lines": [
			"要过河？上来。我撑了十年船，哪儿有暗桩、哪儿有漩涡，我闭着眼都知道。",
			"我是在断桥渡生的，没见过那座城。在我眼里，水底下的屋顶就是河床。",
			"小时候我常趴在船边往下看那些屋顶，想住在里面的都是什么人。",
			"……现在我知道了。都是跟我们一样的人。"]},
		{"id": "rules", "lines": [
			"坐稳了。我撑船有三条规矩，你记着。",
			"一，看见冒泡就跑。二，别趴在船边往下看。三，船底下有动静，别下去。",
			"前两条是我爹定的。第三条，是我两年前自己加的。",
			"为什么加？……到了。下船慢点，板子滑。"]},
		{"id": "husband", "if": {"stage": 6}, "lines": [
			"敲船底的那东西，第一条拖走的船，是我男人的。",
			"那天夜里他说听见船底有动静，下去看看。我在岸上，就听见“咚”的一声。",
			"船和人，一块儿没了。",
			"第三条规矩，就是那天以后加的。",
			"你把那东西杀了。……我昨晚睡了一整夜。两年来头一回。"]},
		{"id": "biao", "if": {"flag": "biao"}, "lines": [
			"小鳔他爹答应过他，等他长大，带他去钓一条比船还大的鱼。",
			"他爹没了以后，这孩子就天天往水边跑，说要自己去钓。",
			"我知道他在想什么。他觉得他爹是被大鱼吞了，钓上来，就能把他爹放出来。",
			"……我没敢跟他说不是。"]},
		{"id": "lantern", "if": {"stage": 10}, "lines": [
			"今年的河灯，小鳔做了一盏，上面画了一条大鱼。",
			"他说是给他爹的。让大鱼驮着他爹，游到他想去的地方。",
			"我把它放下去的时候没哭。……回来的路上哭了。"]},
	],
	&"biao": [
		{"id": "fish", "if": {"flag": "biao"}, "lines": [
			"冰窖里真的有大鱼！冻得比我还硬！",
			"可是都不够大。我要钓的那条，比船还大！",
			"我爹说的，河底下有一条鱼，比渡口所有的船加起来还大。",
			"我爹从来不骗人。"]},
		{"id": "rod", "if": {"flag": "biao", "before": 16}, "lines": [
			"你看我的钓竿！我爹做的！竹子是他从河滩那头砍的！",
			"鱼钩是我自己弯的，用我娘的发簪。她找了三天，嘿嘿。",
			"我每天在桥墩底下钓。钓上来的都太小，我又放回去了。",
			"我要等那条大的。我爹说过，大鱼都是半夜来的。",
			"我爹从来不骗人！真的！"]},
		{"id": "father", "if": {"stage": 8, "flag": "biao"}, "lines": [
			"我跟你说个秘密，你别告诉我娘。",
			"我爹没有死。他是被大鱼吞进肚子里了，在里面等我。",
			"等我钓上那条鱼，剖开它的肚子，我爹就出来了。",
			"……你为什么不说话？"]},
		{"id": "oar", "if": {"stage": 10, "flag": "biao"}, "lines": [
			"我不钓大鱼了。",
			"钓竿我收起来了。发簪也还给我娘了，她没骂我。",
			"我娘说，我爹没在鱼肚子里。他在河灯里，每年都会回来看我们一次。",
			"我要学撑船，像我娘一样。",
			"这样每年放灯的时候，我就能把灯送到最远的地方。"]},
		{"id": "stowaway", "if": {"stage": 16, "flag": "biao"}, "lines": [
			"嘿嘿，我是偷偷钻进萨尔大叔的货箱里跟来的！",
			"萨尔大叔发现的时候，都翻过三座山了，只好带着我。",
			"我娘肯定气死了。……你能不能帮我跟她说，我在这儿很好？",
			"北边的天好黑。这儿的河里，会不会也有大鱼？"]},
	],
	&"tos": [
		{"id": "lamps", "lines": [
			"今晚水面太静了。",
			"我是守灯的。渡口外面那一圈灯，天黑点上，天亮吹灭。灯灭了，就喊人。",
			"水下的东西怕光。灯亮着，它们就不上来。",
			"……大概吧。反正四十年来，灯亮着的晚上，没出过事。"]},
		{"id": "touch", "lines": [
			"灯还亮着。好。",
			"你看我干什么？……哦，这个。我点灯之前，先用手摸一下灯罩。",
			"烫不烫、裂没裂，摸一下就知道。",
			"其实看一眼也知道。可我改不过来。",
			"……今晚风小，灯不会灭。你回去睡吧。"]},
		{"id": "father", "if": {"stage": 6}, "lines": [
			"守灯是我爹传下来的。他守了三十年，我守了十年。",
			"他最后那年眼睛不行了，看不清灯亮没亮，就一盏一盏去摸。",
			"我现在点灯前也先摸一下灯罩。眼睛好好的，就是改不过来。",
			"手烫了一手泡，他也不让我替。他说，灯是要自己守的。",
			"他走的那天晚上，我头一回一个人点灯。手抖得点不着。"]},
		{"id": "never", "if": {"stage": 8}, "lines": [
			"你别笑。我这辈子，没离开过断桥渡。",
			"白天睡觉，晚上守灯，三十年都这样。河滩那头什么样，我只听人说过。",
			"有时候我站在灯底下，看着对岸的黑，想过去看看。",
			"可我一走，灯谁守呢。"]},
		{"id": "walk", "if": {"stage": 10}, "lines": [
			"水面上全是河灯，比我那一圈还亮。今晚不用我守了。",
			"我想好了。今晚我要过河，去河滩那头走一走。",
			"就走一小段，天亮之前回来。",
			"……第一次。"]},
	],

	&"helda": [
		{"id": "furnace", "lines": [
			"悬铁镇不留闲人，也不赶外乡人。",
			"这镇子是吊在炉子的热气上的。没有炉子，这儿的冬天能把铁冻裂，把人冻成铁。",
			"我是炉长。炉子在山肚子里喘气，我替它数着每一口。",
			"你听。……听见了吗？它今天喘得急。"]},
		{"id": "comb", "lines": [
			"你头发上落灰了。悬铁镇的灰，一天不梳就结块。",
			"我每天早上梳头，梳一百下，一下不多，一下不少。",
			"这把梳子是铁的，拿炉子边上捡的铁打的。镇上的东西，什么都跟炉子有关。",
			"……梳一百下，是我娘定的规矩。",
			"去吧。炉子今天喘得匀，是个好日子。"]},
		{"id": "mother", "if": {"stage": 11}, "lines": [
			"我娘是第一个走进去的。",
			"那年我八岁。煤挖完了，炉火一天比一天小，镇上开始冻死人。",
			"她给我梳了头，说出去一趟，晚饭前回来。",
			"那天她给我梳了一百下。一下不多，一下不少。",
			"那天的晚饭是我爹做的，做得很难吃。我一边吃一边等，一直等到天亮。"]},
		{"id": "father", "if": {"stage": 12}, "lines": [
			"我娘走进去以后，我爹就站在炉门口，不肯走。",
			"我每天给他送饭。头一年他还吃，第二年吃一半，第三年就只喝水。",
			"后来有一天我去送饭，看见他的脚，已经和炉子的铁长在一起了。",
			"他说：去吧，丫头。你是炉长了。",
			"那年我十五岁。"]},
		{"id": "lots", "if": {"stage": 13}, "lines": [
			"签筒是我做的。铜的，你看见了。",
			"每个月抽一根。名字是大家自己写的，自己放进去的。没有人逼。",
			"我抽了七百多根。每一根，我都念出名字，看着那个人点头。",
			"没有一个人哭着求我。一个都没有。……这比哭着求我还难受。"]},
		{"id": "own_name", "if": {"stage": 14}, "lines": [
			"跟你说件事。镇上没有人知道。",
			"炉长不用抽签，这是老规矩。可我每个月都偷偷放一根写着自己名字的签进去。",
			"四十年，一次都没抽中过。",
			"你说，是不是连签都不要我。"]},
		{"id": "keep", "if": {"stage": 15}, "lines": [
			"签筒我收起来了。里面的签，我一根一根烧了。",
			"只留了一根。写着我名字的那根。",
			"……我想留着它。提醒我，这四十年，我也是排在队里的。"]},
	],
	&"tuck": [
		{"id": "hammer", "lines": [
			"嘿！你看，这块我也敲得动了！",
			"敲矿石要听声。闷的是废石，脆的里头有货。我爹教的，我那时候才五岁。",
			"我每天敲一百下。敲够一万下，就能下矿了。",
			"今天是第……第八千二百一十三下。"]},
		{"id": "counting", "if": {"before": 16}, "lines": [
			"从镇口到炉门，一千零四十四步。从我家到名牌墙，三百一十步。",
			"桥上的主索十七根，副索二百零六根。科尔大叔说我数得比他还准。",
			"我爹教的。他说，数清楚的东西，就丢不了。",
			"所以我敲矿石也数。今天是第八千……哎，你一打岔我忘了！"]},
		{"id": "father", "if": {"stage": 11}, "lines": [
			"我爹是矿工，最好的那种。一锤子下去，就知道这条矿脉往哪儿走。",
			"我五岁那年矿道塌了，他没上来。",
			"那天是布伦大叔数的人。数来数去，少了我爹一个。",
			"上炉的人，名字挂在名牌墙上，全镇都记得。我爹是死在矿里的，墙上没有他。",
			"……没关系，我记得他。"]},
		{"id": "wall", "if": {"stage": 12}, "lines": [
			"你去过名牌墙了？",
			"我小时候常去，一块一块地摸那些名字，猜他们长什么样。",
			"我妈不让我去。可我想，要是哪天我的名字也挂上去……",
			"全镇就都记得我了。我爹没有的，我有。"]},
		{"id": "chosen", "if": {"q": &"lot_day", "is": "active"}, "lines": [
			"我不怕。真的。",
			"就是……还差一千七百八十七下没敲。",
			"你能帮我一个忙吗？我走了以后，你帮我看着我妈。",
			"她会假装没事。她每回都假装没事。"]},
		{"id": "ore", "if": {"stage": 14}, "lines": [
			"那颗矿石，你收好了吗？",
			"我敲了这么多年，就敲出那一颗好的。本来想留着，等下矿那天给我妈。",
			"现在我想，给你更对。",
			"……你回来的时候，记得拿给我妈看看。"]},
		{"id": "alive", "if": {"stage": 15}, "lines": [
			"我……不用去了？",
			"这几天我老是半夜醒过来，摸摸自己，还在。",
			"我妈把那件工服压在箱子底下了。我看见了，没说。",
			"我又开始敲了。这回想敲多久，就敲多久。"]},
		{"id": "followed", "if": {"stage": 16}, "lines": [
			"听说你在这儿，我就跟来了。我妈知道，她还给我缝了件厚衣裳。",
			"这儿比悬铁镇冷多了，可是没有灰。",
			"上回是你替我走进去的。",
			"这回，我想站得离你近一点。"]},
	],
	&"brun": [
		{"id": "lamps", "lines": [
			"矿灯、镐、工服，要什么自己挑。",
			"这儿的东西都实在，不实在的早烧了。每一盏灯，我都亲手点过、亲手吹过。",
			"矿工的命就在灯上。灯灭了，人就找不着路。",
			"我当了三十年矿工头，没让一盏灯在我手里灭过。……除了一盏。"]},
		{"id": "tap", "lines": [
			"买东西就买，别敲我柜台。",
			"……你没敲？那是我自己敲的。",
			"老毛病了。手一闲下来，就在柜台上敲。叮，叮叮，叮。",
			"敲的是什么？……一个人的声音。",
			"行了，买东西吧。"]},
		{"id": "count", "if": {"stage": 11}, "lines": [
			"当矿工头，就干一件事：数人。",
			"早上下去几个，晚上上来几个。少一个，我就不收工，下去找。",
			"三十年，我下去找过十九回。找回来十四个。",
			"剩下那五个的名字我都记着。名牌墙上的那些……我不敢记。"]},
		{"id": "brother", "if": {"stage": 12}, "lines": [
			"我有个弟弟，叫布里。比我小三岁，比我能干。",
			"他敲矿石的声音，全矿道都认得。叮，叮叮，叮。三下一停。",
			"我在柜台上敲的，就是他。",
			"后来……后来他不在了。",
			"……买东西吧。别问了。"]},
		{"id": "light", "if": {"q": &"stand_in", "is": "done"}, "lines": [
			"那盏灯，我摆在柜台上了。",
			"在我手里灭的，就是那一盏。",
			"四十年，我每天早上开店，第一件事就是看它一眼。",
			"……我想重新点上它。等哪天镇上不抽签了，我就点上。"]},
		{"id": "after", "if": {"stage": 15}, "lines": [
			"灯油不涨了。也没人下矿了。",
			"卖了一辈子矿灯，现在不知道该卖什么。",
			"昨天塔克来问我，能不能教他做灯。我说，现在谁还要矿灯。",
			"他说，风箱那边晚上要照亮。……行，教他。"]},
	],
	&"knocker": [
		{"id": "ore", "lines": [
			"一筐矿石，敲开看运气。",
			"规矩是这样：你挑一块，我当面敲开。里头是废石，算你倒霉；是宝石，算你的。",
			"我一只手敲了二十年，比两只手的人敲得还准。",
			"来一块？"]},
		{"id": "snow", "if": {"before": 15}, "lines": [
			"下真雪的那几天，我不出摊，门都不出。",
			"灰雪还行。白的那种，我看着就烦。",
			"怕冷？不是。我在雪地里坐过一整夜，坐够了。",
			"为什么坐？……嘿，赌输了呗。",
			"雪停了再来。到时候请你敲一块。"]},
		{"id": "arm", "if": {"stage": 11}, "lines": [
			"这条胳膊？矿里留下的。",
			"那年塌方，一块石头砸下来，正好压在胳膊上。他们拿锯子锯的。",
			"我没喊。……真的。",
			"嘿，你看我干什么。来一块？"]},
		{"id": "choose", "if": {"stage": 12}, "lines": [
			"你知道我为什么只赌矿石吗？",
			"因为赌，至少是自己选的。挑哪一块、敲不敲，都是你自己的事。",
			"这镇上，能自己选的事不多。",
			"……我说多了。来一块。"]},
		{"id": "truth", "if": {"stage": 14}, "lines": [
			"胳膊的事，我骗了你。也骗了全镇。……其实全镇都知道，只是没人说破。",
			"缺胳膊的人不进签筒。这是老规矩，炉子不要残了的人。",
			"我十六岁那年，自己拿斧子砍的。砍完了，在雪地里坐了一整夜。",
			"所以下雪天我不出摊。看见雪，就想起那一夜。",
			"签筒里少了我一根，就多了别人一分。",
			"我这辈子赌了无数把。只有那一把我赢了，可我一直觉得，那一把我输了。"]},
		{"id": "after", "if": {"stage": 15}, "lines": [
			"一筐矿石，敲开看运气。这回，赌的只是石头了。",
			"昨天有个小子问我，你后悔吗。",
			"我说，后悔有什么用，胳膊又长不回来。",
			"……可我看着这一筐石头，头一回觉得，赌输了也没什么。"]},
		{"id": "bet", "if": {"stage": 16}, "lines": [
			"来了？坐。这回不赌矿石，赌个大的。",
			"我押你能从门里走回来。押了全部家当，还有这条胳膊。剩下的这条。",
			"别这么看我。我这辈子就赢过一回，砍胳膊那回。",
			"这是第二回。"]},
	],
	&"vera": [
		{"id": "crucible", "lines": [
			"坩埚里的东西别碰，烫。",
			"我是铸工。炉子里那些管子、阀门、炉门的铰链，一半是我铸的。",
			"铁水比人老实。火候对了，它就成形；火候不对，它就裂。不会骗你。",
			"人不一样。"]},
		{"id": "steady", "if": {"before": 16}, "lines": [
			"你看我倒铁水。一滴都不洒。",
			"全镇都说我手稳。铸工里头，没人比我稳。",
			"他们夸的时候，我不说话。",
			"手稳不是什么好事。手稳的人，会被叫去干手稳的活。",
			"……铁水凉了。下回再看。"]},
		{"id": "heat", "if": {"stage": 12}, "lines": [
			"每个月那一天，炉门开了以后，是我看着火候。",
			"人走进去，火会先暗一下，然后一下子旺起来。我得把阀门拧到合适的位置，不能让它烧穿炉壁。",
			"我看了十二年。",
			"镇上夸我手稳的人，都知道我拿这双手干什么。",
			"我的手很稳，所以他们选我。……我恨我的手稳。"]},
		{"id": "plan", "if": {"flag": "bellows_0"}, "lines": [
			"吉姆这张破图，我年轻时就见过。跟所有人一样，笑过他。",
			"现在我一张一张地看。管子怎么走、风箱多大，他全算对了。",
			"三十年前要是有人肯听他……",
			"……算了。现在听，还来得及。"]},
		{"id": "after", "if": {"stage": 15}, "lines": [
			"坩埚还有点余温，省着用。",
			"炉子灭的那天，我把阀门的钥匙扔进了熔渣海。",
			"以后我铸的东西，不用再看着谁走进去。",
			"我想铸点没用的东西。比如……一个铃铛。"]},
		{"id": "bell_cast", "if": {"stage": 16}, "lines": [
			"铸了一辈子炉子的零件，头一回铸一口钟。",
			"钟和炉子不一样。炉子要的是热，钟要的是响。铜要匀，壁要薄，不能有一个气泡。",
			"我在悬铁镇看了十二年火候，看的是人走进去的那一刻。",
			"这回我看着铜水，想的是它响起来的那一刻。……好受多了。"]},
	],
	&"ela": [
		{"id": "clothes", "lines": [
			"灰大，进屋坐坐吧。",
			"我给矿上缝工服。镇上下矿的人身上那件，十件有八件是我缝的。",
			"工服要用双线，肩膀上多打一层补丁，那儿最费。",
			"塔克他爹那件，我缝了四层。……没用。"]},
		{"id": "thread", "lines": [
			"进来坐。我在穿针，你别挡着光。",
			"缝工服用灰线、黑线，耐脏。我这儿什么颜色的线都有。",
			"白线收在那个铁盒子里，锁着。一个月只开一次。",
			"……别问白线是缝什么的。悬铁镇的人都知道，外乡人不用知道。",
			"饿不饿？锅里还有汤。"]},
		{"id": "husband", "if": {"stage": 11}, "lines": [
			"他爹叫汉克。力气大，话少，敲矿石跟弹琴似的。",
			"塔克五岁那年，矿道塌了。他们挖了三天，没挖出来。",
			"那件四层补丁的工服，我收在箱子里。塔克问起来，我就说，等你长大了穿。",
			"……他现在穿正合身。我没拿出来。"]},
		{"id": "white", "if": {"stage": 12}, "lines": [
			"你知道上炉的人穿什么吗？",
			"一件新工服，白的，一块补丁都没有。是镇上给他们最后的体面。",
			"那件衣服……每个月都是我缝的。六年了，七十二件。",
			"铁盒子里那卷白线，就是缝这个的。",
			"每一件我都缝得很仔细。人家最后穿的东西，得是好的。"]},
		{"id": "son", "if": {"q": &"lot_day", "is": "active"}, "lines": [
			"（她一针一针地缝着那件白工服，没有抬头）",
			"这是第七十三件。",
			"我缝得比哪一件都慢。",
			"……你走吧。别看我。"]},
		{"id": "after", "if": {"stage": 15}, "lines": [
			"他在家。他在家。",
			"那件白工服，我拆了。线绕回了线轴上，布裁成了三块抹布。",
			"以后，我再也不缝白的了。",
			"……饿不饿？今天饭做多了。"]},
	],
	&"cole": [
		{"id": "chains", "lines": [
			"过桥看铁索，别看脚下。",
			"悬铁镇是吊着的。十七根主索，二百零六根副索，我每天都要摸一遍。",
			"哪根细了，哪根锈了，我闭着眼睛摸得出来。",
			"铁索不会突然断，它会先告诉你。……人也一样，就是没人听。"]},
		{"id": "knot", "lines": [
			"桥头第一根主索上有个疙瘩，看见没？",
			"那是小时候我和一个人打的结。偷偷爬上去打的，挨了一顿好揍。",
			"后来换过三回索，每回我都把那个结挪到新索上。",
			"那个人？……不在了。铁索记得，我也记得。",
			"过桥看铁索，别看脚下。"]},
		{"id": "below", "if": {"stage": 11}, "lines": [
			"下面的东西最近总在拱。",
			"我守了二十年桥。以前岩浆是平的，像一锅慢慢熬的粥。",
			"这半年它在翻。像有什么东西在底下醒了，翻了个身。",
			"吊索就是被那东西咬断的。你见过它了。"]},
		{"id": "hawk", "if": {"stage": 12}, "lines": [
			"熔渣海那边那条老狗，是霍克的。",
			"霍克是跟我从小一起长大的兄弟。两年前他去熔渣海背矿，脚下的地塌了。",
			"桥头主索上那个结，就是我俩小时候打的。",
			"那天我本来要跟他一起去。我守桥，走不开。",
			"狗就趴在他掉下去的地方，一步都不挪。我每天给它送吃的，送了两年。",
			"……它在替我守着。"]},
		{"id": "dog_home", "if": {"flag": "dog"}, "lines": [
			"老东西肯回来了。趴在桥头，跟我一样，看着下面。",
			"霍克要是知道，准骂我：你自己守桥还不够，还拉上我的狗。",
			"我把霍克的名字刻在桥头第一根主索上了。",
			"以后每天摸铁索，第一根就摸他。"]},
	],
	&"jim": [
		{"id": "plan", "lines": [
			"地里有热气，用不着……嘿嘿，没人信我。",
			"我年轻时候画过一张图。山肚子里全是热气，烧水就能取暖，用不着炉子。",
			"拿去给炉长看，炉长说，煤都没了，哪来的铁管。",
			"图？图我撕成了几块，零件散在山里了。灰雪坡一件，矿道一件……"]},
		{"id": "flatbread", "if": {"before": 16}, "lines": [
			"嘿嘿，你有吃的没有？……饼不要。我不吃饼。",
			"镇上发口粮，一人三张饼。我拿去换别的，换不着就送人。",
			"为什么不吃？饼放得久。放得太久了。",
			"嘿嘿，疯老头说疯话。你别往心里去。"]},
		{"id": "wife", "if": {"stage": 12}, "lines": [
			"我老婆叫玛蒂。",
			"三十年前那个月的签，抽中的是她。",
			"她走之前，给我烙了三张饼。她说，你一天吃一张，吃完了，就别想我了。",
			"我没吃。三张饼，放到发霉，又放到干透。现在还在我床底下。",
			"从那以后，镇上发的饼，我一张都没吃过。",
			"……我是个疯老头，你别听我的。"]},
		{"id": "turn", "if": {"flag": "bellows_done"}, "lines": [
			"转起来了。你看见没有。转起来了。",
			"三十年，我等的就是这个声音。",
			"昨天晚上，我把那三张饼拿出来，放进了风箱底下的火口。",
			"玛蒂，我吃不下，烧给你吧。……现在镇上不冷了。"]},
		{"id": "crack", "if": {"stage": 16, "flag": "bellows_done"}, "lines": [
			"这地缝！你闻闻这热气！比悬铁镇底下还足！",
			"我画了一辈子图，没人信。风箱转起来那天，全镇都来看，有人哭了。",
			"我在给这座堡画新图。等事情完了，这儿的人也不用挨冻。",
			"……这回，有人信了。"]},
	],

	&"sern": [
		{"id": "intro", "lines": [
			"瑟恩。望门堡最后一个守门人。",
			"我在这座堡里出生，在这座堡里长大，一步都没离开过。",
			"我爹是守门人，我爷爷也是。往上数，一千年，三十九代。",
			"你是这些年来，第一个从南边走到这里的人。"]},
		{"id": "rules", "if": {"stage": 15}, "lines": [
			"守门人的规矩只有三条。",
			"第一，门不能没人看着，一天都不行。第二，不许走近门。",
			"第三条，只传给守门人里最老的那一个。我爹临死前告诉了我。",
			"……等你从回廊回来，我再告诉你。"]},
		{"id": "son", "if": {"stage": 16}, "lines": [
			"那十一枚徽章里，有一枚是我儿子的。",
			"他叫艾德，二十岁，守门人里最年轻的。他总说，守着一扇不开的门，一辈子有什么意思。",
			"他失踪的那天晚上，跟我吵了一架。我说，守门人的意思，就是守到死。",
			"……我那天不该那么说。"]},
		{"id": "third_rule", "if": {"stage": 17}, "lines": [
			"第三条是：守门人知道一件事，永远不许说出去。",
			"四重封印，靠的不是锁，是人。守护者活着，封印就在。",
			"所以守门人什么都不能做。不能去救他们，也不能去杀他们，只能看着。",
			"我看着你一路打过来。三重封印，一重一重地断。",
			"我一个字都没说。……这就是守门人。"]},
		{"id": "wait", "if": {"stage": 18}, "lines": [
			"你要进去了。",
			"守门人一千年，只做了一件事：看着这扇门。没人告诉过我们，门开了以后该做什么。",
			"我想了很久。大概就是：在外面等。",
			"……我在这儿等。守门人就是干这个的。"]},
		{"id": "sea", "if": {"stage": 19}, "lines": [
			"门关上了。守门人的规矩，第一条用不着了。",
			"我想做一件这辈子没做过的事：离开这座堡。",
			"艾德总说想去看海。我替他去看。",
			"……你说，海是什么颜色的？"]},
	],
}


const BARKS := {
	&"reg": [
		[{}, ["活人贵，死人更贵。", "要人吗，东家？", "这条腿，明天要下雨。"]],
		[{"stage": 9}, ["……账算不完的。"]],
		[{"stage": 19}, ["今年不写了。"]],
	],

	&"helda": [
		[{}, ["这个月的签，该擦了。", "灰又厚了一指。"]],
		[{"stage": 12}, ["是矿难。"]],
		[{"q": &"lot_day", "is": "active"}, ["……"]],
		[{"stage": 14}, ["……"]],
		[{"stage": 15}, ["灰停了。"]],
	],
	&"tuck": [
		[{}, ["再敲一百下。", "我爹说，铁要慢慢敲。"]],
		[{"q": &"lot_day", "is": "active"}, ["……", "再敲最后一百下。"]],
		[{"stage": 14}, ["……"]],
		[{"stage": 15}, ["再敲一百下！", "我妈说今天吃肉！"]],
		[{"stage": 17, "before": 19}, ["（他拿着小锤，一下一下敲着栏杆）"]],
		[{"stage": 19}, ["再敲一百下！"]],
	],
	&"brun": [
		[{}, ["灯油又涨了。", "这盏灯是好灯。"]],
		[{"q": &"lot_day", "is": "active"}, ["……"]],
		[{"q": &"stand_in", "is": "done"}, ["这盏灯，我摆在柜台上了。"]],
		[{"stage": 15, "not_flag": "bellows_done"}, ["灯油换柴了。不亏。"]],
		[{"stage": 15, "flag": "bellows_done"}, ["这么暖和，灯油都卖不动了。"]],
	],
	&"knocker": [
		[{}, ["听响儿就知道有没有货。", "再来一块？"]],
		[{"q": &"lot_day", "is": "active"}, ["今天不赌。"]],
		[{"stage": 15}, ["听响儿就知道有没有货。", "赌一把？赌石头，不赌别的。"]],
	],
	&"vera": [
		[{}, ["火候差一点。", "铁水比人老实。"]],
		[{"flag": "bellows_0"}, ["吉姆这张破图……", "架子是立起来了。"]],
		[{"q": &"lot_day", "is": "active"}, ["……"]],
		[{"flag": "bellows_2"}, ["吊笼动了！"]],
		[{"flag": "bellows_3"}, ["你听它转的声音。"]],
		[{"stage": 16}, ["这炉子不错。", "火候差一点。"]],
		[{"q": &"last_bell", "is": "active"}, ["铜不够。", "再来一份，就能挂起来了。"]],
		[{"flag": "bell_cast"}, ["你听它的声音。"]],
	],
	&"ela": [
		[{}, ["这件工服又破了。", "塔克！回来吃饭！"]],
		[{"q": &"lot_day", "is": "active"}, ["……", "（她手里的针没有停）"]],
		[{"stage": 14}, ["……"]],
		[{"stage": 15}, ["塔克！回来吃饭！"]],
	],
	&"cole": [
		[{}, ["这根索又细了。", "下面的东西又在拱。"]],
		[{"stage": 11}, ["接上的地方还算结实。", "好久没这么安静了。"]],
		[{"q": &"stubborn_dog", "is": "active"}, ["那根绳子它认得。"]],
		[{"q": &"lot_day", "is": "active"}, ["……"]],
		[{"flag": "dog"}, ["老东西，别趴在桥上。"]],
		[{"stage": 15}, ["灰不落了。"]],
	],
	&"jim": [
		[{}, ["我画过一张图！真的！", "水烧开了就能转……"]],
		[{"q": &"bellows", "is": "active"}, ["我的铜皮！我的铁管！嘿嘿。"]],
		[{"q": &"lot_day", "is": "active"}, ["……早说过的。"]],
		[{"stage": 15, "not_flag": "bellows_done"}, ["烧柴！烧柴能烧几年！", "我的图……"]],
		[{"flag": "bellows_done"}, ["转起来了。转起来了。"]],
		[{"stage": 16}, ["这地缝！这地缝！", "嘿嘿。"]],
	],
	&"sern": [
		[{}, ["门还关着。", "别往下看。"]],
		[{"stage": 16}, ["人多了。好。"]],
		[{"stage": 18, "before": 19}, ["……"]],
		[{"stage": 19}, ["门关上了。"]],
	],
	&"dog": [[{}, ["汪。", "（它抖了抖身上的灰）"]]],

	&"osha": [
		[{}, ["每年今天，我们都放河灯。", "天灾……是吧。都说是天灾。"]],
		[{"q": &"boat_knock", "is": "active"}, ["今晚又有人听见敲船声了。"]],
		[{"stage": 6}, ["铃声一响，全渡口都睡得着。"]],
		[{"flag": "letter_2"}, ["王室卫兵守着水闸……为什么？"]],
		[{"stage": 8}, ["我又看见王城的屋顶了。"]],
		[{"stage": 9}, ["……", "河灯不做了。"]],
		[{"stage": 10}, ["今年的河灯，多做一些。"]],
	],
	&"bain": [
		[{}, ["……", "这块板子又烂了。", "水闸早就不该有人记得了。"]],
		[{"q": &"old_keeper", "is": "active"}, ["铁颚……它还守着那扇门。"]],
		[{"q": &"open_sluices", "is": "active"}, ["又听见转闸的声音了。", "……别开了。"]],
		[{"stage": 8}, ["水退了。"]],
		[{"stage": 9}, ["……"]],
		[{"flag": "letter_3"}, ["她让我别去的。", "……"]],
		[{"stage": 16}, ["这机关和水闸一个样。", "……"]],
		[{"q": &"last_sluice", "is": "done"}, ["这回转对了。"]],
	],
	&"sal": [
		[{}, ["今天捞上来一只银勺子，上面还有家徽。", "货都是好货，别问哪来的！"]],
		[{"q": &"last_cargo", "is": ""}, ["那口箱子……我捞了一辈子。"]],
		[{"q": &"last_cargo", "is": "done"}, ["那只针线盒，我摆在柜台上了。"]],
		[{"flag": "letter_1"}, ["招牌挂起来了，好看吧。", "老头子的字，还挺难看。"]],
		[{"stage": 9}, ["这些东西，都是那天夜里沉下去的。"]],
	],
	&"nora": [
		[{}, ["这种水草晒干了能解毒。", "又有人被咬了？排队。"]],
		[{"stage": 8}, ["水退了，毒草反倒长疯了。"]],
	],
	&"shell": [
		[{}, ["贝壳听得见水底的声音，你信不信？", "来赌一把嘛，反正也带不走。"]],
		[{"stage": 9}, ["难怪贝壳里的声音都在哭。"]],
		[{"flag": "letter_0"}, ["他说窗口挂贝壳，我挂了四十年。", "（她轻轻摸着贝壳串上的银戒）"]],
	],
	&"cam": [
		[{}, ["第三营，集合……唉。", "国王陛下是和城一起沉下去的。那才叫国王。"]],
		[{"q": &"last_guard", "is": "active"}, ["替我说一声：换岗了。"]],
		[{"stage": 9}, ["我守的到底是谁……"]],
		[{"q": &"last_guard", "is": "done"}, ["第三营，解散。"]],
	],
	&"lin": [
		[{}, ["水又涨了一指。", "夜里别靠边走，有东西会抓脚。"]],
		[{"stage": 6, "not_flag": "biao"}, ["小鳔那孩子又跑没影了。", "你见过一个成天说要钓大鱼的孩子吗？"]],
		[{"flag": "biao"}, ["小鳔！别把鱼钩甩到人家脸上！"]],
		[{"stage": 8}, ["水退了一大截，我的篙都快够不着底了。"]],
	],
	&"biao": [[{}, ["我要钓一条比船还大的鱼！", "我才没哭！那是冰化了！"]]],
	&"tos": [
		[{}, ["那边，水在冒泡。", "灯还亮着。好。"]],
		[{"stage": 6}, ["铃回来了。", "灯还亮着。好。"]],
		[{"stage": 10}, ["水面上全是灯。今晚不用我守了。"]],
	],
	&"lia": [
		[{}, ["愿银誓之光指引你。", "我每天都在为修道院里的姐妹祈祷。"]],
		[{"stage": 2}, ["安娜修女……她现在在哪里？"]],
		[{"stage": 4}, ["会长……我真的还要叫她会长吗？"]],
		[{"stage": 5}, ["钟声响过以后，我睡得好多了。"]],
		[{"stage": 15}, ["愿银誓之光指引你。"]],
		[{"stage": 18, "before": 19}, ["（她在火堆边翻书，一页也没翻过去）"]],
		[{"stage": 19}, ["今晚能睡个好觉了。"]],
	],
	&"gregor": [
		[{}, ["夜里眼睛要放亮。", "又是一个睡不着的晚上。"]],
		[{"q": &"gravedigger", "is": "active"}, ["奥德……你怎么就变成了那种东西。"]],
		[{"q": &"oath", "is": "active"}, ["沃伦队长……我还欠你一把剑。"]],
		[{"q": &"oath", "is": "done"}, ["那只鹰，到底还是飞出来了。"]],
	],
	&"mara": [
		[{}, ["新到的药水，便宜卖！", "又是一天没生意……"]],
		[{"q": &"apprentice", "is": ""}, ["提姆……那孩子到底跑哪去了。"]],
		[{"q": &"apprentice", "is": "active"}, ["提姆……那孩子到底跑哪去了。", "要是他回不来，都怪我让他一个人去。"]],
		[{"flag": "apprentice"}, ["提姆！那箱子轻点放！", "这孩子，回来以后干活倒是勤快了。"]],
	],
	&"eileen": [
		[{}, ["火候……还差一点。", "嗯？这颗宝石的成色不错。"]],
		[{"q": &"notes", "is": "active"}, ["我的笔记……第三层……"]],
	],
	&"kuber": [
		[{}, ["来赌一把！", "今天手气不错，你呢？", "一只眼看得更准，嘿嘿。"]],
	],
	&"bella": [
		[{}, ["丹……你在哪……", "他说天黑前就回来的……"]],
		[{"q": &"tusk", "is": "met"}, ["那个外乡人……回来了吗？"]],
		[{"q": &"tusk", "is": "done"}, ["今天的井水很甜。", "丹，我会好好的。"]],
	],
	&"tim": [
		[{}, ["嘿咻……这箱好重。", "我才不怕小鬼呢！……才怪。", "谢谢你救了我！"]],
	],
	&"pip": [
		[{}, ["嘿！看我跑得多快！", "我捡到一块会发光的石头！……不见了。"]],
		[{"stage": 2}, ["蝙蝠！晚上好多蝙蝠！"]],
		[{"q": &"bats", "is": "done"}, ["昨天晚上一只蝙蝠都没有！"]],
		[{"stage": 3, "not_flag": "bell"}, ["钟楼上有人影！我发誓！"]],
		[{"flag": "bell"}, ["钟响了！钟响了！"]],
	],
	&"rowan": [
		[{}, ["～银誓的修女，在钟声里歌唱……～", "这一句……怎么接呢。"]],
		[{"flag": "bell"}, ["～钟声又响，影子归乡……～"]],
		[{"stage": 5}, ["～王城沉在水底，国王仍在守望……～"]],
		[{"stage": 9}, ["……", "（他抱着琴，没有弹）"]],
		[{"stage": 9, "q": &"burnt_annals", "is": "done"}, ["～水是他放的，骨是我们的……～"]],
		[{"stage": 10}, ["～河灯一盏，照你回家……～"]],
		[{"stage": 11}, ["（他在本子上记了一笔）", "……走去哪儿。"]],
		[{"q": &"lot_day", "is": "active"}, ["……"]],
		[{"stage": 15}, ["灰停了。"]],
		[{"stage": 16}, ["（他在本子上写了又划掉）", "……这一句不对。"]],
		[{"stage": 18, "before": 19}, ["……"]],
		[{"stage": 19}, ["～外面的人舍不得，所以你回来了～"]],
	],
	&"bran": [
		[{}, ["站住……哦，是你啊。", "今天的风有股怪味。"]],
		[{"stage": 2, "not_flag": "bats"}, ["又是蝙蝠……羊圈又少了一头。"]],
		[{"flag": "bats"}, ["终于能睡个好觉了。"]],
	],
	&"tomas": [
		[{}, ["一切正常。", "布兰又在偷懒了。"]],
		[{"stage": 1}, ["獠牙死了以后，村口安静多了。"]],
		[{"stage": 5}, ["往南的路，通了。"]],
	],
	&"hob": [
		[{}, ["这地，怕是种不出东西了。", "唉……"]],
		[{"q": &"ledger", "is": "active"}, ["那个外乡人，八成是死在地道里了。"]],
		[{"q": &"ledger", "is": "done"}, ["石棺……挖死人的东西，没好下场。"]],
	],
}


const NPC_HOMES := {
	&"bain": [[{"stage": 9}, Vector2i(35, 23), true, &"duanqiao"]],
	&"osha": [[{"stage": 10}, Vector2i(33, 23), true, &"duanqiao"]],
}


const CHATS := [
	[{"stage": 16, "before": 18}, &"sal", "这位是？", &"tuck", "悬铁镇来的！你那儿收矿石吗？"],
	[{"stage": 16, "before": 18}, &"bain", "你们镇上也有闸吗？", &"vera", "有风门。差不多。"],
	[{"stage": 19}, &"sern", "门关上了。", &"lia", "嗯。"],
	[{"before": 13}, &"cole", "老布伦，这个月的灯油到了吗？", &"brun", "到了。贵了。"],
	[{"before": 13}, &"ela", "塔克，别敲了，吃饭。", &"tuck", "再敲十下！"],
	[{"stage": 11, "before": 13}, &"knocker", "那外乡人又问名牌了？", &"brun", "别说了。"],
	[{"stage": 15}, &"ela", "塔克，别敲了，吃饭。", &"tuck", "再敲十下！"],
	[{"stage": 15, "not_flag": "bellows_done"}, &"cole", "柴还够吗？", &"brun", "够这个月。"],
	[{"flag": "bellows_done"}, &"jim", "听见没？转起来了！", &"vera", "听见了。一天说八百遍。"],
	[{"before": 9}, &"sal", "老贝恩，你那船要修到什么时候？", &"bain", "……修不好的。"],
	[{"before": 9}, &"shell", "奥莎，今年的河灯做好了吗？", &"osha", "快了。今年多做几盏。"],
	[{"before": 6}, &"cam", "托斯，水面怎么样？", &"tos", "太静了。我不喜欢。"],
	[{"stage": 6, "before": 9}, &"tos", "听见没？铃又响了。", &"lin", "听见了。今晚能睡个整觉。"],
	[{"stage": 9}, &"sal", "看见老贝恩了吗？", &"shell", "看见了。别看他。"],
	[{"stage": 9}, &"tos", "还有人跟贝恩说话吗？", &"cam", "……没有。"],
	[{"stage": 10}, &"shell", "奥莎，今年的河灯……", &"osha", "都放下去吧。一盏都别留。"],
	[{}, &"bran", "今天轮到谁守夜？", &"tomas", "你。昨天也是你。"],
	[{}, &"pip", "洛温，给我唱打怪兽的歌！", &"rowan", "等你长大，我唱你的歌。"],
	[{"q": &"tusk", "is": ""}, &"tomas", "贝拉又在井边坐了一天。", &"bran", "丹那家伙……唉。"],
	[{"flag": "apprentice"}, &"mara", "提姆，算账！", &"tim", "来了来了！"],
	[{"stage": 5}, &"hob", "女王死了，明年的地能种了吧？", &"tomas", "能。一定能。"],
]
