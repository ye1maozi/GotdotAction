# 脚本和场景索引

[阅读系统说明](SYSTEMS.md) · [查询图鉴](index.html)

按文件夹排序。数字是声明所在行，包含内部类方法。符号引用为静态文本检索，动态加载与信号调用需结合正文。

## framework/combat


### [combat_body](../framework/combat/combat_body.gd)

路径　framework/combat/combat_body.gd

基类　CharacterBody2D

框架依赖　framework/combat/damage_rules.gd、framework/combat/hit_context.gd、framework/world/tile_grid.gd

信号　damaged L8

常量　Hit L4 · Damage L5 · NavigationGrid L6 · KNOCK_DAMP L10 · GRAVITY L11

方法　targetable L36 · center L40 · knockback L44 · yank L50 · knock_speed L56 · stop_knock L60 · heavy L64 · launch L68 · is_airborne L74 · apply_slow L78 · apply_vulnerable L83 · is_vulnerable L88 · is_slowed L92 · slow_factor L96 · damage_taken_mult L100 · _advance_motion L104 · _tick_air L113 · _on_bounce L128 · _show_lift L132 · _navigation_grid L136 · dir_to L140 · _straight_clear L158 · receive_hit L169 · take_damage L177 · die L193 · _hit_feedback L198 · _ignores_damage L202 · _on_damaged L206 · _on_died L210


### [damage_rules](../framework/combat/damage_rules.gd)

路径　framework/combat/damage_rules.gd

基类　RefCounted

方法　armor_reduction L4 · mitigated L8 · incoming L12 · leech L17


### [effect_set](../framework/combat/effect_set.gd)

路径　framework/combat/effect_set.gd

基类　RefCounted

框架依赖　framework/combat/timed_stacks.gd

内部类　Deadlines L7

常量　Stacks L3

方法　refresh L10 · active L15 · remaining L18 · snapshot L21 · clear L28 · is_empty L37 · remaining L41 · identity L46 · power L51 · layers L56 · replace L61 · stack L77 · consume L91 · clear L97 · advance L101


### [effect_triggers](../framework/combat/effect_triggers.gd)

路径　framework/combat/effect_triggers.gd

基类　RefCounted

框架依赖　framework/combat/trigger_gate.gd

内部类　Rule L7

常量　Gate L3

方法　attempt L19 · register L48 · dispatch L63


### [hit_context](../framework/combat/hit_context.gd)

路径　framework/combat/hit_context.gd

基类　RefCounted

方法　_init L11


### [skill_bar](../framework/combat/skill_bar.gd)

路径　framework/combat/skill_bar.gd

基类　RefCounted

方法　sync L5 · swap L36


### [skill_executor](../framework/combat/skill_executor.gd)

路径　framework/combat/skill_executor.gd

基类　RefCounted

框架依赖　framework/combat/timed_skill.gd

内部类　Request L5

常量　Ability L3

方法　request L15 · clear_requests L28 · tick_cooldowns L33 · held_skill L39 · dispatch L47 · start L68 · update L81 · cancel L90


### [timed_skill](../framework/combat/timed_skill.gd)

路径　framework/combat/timed_skill.gd

基类　RefCounted

枚举　Aim L30

方法　cooldown_factor L4 · affordable L8 · spend L12 · finish L16 · _reset_pose L26 · current_cooldown L47 · total_cooldown L51 · can_use L55 · free_cast L59 · reuse_blocked L63 · full_time L67 · cooldown_ratio L71 · tick_cooldown L76 · begin L81 · update L92 · steering L97 · aim_shape L101 · shape_ring L105 · shape_self L109 · shape_cone L113 · shape_lane L117 · is_self_centered L121 · aims_by_drag L125 · drag_dir L129 · _begin L135 · _update L139 · _end L143


### [timed_stacks](../framework/combat/timed_stacks.gd)

路径　framework/combat/timed_stacks.gd

基类　RefCounted

信号　tick L3

方法　_init L16 · periodic L21 · apply L25 · advance L33 · consume L48


### [trigger_gate](../framework/combat/trigger_gate.gd)

路径　framework/combat/trigger_gate.gd

基类　RefCounted

方法　allow L9


## framework/input


### [joystick](../framework/input/joystick.gd)

路径　framework/input/joystick.gd

基类　Control

常量　DEADZONE L4

方法　_init L49 · _ready L53 · place L57 · zone_contains L65 · touch_down L73 · touch_move L80 · touch_up L94


### [key_bindings](../framework/input/key_bindings.gd)

路径　framework/input/key_bindings.gd

基类　RefCounted

方法　ensure_defaults L4


## framework/persistence


### [json_file](../framework/persistence/json_file.gd)

路径　framework/persistence/json_file.gd

基类　RefCounted

方法　read_dictionary L4 · write_dictionary L13


## framework/progression


### [affix_pool](../framework/progression/affix_pool.gd)

路径　framework/progression/affix_pool.gd

基类　RefCounted

方法　roll L5


### [item_stacks](../framework/progression/item_stacks.gd)

路径　framework/progression/item_stacks.gd

基类　RefCounted

方法　quantity L4 · change L11 · restore L23 · serialize L31 · index_of L40 · selection_indices L48 · transfer L58 · transfer_stack L69


### [level_curve](../framework/progression/level_curve.gd)

路径　framework/progression/level_curve.gd

基类　RefCounted

方法　interpolate L4 · grant L13


### [loadout](../framework/progression/loadout.gd)

路径　framework/progression/loadout.gd

基类　RefCounted

框架依赖　framework/progression/item_stacks.gd

枚举　Result L4

常量　Stacks L3

方法　plan L7 · equip L22 · unequip L38


### [modifiers](../framework/progression/modifiers.gd)

路径　framework/progression/modifiers.gd

基类　RefCounted

方法　add L4 · merge L8 · strongest L13 · scaled L17


### [pity_counter](../framework/progression/pity_counter.gd)

路径　framework/progression/pity_counter.gd

基类　RefCounted

方法　advance L5


### [point_allocation](../framework/progression/point_allocation.gd)

路径　framework/progression/point_allocation.gd

基类　RefCounted

枚举　Result L3

方法　invest L6 · refund L18


### [set_bonuses](../framework/progression/set_bonuses.gd)

路径　framework/progression/set_bonuses.gd

基类　RefCounted

方法　unlocked L5


### [weighted_roll](../framework/progression/weighted_roll.gd)

路径　framework/progression/weighted_roll.gd

基类　RefCounted

方法　pick L4 · pick_index L19


## framework/quests


### [objective_rules](../framework/quests/objective_rules.gd)

路径　framework/quests/objective_rules.gd

基类　RefCounted

方法　matches L5 · satisfied L17 · collect_once L24


### [quest_journal](../framework/quests/quest_journal.gd)

路径　framework/quests/quest_journal.gd

基类　RefCounted

框架依赖　framework/quests/objective_rules.gd

信号　changed L5

常量　Objectives L3

方法　_init L13 · close L19 · state L23 · set_state L27 · items L35 · flags L39 · add_item L43 · set_flag L52 · collect L59 · boss_killed L66 · record_boss L70 · complete L78


### [quest_progress](../framework/quests/quest_progress.gd)

路径　framework/quests/quest_progress.gd

基类　RefCounted

方法　completed_prefix L5 · side_available L14 · open_list L18 · matches_state L32


## framework/world


### [crowd_grid](../framework/world/crowd_grid.gd)

路径　framework/world/crowd_grid.gd

基类　RefCounted

方法　rebuild L15 · _cell L35 · moved L39 · invalidate L52 · candidates L59


### [tile_grid](../framework/world/tile_grid.gd)

路径　framework/world/tile_grid.gd

基类　RefCounted

常量　TILE L3 · VOID L4 · GROUND_A L5 · GROUND_B L6 · WALL L7 · LOW L8

方法　_init L18 · inside L25 · at L29 · put L35 · block L40 · unblock L45 · is_ground L52 · walkable L56 · opaque L60 · is_water L67 · cell_of L71 · center L75 · walkable_at L79 · size_px L83 · build_nav L87 · find_path L100 · nearest_walkable_cell L110 · nearest_walkable L121 · line_clear L128 · clamp_walk L145


## game/actors


### [Actor](../game/actors/actor.gd)

路径　game/actors/actor.gd

基类　framework/combat/combat_body.gd

类名引用　ActorShadow、BodyAnimator、Combat、Frost、FxLib、FxSpell

框架依赖　framework/combat/combat_body.gd

信号　died L5

常量　LAYER_WORLD L7 · LAYER_PLAYER L8 · LAYER_ENEMY L9 · TRAIL_SPEED L10

方法　_enter_tree L26 · build_body L32 · set_facing L61 · stun L70 · is_stunned L74 · fear L78 · is_feared L82 · interrupt L86 · _flow_hit L90 · move_with L94 · _on_bounce L111 · _show_lift L117 · _navigation_grid L122 · _hit_feedback L126 · die L140 · _number_color L145


## game/actors/allies


### [Ally](../game/actors/allies/ally.gd)

路径　game/actors/allies/ally.gd

基类　Actor

类名引用　Actor、FxArt、Player

常量　TILE L5 · SEARCH_EVERY L6 · SEARCH_RANGE L7 · LOSE_RANGE L8 · FIGHT_LEASH L9 · TELEPORT_DIST L10 · STUCK_TIME L11 · FOLLOW_START L12 · FOLLOW_STOP L13 · SPEED L14 · OUT_OF_COMBAT L15 · REGEN L16 · CLOSE_RANGE L17 · LEAD_MOVE L19 · LEAD_DIST L20 · LEAD_TURN L21 · LEAD_CLOSE L22 · LEAD_GAIN L23 · LEAD_CATCH L24

方法　_enter_tree L42 · _exit_tree L48 · heal_ratio L52 · _physics_process L57 · src_key L61 · _ally_tick L65 · _fight L111 · _busy L115 · _leads L119 · _tick_timers L123 · warp_to_hero L129 · _look_around L146 · _stand_spot L180 · _lead_spot L185 · _lead_to L196 · _follow L205 · _ranged_move L226 · _line_clear L238 · _aim_angle L242 · strike L246 · _on_damaged L252


### [Merc](../game/actors/allies/merc.gd)

路径　game/actors/allies/merc.gd

基类　Ally

类名引用　Actor、Ally、FxArt、MercDefs、Monster、MonsterDefs、Player、Progression、Projectile、StatBlock、WeaponDefs、WeaponRig

常量　NEAR_TILES L5 · BASH_CD L7 · BASH_STUN L8 · BASH_MULT L9 · TAUNT_CD L10 · TAUNT_TIME L11 · TAUNT_RANGE L12 · WALL_BONUS L13 · WALL_COUNT L14 · VOLLEY_CD L15 · VOLLEY_GAP L16 · PIN_CD L17 · PIN_SLOW L18 · PIN_TIME L19 · HOP_CD L20 · HOP_DIST L21 · FIREBALL_CD L22 · FIREBALL_MULT L23 · FIREBALL_SPLASH L24 · FIREBALL_RADIUS L25 · NOVA_CD L26 · NOVA_RANGE L27 · NOVA_SLOW L28 · NOVA_TIME L29 · NOVA_MULT L30 · BLINK_CD L31 · BLINK_DIST L32 · ARROW_SPEED L33 · BOLT_SPEED L34 · ICE L35

方法　setup L60 · _ready L68 · apply_equipment L84 · _weapon_look L102 · revive L115 · _busy L127 · _leads L131 · _fight L135 · _tick_timers L143 · _can_use L164 · _roll L168 · _deal L174 · on_hit L179 · _fight_guard L197 · _land_swing L214 · _taunt L236 · _fight_archer L251 · _shoot_arrow L277 · _pin_hit L283 · _launch L288 · _hop_away L304 · _fight_mage L316 · _fireball_hit L339 · _nova L346 · _blink_away L357 · hurt L374 · resist L393 · _number_color L400 · _on_died L404


### [MercDefs](../game/actors/allies/merc_defs.gd)

路径　game/actors/allies/merc_defs.gd

基类　RefCounted（默认）

类名引用　CharacterSession、Items、Progression、StatBlock

常量　KINDS L4 · ORDER L30 · SLOTS L31

方法　current L34 · is_down L38 · compute L42 · hire L58 · revive L90 · hire_cost L101 · revive_cost L105 · slot_for L109 · allows L118


### [Minion](../game/actors/allies/minion.gd)

路径　game/actors/allies/minion.gd

基类　Ally

类名引用　Actor、Ally、FxArt、FxBolt、FxLib、FxShards、Monster、MonsterDefs、NecroRaise、Player、Progression、Projectile、SceneFeedback、Skill、WeaponRig

内部类　ShieldBit L486

常量　TINT L5 · GOLEM_TAUNT_CD L6 · GOLEM_TAUNT_TIME L7 · GOLEM_TAUNT_RANGE L8 · ARROW_SPEED L9 · SHIELD_TAKE L10 · ARROW_SLOW L11 · ARROW_SLOW_TIME L12 · ANVIL_SPARK L13 · ANVIL_BLAST L14 · ANVIL_BLAST_RANGE L15 · REBIRTH_DELAY L16 · REBIRTH_GAP L17 · STONE_TIME L19 · STONE_GAP L20 · STONE_SIZE L21 · STONE_LIFE L22 · STONE_DMG L23 · STONE L24 · KINDS L28 · HOWL_EVERY L55 · HOWL_R L56 · HOWL_STUN L57 · HOWL_DMG L58 · VOLLEY_CD L62 · VOLLEY_ROUNDS L63 · VOLLEY_ARROWS L64 · VOLLEY_GAP L65 · VOLLEY_HALF L66 · THUNDER_CD L67 · THUNDER_X L68 · THUNDER_R L69 · THUNDER_WINDUP L70 · ROLL_R L516 · ROLL_DMG L517

方法　setup L78 · _ready L90 · apply L119 · _leads L132 · _physics_process L136 · src_key L147 · _tick_timers L151 · _busy L174 · _fight L178 · _land_swing L200 · _interval L223 · _crit L228 · _hero_crit_mult L233 · _hero_power L238 · _taunt L243 · _fight_archer L262 · _arrow L286 · _volley_round L305 · on_screen L318 · _foes_near L326 · _thunder_start L334 · _thunder_land L345 · hurt L371 · _crowned L383 · _hero_has L387 · _stone_rise L392 · grow_up L431 · _rebirth L447 · _anvil_sparks L462 · _anvil_blast L470 · _arrow_slow L480 · _draw L487 · collapse L497 · _number_color L504 · _howl L508 · _roll_call L518 · _on_died L532


## game/actors/anim


### [ActorShadow](../game/actors/anim/actor_shadow.gd)

路径　game/actors/anim/actor_shadow.gd

基类　Node2D

方法　_draw L13


### [BodyAnimator](../game/actors/anim/body_animator.gd)

路径　game/actors/anim/body_animator.gd

基类　Node

类名引用　Combat、GameOptions、SceneFeedback

信号　pose_changed L55

常量　SHADER L5 · KICK_DECAY L6 · HAT_LAG L25

方法　_enter_tree L11 · setup L62 · apply_walk L74 · kick L84 · flash L89 · jitter L94 · pose L99 · set_base L114 · apply_tint L120 · _sync_colors L126 · _process L135


## game/actors/monsters/act7


### [altar_demon](../game/actors/monsters/act7/altar_demon.gd)

路径　game/actors/monsters/act7/altar_demon.gd

基类　Monster

类名引用　Actor、FxLib、FxParticles、Monster、SceneFeedback

常量　STATUE_TEX L4 · SWING_HALF L5 · MAX_GROW L6 · STONE L7 · FEL L8

方法　_setup L23 · set_level L34 · _separation L39 · _think L43 · _reach L64 · _smash L68 · _reset_ai L82 · die L88 · revive L119 · _apply_size L154 · crumble L168 · _tick_dead L191 · death_time L205


### [ancient_berserker](../game/actors/monsters/act7/ancient_berserker.gd)

路径　game/actors/monsters/act7/ancient_berserker.gd

基类　Monster

类名引用　Actor、Boss、FxAfterimage、FxArt、FxLib、FxParticles、FxRing、LightSource、Monster、MonsterDefs、Player、SceneFeedback、SoftGlow

内部类　CastBar L363

常量　SPIRIT_TEX L4 · SPIRIT_SHADER L5 · SPIRIT L6 · SPIRIT_HI L7 · SPIRIT_DARK L8 · STUN_DR_WINDOW L9 · SWING_HALF L10 · ORDER L11 · IMMUNE_GAP L12 · GHOST_GAP L13 · DEATH_TIME L14 · RISE L15 · BERSERK_TIP L33 · W L364 · H L365

方法　_setup L43 · targetable L62 · take_damage L66 · stun L76 · fear L89 · interrupt L94 · _separation L99 · _reset_ai L103 · _think L110 · _chop L138 · _fixed_hit L158 · cast L167 · _cast_step L194 · _end_cast L203 · _set_invuln L215 · _quake_step L219 · _gather_dust L234 · _slam L250 · _berserk_step L285 · berserk_scale L343 · _show_bar L347 · _hide_bar L357 · _draw L370 · _gather_soul L377 · _enter_spirit L394 · _leave_spirit L422 · body_tex L442 · _ghosts L446 · _soul_motes L454 · appear L467 · entrance L502 · death_time L525 · _on_died L529 · _play_death L550 · _release_soul L577 · _tick_dead L621


### [BoneStorm](../game/actors/monsters/act7/bone_storm.gd)

路径　game/actors/monsters/act7/bone_storm.gd

基类　Node2D

类名引用　Actor、Combat、FxArt、Monster、PrimDraw、SceneFeedback

内部类　Shadows L168

常量　SOUL L5 · SOUL_HI L6 · SOUL_DARK L7 · TEX L8 · FW L9 · FH L10 · HEIGHT L11 · HIT_R L12 · HIT_GAP L13 · LIFE L14 · SWIRL_N L15

方法　_ready L34 · wave L40 · close L46 · aim_at L51 · _process L58 · _shatter L91 · _collide L103 · _strike L126 · _exit_tree L146 · _draw L151 · _draw L171


### [CorpseBlast](../game/actors/monsters/act7/corpse_blast.gd)

路径　game/actors/monsters/act7/corpse_blast.gd

基类　Node2D

类名引用　Combat、FxArt、FxAtmos、FxLib、FxParticles、FxTelegraph、Monster、Plague、PrimDraw、SceneFeedback、SoftGlow

常量　TEX L5 · WINDOW L6

方法　_ready L20 · cancel L38 · _process L49 · _swell L66 · _blast L81 · _near_player L108 · _draw L116


### [DemonBolts](../game/actors/monsters/act7/demon_bolts.gd)

路径　game/actors/monsters/act7/demon_bolts.gd

基类　Node2D

类名引用　Actor、Combat、DemonFx、FxArt、FxLib、SceneFeedback、SoftGlow

内部类　Glow L101 · Shadows L114

常量　HEIGHT L5 · HEAD L6 · LIFE L7 · GLOW_R L8 · HIT_R L9

方法　_ready L21 · ring L33 · close L39 · pop L43 · _process L49 · _collide L71 · _exit_tree L87 · _draw L92 · _ready L104 · _draw L107 · _draw L117


### [DemonDarkness](../game/actors/monsters/act7/demon_darkness.gd)

路径　game/actors/monsters/act7/demon_darkness.gd

基类　RefCounted（默认）

类名引用　Combat、LightSource

常量　DARK L4 · PLAYER_ENERGY L5 · PLAYER_RADIUS L6

方法　begin L9 · end L25 · _player_lights L44


### [DemonFireball](../game/actors/monsters/act7/demon_fireball.gd)

路径　game/actors/monsters/act7/demon_fireball.gd

基类　Node2D

类名引用　Combat、DemonFx、FxArt、FxAtmos、FxBits、FxLib、FxLight、FxSheet、FxTelegraph、SceneFeedback

常量　UP L5 · HEAD L6

方法　_ready L25 · _sky L44 · _place L56 · _process L69 · _trail L82 · _land L103 · _exit_tree L112 · _draw L117


### [DemonFx](../game/actors/monsters/act7/demon_fx.gd)

路径　game/actors/monsters/act7/demon_fx.gd

基类　RefCounted（默认）

类名引用　FxArt、FxAtmos、FxLib、FxLight、FxRipple、SceneFeedback、SoftGlow

常量　LIGHT L4 · GLOW L5 · ORB L6 · MOUTH L7

方法　tex L10 · light L14 · follow_light L25 · glow L32 · spit L43 · impact L52 · blast L69


### [evil_warlock](../game/actors/monsters/act7/evil_warlock.gd)

路径　game/actors/monsters/act7/evil_warlock.gd

基类　Monster

类名引用　Actor、Boss、FxArt、FxLib、FxParticles、FxRing、Monster、MonsterDefs、Player、Projectile、SceneFeedback、SoftGlow、WarlockBeam

常量　CAST_TEX L4 · DEMON L5 · ORB_IDLE L6 · ORB_CAST L7 · STUN_DR_WINDOW L8 · ORDER L9 · VOID L10 · VOID_DARK L11 · FEL L12 · BLOCK_GRACE L13

方法　_setup L33 · targetable L49 · stun L53 · fear L66 · interrupt L71 · _separation L76 · _reset_ai L80 · orb L86 · _physics_process L91 · _think L97 · _bolts L122 · body_tex L134 · stones L138 · cast L142 · _cast_step L163 · _end_cast L178 · _gather L189 · _open_beam L204 · _close_beam L215 · _seg_hit L221 · _death_step L230 · _obliterate L265 · _energy_step L280 · _pick_stone L322 · appear L334 · entrance L368 · _spawn_demons L385 · death_time L406 · _on_died L410 · _dissolve L439 · _tick_dead L453 · _exit_tree L457


### [fallen_king](../game/actors/monsters/act7/fallen_king.gd)

路径　game/actors/monsters/act7/fallen_king.gd

基类　Monster

类名引用　Actor、BoneStorm、Boss、BossStage、CrashTrail、DemonFx、FxArt、FxAtmos、FxLib、FxParticles、FxShards、LightSource、Monster、MonsterDefs、Player、PrimDraw、SoftGlow

内部类　Ward L47

常量　CAST_TEX L4 · FEET_PAD L5 · EYES L6 · CHEST L7 · SLASH_HALF L8 · STUN_DR_WINDOW L9 · IMMUNE_GAP L10 · ORDER L11 · PARTS L13 · DEATH_TIME L14

方法　_ready L52 · _crack L57 · _process L67 · _draw L70 · _setup L80 · targetable L94 · stun L98 · fear L111 · interrupt L116 · take_damage L121 · _separation L131 · _reset_ai L135 · body_tex L143 · _physics_process L147 · _think L158 · _approach L180 · _slash_step L199 · _slash L205 · cast L226 · _cast_step L252 · _end_cast L259 · _gather L270 · _set_ward L285 · _undying_step L302 · _arm L352 · spike_hit L357 · spikes_fired L362 · _spiked L369 · _break_ward L391 · _open_storm L404 · _close_storm L419 · _storm_step L428 · _wave L457 · _bone_hit L472 · _fixed_hit L482 · die L491 · _scatter L500 · part_died L561 · _scatter_step L573 · _readers L602 · _reform L610 · _rise L622 · _final_death L641 · appear L648 · entrance L685 · death_time L705 · _on_died L709 · _clear_all L737 · _tick_dead L751 · _exit_tree L755


### [fire_demon](../game/actors/monsters/act7/fire_demon.gd)

路径　game/actors/monsters/act7/fire_demon.gd

基类　Monster

类名引用　Actor、Boss、Combat、CrashTrail、DemonBolts、DemonDarkness、DemonFireball、DemonFx、FxArt、FxCracks、FxLib、FxLight、FxParticles、FxRing、GiantFireball、Monster、Player、PrimDraw、SceneFeedback、SoftGlow、SparkOrb

内部类　FireGlow L723 · Omen L749

常量　FIRE_SHADER L4 · ART L5 · FIRE_MAP L6 · CHARRED L7 · PIECES L8 · PIECE_JSON L9 · RUBBLE L10 · DEATH_TIME L11 · PIECE_GRAVITY L12 · CHAR_TINT L13 · SMOKE L14 · SMOKE_DARK L15 · EMBER_GAP L16 · STUN_DR_WINDOW L17 · SWING_HALF L18 · ORDER L19 · DARK_TICK L20 · INVULN_TINT L21 · IMMUNE_GAP L22

方法　_setup L52 · _build_fire L63 · _physics_process L82 · _emit_embers L88 · targetable L102 · take_damage L106 · stun L116 · fear L129 · interrupt L134 · _think L139 · mouth L166 · _separation L170 · _reset_ai L174 · _claw L180 · cast L192 · _cast_step L217 · _end_cast L226 · _set_invuln L238 · _gather L249 · _rain_step L264 · _spit L282 · _rain_land L304 · _barrage_step L309 · _wave L327 · _bolt_hit L342 · _dark_step L347 · _dark_begin L365 · _orb_move L383 · _dark_hurt L402 · _giant_begin L415 · _giant_land L438 · _obliterate L452 · _end_dark L464 · _reform L471 · _exit_tree L480 · _set_rage L491 · appear L498 · intro_omen L513 · entrance L519 · death_time L553 · _on_died L557 · _tick_dead L564 · _play_death L569 · _piece_data L612 · _crack L617 · _crumble L641 · _piece_landed L662 · _set_heat L671 · _land_rubble L679 · _emit_smoke L705 · _ready L727 · _process L732 · _draw L738 · _ready L755 · _process L768 · _draw L794


### [FrostWave](../game/actors/monsters/act7/frost_wave.gd)

路径　game/actors/monsters/act7/frost_wave.gd

基类　Node2D

类名引用　Actor、Combat、FxLib、FxParticles、Monster、PrimDraw、SceneFeedback

常量　SHADE_HALF L5 · ICE L6 · ICE_HI L7

方法　_ready L24 · _make_shades L28 · expanding L37 · _process L41 · sheltered L61 · _check L71 · _front_fx L87 · _near_player L110 · _open_arcs L118 · _draw L142 · _draw_charge L157


### [GiantFireball](../game/actors/monsters/act7/giant_fireball.gd)

路径　game/actors/monsters/act7/giant_fireball.gd

基类　Node2D

类名引用　Combat、DemonFx、FxArt、FxAtmos、FxBits、FxLib、FxLight、FxSheet、SceneFeedback

常量　HEAD L5

方法　_ready L22 · _ground L37 · _place L41 · _process L58 · _trail L75 · _exit_tree L98


### [ice_demon](../game/actors/monsters/act7/ice_demon.gd)

路径　game/actors/monsters/act7/ice_demon.gd

基类　Monster

类名引用　Actor、Boss、CrashTrail、FrostWave、FxArt、FxAtmos、FxLib、FxParticles、IceSpire、LightSource、Monster、MonsterDefs、Player、SceneFeedback、SoftGlow

常量　BALL_TEX L4 · ICE L5 · ICE_HI L6 · ICE_DARK L7 · CORE L8 · STUN_DR_WINDOW L9 · SWING_HALF L10 · ORDER L11 · BALL_H L12 · DEATH_TIME L13

方法　_setup L38 · targetable L64 · stun L68 · fear L81 · interrupt L86 · _separation L91 · _reset_ai L95 · body_tex L101 · _think L105 · _swipe L136 · _drift_mist L147 · cast L163 · _cast_step L181 · _end_cast L187 · _gather L197 · _ball_step L215 · _curl L241 · _leap L254 · _fly L268 · _slam L282 · _fixed_hit L302 · _uncurl L311 · _spires_step L321 · _spire_spots L361 · _walkable L378 · _drop L382 · _charge_storm L395 · _blow L407 · _storm_reach L424 · _obliterate L436 · appear L453 · entrance L490 · death_time L512 · _on_died L516 · _shatter_body L548 · _tick_dead L568 · _exit_tree L572


### [IceSpire](../game/actors/monsters/act7/ice_spire.gd)

路径　game/actors/monsters/act7/ice_spire.gd

基类　Node2D

类名引用　Actor、Combat、FxArt、FxAtmos、FxLib、FxParticles、FxTelegraph、LightSource、PrimDraw、SceneFeedback

常量　TEX L5 · CRACKED L6 · UP L7 · ICE L8 · BLOCK_R L9

方法　_ready L23 · _process L32 · _trail L53 · _height L66 · _land L71 · _push_out L85 · crack L97 · shatter L106 · _draw L119


### [king_part](../game/actors/monsters/act7/king_part.gd)

路径　game/actors/monsters/act7/king_part.gd

基类　Monster

类名引用　Actor、BoneStorm、DemonFx、FxArt、FxLib、FxParticles、Monster、PrimDraw、SceneFeedback、SoftGlow

内部类　Ring L25

常量　HIT_GAP L4 · FLY_TIME L5 · BACK_TIME L6

方法　_process L28 · _draw L31 · _setup L40 · targetable L52 · take_damage L56 · stun L70 · fear L75 · _separation L79 · fly_out L83 · recall L95 · _place L111 · _physics_process L119 · _land L133 · _drop_ring L153 · _think L159 · _slash L186 · _mote L196 · _reset_ai L207 · _on_died L211 · _exit_tree L227


### [Plague](../game/actors/monsters/act7/plague.gd)

路径　game/actors/monsters/act7/plague.gd

基类　RefCounted

类名引用　Actor、Player

常量　GREEN L5 · GREEN_HI L6 · GREEN_DARK L7 · NUMBER L8

方法　fixed_hit L11 · drain L20


### [PlagueAura](../game/actors/monsters/act7/plague_aura.gd)

路径　game/actors/monsters/act7/plague_aura.gd

基类　Node2D

类名引用　Actor、Combat、CrashTrail、FxLib、FxParticles、Monster、Plague、PlagueCloud、Player、PrimDraw、SceneFeedback

常量　FADE L5

方法　_ready L21 · spreading L25 · _process L29 · _finish L49 · _exit_tree L60 · _hurt L65 · _kill L76 · _motes L92 · _draw L117 · _draw_warn L135


### [PlagueCloud](../game/actors/monsters/act7/plague_cloud.gd)

路径　game/actors/monsters/act7/plague_cloud.gd

基类　Node2D

类名引用　Actor、Combat、FxLib、FxParticles、Monster、Plague、PrimDraw、SceneFeedback、SoftGlow

常量　PUFFS L5

方法　_ready L22 · dismiss L39 · gone L44 · covers L48 · sheltered L55 · _process L65 · _alpha L82 · _touch L89 · _near_player L103 · _spores L111 · _draw L126


### [plague_mage](../game/actors/monsters/act7/plague_mage.gd)

路径　game/actors/monsters/act7/plague_mage.gd

基类　Monster

类名引用　Actor、Boss、CrashTrail、DemonFx、FxArt、FxAtmos、FxLib、FxParticles、LightSource、Monster、MonsterDefs、Plague、PlagueAura、PlagueCloud、PlagueMark、PrimDraw、Projectile、SceneFeedback、SoftGlow、SoulOrb

内部类　Channel L40

常量　CAST_TEX L4 · ZOMBIE L5 · SKULL_IDLE L6 · SKULL_CAST L7 · CENSER L8 · STUN_DR_WINDOW L9 · IMMUNE_GAP L10 · ORDER L11 · DEATH_TIME L12

方法　_process L43 · _draw L46 · _setup L55 · targetable L67 · stun L71 · fear L84 · interrupt L89 · take_damage L94 · _separation L104 · _reset_ai L108 · body_tex L114 · skull L118 · _physics_process L123 · _think L129 · _bolts L157 · _censer L168 · cast L184 · _cast_step L207 · _end_cast L214 · _set_ward L225 · _gather L235 · _horde_step L250 · _live_zombies L285 · _raise_zombie L290 · _release_horde L314 · note_blast L331 · _open_spread L336 · _tick_clouds L351 · _make_cloud L365 · _cloud_spots L378 · _spread_step L395 · _close_spread L422 · _clear_clouds L432 · _souls_step L443 · _live_orbs L473 · _launch L478 · _soul_struck L501 · _soul_hit L507 · appear L523 · entrance L565 · death_time L587 · _on_died L591 · _clear_all L616 · _sink L643 · _tick_dead L660 · _exit_tree L664


### [PlagueMark](../game/actors/monsters/act7/plague_mark.gd)

路径　game/actors/monsters/act7/plague_mark.gd

基类　Node2D

类名引用　Actor、FxAtmos、FxLib、FxParticles、Plague、PrimDraw、SceneFeedback、SoftGlow

常量　TICK L5 · RING_R L6 · RING_Y L7

方法　of L19 · infected L26 · expose L31 · clear L52 · status L58 · _ready L64 · _process L76 · _source_alive L98 · _turn L102 · _bubbles L114 · _draw L131


### [plague_zombie](../game/actors/monsters/act7/plague_zombie.gd)

路径　game/actors/monsters/act7/plague_zombie.gd

基类　game/actors/monsters/ai/melee.gd

类名引用　CorpseBlast、FxLib、SceneFeedback

方法　wither L8 · dispel L15 · _death_fx L23


### [SoulOrb](../game/actors/monsters/act7/soul_orb.gd)

路径　game/actors/monsters/act7/soul_orb.gd

基类　Node2D

类名引用　Combat、DemonFx、FxArt、FxAtmos、FxLib、FxLight、FxParticles、Monster、Plague、SceneFeedback、SoftGlow

常量　TEX L5 · HEIGHT L6 · LIFT_DROP L7

方法　is_gone L36 · _ready L40 · burst_in L54 · _process L62 · _valid L79 · _steer L83 · _check L95 · _strike L108 · cancel L119 · _end L128 · _exit_tree L144 · _sky L150 · _blast L154 · _fizzle L166 · _look L175 · _near_player L200


### [SparkOrb](../game/actors/monsters/act7/spark_orb.gd)

路径　game/actors/monsters/act7/spark_orb.gd

基类　Node2D

类名引用　Combat、DemonFx、FxArt、FxAtmos、FxBits、FxLib、FxLight、FxSheet、SceneFeedback、SoftGlow

常量　HEIGHT L5

方法　_ready L19 · burst_in L35 · _process L42 · vanish L76


### [WarlockBeam](../game/actors/monsters/act7/warlock_beam.gd)

路径　game/actors/monsters/act7/warlock_beam.gd

基类　Node2D

类名引用　Combat、FxParticles、LightSource、PrimDraw、SoftGlow

枚举　Kind L5

常量　COLORS L7 · SPARK_GAP L11

方法　_ready L28 · close L53 · _process L57 · _sparks L74 · _draw L99 · _draw_progress L131


### [water_fiend](../game/actors/monsters/act7/water_fiend.gd)

路径　game/actors/monsters/act7/water_fiend.gd

基类　game/actors/monsters/act7/water_lord.gd

类名引用　Monster、SceneFeedback、WaterFx

信号　downed L4

常量　FIEND_FLOW L6 · RISE_TIME L7

方法　_flow_map L14 · _uses_skills L18 · _boss_rules L22 · _setup L26 · _separation L32 · rise L44 · die L60 · flow_away L90 · _exit_tree L95 · death_time L101 · _on_died L105


### [WaterFx](../game/actors/monsters/act7/water_fx.gd)

路径　game/actors/monsters/act7/water_fx.gd

基类　RefCounted

类名引用　Combat、FxLib、FxParticles、PrimDraw、SceneFeedback

内部类　Ripples L26 · Shell L62 · WaterRush L83 · CalmRipples L270 · WaterBlob L296 · Puddle L333

常量　WATER_DEEP L5 · WATER_MID L6 · WATER_LIGHT L7 · FOAM L8 · FOAM_DARK L9 · COLORS L10 · STREAMS L84 · STARTS L271 · LIFE L272 · FROM L273 · TO L274

方法　splash L13 · _process L34 · _draw L44 · _process L66 · _draw L70 · _ready L94 · _perimeter L102 · _process L114 · _tick_in L129 · _tick_out L169 · _splash L184 · _rush L190 · _back L194 · _head L198 · _draw L205 · _draw_stream L228 · _draw_vortex L254 · _process L277 · _draw L284 · _process L304 · _draw L325 · _process L340 · _draw L355


### [water_lord](../game/actors/monsters/act7/water_lord.gd)

路径　game/actors/monsters/act7/water_lord.gd

基类　Monster

类名引用　Actor、Boss、FxAfterimage、FxLib、FxParticles、FxRing、FxSlash、Monster、MonsterDefs、SceneFeedback、WaterFx

常量　SHADER L4 · ART L5 · FLOW_MAP L6 · FIEND L7 · SWING_HALF L8 · FORM_TIME L9 · FORM_HOLD L10 · DEATH_TIME L11 · DRIP_GAP L12 · FIST_HEIGHT L13 · SPLIT_OUT L14 · SPLIT_FLY L15 · MERGE_TIME L16 · REFORM_HOLD L17 · CHARGE_PAUSE L18 · STUN_DR_WINDOW L19 · IMMUNE_GAP L20 · INVULN_TINT L21 · ORDER L22

方法　_flow_map L50 · _uses_skills L54 · _boss_rules L58 · _setup L64 · _physics_process L87 · targetable L95 · take_damage L99 · stun L109 · fear L122 · interrupt L127 · _tick_skill_cd L132 · _separation L137 · _reset_ai L141 · _think L147 · _punch L213 · _splash_arc L226 · _emit_drips L263 · _set_shell L280 · cast L290 · _end_cast L310 · start_split L323 · _spawn_fiends L335 · _land L370 · _on_fiend_downed L374 · _reform L399 · start_flood L414 · _flood_pose L427 · _end_flood L435 · start_charge L443 · _aim_dash L453 · _dash_reach L465 · _begin_dash L474 · _tick_dash L487 · _hit_by_dash L501 · _stop_dash L512 · _end_charge L522 · _dash_trail L529 · appear L555 · entrance L572 · _formed L596 · _set_solidity L603 · _form_splash L609 · death_time L627 · _on_died L631 · _tick_dead L661 · _exit_tree L665


## game/actors/monsters/ai


### [burrower](../game/actors/monsters/ai/burrower.gd)

路径　game/actors/monsters/ai/burrower.gd

基类　Monster

类名引用　Actor、FxCracks、FxLib、Monster

常量　RISE_TIME L4 · SINK_TIME L5 · STAGGER_MS L6

方法　_setup L17 · targetable L25 · _on_notice L29 · _think L33 · _think_under L74 · _begin_warn L88 · _erupt L105 · _think_surface L119 · _strike L131 · _begin_sink L141 · _set_under L146 · _reset_ai L155 · stun L162 · fear L168 · _draw_overlay L174


### [caster](../game/actors/monsters/ai/caster.gd)

路径　game/actors/monsters/ai/caster.gd

基类　Monster

类名引用　Actor、BloodPool、DelayedBlast、FxLib、Monster、Projectile

方法　_setup L11 · _think L20 · _after_cast L90 · _blink L95 · _blink_fx L115 · _reset_ai L126


### [charger](../game/actors/monsters/ai/charger.gd)

路径　game/actors/monsters/ai/charger.gd

基类　Monster

类名引用　Actor、BloodPool、FxLib、Monster

常量　STAGGER_MS L4

方法　_setup L17 · _think L23 · _drop_fire L116 · _my_turn L126 · _begin_warn L134 · _begin_charge L144 · _end_charge L155 · _back_off L164 · _after_move L169 · _reset_ai L185


### [drifter](../game/actors/monsters/ai/drifter.gd)

路径　game/actors/monsters/ai/drifter.gd

基类　Monster

类名引用　Actor、FxLib、MapGrid、Monster

方法　_setup L7 · _think L12 · _sting L31


### [exploder](../game/actors/monsters/ai/exploder.gd)

路径　game/actors/monsters/ai/exploder.gd

基类　Monster

类名引用　Actor、FxLib、FxShards、FxTelegraph、Monster

常量　PLAYER_BLAST_GAP_MS L4

方法　_setup L14 · _think L20 · _on_died L48 · _tick_dead L56 · _explode L72 · _reset_ai L107


### [fire_taker](../game/actors/monsters/ai/fire_taker.gd)

路径　game/actors/monsters/ai/fire_taker.gd

基类　Monster

类名引用　Actor、Campfire、Frost、FxLib、LightSource、Monster

常量　LIT_TEX L4 · FIRE L5

方法　_setup L14 · _on_hurt L20 · _think L26 · _fight L72 · _find_fire L82 · _steal L98 · _stop_steal L115 · _take_fire L121 · _strike L134 · _reset_ai L146


### [heavy](../game/actors/monsters/ai/heavy.gd)

路径　game/actors/monsters/ai/heavy.gd

基类　Monster

类名引用　Actor、FxLib、Monster、WaterWave

常量　BREAK_TIME L4 · PUNCH_COOLDOWN L5

方法　_setup L14 · _think L22 · _start_big L84 · _sweep L99 · _slam L113 · _reset_ai L137 · _draw_overlay L144


### [lurker](../game/actors/monsters/ai/lurker.gd)

路径　game/actors/monsters/ai/lurker.gd

基类　Monster

类名引用　Actor、FxLib、MapGrid、Monster

常量　LEAP_TIME L4 · LEAP_HEIGHT L5 · DIVE_TIME L6 · WATER_SEARCH L7 · NEAR_PLAYER L8 · STAGGER_MS L9

方法　_setup L25 · targetable L36 · _on_notice L40 · _think L44 · _think_hidden L85 · _begin_warn L111 · _leap_out L129 · _arc L139 · _land L148 · _think_shore L162 · _strike L180 · _dive L191 · _place L203 · _water_near L212 · _swim_dir L230 · _submerge L241 · _surface L252 · _reset_ai L261 · _draw_overlay L268


### [melee](../game/actors/monsters/ai/melee.gd)

路径　game/actors/monsters/ai/melee.gd

基类　Monster

类名引用　Actor、FxLib、Monster、SceneFeedback

常量　RISE_TIME L4

方法　_setup L10 · targetable L19 · _think L23 · _rise L59 · _start_attack L73 · _strike L78 · _reset_ai L90 · _draw_overlay L97


### [phantom](../game/actors/monsters/ai/phantom.gd)

路径　game/actors/monsters/ai/phantom.gd

基类　game/actors/monsters/ai/melee.gd

类名引用　Actor、FxLib、Monster、SceneFeedback

方法　_setup L8 · _think L13 · _split L20 · _clear_decoys L32 · _on_damaged L40 · _on_died L47


### [phantom_decoy](../game/actors/monsters/ai/phantom_decoy.gd)

路径　game/actors/monsters/ai/phantom_decoy.gd

基类　game/actors/monsters/ai/melee.gd

类名引用　Actor

方法　_setup L4 · _think L11 · _modify_incoming L16 · _strike L20


### [ranged](../game/actors/monsters/ai/ranged.gd)

路径　game/actors/monsters/ai/ranged.gd

基类　Monster

类名引用　Actor、Monster、Projectile

常量　VOLLEY_DRAW L4

方法　_setup L11 · _think L15 · _begin_draw L41 · order_volley L47 · _release L54 · _reset_ai L65


### [reviver](../game/actors/monsters/ai/reviver.gd)

路径　game/actors/monsters/ai/reviver.gd

基类　Monster

类名引用　Actor、FxBeam、FxLib、Monster、Projectile

方法　_setup L11 · _think L16 · _start_chant L64 · _beam_color L84 · _stop_chant L88 · _on_hurt L97 · _reset_ai L105


### [skirmisher](../game/actors/monsters/ai/skirmisher.gd)

路径　game/actors/monsters/ai/skirmisher.gd

基类　Monster

类名引用　Actor、Monster

常量　WING_TEX L4 · WING_ROOT L5

方法　_setup L15 · _physics_process L36 · _think L45 · _end_dive L81 · _reset_ai L86 · _draw_overlay L90


### [snow_wolf](../game/actors/monsters/ai/snow_wolf.gd)

路径　game/actors/monsters/ai/snow_wolf.gd

基类　game/actors/monsters/ai/swarm.gd

类名引用　Actor、Frost

常量　RING_OUT L4

方法　_setup L9 · _think L14


### [swarm](../game/actors/monsters/ai/swarm.gd)

路径　game/actors/monsters/ai/swarm.gd

基类　Monster

类名引用　Actor、Monster

常量　FLEE_TIME L4 · CROUCH L5 · POUNCE_TIME L6 · POUNCE_SPEED L7

方法　_setup L18 · _think L26 · _start_attack L78 · _strike L83 · _on_ally_died L94 · _reset_ai L106


## game/actors/monsters/bosses


### [anvil_boss](../game/actors/monsters/bosses/anvil_boss.gd)

路径　game/actors/monsters/bosses/anvil_boss.gd

基类　Boss

类名引用　Actor、Boss、DelayedBlast、FireStripes、FxBoss、FxLib

常量　CHANT L4 · SWING_HALF L5 · STRIPES L6 · STRIPE_W L7

方法　_setup L16 · _fight L23 · _hammer L94 · _sparks L106 · _mold L132 · _stripe L157 · _reset_ai L176 · stun L182


### [bellows_chain](../game/actors/monsters/bosses/bellows_chain.gd)

路径　game/actors/monsters/bosses/bellows_chain.gd

基类　Monster

类名引用　Actor、Monster

方法　_setup L7 · _modify_incoming L15 · _think L19 · _on_died L23


### [blood_queen](../game/actors/monsters/bosses/blood_queen.gd)

路径　game/actors/monsters/bosses/blood_queen.gd

基类　Boss

类名引用　Actor、BloodPool、Boss、FxBoss、FxLib、Projectile

常量　SCREAM_TIME L4 · ARC_WINDUP L5 · SUMMON_AT L6 · PILLAR_STUN L7

方法　_setup L20 · echo_tint L38 · _on_notice L42 · _fight L46 · _sweep L116 · _arc L129 · _summon_imps L139 · _change_phase L153 · _start_rain L169 · _rain_hit L189 · _start_charge L205 · _charging L218 · _reset_ai L248 · stun L254


### [bone_cage](../game/actors/monsters/bosses/bone_cage.gd)

路径　game/actors/monsters/bosses/bone_cage.gd

基类　Monster

类名引用　Actor、Monster、Player

常量　MAX_TIME L4

方法　_setup L9 · _modify_incoming L19 · _think L23 · _after_move L35 · _release L41 · _on_died L47 · _exit_tree L52


### [bone_king](../game/actors/monsters/bosses/bone_king.gd)

路径　game/actors/monsters/bosses/bone_king.gd

基类　Boss

类名引用　Actor、Boss、DelayedBlast、FloodRing、FxBoss、FxLib、FxShards、MonsterAffixes

常量　NAMES_TIME L4 · PACE L5 · FAN L6 · SPIKE_STEP L7 · SPIKE_GAP L8

方法　_setup L22 · player_in_arena L35 · _fight L40 · _start_sweep L99 · _sweep L107 · _raise L121 · _soldier L130 · _start_cage L142 · _cage_hit L153 · _start_spikes L171 · _spikes L179 · _change_phase L202 · _drain L230 · reset_fight L236 · _on_died L241 · _reset_ai L246 · stun L252


### [Boss](../game/actors/monsters/bosses/boss.gd)

路径　game/actors/monsters/bosses/boss.gd

基类　Monster

类名引用　Actor、BloodPool、FxLib、Monster

常量　RESET_DELAY L5 · HIT_CAP L6 · SLOW_MO L8 · SLOW_SCALE L9 · STUN_DR_WINDOW L10 · HIGHLIGHT L11 · BIG_HINTS L13 · ECHO_TINT L62 · ECHO_RAIN L64 · ECHO_CD L65 · ECHO_TRAIL_STEP L66 · ECHO_WHISPER L67 · ECHO_FIRE_EVERY L68 · ECHO_DECOY_HEAL L69

方法　title L77 · _ready L84 · _fight L96 · player_in_arena L100 · _update_awareness L105 · _think L110 · reset_fight L125 · _echo_look L142 · echo_tint L148 · echo_trail L152 · echo_fire L161 · call_minion L172 · arena_point L181 · stun L186 · big_warning L197 · _on_died L214 · _exit_tree L227


### [burn_throat](../game/actors/monsters/bosses/burn_throat.gd)

路径　game/actors/monsters/bosses/burn_throat.gd

基类　Boss

类名引用　Actor、Boss、DelayedBlast、FxBoss、FxLib

常量　CALLS L4 · ROAR L5 · SINK L6 · SWING_HALF L7 · SPIT_GAP L8 · SPIT_STEP L9

方法　_setup L20 · targetable L29 · _fight L33 · _bite L119 · _spit L130 · _burst L154 · _spawn_worms L168 · _set_under L175 · _reset_ai L184 · stun L192 · _draw_overlay L198


### [dark_god](../game/actors/monsters/bosses/dark_god.gd)

路径　game/actors/monsters/bosses/dark_god.gd

基类　Boss

类名引用　Actor、Boss、DelayedBlast、FireStripes、FloodRing、FxBoss、FxLib、WhisperWave

常量　DIR L4 · FORMS L5 · AT L6 · QUOTES L7 · LAST_WORDS L8 · CHANGE_TIME L9 · CHARGE_STUN L10 · SUCK_ON L11 · SPIKE_STEP L12 · SPIKE_GAP L13 · SPIKE_FAN L14 · STRIPES L15 · STRIPE_W L16 · TINTS L17

方法　_setup L39 · player_in_arena L56 · _fight L61 · _start_rain L158 · _rain_hit L176 · _start_charge L191 · _charging L199 · _start_cage L227 · _cage_hit L237 · _start_spikes L254 · _spikes L261 · _suck L282 · _mold L302 · _whisper L324 · _change_form L346 · _speak L375 · _drain L380 · reset_fight L386 · _on_died L391 · _reset_ai L397 · stun L404


### [drown_hook](../game/actors/monsters/bosses/drown_hook.gd)

路径　game/actors/monsters/bosses/drown_hook.gd

基类　Boss

类名引用　Actor、Boss、ChainHook、FxBoss、FxLib、MapGrid

常量　CALLS L4 · ROAR L5 · JUMP_TIME L6 · JUMP_HEIGHT L7 · UNDER_TIME L8 · SWING_HALF L9

方法　_setup L25 · targetable L36 · _fight L40 · _start_swing L124 · _swing L134 · _start_hook L146 · _throw L157 · _rest L172 · _start_dive L177 · _begin_rise L194 · _arc L208 · _burst L217 · _set_under L233 · _nearest_water L248 · _find_water L261 · _spawn_lurkers L274 · _reset_ai L285 · stun L295


### [face_decoy](../game/actors/monsters/bosses/face_decoy.gd)

路径　game/actors/monsters/bosses/face_decoy.gd

基类　game/actors/monsters/ai/phantom_decoy.gd

类名引用　Actor、Boss、DelayedBlast、FxBeam、FxLib、Projectile、SceneFeedback

常量　ECHO_BOLT_CD L9

方法　_setup L12 · _think L17 · _echo L34 · vanish L38 · _on_died L44


### [furnace_lord](../game/actors/monsters/bosses/furnace_lord.gd)

路径　game/actors/monsters/bosses/furnace_lord.gd

基类　Boss

类名引用　Actor、BloodPool、Boss、DelayedBlast、FxBoss、FxLib

常量　OPEN_TIME L4 · SUCK_SOUND L5 · PACE L6 · CHAIN_SPOTS L7

方法　_setup L25 · player_in_arena L40 · _fight L45 · _sweep L103 · _pour L115 · _mark_hit L135 · _mark_fire L143 · _change_phase L158 · sucking L177 · _suck L181 · chain_broken L206 · _reset_ai L216 · stun L223


### [gravedigger](../game/actors/monsters/bosses/gravedigger.gd)

路径　game/actors/monsters/bosses/gravedigger.gd

基类　Boss

类名引用　Actor、Boss、FxBoss、FxLib、Projectile

常量　SINK L4 · HUG_TIME L5

方法　_setup L16 · _on_notice L25 · targetable L33 · _fight L37 · _bolt L118 · _shovel L130 · _raise L141 · _on_hurt L155 · _burst L164 · _set_burrowed L178 · _reset_ai L186 · stun L193 · _draw_overlay L199


### [iron_jaw](../game/actors/monsters/bosses/iron_jaw.gd)

路径　game/actors/monsters/bosses/iron_jaw.gd

基类　Boss

类名引用　Actor、Boss、FxBoss、FxLib、FxTelegraph、WaterJet

常量　GATES L4 · PULL L5

方法　_setup L13 · _fight L19 · _punch L66 · _start_smash L77 · _smash L85 · _open_gates L97 · _jet L114 · _clip L141 · _on_jet_end L152 · reset_fight L159 · _reset_ai L167 · stun L173


### [kamen](../game/actors/monsters/bosses/kamen.gd)

路径　game/actors/monsters/bosses/kamen.gd

基类　Boss

类名引用　Actor、Boss、DelayedBlast、FxLib、MapGrid、PrimDraw

内部类　CoinSlick L196

常量　SWING_HALF L4 · TEX L197

方法　_setup L14 · reset_fight L21 · _on_died L27 · _clear_cracks L32 · _fight L40 · _swing L97 · _throw_coins L108 · _coin_slick L132 · _smash L146 · _horn L173 · _ready L203 · _process L208 · _draw L215


### [pustule](../game/actors/monsters/bosses/pustule.gd)

路径　game/actors/monsters/bosses/pustule.gd

基类　Monster

类名引用　Actor、FxLib、FxTelegraph、Monster

方法　_setup L8 · _think L16 · _after_move L24 · launch L29 · knockback L33 · _on_died L37


### [rot_mother](../game/actors/monsters/bosses/rot_mother.gd)

路径　game/actors/monsters/bosses/rot_mother.gd

基类　Boss

类名引用　Actor、BloodPool、Boss、FxBoss、FxLib、Monster、MonsterDefs、Progression

常量　SWELL L4 · PUSTULES L5 · PUSTULE_LIFT L6

方法　_setup L16 · _grow_pustules L25 · _on_notice L43 · _after_move L47 · _fight L51 · _slap L92 · _spew L102 · _birth L123 · pustule_popped L134 · corpse_blast L141 · reset_fight L145 · _on_died L150 · _reset_ai L158 · stun L164


### [salt_hag](../game/actors/monsters/bosses/salt_hag.gd)

路径　game/actors/monsters/bosses/salt_hag.gd

基类　Boss

类名引用　Actor、BloodPool、Boss、DelayedBlast、FxLib

常量　SWING_HALF L4

方法　_setup L14 · _fight L21 · _home_step L82 · _swing L87 · _throw L98 · _salt_pool L122 · _pickle L135


### [thousand_face](../game/actors/monsters/bosses/thousand_face.gd)

路径　game/actors/monsters/bosses/thousand_face.gd

基类　Boss

类名引用　Actor、Boss、FxBoss、FxLib、Monster、Projectile

常量　SWING_HALF L4 · FAN L5 · SPLIT_TIME L6

方法　_setup L16 · _fight L24 · _claw L85 · _bolts L96 · _split L107 · _clear_decoys L127 · _on_damaged L134 · _reset_ai L145 · stun L151


### [tide_caller](../game/actors/monsters/bosses/tide_caller.gd)

路径　game/actors/monsters/bosses/tide_caller.gd

基类　Boss

类名引用　Actor、BellWave、Boss、FxLib、MapGenerator、MapGrid、Player、TideBell、WaterPatch

常量　SWING_HALF L4 · BELL_REACH L5 · WALK_GIVE_UP L6

方法　setup_arena L21 · _setup L54 · reset_fight L62 · _on_died L67 · _calm L72 · _fight L80 · _wobble L167 · _pick_bell L174 · _ring L186 · _end_round L204 · _rage L212 · _begin_charge L223 · _swing L230 · _on_bell_rung L242 · _drown_check L251


### [tide_lord](../game/actors/monsters/bosses/tide_lord.gd)

路径　game/actors/monsters/bosses/tide_lord.gd

基类　Boss

类名引用　Actor、Boss、Breakable、Combat、DelayedBlast、FxLib、MapGrid、Monster、Player、Projectile、TideBell、WaterPatch

内部类　LotMark L453 · AltarStake L500

常量　NAMES L4 · PHASE_LINES L5 · STAKE_NEAR L6 · CORE_R L7 · RING_R L8

方法　setup_arena L34 · _nearest_pad L87 · _patch L98 · _setup L106 · reset_fight L119 · _on_died L124 · _calm L129 · tide_text L142 · _fight L148 · _to_phase L218 · _say L250 · _call_name L254 · _throw_lot L289 · _wave L311 · _slap L319 · _raise_stakes L328 · _sink_stakes L342 · _alive_stakes L351 · _update_rings L355 · _tick_undertow L371 · _tick_great_tide L386 · _throw_drowned L396 · _last_page L415 · _page_hit L425 · _drown_check L439 · _process L460 · _burst L480 · _draw L494 · make L501 · special L507


### [tusk](../game/actors/monsters/bosses/tusk.gd)

路径　game/actors/monsters/bosses/tusk.gd

基类　Boss

类名引用　Actor、Boss、FxBoss、FxLib

常量　WAVES L4 · SCREAM L5 · RAGE_MULT L6

方法　_setup L18 · _speed L27 · _fight L31 · _slash L97 · _start_leap L111 · _land L121 · _spawn_wave L133 · _reset_ai L142 · stun L151


### [vasily](../game/actors/monsters/bosses/vasily.gd)

路径　game/actors/monsters/bosses/vasily.gd

基类　Boss

类名引用　Actor、Boss、Campfire、Combat、Frost、FxLib、IcePillar、LightSource、MapGrid、Monster、SceneFeedback

内部类　ThrownAxe L280

常量　AXE_TEX L4 · SITTER_TEX L5 · MOTHER_TEX L6 · KID_SIT_TEX L7 · KID_ICE_TEX L8 · KID_TEX L9 · ROOM L10 · LAMP_COL L11 · LAMP_AT L12 · FETCH_GAP L13 · FEED_TIME L14 · MIN_PILLARS L15 · SMASH_GIVE_UP L16 · SWEEP_HALF L17

方法　setup_arena L53 · _build L70 · _prop L96 · _block L111 · _in_room L119 · _update_awareness L123 · _on_notice L128 · _setup L136 · _fight L154 · _sweep_r L263 · _throw L267 · _ready L290 · _physics_process L294 · _draw L313 · _next_kid L319 · _ice_waiting L327 · _kids_done L334 · _fetch_step L341 · _carry_step L360 · _drop L369 · _save L404 · _tick_kids L423 · _carry_stop L439 · _taken L444 · _gone_step L462 · _set_gone L474 · targetable L481 · stun L485 · _reset_ai L491 · _begin_leave L497 · _leave_step L517 · _storm_on L526 · _start_smash L540 · _smash_step L567 · _break_pillar L582 · _tug L599 · take_damage L612 · _kneeling L626 · _modify_incoming L630 · _steer L634 · _toast L655 · reset_fight L661 · _on_died L706


### [whitethroat](../game/actors/monsters/bosses/whitethroat.gd)

路径　game/actors/monsters/bosses/whitethroat.gd

基类　Boss

类名引用　Actor、Boss、Frost、FxLib、MapGrid

常量　RING_OUT L4 · STEP_ANGLES L5

方法　_setup L21 · _make_fires L30 · _lit_fires L41 · _fight L49 · _prowl L124 · _end_pounce L151 · _start_drag L158 · _drag_step L178 · _howl L195 · _modify_incoming L210 · reset_fight L220 · _draw_overlay L226


## game/actors/monsters/elites


### [barnacle_guard](../game/actors/monsters/elites/barnacle_guard.gd)

路径　game/actors/monsters/elites/barnacle_guard.gd

基类　game/actors/monsters/ai/charger.gd

类名引用　Actor、FxLib、MapGrid、SceneFeedback

方法　_setup L9 · _think L15 · _modify_incoming L25 · _draw_overlay L38


### [captain](../game/actors/monsters/elites/captain.gd)

路径　game/actors/monsters/elites/captain.gd

基类　game/actors/monsters/ai/melee.gd

类名引用　Actor、FxLib、Monster、SceneFeedback

方法　_setup L7 · _think L12 · _order_volley L19 · _modify_incoming L36


### [caravan_leader](../game/actors/monsters/elites/caravan_leader.gd)

路径　game/actors/monsters/elites/caravan_leader.gd

基类　game/actors/monsters/ai/melee.gd

类名引用　Actor、FxLib、Monster、SceneFeedback

方法　_setup L8 · _think L13 · _alive_mules L39 · _blow L47


### [fire_douser](../game/actors/monsters/elites/fire_douser.gd)

路径　game/actors/monsters/elites/fire_douser.gd

基类　game/actors/monsters/ai/melee.gd

类名引用　FxLib、Monster、PrimDraw、SceneFeedback

内部类　AuraRing L47

常量　DOUSE_HOLD L4

方法　_setup L9 · _after_move L17 · _heavy_resolve L30 · _on_died L41 · _ready L52 · _process L56 · _draw L60


### [ice_coffin](../game/actors/monsters/elites/ice_coffin.gd)

路径　game/actors/monsters/elites/ice_coffin.gd

基类　game/actors/monsters/ai/melee.gd

类名引用　Actor、FxLib、SceneFeedback

常量　OPEN_TEX L4

方法　_setup L12 · _think L19 · _in_warmth L35 · _thaw L46 · _modify_incoming L61 · _draw_overlay L71


### [matron](../game/actors/monsters/elites/matron.gd)

路径　game/actors/monsters/elites/matron.gd

基类　game/actors/monsters/ai/caster.gd

类名引用　Actor、FxBeam、FxLib、Monster、SceneFeedback

常量　SACRIFICE_TIME L4

方法　_setup L11 · _think L18 · _cast_shields L43 · _start_sacrifice L55


### [overseer](../game/actors/monsters/elites/overseer.gd)

路径　game/actors/monsters/elites/overseer.gd

基类　game/actors/monsters/ai/swarm.gd

类名引用　Actor、FxLib、SceneFeedback

方法　_setup L7 · _think L12 · _rally L19


### [wailer](../game/actors/monsters/elites/wailer.gd)

路径　game/actors/monsters/elites/wailer.gd

基类　game/actors/monsters/ai/reviver.gd

类名引用　Actor、FxLib、SceneFeedback

方法　_setup L7 · _think L12 · _wail L19


## game/actors/monsters


### [Monster](../game/actors/monsters/monster.gd)

路径　game/actors/monsters/monster.gd

基类　Actor

类名引用　Actor、Beacon、BloodPool、Boss、Combat、DelayedBlast、FxLib、FxShards、FxSpell、FxTelegraph、LightSource、MonsterAffixes、MonsterDefs、MonsterRemains、Poison、Progression、Projectile、WeaponRig

框架依赖　framework/combat/effect_set.gd

信号　freeze_changed L29 · shield_absorbed L30 · element_scaled L31

常量　EffectSet L5 · Overlay L6 · EliteRing L7 · TILE L9 · BASE_LIFE L10 · REMAINS_TIME L11 · REVIVE_WINDOW L12 · RESPAWN_AFTER L13 · REVIVE_TIME L14 · SLEEP_DIST L15 · LEASH L16 · ALERT_RADIUS L17 · SEPARATION L18 · EMERGE_TIME L19 · MAX_SHOOTERS L20 · SCREEN_HALF L21 · STATE_POSES L24 · POSE_NAMES L26 · ELEMENT_ORDER L83 · RETARGET L435 · SWITCH_RATIO L436 · ENRAGE_SPEED L441 · AFFIX_ELEM L666 · FIXED_ELEM L667 · FLOW_STUN L828 · FLOW_STUN_CD L829 · BURN_MAX L1238 · BURN_TICK L1239 · HEAVY_FREEZE L1240 · ICE_TINT L1241 · HEAVY_CURSE L1353 · DECREPIFY_DAMAGE L1354 · CURSE_COLORS L1355 · COLD_RADIUS L1427 · SHOCK_RADIUS L1428 · FIRE_RADIUS L1429

方法　_elements L88 · _duration L94 · _set_duration L98 · set_level L147 · prm L153 · tiles L164 · _ready L168 · _physics_process L208 · strand L279 · _setup L287 · _think L291 · _after_move L295 · _on_notice L299 · _on_ally_died L303 · _on_hurt L307 · _reset_ai L311 · _draw_overlay L315 · needs_overlay L319 · go L324 · _load_poses L331 · stun L344 · make_statue L352 · wake_statue L362 · emerge L377 · is_stunned L385 · heavy L389 · fear L393 · is_feared L405 · interrupt L409 · _flee L419 · _player L430 · _fight_target L445 · taunt L470 · _update_awareness L482 · notice L493 · nearby_monsters L505 · dist_to L516 · in_reach L520 · face L525 · on_screen L529 · chase L537 · keep_distance L541 · wander L552 · _enter_tree L561 · _notification L573 · _straight_clear L581 · _separation L597 · _push_from L609 · hit_player L628 · friends_in L645 · hit_circle L649 · hit_cone L656 · elem_of L670 · elem_into L681 · elem_hint L689 · _heavy_def L703 · _heavy_ready L707 · _heavy_start L724 · _heavy_step L749 · _heavy_resolve L783 · _heavy_after L819 · _flow_hit L831 · _heavy_hit_wall L844 · _heavy_stop_dash L852 · claim_shot L858 · shoot L874 · ensure_ring L896 · skill_base L906 · summon L911 · telegraph_circle L923 · telegraph_cone L930 · telegraph_line L940 · _add_tele L950 · clear_telegraphs L957 · part_raise L964 · part_swing L969 · part_aim L974 · hand_pos L980 · targetable L984 · center L988 · take_damage L992 · _elem_scale L1012 · _modify_incoming L1023 · heal L1027 · _on_damaged L1033 · _on_died L1041 · _variant_on_hit L1058 · _variant_on_death L1071 · _begin_death L1097 · _finish_death L1109 · _death_fx L1123 · _tick_dead L1159 · can_revive L1177 · has_corpse L1181 · consume_corpse L1185 · revive L1192 · respawn L1201 · _come_back L1209 · _clear_remains L1227 · _exit_tree L1233 · ignite L1244 · consume_burn L1250 · _burn_tick L1254 · chill L1262 · freeze L1269 · is_frozen L1283 · thaw L1287 · shock L1300 · imprison L1305 · _hold_still L1317 · element_count L1328 · _tick_elements L1339 · _draw_elements L1349 · status_list L1359 · curse_with L1388 · damage_taken_mult L1403 · slow_factor L1408 · cursed L1413 · curse_pow L1417 · _tick_affixes L1432 · _affix_on_hurt L1438 · _affix_on_death L1459


### [MonsterAffixes](../game/actors/monsters/monster_affixes.gd)

路径　game/actors/monsters/monster_affixes.gd

基类　RefCounted（默认）

类名引用　Monster、Tiers

常量　NAMES L4 · CHAMPION_LIFE L8 · CHAMPION_DAMAGE L9 · RANGED_AI L10 · NO_TELEPORT_AI L11 · COLORS L14

方法　roll L20 · apply L46 · describe L63


### [MonsterDefs](../game/actors/monsters/monster_defs.gd)

路径　game/actors/monsters/monster_defs.gd

基类　RefCounted（默认）

类名引用　Monster、Projectile

常量　DIR L4 · AI L5 · ELITES L6 · BOSSES L7 · ACT7 L8 · DEFS L10 · DUMMY L1186

方法　create L1195 · texture_path L1203 · part_path L1207


### [MonsterRemains](../game/actors/monsters/monster_remains.gd)

路径　game/actors/monsters/monster_remains.gd

基类　Node2D

类名引用　FxShards、Monster

方法　setup L9 · _process L35 · _draw L42


### [TrainingDummy](../game/actors/monsters/training_dummy.gd)

路径　game/actors/monsters/training_dummy.gd

基类　Monster

类名引用　BonePile、Items、Monster、Progression、SkillDefs

常量　IDLE L5 · LIFE L6 · CORPSES L9 · CORPSE_REFILL L10 · CORPSE_EVERY L11 · ALLY_NAMES L12 · DOT_NAMES L13

方法　_setup L26 · _enter_tree L35 · _exit_tree L40 · _physics_process L46 · _tick_corpses L57 · take_damage L80 · knockback L93 · launch L97 · yank L101 · _on_damaged L105 · record L109 · reset L120 · game_time L127 · seconds L131 · dps L135 · engaged L139 · breakdown L143 · source_name L155


## game/actors/player


### [ClassDefs](../game/actors/player/class_defs.gd)

路径　game/actors/player/class_defs.gd

基类　RefCounted（默认）

类名引用　BerserkerSkills、MageSkills、NecroSkills

常量　DEFAULT L4 · LIST L6

方法　id_of L74 · def L79 · display_name L83 · skills L87 · ids L93 · random_name L97


### [Player](../game/actors/player/player.gd)

路径　game/actors/player/player.gd

基类　Actor

类名引用　Actor、Bash、BasicAttack、BonePile、BoneStorm、Boss、CharacterSession、ClassDefs、Combat、FxAfterimage、FxArt、FxBolt、FxLib、FxRing、FxSpell、GuideAxe、IceSpire、KnockSlam、MapGrid、Monster、NecroCurse、NecroRaise、PlagueMark、Poison、Progression、Skill、SkillDefs、SoulOrb、Spell、StatBlock、Thunderstorm、WeaponDefs、WeaponRig、Whirlwind

框架依赖　framework/combat/effect_set.gd、framework/combat/skill_executor.gd、framework/combat/trigger_gate.gd

信号　cast_enhanced L10 · star_started L11 · heavy_hit L12 · blocked_hit L13 · survived_lethal L14 · critical_hit L15 · killing_hit L16 · injury L17 · armor_break_changed L18 · elite_power_started L19 · spirit_started L20 · tide_started L21 · retaliated L22 · soul_harvested L23 · ward_started L24 · skill_started L25 · ride_refused L26

常量　Gate L5 · EffectSet L6 · PlayerTriggers L8 · RIDE_BLOCKED L29 · BASE_LIFE L31 · BASE_SPEED L32 · CRIT_MULT L33 · POTION_MAX L34 · POTION_COOLDOWN L35 · ACQUIRE_RANGE L36 · BREAKABLE_AIM L37 · HEAVY_HIT L38 · LOCK_RANGE L39 · STAGGER_RATIO L40 · STAGGER_TIME L41 · REQUEST_BUFFER L42 · ATK_SPEED_CAP L43 · STEAL_CAP L44 · LEECH_TARGETS L45 · FRENZY_MAX L46 · FRENZY_TIME L47 · KILL_HEAL L49 · RETALIATE_RANGE L50 · RETALIATE_MULT L51 · BLOCK_RAGE L52 · LOW_LIFE L53 · LOW_LIFE_BONUS L54 · FULL_RAGE_BONUS L55 · STRIKE_MULT L56 · WHIRL_RAGE L57 · WHIRL_RAGE_MAX L58 · WHIRL_ONHIT L59 · SWORD_ECHO L61 · THORNS_NEAR L62 · AUTO_WARCRY L63 · CHAIN_TICK_WEAK L65 · CHAIN_TARGETS_WEAK L66 · DANCER_STACKS_WEAK L67 · WARD_RES_WEAK L68 · ECHO_STRIKE_CD_WEAK L69 · CHAIN_RAPID_EVERY_WEAK L70 · CHAIN_RAPID_COST_WEAK L71 · EMBER_MANA_WEAK L72 · CHAIN_TICK L73 · CHAIN_TARGETS L74 · CHAIN_RANGE L75 · CHAIN_MULT L76 · WATCH_SKILLS L78 · SALT_BONUS L79 · SALT_CHILL L80 · SALT_TIME L81 · LATE_BELL_EVERY L82 · LATE_BELL_R L83 · LATE_BELL_DMG L84 · SPIRE_EVERY L85 · SPIRE_RANGE L86 · SPIRE_R L87 · SPIRE_DMG L88 · SPIRE_FREEZE L89 · PLAGUE_EVERY L90 · PLAGUE_SKILLS L91 · PLAGUE_RANGE L92 · PLAGUE_R L93 · PLAGUE_DMG L94 · KING_EVERY L95 · KING_RANGE L96 · KING_COUNT L97 · KING_SPEED L98 · KING_REACH L99 · KING_DMG L100 · COIN_R L102 · COIN_MAX L103 · COIN_DMG L104 · COIN_GAP L105 · AXE_EVERY L107 · SPIRIT_TIME L109 · SPIRIT_SPEED L110 · SPIRIT_GHOST L111 · SPIRIT_COLOR L112 · TIDE_AT L113 · TIDE_TIME L114 · TIDE_CD L115 · TIDE_PUSH L116 · AXE_DMG L117 · SHATTER_RADIUS L120 · SHATTER_MULT L121 · SPREAD_RANGE L122 · SPREAD_TIME L123 · DIG_RANGE L124 · DIG_COMBAT L125 · DIG_TIME L126 · DIG_LIFE L127 · HALF_LIFE L128 · BREAK_STEAL L129 · ABYSS_DMG L131 · ABYSS_TIME L132 · TRI_TIME L133 · TRI_SHOCK L134 · DANCER_STACKS L135 · WARD_RES L136 · WARD_TIME L137 · CLEAR_SHIELD L138 · RIME_CHILL L139 · HARVEST_MORE L140 · ECHO_STRIKE_CD L142 · ECHO_STRIKE_DELAY L143 · ECHO_STRIKE_MULT L144 · LOCK_STACK L145 · LOCK_MAX L146 · LOCK_TIME L147 · STAR_EVERY L148 · STAR_MULT L149 · STAR_TIME L150 · HEAVY_FREEZE_CHANCE L152 · CHILL_SLOW L153 · CHILL_TIME L154 · BURN_PCT L155 · BURN_TIME L156 · CONDUCT_MULT L157 · CONDUCT_RANGE L158 · ALT_TIME L159 · CAST_SPEED_CAP L160 · CAUSE_NEAR L161 · CHAIN_RAPID_EVERY L162 · CHAIN_RAPID_COST L163 · EMBER_MANA L164 · EMBER_PER_STRIKE L165 · TAG_STATS L166 · DURATION_TAGS L167 · SOUL_RANGE L168 · Executor L194 · BEFORE_ECHO L203 · AFTER_ECHO L204

方法　_ready L263 · skill L294 · passive L298 · skill_rank L302 · pval L308 · weapon_kind L312 · is_held L316 · set_pose L320 · set_weapon L324 · apply_stats L329 · hurt L364 · armor_now L390 · taunt_armor L396 · _thorns L401 · _cause_of L411 · resist L430 · _mana_shield L437 · take_damage L452 · request_skill L475 · request_potion L479 · lock_at L483 · current_target L497 · aim_dir L505 · facing_dir L517 · gain_resource L521 · base_resource L525 · mana_points L530 · resource_cap L534 · area_mult L541 · cd_mult L545 · spend_resource L549 · _king_rage L557 · _king_bones L571 · _king_hit L585 · enraged L593 · add_frenzy L597 · frenzy_max L601 · power_mult L606 · attack_speed_factor L610 · total_attack_speed L621 · move_factor L625 · deal_damage L631 · mstat L688 · shout_mult L692 · cast_speed L696 · spam_speed L700 · chain_rapid_extra L705 · cost_mult L709 · spell_base L713 · spell_avg L719 · spell_mult L725 · duration_mult L736 · note_cast L743 · _demon_spire L757 · _plague_skull L782 · _late_bell L809 · _kamen_coins L827 · _throw_axe L850 · _tri_mark L863 · _echo_strike L872 · _lock L889 · chill_time L900 · spell_hit L904 · _ember_mana L957 · dot_hit L962 · _raw_hit L966 · _conduct L989 · ignite L1004 · try_freeze L1012 · on_reanimate L1028 · on_monster_died L1034 · effect_damage L1040 · has_effect L1044 · effect_level L1048 · _leech L1052 · life_steal L1059 · on_elem_death L1068 · shatter_corpse L1077 · spread_burn L1090 · _tick_dig L1101 · _effects_on_hit L1116 · _frame_key L1126 · _new_strike L1130 · _effect_damage L1134 · _lightning L1139 · _on_kill L1146 · _spirit_frenzy L1150 · sword_swing L1156 · _tick_echoes L1164 · _on_block L1184 · _tick_chain L1188 · drink_potion L1207 · revive L1221 · _tide_form L1238 · status_list L1252 · _physics_process L1291 · _ice_slide L1366 · board L1381 · unboard L1389 · paralyze L1395 · _melee_chase L1405 · _in_reach L1419 · _held_of L1423 · _held_repeat L1427 · _handle_requests L1431 · _start L1435 · _before_skill L1442 · _tick_resource L1447 · _tick_buffs L1465 · _ignores_damage L1489 · _number_color L1493 · _on_damaged L1497 · _on_died L1509


### [player_triggers](../game/actors/player/player_triggers.gd)

路径　game/actors/player/player_triggers.gd

基类　RefCounted

类名引用　Actor、Bash、Boss、Monster、Player、Skill、Spell、StatBlock、Warcry、Whirlwind

框架依赖　framework/combat/effect_triggers.gd

常量　Router L3

方法　_init L9 · _chain_interval L43 · tick L47 · _pain L54 · _thorns L58 · _ward L62 · _spread L67 · _mana L71 · _plague_skill L75 · _cold L79 · _changed_element L83 · _heavy L87 · _bashing L91 · _spinning L95 · _elite L99 · _skull L103 · _alternate L107 · _spire L113 · _bell L117 · _star L121 · _tri L127 · _echo L133 · _axe L137 · _lock L141 · _bolt L145 · _whirl L149 · _coins L153 · _elite_power L157 · _harvest L162 · _heal L168 · _warcry L172 · _spirit L177 · _rage L181 · _retaliate L185


## game/actors/player/skills


### [Bash](../game/actors/player/skills/bash.gd)

路径　game/actors/player/skills/bash.gd

基类　Skill

类名引用　Actor、FxAfterimage、FxArt、FxLib、FxLight、KnockSlam、Player、Progression、Skill、SkillDefs

常量　FLY L5 · SLAM_RATIO L6 · WINDUP L7 · STRIKE L8 · TOTAL L9 · MAX_LUNGE L10 · TAP L11 · FRONT L12

方法　_init L27 · aims_by_drag L32 · aim_shape L36 · steering L41 · begin L45 · guarding L50 · guard_dir L54 · absorb L64 · _begin L81 · _update L97 · _release L133 · _strike L162 · _drop_glow L199 · _end L205


### [BasicAttack](../game/actors/player/skills/basic_attack.gd)

路径　game/actors/player/skills/basic_attack.gd

基类　Skill

类名引用　FxArt、Skill

常量　RAGE_GAIN L5 · HALF_ANGLE L6 · KNOCKBACK L7

方法　_begin L14 · full_time L27 · aim_shape L31 · _update L37 · _strike L49


### [BerserkerSkills](../game/actors/player/skills/berserker_skills.gd)

路径　game/actors/player/skills/berserker_skills.gd

基类　RefCounted（默认）

类名引用　Boss、SkillDefs

常量　PAGES L4 · ATTACK L5 · OLD_IDS L7 · SANDBOX_SLOTS L9 · PAGE_IDS L11 · LIST L17 · SCRIPTS L118

方法　passive_mods L129


### [ChainAxe](../game/actors/player/skills/chain_axe.gd)

路径　game/actors/player/skills/chain_axe.gd

基类　Skill

类名引用　Actor、FxAfterimage、FxArt、FxChainAxe、FxLib、Skill

枚举　Phase L14

常量　WINDUP L5 · FLY_SPEED L6 · BACK_SPEED L7 · HIT_WIDTH L8 · PULL_SPEED L9 · GAP L10 · RECOVER L11 · HOOK_NEAR L12

方法　current_cooldown L27 · aim_shape L31 · _aim_dir L35 · _begin L43 · _update L57 · _first_hit L113 · _hook L130 · _drag_second L158 · _finish_throw L183 · _end L194 · register_effects L201


### [Execute](../game/actors/player/skills/execute.gd)

路径　game/actors/player/skills/execute.gd

基类　Skill

类名引用　Actor、FxArt、Player、Skill、SkillDefs

常量　PICK_RANGE L5 · WINDUP L6 · STRIKE L7 · TOTAL L8 · MAX_LUNGE L9 · QUAKE_RANGE L10 · QUAKE_STUN L11

方法　_init L18 · is_prey L23 · aims_by_drag L27 · aim_shape L31 · _pick L36 · _begin L54 · _update L75 · _strike L91 · _quake L129 · register_effects L142


### [Frenzy](../game/actors/player/skills/frenzy.gd)

路径　game/actors/player/skills/frenzy.gd

基类　Skill

类名引用　FxAfterimage、FxArt、FxLib、FxRingSheet、Skill、StatBlock

常量　SPEED L5 · HALF_ANGLE L6 · STEP L7 · KNOCKBACK L8 · PHANTOM_MULT L9 · PHANTOM_BACK L10 · PHANTOM_ALPHAS L11 · DANCE_EVERY L12 · DANCE_EVERY_WEAK L13 · WAVE_RANGE L14 · WAVE_HALF L15 · WAVE_MULT L16

方法　aims_by_drag L26 · aim_shape L30 · _begin L35 · full_time L58 · _update L62 · _strike L77 · _phantom L100 · _sword_wave L115 · _dance L132 · register_effects L138


### [Fury](../game/actors/player/skills/fury.gd)

路径　game/actors/player/skills/fury.gd

基类　Skill

类名引用　BurningGround、FxArt、Player、Skill、SkillDefs

常量　WINDUP L5 · STRIKE L6 · TOTAL L7 · HALF_ANGLE L8 · EXTRA_REACH L9 · MAX_LUNGE L10 · THROAT_PATCHES L11 · THROAT_TICK L12 · THROAT_TIME L13 · THROAT_MORE L14

方法　_init L21 · full_time L27 · affordable L31 · begin L37 · aim_shape L47 · _begin L50 · _update L68 · _strike L84 · _fire_trail L107 · register_effects L123


### [Howl](../game/actors/player/skills/howl.gd)

路径　game/actors/player/skills/howl.gd

基类　Skill

类名引用　FxArt、Monster、Skill

常量　SHOUT_AT L5 · TOTAL L6

方法　current_cooldown L11 · aim_shape L15 · _begin L19 · _update L25


### [Leap](../game/actors/player/skills/leap.gd)

路径　game/actors/player/skills/leap.gd

基类　Skill

类名引用　FxAfterimage、FxArt、FxLib、Player、Skill

常量　MAX_RANGE L5 · RADIUS L6 · AIR_TIME L7 · HEIGHT L8 · RECOVER L9 · KNOCKBACK L10

方法　current_cooldown L18 · can_use L22 · multiplier L26 · aim_shape L30 · steering L34 · landing_point L38 · _begin L49 · _update L63 · _land L84 · _end L112 · _double_jump L118 · register_effects L127


## game/actors/player/skills/mage


### [ChainLightning](../game/actors/player/skills/mage/chain_lightning.gd)

路径　game/actors/player/skills/mage/chain_lightning.gd

基类　Spell

类名引用　Actor、FxArt、FxBolt、FxSpell、MirrorDecoy、Monster、Spell

常量　DECOYS L5

方法　aims_by_drag L10 · aim_shape L14 · _release L18 · _chain L44 · _decoy L79 · zap L92 · register_effects L98


### [Combust](../game/actors/player/skills/mage/combust.gd)

路径　game/actors/player/skills/mage/combust.gd

基类　Spell

类名引用　FxArt、FxSpell、Monster、Spell

常量　SPLASH_R L5 · REIGNITE L6 · CHAIN_MAX L9 · CHAIN_DELAY L10 · MANA_PER_LAYER L11 · MANA_MAX L12

方法　aim_shape L15 · _release L19 · _chain L71 · _reignite L95 · register_effects L101


### [Fireball](../game/actors/player/skills/mage/fireball.gd)

路径　game/actors/player/skills/mage/fireball.gd

基类　Spell

类名引用　Actor、FxArt、FxSpell、Monster、Player、Projectile、Spell

常量　RANGE L5 · SPEED L6 · GIANT_EVERY L7 · GIANT_SPEED L8 · GIANT_SIZE L9 · GIANT_BURN L10 · HOT_STACKS L11

方法　aim_shape L14 · _release L22 · _explode L36 · register_effects L54


### [FlameJet](../game/actors/player/skills/mage/flame_jet.gd)

路径　game/actors/player/skills/mage/flame_jet.gd

基类　Spell

类名引用　FxArt、FxLight、Spell

常量　TICK L5 · HALF L6 · FLAMER_REACH L7 · RAMP_FROM L10 · RAMP_TO L11 · RAMP_TIME L12

方法　affordable L20 · aim_shape L27 · ramp L32 · _begin L36 · _update L46 · _end L85


### [FrostNova](../game/actors/player/skills/mage/frost_nova.gd)

路径　game/actors/player/skills/mage/frost_nova.gd

基类　Spell

类名引用　FxArt、FxSpell、Monster、Player、Spell

方法　_init L5 · _windup L10 · aim_shape L17 · _release L21


### [IceLance](../game/actors/player/skills/mage/ice_lance.gd)

路径　game/actors/player/skills/mage/ice_lance.gd

基类　Spell

类名引用　Actor、FxArt、FxSpell、Monster、Projectile、Spell

常量　RANGE L5 · SPEED L6 · TIDE_FREEZE L7

方法　aim_shape L10 · _release L13 · _on_hit L21 · _freeze L38 · register_effects L42


### [IcePrison](../game/actors/player/skills/mage/ice_prison.gd)

路径　game/actors/player/skills/mage/ice_prison.gd

基类　Spell

类名引用　FxArt、FxSpell、Monster、Player、Spell

常量　RANGE L5

方法　aim_shape L8 · _init L11 · _release L16


### [IceTurretSkill](../game/actors/player/skills/mage/ice_turret.gd)

路径　game/actors/player/skills/mage/ice_turret.gd

基类　Spell

类名引用　Actor、FxArt、FxAtmos、FxSpell、IceTurret、Monster、Projectile、Spell

常量　RANGE L5 · MAX_TURRETS L6

方法　aim_shape L11 · _release L14 · fire_shard L37 · _shard_hit L44


### [MagicBolt](../game/actors/player/skills/mage/magic_bolt.gd)

路径　game/actors/player/skills/mage/magic_bolt.gd

基类　Spell

类名引用　Actor、FxSpell、Projectile、Spell

常量　RANGE L5 · SPEED L6

方法　cast_time L9 · recover_time L13 · aim_shape L17 · _release L23 · _nearest_in L39 · _on_hit L50 · _ignite L57 · register_effects L61


### [ManaShield](../game/actors/player/skills/mage/mana_shield.gd)

路径　game/actors/player/skills/mage/mana_shield.gd

基类　Spell

类名引用　FxArt、FxAtmos、FxSheet、Player、Spell

内部类　ManaShieldFx L19

常量　AT L20

方法　_release L5 · pop L26 · _ready L31 · _process L40


### [Meteor](../game/actors/player/skills/mage/meteor.gd)

路径　game/actors/player/skills/mage/meteor.gd

基类　Spell

类名引用　Actor、BurningGround、FxSpell、MeteorStrike、Player、Spell

常量　RANGE L5 · DELAY L6 · BURN_STACKS L7 · FALLEN_SIZE L8 · FALLEN_TIME L9 · KNOCK_STUN L12 · HEAVY_STUN L13 · EXTRA L16 · SCATTER L17 · EXTRA_FIRST L18 · EXTRA_GAP L19

方法　aim_shape L22 · _init L25 · _release L31 · _drop L45 · _land L53


### [Spell](../game/actors/player/skills/mage/spell.gd)

路径　game/actors/player/skills/mage/spell.gd

基类　Skill

类名引用　Actor、FxArt、FxSpell、Player、Projectile、Skill、SkillDefs、StatBlock

常量　TILE L5 · CAST L6 · RECOVER L7 · LANE_W L8 · SPREAD L9

方法　move_mult L21 · _init L25 · fx_elem L32 · has_val L36 · current_cooldown L40 · full_time L44 · mana_cost L48 · affordable L55 · dmg L62 · dur L66 · hit L70 · cast_time L74 · recover_time L78 · speed L82 · _begin L86 · _windup L95 · _update L105 · _release L120 · aim_point L124 · point_shape L135 · dir_shape L139 · volley L143 · shoot L151


### [StaticField](../game/actors/player/skills/mage/static_field.gd)

路径　game/actors/player/skills/mage/static_field.gd

基类　Spell

类名引用　Boss、FxArt、FxBolt、FxSpell、Player、Spell

常量　BOSS_MULT L5 · FLOOR L6 · BOLTS L7

方法　_init L10 · _windup L16 · aim_shape L23 · _release L27


### [Teleport](../game/actors/player/skills/mage/teleport.gd)

路径　game/actors/player/skills/mage/teleport.gd

基类　Spell

类名引用　FxAfterimage、FxArt、FxSpell、Monster、Player、Spell

常量　FROST_RADIUS L5 · FROST_PUSH L6

方法　can_use L8 · cast_time L12 · recover_time L16 · aim_shape L20 · aim_point L24 · _release L30 · _frost L44 · register_effects L59


### [Thunderstorm](../game/actors/player/skills/mage/thunderstorm.gd)

路径　game/actors/player/skills/mage/thunderstorm.gd

基类　Spell

类名引用　Actor、FxArt、FxBolt、Monster、Spell、StatBlock、StormCloud

常量　STAR_RANGE L43 · STAR_RANGE_WEAK L44 · STAR_JUMP L45 · STAR_MULT L46

方法　_windup L8 · aim_shape L15 · _release L19 · time_left L30 · strike L34 · _star_jump L49 · _jump L69 · register_effects L74


## game/actors/player/skills


### [MageSkills](../game/actors/player/skills/mage_skills.gd)

路径　game/actors/player/skills/mage_skills.gd

基类　RefCounted（默认）

类名引用　Boss

常量　PAGES L4 · ATTACK L5 · SANDBOX_SLOTS L6 · PAGE_IDS L7 · LIST L14 · SCRIPTS L117

方法　passive_mods L135


## game/actors/player/skills/necro


### [BoneSpear](../game/actors/player/skills/necro/bone_spear.gd)

路径　game/actors/player/skills/necro/bone_spear.gd

基类　Spell

类名引用　Actor、CorpseExplosion、FxSpell、Player、Projectile、Spell、StatBlock

常量　RANGE L5 · SPEED L6 · SUNKEN_MULT L7 · SUNKEN_WIDTH L8 · ECHO_CHANCE L9 · ECHO_CHANCE_WEAK L10 · ECHO_DELAY L11

方法　aim_shape L14 · _init L17 · _release L22 · _echo L32 · _blast_corpses L42 · _hit L66 · register_effects L71


### [BoneSpirit](../game/actors/player/skills/necro/bone_spirit.gd)

路径　game/actors/player/skills/necro/bone_spirit.gd

基类　Spell

类名引用　Actor、FxArt、FxSpell、Player、Projectile、Spell

常量　RANGE L5 · SPEED L6 · SCORCH_RADIUS L7 · SPLIT_DMG L8 · SPLIT_RADIUS L9

方法　_init L12 · aims_by_drag L17 · aim_shape L21 · _release L26 · _boom L39 · _split L53 · _small_boom L68 · _split_on_hit L79 · register_effects L83


### [BoneTeeth](../game/actors/player/skills/necro/bone_teeth.gd)

路径　game/actors/player/skills/necro/bone_teeth.gd

基类　Spell

类名引用　Actor、FxSpell、Projectile、Spell

常量　RANGE L5 · SPEED L6 · HALF L7 · TEETH_EXTRA L8 · TEETH_NARROW L9

方法　cast_time L14 · recover_time L18 · aim_shape L22 · _teeth_dir L26 · _release L34 · _hit L49


### [CorpseExplosion](../game/actors/player/skills/necro/corpse_explosion.gd)

路径　game/actors/player/skills/necro/corpse_explosion.gd

基类　Spell

类名引用　Actor、BurningGround、FxArt、FxSpell、Monster、Progression、Spell

常量　RANGE L5 · PICK L6 · POOL_TIME L7 · POOL_TICK L8 · POOL_SIZE L9 · FEAST_RADIUS L10 · LIFE_CAP L11

方法　affordable L14 · aim_shape L18 · _pick L24 · _release L34 · explode L42 · _poison_pool L60 · register_effects L77


### [NecroCurse](../game/actors/player/skills/necro/curse.gd)

路径　game/actors/player/skills/necro/curse.gd

基类　Spell

类名引用　FxArt、FxAtmos、FxLib、FxSpell、Minion、Monster、Progression、Spell、StatBlock

常量　RANGE L5 · RISEN_MAX L6 · RISE_DELAY L7 · BELLOWS_PULL L8 · FACELESS_MORE L9 · FACELESS_TIME L10 · TWO_CURSE_WEAK L11

方法　radius_px L16 · curse_time L21 · power L26 · aim_shape L34 · _release L37 · _pull L61 · rise L73 · _pull_effect L101 · register_effects L105


### [NecroRaise](../game/actors/player/skills/necro/raise.gd)

路径　game/actors/player/skills/necro/raise.gd

基类　Spell

类名引用　Actor、FxArt、FxSpell、Minion、Player、Progression、Spell、StatBlock

常量　KIND L5 · STAGGER L6 · RING L7

方法　_init L13 · current_cooldown L18 · begin L22 · cooldown_ratio L27 · _windup L31 · _release L38 · _spot L59 · mine L68 · max_count L74 · minion_stats L84 · summon L94 · refresh_minions L116 · _on_golem_died L122


### [Sacrifice](../game/actors/player/skills/necro/sacrifice.gd)

路径　game/actors/player/skills/necro/sacrifice.gd

基类　Spell

类名引用　BonePile、FxArt、FxBolt、FxSpell、Minion、Spell

常量　RANGE L5 · PACT_HEAL L6

方法　affordable L9 · _skeletons L13 · _pick L17 · aim_shape L31 · _release L35 · _heal L59 · register_effects L68


## game/actors/player/skills


### [NecroSkills](../game/actors/player/skills/necro_skills.gd)

路径　game/actors/player/skills/necro_skills.gd

基类　RefCounted（默认）

类名引用　Boss

常量　PAGES L4 · ATTACK L5 · SANDBOX_SLOTS L6 · CORPSE_RANGE L7 · PAGE_IDS L8 · LIST L14 · SCRIPTS L106

方法　passive_mods L123


### [Scavenge](../game/actors/player/skills/scavenge.gd)

路径　game/actors/player/skills/scavenge.gd

基类　Skill

类名引用　FxArt、Player、Skill、SkillDefs

常量　SHOUT_AT L5 · TOTAL L6

方法　_init L11 · aim_shape L16 · _begin L20 · _update L25 · _search L35


### [Skill](../game/actors/player/skills/skill.gd)

路径　game/actors/player/skills/skill.gd

基类　framework/combat/timed_skill.gd

类名引用　Actor、Player、SkillDefs

框架依赖　framework/combat/effect_triggers.gd、framework/combat/timed_skill.gd

常量　Triggers L4

方法　register_effects L8 · trigger L12 · _init L16 · icon_for L28 · icon L35 · level L39 · val L43 · cooldown_factor L47 · spend L51 · radius_px L55 · affordable L59 · _reset_pose L65 · stop_frames L72 · move_mult L76 · shape_target L80 · target_in_dir L88 · aim_direction L101


### [SkillDefs](../game/actors/player/skills/skill_defs.gd)

路径　game/actors/player/skills/skill_defs.gd

基类　RefCounted（默认）

类名引用　CharacterSession、ClassDefs

常量　MAX_LEVEL L4

方法　table L9 · pages L13 · page_ids L17 · basic_id L21 · scripts L25 · info L29 · owns L40 · display_name L44 · is_passive L48 · is_basic L52 · _cls L56 · all_ids L60 · active_ids L73 · passive_ids L81 · value L89 · points L97 · level_of L101 · weapon_kind L105 · passive_mods L113 · grow_text L117 · mana_points L124


### [Slam](../game/actors/player/skills/slam.gd)

路径　game/actors/player/skills/slam.gd

基类　Skill

类名引用　BurningGround、FxArt、Player、Skill、SkillDefs

常量　WINDUP L5 · STRIKE L6 · TOTAL L7 · SLOW_TIME L8 · GAP L9

方法　_init L14 · aim_shape L21 · _begin L25 · full_time L33 · _update L37 · _strike L49 · _burn L75 · register_effects L86


### [WarShout](../game/actors/player/skills/war_shout.gd)

路径　game/actors/player/skills/war_shout.gd

基类　Skill

类名引用　FxArt、Skill

常量　SHOUT_AT L5 · TOTAL L6

方法　current_cooldown L11 · aim_shape L15 · _begin L19 · _update L26


### [Warcry](../game/actors/player/skills/warcry.gd)

路径　game/actors/player/skills/warcry.gd

基类　Skill

类名引用　FxArt、Skill

常量　SHOUT_AT L5 · TOTAL L6

方法　current_cooldown L11 · aim_shape L15 · _begin L19 · _update L26 · shout L38


### [Whirlwind](../game/actors/player/skills/whirlwind.gd)

路径　game/actors/player/skills/whirlwind.gd

基类　Skill

类名引用　Actor、FxAfterimage、FxArt、FxLib、FxSheet、Skill

常量　TICK L5 · RADIUS L6 · COST_PER_TICK L7 · KNOCKBACK L8

方法　multiplier L14 · rage_factor L18 · _tick L23 · affordable L27 · aim_shape L33 · _begin L37 · _update L44 · _end L72


## game/actors/player


### [WeaponRig](../game/actors/player/weapon_rig.gd)

路径　game/actors/player/weapon_rig.gd

基类　Node2D

类名引用　Actor

常量　SHIELD_TEX L5 · SHIELD_POS L6 · SHIELDS L7

方法　setup L36 · set_weapon L50 · set_shield L60 · _tiered L66 · _update_shield L76 · set_pose_offset L85 · set_part L91 · play L99 · start_spin L105 · stop_spin L111 · _process L116


## game/combat


### [BellWave](../game/combat/bell_wave.gd)

路径　game/combat/bell_wave.gd

基类　Node2D

类名引用　Actor、Combat、FxLib、SceneFeedback

常量　WIDTH L5

方法　_process L17 · _draw L34


### [BloodPool](../game/combat/blood_pool.gd)

路径　game/combat/blood_pool.gd

基类　Node2D

类名引用　Actor、Combat、FxLib、Monster、SceneFeedback

常量　TICK L5 · SALT_SLOW L7

方法　base_elem L20 · _ready L28 · _process L38 · _draw L65


### [BonePile](../game/combat/bone_pile.gd)

路径　game/combat/bone_pile.gd

基类　Node2D

类名引用　Combat

常量　LIFE L5

方法　_ready L13 · has_corpse L25 · consume_corpse L29 · _process L34 · _draw L42


### [BurningGround](../game/combat/burning_ground.gd)

路径　game/combat/burning_ground.gd

基类　Node2D

类名引用　Actor、Combat、FxArt、FxAtmos、LightSource、SceneFeedback

常量　TICK L5

方法　_ready L26 · _process L41 · _tick_haze L66 · _draw L85


### [ChainHook](../game/combat/chain_hook.gd)

路径　game/combat/chain_hook.gd

基类　Node2D

类名引用　Actor、Combat、FxLib、Monster、SceneFeedback

常量　STOP L5 · HIT L6 · BACK_SPEED L7

方法　_process L20 · _catch L45 · _draw L57


### [Combat](../game/combat/combat.gd)

路径　game/combat/combat.gd

基类　RefCounted（默认）

类名引用　Actor、Beacon、BonePalace、BonePile、Boss、Breakable、CharacterSession、Currents、Frost、FxNumber、GameOptions、IceLake、Lighting、MapGrid、Merc、Minion、Monster、PlagueLand、Player、SceneFeedback、Shallows、Tide、TrainingDummy、WarPortals

框架依赖　framework/world/crowd_grid.gd

常量　CONTEXT L5 · CORPSE_TIME L61 · MAX_CORPSES L65 · PIERCE_RATIO L67 · ELEM_NAMES L74 · ELEM_COLORS L75

方法　add_remains L79 · corpse_life L87 · corpses_near L93 · on_friend_hit L102 · add_corpse L117 · fresh_corpses L132 · _prune_corpses L137 · is_walkable L142 · clamp_walkable L148 · blocks_shot L154 · friends L160 · hurt_friend L170 · enemies L183 · awake L192 · in_circle L196 · in_cone L206 · smash_circle L220 · smash_cone L230 · nearest_breakable L240 · breakables_touching L251 · _breakables_near L255 · nearest L259 · auto_target L272 · add_ground L291 · add_air L297 · hit_as L303 · damage_text L309 · damage_number L318 · bind L345 · session_of L351 · of L363 · release L371 · invalidate_order L402 · scoped_nodes L407 · members L418 · index_crowd L424 · _refresh_density L432 · nearby_candidates L441


### [DelayedBlast](../game/combat/delayed_blast.gd)

路径　game/combat/delayed_blast.gd

基类　Node2D

类名引用　Actor、BloodPool、Combat、FxLib、SceneFeedback

方法　base_elem L15 · _process L19 · _draw L54


### [FireStripes](../game/combat/fire_stripes.gd)

路径　game/combat/fire_stripes.gd

基类　Node2D

类名引用　Actor、Combat、Poison、SceneFeedback

方法　_process L16 · _draw L37


### [FloodRing](../game/combat/flood_ring.gd)

路径　game/combat/flood_ring.gd

基类　Node2D

类名引用　Actor、Combat、FxLib、SceneFeedback

常量　TICK L5 · DRAW_EVERY L6 · DRAIN_TIME L7

方法　_ready L23 · drain L27 · safe_rect L32 · _process L36 · _draw L64


### [GuideAxe](../game/combat/guide_axe.gd)

路径　game/combat/guide_axe.gd

基类　Node2D

类名引用　Actor、Combat、FxLib、MapGrid、SceneFeedback

常量　TEX L5 · HIT_R L6

方法　_ready L20 · _physics_process L25 · _draw L46


### [IceTurret](../game/combat/ice_turret.gd)

路径　game/combat/ice_turret.gd

基类　Node2D

类名引用　Actor、Combat、FxArt、FxHoldSheet、FxLight、IceTurretSkill、SceneFeedback

常量　LEASH L5 · SEARCH_EVERY L6 · MELT L7

方法　_ready L23 · melt L38 · _process L48


### [KnockSlam](../game/combat/knock_slam.gd)

路径　game/combat/knock_slam.gd

基类　Node

类名引用　Actor、Combat、FxAfterimage、FxArt、FxAtmos、Player、SceneFeedback

常量　MAX_TIME L5 · STOP_SPEED L6 · OTHER_PUSH L7

方法　launch L23 · _physics_process L49 · _slam_wall L87 · _slam_other L98 · _hurt L115


### [MeteorStrike](../game/combat/meteor_strike.gd)

路径　game/combat/meteor_strike.gd

基类　Node2D

类名引用　Combat、FxArt、FxAtmos、FxBits、FxLib、FxLight、FxSheet、FxSpell、SceneFeedback

常量　FROM L5 · ROCK_IN_TAIL L6

方法　_ready L23 · _sky L32 · _place L43 · _process L50 · _exit_tree L81 · _land L87 · _draw L98


### [MirrorDecoy](../game/combat/mirror_decoy.gd)

路径　game/combat/mirror_decoy.gd

基类　Node2D

类名引用　Actor、ChainLightning、Combat、FxArt、FxBolt、LightSource、SceneFeedback

常量　LIFE L5 · TICK L6 · RANGE L7 · TARGETS L8 · MULT L9 · COLOR L10 · CORE L11

方法　_ready L22 · _process L28 · _zap L43 · _draw L56


### [Poison](../game/combat/poison.gd)

路径　game/combat/poison.gd

基类　Node

类名引用　Actor、FxLib、SceneFeedback

框架依赖　framework/combat/timed_stacks.gd

常量　TICK L5 · COLOR L6 · FIRE L7 · TimedStacks L9

方法　_init L22 · status L27 · apply L31 · _process L44 · _hurt L54


### [Projectile](../game/combat/projectile.gd)

路径　game/combat/projectile.gd

基类　Node2D

类名引用　Actor、Ally、BloodPool、Combat、FxArt、FxAtmos、FxBits、FxLib、FxParticles、FxSheet、FxSpell、LightSource、SceneFeedback、SoftGlow

枚举　Kind L5

常量　COLORS L7 · ART L53 · ART_ALT L64 · ART_SND L68 · LIGHTS L89 · GLOWS L96

方法　_aim_sheet L83 · _ready L102 · _process L149 · _tick_embers L194 · _tick_haze L210 · _tick_hostile L241 · _next_home L259 · _smash_path L272 · _tick_friendly L279 · _impact L306 · _draw L358


### [StormCloud](../game/combat/storm_cloud.gd)

路径　game/combat/storm_cloud.gd

基类　Node2D

类名引用　Actor、Combat、FxArt、FxBolt、FxSheet、FxSpell、SceneFeedback、Thunderstorm

常量　HEIGHT L5 · LIT L6 · SKY L7

方法　_ready L20 · _add_cloud L31 · _process L46


### [WaterJet](../game/combat/water_jet.gd)

路径　game/combat/water_jet.gd

基类　Node2D

类名引用　Actor、Combat、FxLib、SceneFeedback

信号　ended L5

常量　GROW L7

方法　_process L26 · _draw L60


### [WaterWave](../game/combat/water_wave.gd)

路径　game/combat/water_wave.gd

基类　Node2D

类名引用　Actor、Combat、Poison、SceneFeedback

常量　BAND L5

方法　_ready L20 · _process L25 · _draw L49


### [WhisperWave](../game/combat/whisper_wave.gd)

路径　game/combat/whisper_wave.gd

基类　Node2D

类名引用　Actor、Combat、FxLib、SceneFeedback

常量　WIDTH L5 · MOVING L6

方法　_process L18 · _draw L36


## game/core


### [AbyssConfig](../game/core/abyss_config.gd)

路径　game/core/abyss_config.gd

基类　RefCounted（默认）

类名引用　Boss、Items、MonsterDefs

常量　PATH L4 · DEFAULT_LEVELS L6 · DEFAULT_LIFE_STEPS L9 · DEFAULT_DMG_STEPS L10 · DEFAULT_BAND L11 · DEFAULT_GROW L12 · DEFAULT_FARM L13 · DEFAULT_RECORD L14 · DEFAULT_CHANCES L15 · MULT_CAP L16 · DEFAULT_VARIETY_N L19 · DEFAULT_VARIETY L20 · DEFAULT_POWERS L23 · POWER_STATS L36 · CURVES L46

方法　level L55 · step L70 · mult L88 · life_mult L98 · dmg_mult L102 · _curve L106 · power_kinds L110 · power_of L115 · stat_name L123 · stat_line L127 · farm_range L133 · farm_gaps L138 · record_range L146 · chances L151 · variety_n L156 · variety_mult L161 · variety_table L168 · pts L173 · roll L178 · reload L182 · _load L187 · use_text L204 · _read L212 · _parse L220 · _read_power L324 · _power_stat L367 · _first_int L380 · _range L390 · _problem L404


### [CharacterSession](../game/core/character_session.gd)

路径　game/core/character_session.gd

基类　RefCounted

类名引用　ClassDefs、GameOptions、Items、Loot、QuestDefs、RegionDefs、RewardOffers、Tiers

框架依赖　framework/quests/quest_journal.gd

常量　Journal L4 · Endgame L6 · QuestBook L7

方法　_init L26 · inventory L40 · _on_progress L46 · mark_dirty L50 · save L55 · list_characters L60 · material_count L64 · add_material L68 · close L72 · discount L80 · class_id L87 · skill_rank L91 · floor_flooded L100 · tier L105 · tier_open L109 · level_open_abyss L113 · tier_name L123 · abyss_best L127 · note_abyss L131 · boss_power L135 · alloc_power L139 · reset_power L154 · power_free L161 · power_free_exact L165 · add_power L169 · power_spent L173 · power_total L180 · power_recent_count L184 · power_variety L188 · note_power_kill L192 · power_mods L196 · abyss_challenge L200 · abyss_fail L204 · abyss_chances L208 · abyss_records L212 · tier_cleared L222 · is_bonus L226 · progress L230 · waypoint_active L234 · map_cleared L238 · mark_cleared L242 · activate_waypoint L249


### [CrashTrail](../game/core/crash_trail.gd)

路径　game/core/crash_trail.gd

基类　RefCounted

内部类　Catcher L440

常量　TRAIL L5 · LAST L6 · BUILD L7 · KEEP L8 · EVERY L9 · MAX_ERRORS L10 · TOMB_FRAMES L223 · TOMB_LOGS L224

方法　start L30 · stop L59 · last L70 · forget_last L81 · running L86 · note L93 · tick L100 · _proc_kb L131 · _native_heap L146 · _exit_reason L160 · _tombstone L200 · _copy_stream L211 · tomb_text L227 · _tomb_signal L281 · _tomb_thread L299 · _tomb_logs L328 · _pb_fields L352 · _pb_varint L381 · _pb_str L394 · _hex L398 · _add L404 · _write L410 · _mb L427 · _caught L432 · _log_error L441 · _log_message L451


### [endgame_rewards](../game/core/endgame_rewards.gd)

路径　game/core/endgame_rewards.gd

基类　RefCounted

类名引用　AbyssConfig、Boss、CharacterSession、RegionDefs、Tiers

方法　tier L4 · tier_open L8 · tier_cleared L12 · abyss_fail L19 · abyss_chances L23 · abyss_best L27 · abyss_challenge L34 · power_recent_count L40 · power_variety L45 · note_power_kill L49 · add_power L56 · power_free_exact L60 · note_abyss L64 · _layers_text L76 · clear_tier L81 · clear_abyss L100 · power_mods L159


### [FollowCamera](../game/core/follow_camera.gd)

路径　game/core/follow_camera.gd

基类　Camera2D

类名引用　SceneFeedback

方法　_ready L8 · _process L12


### [SceneFeedback](../game/core/game_feel.gd)

路径　game/core/game_feel.gd

基类　Node

类名引用　ButtonLayout、GameAudio、GameOptions

常量　CONTEXT L5 · FRAME L53 · MAX_SHAKE_PX L54 · TRAUMA_DECAY L55 · KICK_RETURN L56 · MAX_KICK_PX L57

方法　bind L22 · of L29 · play L37 · music L42 · _exit_tree L47 · _ready L90 · hit_stop L112 · _end_hit_stop L122 · shake L129 · kick L133 · flash L139 · vignette L146 · _process L151 · _make_vignette L172


### [RewardOffers](../game/core/gg.gd)

路径　game/core/gg.gd

基类　RefCounted

信号　ad_finished L4

方法　can_show L7 · left_today L11 · show_ad L15


### [Leaderboard](../game/core/leaderboard.gd)

路径　game/core/leaderboard.gd

基类　RefCounted（默认）

类名引用　CharacterSession、QuestDefs、RegionDefs、Tiers

框架依赖　framework/quests/quest_progress.gd

常量　ABYSS_BASE L4 · NIGHTMARE_BASE L5

方法　score_of L6 · record_text L26 · local_entries L36


### [Music](../game/core/music.gd)

路径　game/core/music.gd

基类　Node

常量　DIR L5 · EXTS L6 · BUS L7 · FADE L8 · BASE_DB L9

方法　_ready L17 · _player L28 · play L36 · current L40 · _play L44 · _fade L62 · _load L76


### [Progression](../game/core/progression.gd)

路径　game/core/progression.gd

基类　RefCounted（默认）

框架依赖　framework/combat/damage_rules.gd、framework/progression/level_curve.gd

常量　Damage L4 · CurveRule L5 · MAX_LEVEL L6 · TYPE_MULT L8 · KILLS_PER_LEVEL L11 · GOLD_PILE L13 · LEVEL_GAP L14 · GAP_FREE L17 · GAP_STEP L18 · HIGH_LIFE_GROWTH L19 · HIGH_DMG_GROWTH L20 · GAP_PENALTY L21 · REF_HIT_1 L24 · REF_HIT_GROWTH L25 · REF_LIFE_1 L26 · REF_LIFE_PER_LEVEL L27 · HITS_PER_MONSTER L28 · NAKED_RATIO L65 · WHITE_RATE L66 · REF_ARMOR_PER_LEVEL L67 · SPELL_PER_WHITE L69

方法　ref_hit L31 · ref_life L35 · monster_life L39 · monster_hit L45 · level_gap L52 · gap_mult L56 · player_base_life L61 · naked_ratio L72 · white_avg L80 · ref_armor L84 · unit L88 · exp_kill L99 · kills_per_level L103 · exp_to_next L107 · gold_unit L111 · price L115 · monster_exp L119 · spell_base L126 · add_exp L130 · exp_ratio L138 · armor_reduction L145


### [CampaignStore](../game/core/save_manager.gd)

路径　game/core/save_manager.gd

基类　Node

类名引用　BerserkerSkills、CharacterSession、ClassDefs、CrashTrail、GameOptions、Items、RegionDefs、SkillDefs、SkillSlots、Tiers

框架依赖　framework/persistence/json_file.gd

信号　recovered L7

常量　Endgame L4 · SAVE_VERSION L9 · MAX_CHARS L10 · AUTOSAVE L11 · DELETED_KEEP_DAYS L12 · REQUIRED L13 · RESTART_LAYER L515 · OLD_TIER_LAYER L518

方法　_ready L35 · _self_check L43 · reload L62 · _process L79 · _notification L89 · _exit_tree L98 · save_files L102 · known_ids L122 · _ls L131 · _rename L135 · move_file L139 · copy_file L146 · list_characters L153 · _rescue L179 · load_character L189 · _upgraded L208 · _rescue_broken L216 · name_taken L240 · new_character L247 · make_character L255 · select L278 · deselect L287 · delete_character L294 · _index L309 · mark_dirty L317 · save_current L321 · save_profile L333 · floor_flooded L340 · tier L344 · tier_open L348 · level_open_abyss L352 · tier_name L356 · abyss_best L360 · note_abyss L364 · boss_power L368 · alloc_power L372 · reset_power L376 · power_free L380 · power_free_exact L384 · add_power L388 · power_spent L392 · power_total L396 · power_recent_count L400 · power_variety L404 · note_power_kill L408 · power_mods L412 · abyss_challenge L416 · abyss_fail L420 · abyss_chances L424 · abyss_records L428 · tier_cleared L432 · is_bonus L436 · progress L440 · waypoint_active L444 · map_cleared L448 · mark_cleared L452 · activate_waypoint L456 · _valid L460 · _upgrade L467 · _fix_boss_power L485 · _fix_tier_open L494 · _upgrade_abyss L519 · _upgrade_tiers L534 · _upgrade_cleared L548 · _upgrade_skills L574 · _read_json L596 · _write_json L600 · _check_written L624 · _purge_deleted L634 · _write_local L643


### [GameAudio](../game/core/sfx.gd)

路径　game/core/sfx.gd

基类　Node

类名引用　Music

常量　DIR L7 · EXTS L8 · VOICES L9 · MAX_PER_NAME L10 · MIN_GAP_MS L11

方法　_ready L19 · play L28 · has L50 · _streams L54 · _free_player L69


### [SkillSlots](../game/core/skill_slots.gd)

路径　game/core/skill_slots.gd

基类　RefCounted（默认）

类名引用　CharacterSession、ClassDefs、SkillDefs

框架依赖　framework/combat/skill_bar.gd

常量　Bar L4 · COUNT L5 · NAMES L6 · FILL_ORDER L7

方法　default_slots L9 · slots L13 · at L22 · slot_of L29 · sync L39 · sync_for L46 · assign L57 · clear L77


### [skill_training](../game/core/skill_training.gd)

路径　game/core/skill_training.gd

基类　RefCounted

类名引用　CharacterSession、ClassDefs、Progression、SkillDefs、SkillSlots

框架依赖　framework/progression/point_allocation.gd

常量　Points L3 · Result L4

方法　sync_slots L7 · invest L13 · reset_cost L28 · reset L35


### [StatBlock](../game/core/stat_block.gd)

路径　game/core/stat_block.gd

基类　RefCounted（默认）

类名引用　CharacterSession、Items、Progression、SkillDefs、Tiers

框架依赖　framework/progression/modifiers.gd、framework/progression/set_bonuses.gd

常量　Mods L4 · FISTS L5 · BASE_CRIT_MULT L6 · RES_CAP L7 · RES_FLOOR L8 · MERC_RES L9 · BLOCK_CAP L10 · CDR_CAP L11 · PERM_LEVEL L12 · MERC_STATS L56 · FULL L59 · MERC_EFFECTS L60 · MAGIC_KEYS L69

方法　merc_uses L63 · compute L74 · compute_for L78 · _collect_equipment L88 · _apply_sets L136 · _collect_progression L153 · _resolve_stats L169 · _tier L210 · has L215 · effect_level L219 · dps L223 · display L229 · diff L250


### [Tiers](../game/core/tiers.gd)

路径　game/core/tiers.gd

基类　RefCounted（默认）

类名引用　AbyssConfig、CharacterSession、Combat、MapGenerator、RegionDefs

常量　LIST L4 · GROUPS L10 · SUBS L11 · ABYSS L14 · ABYSS_MAX L15 · ABYSS_RES L16 · ABYSS_OPEN_LEVEL L17 · LATE_ACTS_LEVEL L19 · ABYSS_LOOT_CAP L21 · KEY_MIN_TIER L22 · ABYSS_MILESTONES L24 · MILESTONE_KEY L25 · ECHO_BOSS L26 · CLEAR_SKILL L28 · CLEAR_RES L29 · BONUS_COUNT L31 · BONUS_EXP L32 · BONUS_MF L33 · BONUS_GOLD L34

方法　count L36 · is_abyss L40 · layer L44 · tier_name L48 · eff L54 · now L65 · level L69 · mob_mults_of L75 · set_mob_mults L82 · boss_mult L86 · res_penalty L93 · affix_count L99 · loot_step L108 · group_of L114 · sub_of L120 · index L126 · bonus_pool L134 · bonus_names L145 · roll_bonus L152


### [GameOptions](../game/core/tuning.gd)

路径　game/core/tuning.gd

基类　RefCounted

类名引用　Loot、Music

信号　changed L5

常量　DEFAULTS L7 · PAGES L75 · CFG L136 · SECTION L137 · PICKUP_LEVEL_GAP L153

方法　f L42 · i L46 · b L50 · set_value L54 · reset L61 · to_json L66 · value L139 · auto_pickup_on L149 · pickup_wants L154 · pickup_lock_on L166 · load_all L170 · save_all L182 · vibrate L194 · _apply L199 · _bus_volume L219


## game/fx


### [Fx](../game/fx/fx.gd)

路径　game/fx/fx.gd

基类　Node2D

类名引用　FxLib

方法　_ready L25 · _process L32 · _tick L53 · frame_at L57 · play_seconds L67 · progress L73 · pick L77


### [FxAfterimage](../game/fx/fx_afterimage.gd)

路径　game/fx/fx_afterimage.gd

基类　Fx

类名引用　Actor、Fx、FxLib、Player、SceneFeedback

常量　ALPHAS L14

方法　_init L18 · snapshot L23 · _draw L39


### [FxArt](../game/fx/fx_art.gd)

路径　game/fx/fx_art.gd

基类　RefCounted（默认）

类名引用　Actor、Fx、FxAtmos、FxBits、FxHoldSheet、FxLib、FxLight、FxRingSheet、FxRipple、FxScatter、FxShards、FxSheet、FxSigil、FxSpell、Player、SceneFeedback

常量　DIR L4 · LIGHT L7 · TAIL L15 · RING_TAIL L16 · LIGHT_LINGER L17 · BITS_LINGER L18 · MARK_LINGER L19 · SIGIL_LINGER L20 · BOLT_LINGER L21 · HOLD_GAIN L22 · RAMP L25 · CURSE_RAMP L539

方法　ramp L30 · tex L34 · flash L41 · follow L52 · hold_light L66 · grow L77 · sheet L88 · linger L96 · ring L103 · bits L117 · smoke L138 · scorch L142 · sigil L154 · chunks L167 · dust L183 · dust_ring L197 · icebits L210 · zaps L225 · zaps_add L238 · cracks L247 · cast L269 · hit_small L276 · hit L287 · spark_hit L306 · shatter L313 · death L323 · explode L351 · nova L387 · pillars L405 · blink L430 · flame_jet L439 · static_field L468 · meteor_impact L483 · corpse_burst L504 · flame L526 · raise L542 · golem_rise L550 · wisp L557 · collapse L575 · slash L582 · melee_hit L594 · crit L612 · bash_charge L623 · bash_wave L633 · bash_impact L643 · execute_mark L667 · execute L678 · takeoff L708 · ground_smash L713 · whirl L744 · fury_cleave L756 · shout L779 · armor_break L798 · fear_mark L804 · taunt_mark L811 · unyield L818 · scavenge_call L830 · scavenge_corpse L836 · potion L847 · proc L857 · bump L870


### [FxAtmos](../game/fx/fx_atmos.gd)

路径　game/fx/fx_atmos.gd

基类　Node2D

类名引用　FxArt、FxLib、FxRipple、SceneFeedback

内部类　Emit L71

枚举　K L5

常量　BUDGET L7 · SPARE_PER_FRAME L8 · ALPHA_STEPS L9 · WIND L10 · STRIDE L13 · F_K L14 · F_X L15 · F_Y L16 · F_VX L17 · F_VY L18 · F_Z L19 · F_VZ L20 · F_AZ L21 · F_DRAG L22 · F_LIFE L23 · F_MAX L24 · F_DELAY L25 · F_R0 L26 · F_R1 L27 · F_PAL L28 · F_WOB L29 · F_WAMP L30 · F_ORBIT L31 · F_OX L32 · F_OY L33 · F_FLICK L34 · F_VAR L35 · PUFF_MAX L37 · MIST_MAX L38 · FLARE_MAX L39 · ARC_VARIANTS L40 · STREAK_DIRS L41 · STREAK_LEN L42 · FIRE_FLARE L495 · FIRE_FLARE_SOFT L496 · FIRE_SMOKE L497 · EMBER L498 · DUST L499 · FROST L500 · ICE_GLINT L501 · ARC_LIGHT L502 · ARC_MAGIC L503 · BLOOD_MIST L504 · BLOOD_DROP L505 · SMOLDER L506 · MOTE L509 · BLOOM L523 · HAZE L537

方法　add L78 · make L86 · setup L95 · layer L102 · n L123 · spare L129 · _pal L138 · _ready L156 · _exit_tree L161 · clear L167 · push L174 · _process L206 · _stepa L270 · _draw L274 · _alloc L357 · _build_atlas L371 · _line L476 · _jag L484 · _e L552 · _ell L557 · bloom L561 · smoke L572 · motes L582 · smolder L591 · mist L600 · glints L608 · snow L616 · crackle L624 · streaks L632 · dust L641 · blood L652 · swirl L664 · aftermath L673


### [FxAura](../game/fx/fx_aura.gd)

路径　game/fx/fx_aura.gd

基类　Fx

类名引用　Fx

方法　_init L13 · _tick L18 · _draw L37


### [FxBeam](../game/fx/fx_beam.gd)

路径　game/fx/fx_beam.gd

基类　Node2D

类名引用　FxLib、SceneFeedback

方法　link L19 · _ready L34 · _process L38 · _draw L58


### [FxBits](../game/fx/fx_bits.gd)

路径　game/fx/fx_bits.gd

基类　Node2D

类名引用　FxLib

内部类　B L5

方法　emit L27 · _ready L40 · _process L45 · _draw L82


### [FxBolt](../game/fx/fx_bolt.gd)

路径　game/fx/fx_bolt.gd

基类　Node2D

类名引用　Actor、FxArt、FxLib、SceneFeedback

常量　STEP L5 · SHAPES L6

方法　link L22 · _ready L40 · _process L45 · _draw L57


### [FxBoss](../game/fx/fx_boss.gd)

路径　game/fx/fx_boss.gd

基类　RefCounted（默认）

类名引用　Actor、FxCracks、FxLib、FxParticles、FxRing、FxSlash、SceneFeedback

常量　SOUL L4 · ROT L5 · SPECTRAL L6 · MOLTEN L7 · IRON L8 · GORE_RING L9 · VOID_RING L10

方法　_ring L13 · _cracks L33 · _column L45 · tusk_land L56 · grave_burst L69 · rot_spew L86 · blood_rain L113 · hook_burst L134 · iron_smash L140 · king_sweep L153 · throat_erupt L175 · anvil_strike L181 · molten_pour L196 · face_split L210 · god_shift L222


### [FxChainAxe](../game/fx/fx_chain_axe.gd)

路径　game/fx/fx_chain_axe.gd

基类　Node2D

类名引用　Actor、FxArt、FxLib、Player、SceneFeedback

常量　LINK_STEP L5 · SPIN_FPS L6

方法　lash L21 · _ready L29 · _process L34 · _draw L55


### [FxCracks](../game/fx/fx_cracks.gd)

路径　game/fx/fx_cracks.gd

基类　Fx

类名引用　Fx

常量　HOT L15

方法　_init L19 · _ready L25 · _make_line L34 · _tick L46 · _draw L52


### [FxFlame](../game/fx/fx_flame.gd)

路径　game/fx/fx_flame.gd

基类　Node2D

类名引用　FxLib、FxSpell

方法　_ready L13 · _process L17 · _draw L25


### [FxFlare](../game/fx/fx_flare.gd)

路径　game/fx/fx_flare.gd

基类　Fx

类名引用　Fx

常量　SCALES L13

方法　_init L16 · _draw L21 · _spike L39


### [FxGlow](../game/fx/fx_glow.gd)

路径　game/fx/fx_glow.gd

基类　Fx

类名引用　Fx、LightSource、SoftGlow

常量　SIZE L10 · PEAK L11

方法　_init L14 · _ready L22 · _draw L27


### [FxHoldSheet](../game/fx/fx_hold_sheet.gd)

路径　game/fx/fx_hold_sheet.gd

基类　FxSheet

类名引用　FxSheet

方法　release L12 · _process L17


### [FxLib](../game/fx/fx_lib.gd)

路径　game/fx/fx_lib.gd

基类　RefCounted（默认）

类名引用　Actor、FxArt、FxAura、FxCracks、FxFlare、FxGlow、FxParticles、FxPuddle、FxRing、FxShards、FxSlash、FxSpikes、FxWhirl、SceneFeedback

常量　PHYS L4 · RAGE L5 · DANGER L6 · HEAL L7 · SPARK L8 · SPARK_MAIN L9 · SPARK_DARK L10 · GLOW_PHYS L11 · GLOW_RAGE L12 · GLOW_DANGER L13 · DUST L14 · DUST_DARK L15 · ROCK L16 · ROCK_DARK L17 · WOOD L18 · WOOD_DARK L19 · GORE L21 · GORE_DARK L22 · BLOOD L23 · BLOOD_DARK L24 · BONE L25 · BONE_DARK L26 · EMBER L27 · EMBER_DARK L28 · WATER L29 · WATER_DARK L30 · FOAM L31 · WATER_RING L32 · VOID L33 · VOID_DARK L34 · FLY L35 · FLY_DARK L36 · AFTERIMAGE L37 · AFTERIMAGE_RAGE L38 · BRIGHT_PER_FRAME L41 · TRAVEL L318 · FEAR L686 · GOLD L687 · ICE L869 · ICE_DARK L870 · FIRE L871 · FIRE_DARK L872

方法　add_mat L46 · n L53 · _bright_budget L57 · slash L66 · sparks L83 · glow L95 · hit_spark L107 · impact L120 · crit L146 · kill L162 · dust L181 · dust_ring L192 · rocks L202 · leap_takeoff L215 · leap_land L227 · warcry L266 · slam L314 · whirl L369 · potion L376 · enemy_slam L399 · enemy_cleave L425 · death_puff L451 · blood_mist L462 · bubbles L472 · ripple L483 · splash L495 · drown_kill L511 · bone_spikes L519 · cinder_kill L530 · ember_puff L536 · fire_burst L546 · void_kill L564 · void_puff L577 · shock_burst L587 · toad_burst L604 · corpse_explode L621 · chains_break L652 · rally L666 · stun_hit L679 · slam_pull L690 · execute_hit L730 · fury_cleave L740 · howl L777 · war_shout L803 · scavenge_call L841 · scavenge_corpse L853 · fire_pop L875 · flame_cone L887 · frost_burst L900 · ice_shatter L912 · ice_pillars L918 · static_field L929 · blink L945 · meteor_impact L950 · spirit_burst L967 · bone_burst L980 · curse_ring L1001 · layer L1013 · place L1019


### [FxLight](../game/fx/fx_light.gd)

路径　game/fx/fx_light.gd

基类　Node2D

类名引用　LightSource、SceneFeedback

枚举　Mode L5

常量　MAX L7 · SQUASH L8 · POOL_GAIN L9 · REACH L12 · LIGHT_GAIN L13 · POOL_REACH L14 · FLASH_FALL L15 · SHADER L17

方法　_ready L46 · _exit_tree L74 · stop L78 · _process L83 · _step L96 · _draw L135


### [FxMark](../game/fx/fx_mark.gd)

路径　game/fx/fx_mark.gd

基类　Node2D

方法　_ready L13 · _process L19 · _draw L28


### [FxNumber](../game/fx/fx_number.gd)

路径　game/fx/fx_number.gd

基类　Node2D

类名引用　PixelFont

方法　_ready L13 · _process L20 · _draw L29


### [FxParticles](../game/fx/fx_particles.gd)

路径　game/fx/fx_particles.gd

基类　Node2D

类名引用　FxLib

内部类　P L5

方法　emit L25 · _ready L39 · _process L44 · _draw L78


### [FxPuddle](../game/fx/fx_puddle.gd)

路径　game/fx/fx_puddle.gd

基类　Node2D

方法　_process L11 · _draw L19


### [FxRing](../game/fx/fx_ring.gd)

路径　game/fx/fx_ring.gd

基类　Fx

类名引用　Fx

方法　_draw L15


### [FxRingSheet](../game/fx/fx_ring_sheet.gd)

路径　game/fx/fx_ring_sheet.gd

基类　Fx

类名引用　Fx

方法　flat_angle L15 · _draw L19


### [FxRipple](../game/fx/fx_ripple.gd)

路径　game/fx/fx_ripple.gd

基类　Node2D

类名引用　FxArt、FxLib、SceneFeedback

常量　MAX L5 · SHADER L6

方法　prewarm L19 · spawn L28 · _ready L43 · _process L56 · _step L64 · _draw L70


### [FxScatter](../game/fx/fx_scatter.gd)

路径　game/fx/fx_scatter.gd

基类　Fx

类名引用　Fx

方法　add L10 · _ready L15 · _tick L21 · _draw L28


### [FxShards](../game/fx/fx_shards.gd)

路径　game/fx/fx_shards.gd

基类　Node2D

类名引用　Actor、FxLib、SceneFeedback

内部类　Shard L5

常量　GRAVITY L15 · LIFE L16

方法　image_of L28 · assemble L34 · burst L59 · burst_texture L65 · _process L97 · _tick_assemble L123 · _draw L136


### [FxSheet](../game/fx/fx_sheet.gd)

路径　game/fx/fx_sheet.gd

基类　Fx

类名引用　Fx、FxLib、SceneFeedback

方法　spawn L13 · _draw L27


### [FxSigil](../game/fx/fx_sigil.gd)

路径　game/fx/fx_sigil.gd

基类　Fx

类名引用　Fx

常量　IN L12 · OUT L13

方法　_ready L16 · _tick L21 · _draw L26


### [FxSlash](../game/fx/fx_slash.gd)

路径　game/fx/fx_slash.gd

基类　Fx

类名引用　Fx

常量　WIDTHS L15 · TAIL L16

方法　_init L19 · _draw L24 · _crescent L44 · _angle_at L57


### [FxSpell](../game/fx/fx_spell.gd)

路径　game/fx/fx_spell.gd

基类　RefCounted（默认）

类名引用　Actor、FxArt、FxParticles、FxSigil、Player、SceneFeedback

常量　PAL L4 · NUMBER L15

方法　pal L20 · main L24 · feel L28 · cast L46 · sigil L50 · hit L54 · burst L58 · death L62 · trail L66


### [FxSpikes](../game/fx/fx_spikes.gd)

路径　game/fx/fx_spikes.gd

基类　Node2D

内部类　Spike L5

常量　RISE L12 · HOLD L13 · SINK L14 · ROCK L16 · ROCK_LIGHT L17 · ROCK_DARK L18 · TIP L19 · BONE_MID L20 · BONE_LIGHT L21 · BONE_DARK L22 · ICE_MID L27 · ICE_LIGHT L28 · ICE_DARK L29

方法　add L33 · _process L43 · _draw L56


### [FxTelegraph](../game/fx/fx_telegraph.gd)

路径　game/fx/fx_telegraph.gd

基类　Node2D

类名引用　LightSource、PrimDraw、SceneFeedback

枚举　Shape L5

常量　FILL L15 · INNER L16 · EDGE L17 · GLOW L18

方法　_ready L24 · _process L32 · _draw L39 · _segs L69 · _draw_glow L73 · _bar L81 · _cone L87


### [FxWhirl](../game/fx/fx_whirl.gd)

路径　game/fx/fx_whirl.gd

基类　Fx

类名引用　Fx

方法　_init L14 · stop L20 · _tick L24 · _draw L31


### [player_feedback](../game/fx/player_feedback.gd)

路径　game/fx/player_feedback.gd

基类　RefCounted

类名引用　Actor、Combat、FxArt、FxSpell、MapGrid、Player、WaterFx、World

常量　TIDE_COLOR L3

方法　attach L6 · _enhanced L24 · _star L28 · _block L34 · _unbroken L38 · _critical L45 · _kill L51 · _hurt L57 · _ward L71 · _harvest L75 · _armor_break L79 · _elite_power L83 · _spirit L88 · _retaliation L96 · _tide L101


### [PrimDraw](../game/fx/prim_draw.gd)

路径　game/fx/prim_draw.gd

基类　RefCounted

方法　fill L5 · seg L17 · line L26 · arc L40 · disc L50


### [SoftGlow](../game/fx/soft_glow.gd)

路径　game/fx/soft_glow.gd

基类　Node2D

常量　SHADER L5

方法　material_shared L20 · paint L32 · _ready L40 · _process L44 · _draw L50


## game/input


### [InputActions](../game/input/input_actions.gd)

路径　game/input/input_actions.gd

基类　RefCounted（默认）

框架依赖　framework/input/key_bindings.gd

常量　MAP L4

方法　ensure_defaults L19


## game/items


### [alchemy](../game/items/alchemy.gd)

路径　game/items/alchemy.gd

基类　RefCounted

类名引用　CharacterSession、Items、Progression

内部类　Order L17

常量　Inventory L3 · RECIPES L5 · UNLOCKED_BEFORE_QUEST L14 · SALVAGE_MAX L15

方法　_init L25 · item L36 · unlocked L40 · item_eligible L44 · essence L62 · essence_count L73 · _socket_guide L77 · price L81 · upgrade_preview L91 · quote L103 · execute L162


### [equipment](../game/items/equipment.gd)

路径　game/items/equipment.gd

基类　RefCounted

类名引用　CharacterSession、ClassDefs、Items、MercDefs

框架依赖　framework/progression/loadout.gd

常量　Loadout L3 · Result L4

方法　slots_for L7 · conflicts L12 · plan L20 · allowed L24 · level_ok L31 · equip L35 · unequip L49 · _refresh_sets L57


### [inventory_actions](../game/items/inventory_actions.gd)

路径　game/items/inventory_actions.gd

基类　RefCounted

类名引用　CharacterSession、Items

方法　toggle_lock L4 · set_locked L8 · sort_bag L25 · lock_best L30 · socket L37 · salvage_yield L50 · salvage L60


### [Items](../game/items/items.gd)

路径　game/items/items.gd

基类　RefCounted（默认）

类名引用　Boss、CharacterSession、ClassDefs、Progression、SkillDefs

框架依赖　framework/progression/affix_pool.gd、framework/progression/item_stacks.gd

常量　AffixPool L4 · Stacks L5 · DATA L6 · SLOTS L7 · SLOT_NAMES L8 · QUALITY_NAMES L12 · ICON_DIR L13 · RUNES L14 · BACKPACK_SIZE L15 · STASH_PAGE L16 · STASH_START_PAGES L17 · SAVE_KEYS L18 · STATS L21 · UNIT_STATS L58 · TIER_MULT L61 · TWO_HAND_MULT L62 · CASTER_PHYS L64 · MELEE_SPELL L65 · FIST_SPELL L66 · ARMOR_WHITE_PER_LEVEL L67 · ARMOR_SHARE L68 · REQ_SLACK L69 · REQ_CAP L70 · WEAR_ABOVE L71 · RESOURCE_STATS L78 · OWN_SHARE L80 · EFFECT_TEXT L81 · KEY_MATS L207 · KEY_TIER L366 · SET_MISSING_WEIGHT L475 · SCALE_FULL L664 · SCALE_NONE L667 · UNIQUE_POWER L670 · UNIQUE_SKIP L671 · STORY_MAX_ILVL L673 · SELL_UNITS L1084

方法　level_ok L74 · table L145 · by_id L158 · base L163 · affix L167 · unique L171 · effect_owner L176 · _own_effect L188 · set_piece L196 · material_def L215 · material_kind L226 · icon L232 · icon_named L252 · slot_of L259 · fits L263 · headline L268 · _viewer L276 · make L280 · _class_ok L304 · item_class L315 · weapon_group L332 · _roll_affixes L342 · _draw_affixes L351 · affix_rollable L358 · _group_top L371 · roll_values L383 · item_armor L393 · fixed_value L402 · scaled L408 · weapon_damage L415 · spell_damage L428 · armor_value L441 · pick_special L457 · owned_set_pieces L478 · special_pool L492 · pick_base L508 · usable_by L546 · mods_of L551 · runeword_where L593 · runeword_lines L600 · runeword_recipe L625 · runewords_for L629 · runeword_of L649 · special_of L677 · stat_curve L685 · special_scaled L705 · special_boost L718 · upgrade_target L727 · upgrade_special L734 · _refresh_for L746 · refresh L750 · stat_info L825 · stat_text L837 · _name L841 · lock_best_copies L866 · copy_key L896 · sort_items L907 · set_size L916 · set_count L920 · _set_count L924 · set_count_on L928 · to_save L937 · from_save L947 · state L968 · _load L972 · _mats_from L1013 · _mats_to L1017 · write_back L1021 · reset L1041 · starter_inventory L1045 · material L1057 · material_count L1062 · add_material L1066 · socket L1070 · salvage_result L1080 · sell_price L1087 · rng L1092 · roll_text L1096 · max_sockets L1104 · drill L1108 · reforge L1117 · enchant L1128 · enchant_cost L1146 · rune_recipe L1150 · gem_next L1162


### [Loot](../game/items/loot.gd)

路径　game/items/loot.gd

基类　RefCounted（默认）

类名引用　CharacterSession、Items、Progression

框架依赖　framework/progression/pity_counter.gd、framework/progression/weighted_roll.gd

常量　PityCounter L4 · WeightedRoll L5 · PITY_QUALITY L6 · MF_K L7 · DROP_BASE_MAX L19 · ILVL_MAX L20 · DROP_SPREAD L22

方法　_init L25 · drop_ilvl L29 · roll L35 · _pick L85 · make_item L107 · boss_pity L133 · pity_bump L137 · _apply_pity L143 · pool_factor L163 · _culled L176 · _material L183 · _weighted L202


### [merchant](../game/items/merchant.gd)

路径　game/items/merchant.gd

基类　RefCounted

类名引用　CharacterSession、ClassDefs、Items、Player、Progression

枚举　Result L8

常量　POTION_UNITS L3 · ITEM_UNITS L4 · SOCKET_UNITS L5 · POTION_MAX L6 · BUYBACK_MAX L7 · STOCK_SIZE L10 · SOCKET_SLOTS L11

方法　refresh_stock L14 · discounted L51 · potion_price L55 · bulk_list L59 · sell L64 · buy L85 · buy_potions L107


### [stash_actions](../game/items/stash_actions.gd)

路径　game/items/stash_actions.gd

基类　RefCounted

类名引用　CharacterSession、Items、Progression

枚举　Result L5

常量　MAX_PAGES L3 · PAGE_UNITS L4

方法　page_of L8 · contains L16 · move L20 · move_material L35 · store_all L45 · sort_pages L55 · page_price L71 · buy_page L75


### [WeaponDefs](../game/items/weapon_defs.gd)

路径　game/items/weapon_defs.gd

基类　RefCounted（默认）

常量　LIST L4


### [world_drops](../game/items/world_drops.gd)

路径　game/items/world_drops.gd

基类　RefCounted

类名引用　Boss、CharacterSession、EchoGate、Items、Loot、MapSpawner、Monster、Player、Progression、StatBlock、Tiers

常量　TABLES L3 · QUEST_KEYS L4

方法　quest_key L12 · experience L19 · monster L28 · tier_of L57 · breakable L67 · collect L79 · take_item L98 · record L110


## game/main


### [main](../game/main/main.gd)

路径　game/main/main.gd

基类　Node

类名引用　CharSelect、RegionDefs、SceneFeedback、TitleScreen、World

方法　_ready L9 · _set_screen L19 · show_start L29 · show_select L37 · _enter L46 · _quit L60 · _unhandled_key_input L65


## game/quests


### [campaign_ending](../game/quests/campaign_ending.gd)

路径　game/quests/campaign_ending.gd

基类　RefCounted

类名引用　Actor、Boss、Campfire、Combat、CreditsScreen、EchoGate、FxLib、Items、Monster、QuestDefs、RegionDefs、Tiers、World

常量　Level L3

方法　_init L8 · _ending L12 · _act5_ending L25 · _act6_ending L43 · _shelter_thaw L65 · _ending_town L88 · _credits L95 · _on_stage_boss_died L105 · _on_boss_died L120 · _echo_boss_died L191


### [quest_completion](../game/quests/quest_completion.gd)

路径　game/quests/quest_completion.gd

基类　RefCounted

类名引用　CharacterSession、Items、QuestDefs

常量　Rewards L3 · Merchant L4

方法　_init L11 · request_refresh L16 · cancel_refresh L23 · refresh L27 · complete L47


### [QuestDefs](../game/quests/quest_defs.gd)

路径　game/quests/quest_defs.gd

基类　RefCounted（默认）

常量　ORDER L4 · SIDES L10 · SAIL_NPC L18 · SAIL_LINES L19 · QUESTS L34 · ITEMS L946 · PAGES L998 · CHAIN_PIECES L1014 · CLASS_CHAINS L1015 · LETTERS L1089 · BELLOWS_TO L1109 · BELLOWS L1110 · LOT_DAY L1130 · LOT_SPOTS L1144 · COPPERS L1148 · BOAT_PARTS L1163 · BOTTLES L1182 · KEEPER_LOG L1188 · SIGNPOSTS L1191 · PART_CHAINS L1215 · STELES L1227 · TRUTH_DAY L1234 · TRUTH_SPOTS L1249 · ENDING_IN L1253 · ENDING_BELL L1254 · ENDING_SONG L1255 · ENDING_WALK L1256 · ENDING_TOWN L1257 · SONG L1265 · QUEEN_LAST L1285 · QUEEN_ECHO L1289 · KING_LAST L1292 · KING_ECHO L1296 · FURNACE_LAST L1299 · EMPTY_STAKE L1304 · OLD_STELE L1306 · HIDDEN_NOOK L1309 · VASILY_LAST L1312 · VASILY_LAST_GRISHA L1315 · ACT6_ENDING L1317 · ACT6_ENDING_SIGNS L1320 · ACT6_ENDING_STAY L1321 · ICE_BROTHER L1323 · WINDOW_SCENE L1325 · CABIN_INSIDE L1327 · ODWIN_LAST L1330 · ACT5_ENDING L1335 · ACT5_ENDING_BOAT L1339 · ACT5_ENDING_STAY L1340 · HAG_LAST L1342 · KAMEN_LAST L1347 · ERIC_LAST L1352 · FURNACE_ECHO L1356 · BELL_PHANTOM L1359 · TOWNSFOLK L1364 · GATE_FOLK L1409 · IDLE L1412 · IDLE_IF L1682 · STORIES L1701 · BARKS L3246 · NPC_HOMES L3448 · CHATS L3454


### [QuestItem](../game/quests/quest_item.gd)

路径　game/quests/quest_item.gd

基类　Node2D

类名引用　QuestDefs、SoftGlow

常量　PICK L5 · COLOR L6 · FLY_DELAY L7 · FLY_ACCEL L8 · FLY_MAX L9

方法　_init L22 · title L39 · flying L50 · _process L54 · _draw L64


### [QuestObject](../game/quests/quest_object.gd)

路径　game/quests/quest_object.gd

基类　Node2D

类名引用　SoftGlow

常量　RANGE L5 · COLOR L6

方法　_init L16 · _ready L22 · set_look L41 · use L47 · _process L56


### [quest_objects](../game/quests/quest_objects.gd)

路径　game/quests/quest_objects.gd

基类　RefCounted

类名引用　FxLib、MapGrid、MonsterAffixes、MonsterDefs、QuestDefs、QuestItem、QuestObject、RegionDefs、World

常量　Level L3

方法　_init L8 · _spawn_quest_things L12 · _spawn_quest_objects L70 · _dry_spot L241 · _place_sluice L254 · _spawn_sluice_guard L261 · _place_object L282 · _place_page L290 · _check_quest_objects L298 · _object_locked L425 · _open_damper L444 · _open_sluice L453 · _drop_quest_item L464


### [quest_rewards](../game/quests/quest_rewards.gd)

路径　game/quests/quest_rewards.gd

基类　RefCounted

类名引用　CharacterSession、ClassDefs、Items、Progression、QuestDefs、Tiers

常量　RES_PER_SIGIL L52

方法　grant L4 · _guide_item L39 · perm_mods L55


### [Quests](../game/quests/quests.gd)

路径　game/quests/quests.gd

基类　RefCounted（默认）

类名引用　CharacterSession、DemonAvatars、QuestDefs、RegionDefs、Tiers

框架依赖　framework/quests/objective_rules.gd、framework/quests/quest_progress.gd

常量　Progress L14 · Objectives L15 · SIGIL_NEED L16 · Rewards L17 · RES_PER_SIGIL L18 · NEWS_MARK L286

方法　_init L9 · _q L21 · state L25 · set_state L29 · done L33 · items L37 · item_count L44 · add_item L57 · flags L61 · flag L65 · set_flag L69 · has_page L73 · add_page L77 · has_letter L81 · add_letter L85 · letter_for L89 · deliver_letter L96 · letters_sent L102 · has_part L110 · add_part L114 · part_given L118 · part_for L122 · deliver_part L132 · parts_given L139 · song_lines L147 · relics L155 · class_chain L161 · chain_piece_for L167 · current L175 · late_level_reached L183 · _wip L189 · stage L195 · auto_mode L199 · def L203 · is_side L214 · side_open L218 · open_quests L222 · auto_accept L226 · _need_met L242 · objective_met L246 · progress_of L250 · auto_completable L257 · npc_mark L265 · heard L289 · news_for L295 · heard_stories L305 · mark_heard L310 · talk L318 · sail_target L355 · auto_open_acts L366 · idle L374 · has_quest_talk L390 · cond L395 · barks L417 · tracker L425 · tracker_entries L432 · _regions L479 · step_line L490 · _line L494 · quest_town L550 · line_target L560 · set_clear_left L603 · npc_name L607 · perm_mods L622 · discount L626


### [town_sequence](../game/quests/town_sequence.gd)

路径　game/quests/town_sequence.gd

基类　RefCounted

类名引用　MapGrid、TownNpc

方法　gather L10 · finish L29


## game/ui


### [DragScroll](../game/ui/drag_scroll.gd)

路径　game/ui/drag_scroll.gd

基类　ScrollContainer

常量　DRAG_START L5 · FRICTION L6 · MIN_SPEED L7 · STILL L8

方法　_init L20 · _ready L26 · _notification L45 · _let_buttons_pass L50 · _cancel_presses L58 · is_dragging L67 · _gui_input L71 · _release L109 · _process L121


### [DragStrip](../game/ui/drag_strip.gd)

路径　game/ui/drag_strip.gd

基类　HBoxContainer

信号　picked L5

常量　DRAG_START L7 · WHEEL_STEP L8 · ARROW_W L9 · ARROW_ON L10 · ARROW_OFF L11

方法　_init L24 · add L47 · show_index L54 · _reveal L61 · _gui_input L74 · _pick_at L114 · _update_arrows L125 · _arrow L132


## game/ui/hud


### [BigMap](../game/ui/hud/big_map.gd)

路径　game/ui/hud/big_map.gd

基类　Control

类名引用　MapGrid、Minimap、UiKit

信号　destination_picked L5 · place_picked L6 · close_requested L7

常量　PLACE_PICK L9 · COL_PLACE L10 · MARGIN L12 · COL_BG L13

方法　_ready L24 · _process L32 · _draw L37 · _places L82 · _to_screen L86 · _mark L90 · _gui_input L96


### [BossBar](../game/ui/hud/boss_bar.gd)

路径　game/ui/hud/boss_bar.gd

基类　Control

类名引用　Actor、MonsterLabels、PrimDraw、UiKit

常量　StatusView L4 · W L7 · H L8 · ICON L9 · ICON_GAP L10 · ICON_Y L11 · SWEEP L12 · EDGE L13

方法　_init L27 · _process L32 · _draw L37 · _draw_status L58 · sweep L104


### [ButtonLayout](../game/ui/hud/button_layout.gd)

路径　game/ui/hud/button_layout.gd

基类　RefCounted（默认）

类名引用　GameOptions、Hud

常量　MOVABLE L4 · NAMES L5 · CFG L7 · SECTION L8 · ATTACK_R L11 · ATTACK_IN L12 · SKILL_R L13 · SKILL_CENTER_IN L14 · SKILL_ARC L15 · SKILL_ANGLES L16 · POTION_R L17 · POTION_IN L18 · STICK_R L19 · STICK_IN L20 · ACTION_R L21 · PICKUP_IN L22 · TALK_IN L23 · EDGE L24

方法　_init L30 · radius L35 · default_center L45 · center L58 · mirror L68 · clamp_center L72 · is_custom L76 · save L81 · reset L92 · fixed_rects L97 · _load L110 · _write L123


### [ButtonLayoutEditor](../game/ui/hud/button_layout_editor.gd)

路径　game/ui/hud/button_layout_editor.gd

基类　Control

类名引用　AdventureJoystick、ButtonLayout、SceneFeedback、UiKit、VirtualButton

信号　closed L5

常量　HIT_PAD L7 · GAP L8

方法　_ready L26 · _load_centers L89 · _place L96 · _close L105 · _say L110 · _process L115 · _gui_input L120 · _press L136 · _release L150 · _blocked L161 · _draw L174 · _text L201


### [DummyMeter](../game/ui/hud/dummy_meter.gd)

路径　game/ui/hud/dummy_meter.gd

基类　Control

类名引用　Combat

常量　W L5 · ROW L6 · HEAD L7 · MAX_ROWS L8 · NEAR L9 · NAME_W L10 · BAR_W L11 · FONT L12 · COL_HEAD L13 · COL_TEXT L14 · COL_DIM L15 · COL_BAR L16 · COL_BAR_BG L17

方法　_ready L26 · _process L31 · _draw L61 · _text L81 · num L86


### [Hud](../game/ui/hud/hud.gd)

路径　game/ui/hud/hud.gd

基类　CanvasLayer

类名引用　Actor、AdventureJoystick、BigMap、BossBar、ButtonLayout、Combat、DummyMeter、LootLabels、MapGrid、Minimap、MonsterLabels、NpcLabels、Player、RegionDefs、SceneFeedback、Skill、SkillDefs、SkillSlots、Spell、StatusBars、TrainingDummy、UiKit、VirtualButton

信号　menu_pressed L5 · skills_pressed L6 · portal_pressed L7 · bag_pressed L8 · place_picked L9 · world_tapped L10 · loot_tapped L11 · quest_tapped L12 · pickup_pressed L13 · talk_pressed L14 · toast_shown L15

内部类　Offer L286 · CastBar L1026

常量　SLOT_ACTIONS L17 · KEY_HINTS L18 · MENU_LABELS L19 · QUEST_BTN_SIZE L20 · QUEST_HIDDEN_KEY L21 · AUTO_PICK_W L22 · BOSS_LEFT L23 · AIM_DRAG_MAX L24 · AIM_DEADZONE L25 · LONG_PRESS L26 · AUTO_STOP_ENEMY L27 · AUTO_REPATH L28 · AUTO_STUCK_EVERY L29 · AUTO_STUCK_MOVE L30 · AUTO_SIDE_TIME L31 · AUTO_GIVE_UP L32 · AUTO_BEST_NONE L33 · OFFER_MAIN L80 · OFFER_POWER L81 · OFFER_ROWS L82 · GAIN_FADE L95 · W L1027 · H L1028

方法　_ready L109 · bind L208 · slot_btn L220 · slot_skill L224 · _use_skill L229 · _basic_skill L235 · _attack_pick L239 · _update_attack_use L245 · _skill_level L259 · _refresh_slots L264 · set_map L279 · shown L293 · close L296 · offer_ad L303 · offer_replay L329 · set_replay_merc L354 · close_replay L363 · replay_visible L371 · close_offer L375 · offer_text L381 · press_offer L386 · set_tide L392 · auto_walking L413 · auto_path_ahead L417 · offer_visible L424 · show_boss L429 · walk_to L436 · _arrived L458 · toggle_big_map L465 · _on_destination_picked L474 · stop_auto_walk L486 · _auto_reset L494 · _auto_walk_vec L501 · _auto_blocked L523 · _auto_unstick L536 · show_tip L558 · show_gain L563 · gain_text L584 · _gain_label L588 · show_toast L598 · _make_button L606 · _all_buttons L615 · _on_tuning_changed L624 · _layout L629 · _offer_y L681 · _process L685 · _unhandled_input L773 · _input L793 · _touch_down L803 · _touch_move L841 · set_blocked L852 · release_all L861 · _notification L869 · _unblock L875 · _drop_finger L880 · _clear_preview L893 · _touch_up L902 · _button_down L929 · skills_btn L973 · toggle_quest L977 · _show_quest L984 · auto_pick_rect L989 · toggle_auto_pickup L996 · _show_auto_pick L1005 · _slot_index L1011 · _tap_world L1018 · _process L1031 · _draw L1035


### [LootLabels](../game/ui/hud/loot_labels.gd)

路径　game/ui/hud/loot_labels.gd

基类　Control

类名引用　Combat、GroundLoot、QuestItem、UiKit

方法　_init L9 · _process L13 · shown L17 · pick L29 · _draw L36 · _edge_arrow L96


### [Minimap](../game/ui/hud/minimap.gd)

路径　game/ui/hud/minimap.gd

基类　Control

类名引用　Actor、Combat、MapGrid、UiKit

内部类　ExitArrow L170

常量　REVEAL_RADIUS L5 · VIEW_CELLS L6 · COL_GROUND L7 · COL_LOW L8 · COL_WALL L9 · COL_BG L10 · COL_PLAYER L11 · COL_EXIT L12 · COL_WAYPOINT L13 · COL_QUEST L14 · COL_MOB L15 · COL_SIDE L16 · COL_QUEST_ARROW L28 · QUEST_NPC_NEAR L29 · MARGIN L171

方法　_ready L38 · set_map L47 · seen_state L68 · is_seen L72 · map_texture L76 · _process L80 · _reveal L92 · _color_of L114 · _draw L126 · _dot L165 · _draw L174 · _quest_target L201 · _arrow L223


### [MonsterLabels](../game/ui/hud/monster_labels.gd)

路径　game/ui/hud/monster_labels.gd

基类　Control

类名引用　Actor、Boss、Combat、Monster、MonsterAffixes、Player、Progression

常量　COL_UNIQUE L5 · COL_ELITE L6 · COL_CHAMP L7 · COL_AFFIX L8 · COL_HIGH L9 · SIZE_NAME L10 · SIZE_AFFIX L11

方法　_init L16 · _process L20 · _draw L24 · high_text L61 · _text L69


### [NpcLabels](../game/ui/hud/npc_labels.gd)

路径　game/ui/hud/npc_labels.gd

基类　Control

类名引用　Combat、Quests、TownNpc、UiKit

常量　NAME_SIZE L5 · ROLE_SIZE L6 · NAME_COLOR L7 · ROLE_COLOR L8 · MARK_SIZE L9 · MARK_COLOR L10 · NEWS_COLOR L11 · BUBBLE_SIZE L12 · GAP L13

方法　_init L23 · invalidate_marks L27 · _process L32 · _draw L39 · _bubble L89 · _box_style L117


### [StatusBars](../game/ui/hud/status_bars.gd)

路径　game/ui/hud/status_bars.gd

基类　Control

类名引用　Merc、MercDefs、Minion、Player、Skill、UiKit

常量　StatusView L4 · BAR_W L7 · BUFF_Y L8 · QUEST_Y L9 · MERC_X L10 · PET_ICON L11 · PET_SEG L12 · PET_ORDER L13 · BOSS_DROP L14

方法　_init L26 · _process L34 · _draw L48 · quest_line_at L81 · _draw_merc L95 · _draw_pets L111 · _thin_bar L139 · _bar L147 · _text L157


### [status_view](../game/ui/hud/status_view.gd)

路径　game/ui/hud/status_view.gd

基类　RefCounted

类名引用　Combat、Skill

常量　STYLES L3 · WARDS L29 · UNKNOWN L30

方法　format_list L34


### [VirtualButton](../game/ui/hud/virtual_button.gd)

路径　game/ui/hud/virtual_button.gd

基类　Control

类名引用　Skill、UiKit

常量　TEXT_COLOR L5 · RINGS L7

方法　_init L146 · _ready L150 · place L154 · center_global L160 · hit L164 · is_down L170 · _update_processing L174 · _process L178 · _update_skill_display L188 · _ring_name L205 · _draw L213 · _draw_notify L263 · _text L295 · _pie L305


### [AdventureJoystick](../game/ui/hud/virtual_joystick.gd)

路径　game/ui/hud/virtual_joystick.gd

基类　framework/input/joystick.gd

类名引用　UiKit

框架依赖　framework/input/joystick.gd

方法　_draw L5


## game/ui


### [ItemDetail](../game/ui/item_detail.gd)

路径　game/ui/item_detail.gd

基类　VBoxContainer

类名引用　Combat、DragScroll、Items、StatBlock、UiKit、UiScreen

信号　compare_picked L7

内部类　MoreHint L342

枚举　Tag L9

方法　_init L19 · show_hint L46 · add_button L52 · show_item L58 · _clear L119 · _sockets L125 · _compare L136 · _sums L220 · _effects L228 · _num L233 · _arrow L240 · _col L244 · _esc L248 · _box L252 · _section L258 · _affix L269 · _rich L307 · _button L322 · _line L329 · _update_more L337 · _init L343 · _draw L347


### [ItemSlot](../game/ui/item_slot.gd)

路径　game/ui/item_slot.gd

基类　Control

类名引用　CrashTrail、Items、UiKit

信号　pressed L5 · long_pressed L6

常量　HOLD L8 · DRAG_CANCEL L9 · FIT L10 · REMOVE L11 · STRIPE L12

方法　_init L61 · _gui_input L69 · _process L88 · _draw L100 · _check L145 · _corner_number L154 · _draw_marks L161 · _stripes L180 · _icon L190 · _lock L198


### [PixelFont](../game/ui/pixel_font.gd)

路径　game/ui/pixel_font.gd

基类　RefCounted（默认）

常量　GLYPHS L4 · OUTLINE_DIRS L29

方法　text_width L35 · draw L39 · _draw_raw L46


## game/ui/screens


### [AlchemyScreen](../game/ui/screens/alchemy_screen.gd)

路径　game/ui/screens/alchemy_screen.gd

基类　UiScreen

类名引用　ItemSlot、Items、SceneFeedback、UiKit、UiScreen、World

常量　Inventory L4 · Alchemy L7 · RECIPES L8 · SALVAGE_MAX L9

方法　_init L25 · _build L29 · unlocked L53 · _clear_pick L57 · _refresh L64 · _recipe L89 · _show_recipe L93 · _slot L180 · _essence L190 · _ess_need L194 · _upgrade_preview L198 · _changes L202 · _order L215 · _cost L219 · _enchant_list L223 · _pick_item L248 · _pick_mat L262 · _pick_gem L273 · _choose L278 · _salvage_yield L302 · _result_preview L306 · _result_text L318 · _missing L344 · _error_text L348 · _execute L366 · _watch_ad L402 · _on_ad_finished L415 · _finish L426


### [BossPowerPanel](../game/ui/screens/boss_power_panel.gd)

路径　game/ui/screens/boss_power_panel.gd

基类　Control

类名引用　AbyssConfig、Boss、Combat、DragScroll、MonsterDefs、SceneFeedback、Tiers、UiKit

信号　changed L7

常量　STAT_COLS L9 · BOSS_COLS L10

方法　_ready L18 · _rebuild L62 · _fill L77 · _wrap L125 · _power_row L131 · _alloc L155 · _ask_reset L164 · variety_text L177 · rules_text L185


### [CharCreate](../game/ui/screens/char_create.gd)

路径　game/ui/screens/char_create.gd

基类　Control

类名引用　CampaignStore、ClassDefs、UiKit

信号　created L5 · back_pressed L6

方法　_init L23 · _ready L27 · _submit L128 · _pick L142


### [CharSelect](../game/ui/screens/char_select.gd)

路径　game/ui/screens/char_select.gd

基类　Control

类名引用　CampaignStore、ClassDefs、RegionDefs、SceneFeedback、SettingsScreen、Tiers、UiKit

信号　enter_game L5 · created L6

常量　LIST_W L8 · INFO_H L9 · ART_FIRE L10 · ART_INFO_TOP L11 · FIRE_FRAME L12 · FIRE_FPS L13 · HERO_SCALE L14 · STANDEE_DIR L15 · STANDEE_FEET L16 · HERO_SPACING L17 · FEET_FRONT L18 · FEET_BACK L19 · STEP L20 · HOLD_TIME L21 · FACE_REGION L22 · LOOK_DIM L23 · LOOK_WAIT L24 · NEW L25

方法　_init L51 · _ready L55 · _add_broken_button L83 · _show_broken L93 · _on_recovered L98 · _build_scene L102 · _spot L139 · _standee L147 · _hero_art L152 · _add_hero L160 · _embers L195 · _pixel_rect L214 · _soft_light L224 · _additive L238 · _layout L244 · _build_list L248 · _build_info L275 · _reload L287 · _refresh L299 · _refresh_slots L309 · _style_card L336 · _char_card L342 · _refresh_heroes L385 · _pick_class L407 · _refresh_info L415 · _head L451 · _blurb L463 · _info_char L470 · _info_new L488 · _go L500 · _process L507


### [CodexScreen](../game/ui/screens/codex_screen.gd)

路径　game/ui/screens/codex_screen.gd

基类　UiScreen

类名引用　ItemSlot、Items、Tiers、UiKit、UiScreen

信号　back_requested L5

常量　RW_TAGS L8 · STORY_TOP L10 · TAB_NAMES L11 · TAB_QUALITY L12

方法　_init L20 · entries L25 · _entry L57 · earliest L63 · _build L72 · id_of L111 · fixed_lines L125 · record L153 · found L157 · _refresh L161 · _show_detail L196


### [CreditsScreen](../game/ui/screens/credits_screen.gd)

路径　game/ui/screens/credits_screen.gd

基类　Control

类名引用　UiKit

信号　finished L5

常量　SPEED L7 · FAST L8 · LINE_H L9

方法　_ready L17 · _on_input L48 · _process L53


### [DeathScreen](../game/ui/screens/death_screen.gd)

路径　game/ui/screens/death_screen.gd

基类　Control

类名引用　Combat、RegionDefs、SceneFeedback、UiKit

信号　revive_pressed L7 · revive_here_pressed L8

常量　TIPS L10

方法　_ready L31 · _process L78 · _wait_left L83 · _update_ad L87 · _note L95


### [DialogBox](../game/ui/screens/dialog_box.gd)

路径　game/ui/screens/dialog_box.gd

基类　Control

类名引用　Combat、UiKit、UiScreen

信号　finished L7 · chosen L8 · said L9

内部类　Portrait L287

常量　BOX_H L11 · HISTORY_W L12 · EXCERPT L13 · FACES L15

方法　_ready L54 · say L128 · _key L141 · _mark_read L145 · _process L153 · _show_line L159 · _on_tap L167 · _show_end L176 · _show_menu L199 · _open_history L217 · _close_history L256 · notice L265 · _init L292 · _draw L297


### [EchoGateScreen](../game/ui/screens/echo_gate_screen.gd)

路径　game/ui/screens/echo_gate_screen.gd

基类　UiScreen

类名引用　EchoGate、Items、SceneFeedback、UiKit、UiScreen

信号　enter L5

方法　_init L11 · _build L16 · _refresh L24 · _intro_text L34 · _row L38 · _watch_ad L65 · _on_ad_finished L72 · _info L85 · _short L98 · _can_craft L102 · _craft L108


### [GambleScreen](../game/ui/screens/gamble_screen.gd)

路径　game/ui/screens/gamble_screen.gd

基类　UiScreen

类名引用　ItemDetail、Items、Progression、SceneFeedback、UiKit、UiScreen、World

内部类　Card L155

常量　PARTS L5 · REVEAL L8

方法　_init L20 · _build L24 · _gamble L76 · _free L112 · _refresh_free L116 · _watch_ad L125 · _on_ad_finished L132 · _show_info L144 · _init L161 · start L165 · _process L171 · _draw L179 · part_price L213


### [IntroNarration](../game/ui/screens/intro_narration.gd)

路径　game/ui/screens/intro_narration.gd

基类　Control

类名引用　UiKit

信号　finished L5

常量　FADE_IN L7 · HOLD L8 · FADE_OUT L9

方法　_ready L19 · _draw L43 · _next L47 · _process L57 · _gui_input L72 · _finish L81


### [InventoryScreen](../game/ui/screens/inventory_screen.gd)

路径　game/ui/screens/inventory_screen.gd

基类　UiScreen

类名引用　BossPowerPanel、ClassDefs、DragScroll、ItemDetail、ItemSlot、Items、MercDefs、Progression、SceneFeedback、StatBlock、Tiers、UiKit、UiScreen

信号　codex_requested L10

常量　StatView L5 · Gear L6 · Inventory L7 · Merchant L8 · EQUIP_LAYOUT L12 · SLOT_ICONS L13 · BP_COLS L15 · BAG_CELL L16 · EQUIP_CELL L17 · CELL_GAP L18 · LEFT_W L19 · MAT_KINDS L20

方法　_init L42 · _build L46 · _refresh L123 · _abyss_power_row L182 · _fit_slots L205 · _knocked_off L209 · _sync_center L213 · _build_bag L222 · _update_bag L241 · _hero_can_wear L253 · _pick_bag L257 · _lock_bag L267 · _refresh_center L275 · _merc_page L302 · _pick_merc L361 · _give_merc L371 · _merc_take_off L376 · _merc_can_wear L380 · _merc_compares L384 · _pick L396 · _pick_equipped L405 · _show_detail L419 · _ring_slot L448 · _compares L452 · _delta L464 · _equipped_after L471 · _equip L475 · _put_on L480 · _unequip L484 · _show_exchange L488 · _changed L505 · _toggle_lock L512 · _salvage L520 · _sell L533 · _socket L548 · _sort L576 · _lock_best L581 · _salvage_list L587 · _set_picking L591 · _is_checked L606 · _toggle_check L610 · _uncheck L619 · _all_checked L625 · _lock_checked L635 · _update_pick L642 · _gold_warn L737 · _salvage_all L748 · _essence_of L757


### [LeaderboardScreen](../game/ui/screens/leaderboard_screen.gd)

路径　game/ui/screens/leaderboard_screen.gd

基类　UiScreen

类名引用　ClassDefs、Leaderboard、UiKit、UiScreen

常量　TIMEOUT L5 · ROW_H L6

方法　_init L14 · _build L19 · _fill L41


### [MercScreen](../game/ui/screens/merc_screen.gd)

路径　game/ui/screens/merc_screen.gd

基类　UiScreen

类名引用　Items、MercDefs、SceneFeedback、UiKit、UiScreen

常量　CARD_SEP L5

方法　_init L8 · _build L12 · _card L20 · _hire L73


### [MerchantScreen](../game/ui/screens/merchant_screen.gd)

路径　game/ui/screens/merchant_screen.gd

基类　UiScreen

类名引用　ItemDetail、ItemSlot、Items、SceneFeedback、UiKit、UiScreen、World

常量　Merchant L5 · POTION_MAX L6 · BUYBACK_MAX L7 · SELL_HINT L8 · BULK_NAMES L9

方法　_init L19 · refresh_stock L23 · _build L27 · _sell_price L75 · _on_restock_ad L79 · _refresh L92 · _row L117 · _pick L136 · _show_detail L141 · _pay L164 · discounted L178 · potion_price L182 · _buy_potions L186 · _buy L197 · _sell L203 · _buy_back L212 · _bulk_menu L218 · _bulk_name L243 · _bulk_list L247 · _bulk_sell L251


### [PauseMenu](../game/ui/screens/pause_menu.gd)

路径　game/ui/screens/pause_menu.gd

基类　Control

类名引用　ClassDefs、Combat、RegionDefs、UiKit

信号　resumed L13 · settings_requested L14 · to_char_select L15 · quit_game L16

方法　_unhandled_key_input L7 · _ready L22


### [SettingsScreen](../game/ui/screens/settings_screen.gd)

路径　game/ui/screens/settings_screen.gd

基类　UiScreen

类名引用　ButtonLayout、ButtonLayoutEditor、CrashTrail、GameOptions、SceneFeedback、Tips、UiKit、UiScreen

内部类　Preview L188

常量　PAGES L5

方法　_init L14 · _build L19 · value L37 · _refresh L41 · _row L69 · _crash_rows L106 · _button L127 · _change L137 · auto_pickup_on L145 · pickup_wants L149 · pickup_lock_on L153 · load_all L157 · save_all L161 · vibrate L165 · _apply L169 · _bus_volume L173 · _reset_page L177 · _init L191 · _ready L195 · _draw L199


### [SkillScreen](../game/ui/screens/skill_screen.gd)

路径　game/ui/screens/skill_screen.gd

基类　UiScreen

类名引用　ButtonLayout、ClassDefs、DragScroll、SceneFeedback、Skill、SkillDefs、SkillSlots、SkillTile、StatBlock、UiKit、UiScreen

内部类　MiniMap L471

常量　Training L5 · MAX_LEVEL L6 · HOLD_START L7 · HOLD_REPEAT L8 · GRID_COLS L9 · INFO L10

方法　_init L32 · _build L36 · _info_text L124 · _first_of L128 · _process L135 · points_of L148 · bonus_of L152 · level_of L156 · _refresh L160 · _build_grid L170 · _cell_rows L184 · _refresh_keys L210 · _level_text L225 · _show_detail L232 · _on_cell_tapped L298 · _on_key_tapped L304 · _key_under L313 · _on_drag_moved L320 · _on_drag_ended L349 · _place L368 · _take_off L392 · _add_point L407 · _reset L424 · _do_reset L458 · reset_cost L467 · _init L474 · _draw L479


### [StashScreen](../game/ui/screens/stash_screen.gd)

路径　game/ui/screens/stash_screen.gd

基类　UiScreen

类名引用　DragScroll、ItemDetail、ItemSlot、Items、SceneFeedback、UiKit、UiScreen

常量　Stash L5 · Inventory L6 · MAX_PAGES L7 · COLS L8 · CELL L9

方法　_init L23 · _build L27 · _refresh L50 · _sort_stash L89 · _scroll L104 · _grid L116 · _show_detail L139 · _take L158 · _store L162 · _show_take_state L169 · _page_button L174 · _mats L185 · _move L203 · _move_mat L214 · _store_all_mats L219 · _buy_page L227 · _confirm_purchase L236


### [TitleScreen](../game/ui/screens/title_screen.gd)

路径　game/ui/screens/title_screen.gd

基类　Control

类名引用　CrashTrail、MapGenerator、MapPainter、SceneFeedback、UiKit

信号　start_pressed L5

常量　VERSION L7 · HEALTH L8

方法　_ready L13 · _unhandled_key_input L64 · _line L70 · _big L78 · _crash_row L94 · _build_background L120


### [UiScreen](../game/ui/screens/ui_screen.gd)

路径　game/ui/screens/ui_screen.gd

基类　Control

类名引用　Combat、DragScroll、SceneFeedback、UiKit

信号　closed L7

常量　MARGIN L9 · ERROR_WORDS L82

方法　_ready L21 · _build L63 · close L67 · _unhandled_key_input L72 · refresh_gold L78 · flash L85 · column L91 · scroll_list L99 · clear L108 · popup L114 · close_popup L133


### [WaypointList](../game/ui/screens/waypoint_list.gd)

路径　game/ui/screens/waypoint_list.gd

基类　Control

类名引用　AbyssConfig、Boss、CharacterSession、Combat、DragStrip、MonsterDefs、RegionDefs、Tiers、UiKit、World

信号　travel L7 · closed L8

常量　ACT_STRIP_W L17

方法　_ready L37 · quest_pick L149 · _act_open L166 · test_mode L179 · _act_maps L183 · _can_go L196 · close L203 · _unhandled_key_input L207 · _top_open L213 · _unlock_hint L224 · _group_ok L232 · _fit_tier L238 · _refresh_tiers L256 · _mult_text L338 · _abyss_power_hint L347 · _refresh L362 · _side_title L435 · _boss_of L440 · _show_boss_list L445


## game/ui


### [SkillTile](../game/ui/skill_tile.gd)

路径　game/ui/skill_tile.gd

基类　Control

类名引用　Skill、SkillDefs、UiKit

信号　tapped L5 · drag_moved L6 · drag_ended L7

枚举　Mode L9

常量　DRAG_START L11 · TILE L12 · KEY L13 · ATTACK_KEY L14 · GHOST L15 · BORDER L16 · RING L17 · FILL L18 · SEL L19 · BADGE_RED L20 · PLUS L21

方法　setup L45 · set_skill L58 · flash L67 · _ready L72 · _process L76 · _gui_input L84 · cancel_drag L110 · _draw L115 · _draw_icon L123 · _draw_cell L132 · _draw_key L181 · _draw_ghost L202


### [stat_view](../game/ui/stat_view.gd)

路径　game/ui/stat_view.gd

基类　RefCounted

常量　LABELS L3

方法　label L28 · format_values L32


### [UiKit](../game/ui/ui_kit.gd)

路径　game/ui/ui_kit.gd

基类　RefCounted（默认）

类名引用　CrashTrail、SceneFeedback

常量　BG L4 · PANEL L5 · BORDER L6 · TEXT L7 · DIM L8 · RED L9 · GOLD L10 · BLUE L11 · GREEN L12 · UP L13 · DOWN L14 · QUALITY L17 · QUALITY_RED L18 · DIR L20 · PANEL_MARGIN L21 · PANEL_CONTENT L22 · CORNER_OUT L23

方法　tex L28 · nine L34 · nine_cached L44 · box L51 · panel L61 · panel_box L69 · draw_corners L73 · inset L85 · label L92 · button L100 · ad_button L133 · style_slider L140 · frame_box L161 · tabs L165 · spacer L180 · rule L190 · gold_text L205 · dim L214 · confirm L222 · notice L254 · flash L281


## game/ui/world


### [AimPreview](../game/ui/world/aim_preview.gd)

路径　game/ui/world/aim_preview.gd

基类　Node2D

类名引用　Hud、Player、Skill、SkillDefs

枚举　Keep L15

常量　LINGER L5 · FADE L6 · POP L7 · LINE L8 · GLOW L9 · FILL L10 · DASH L11 · GAP L12 · MARCH L13

方法　_ready L24 · _connect L28 · _on_skill_started L33 · _winding_up L46 · _shows_held L50 · clear L56 · _process L60 · _draw L97 · _shape L116 · _ring L141 · _cone L153 · _lane L162 · _arrow L172 · _dashes L177 · _fade L196


### [elite_ring](../game/ui/world/elite_ring.gd)

路径　game/ui/world/elite_ring.gd

基类　Node2D

类名引用　Monster、MonsterAffixes、PrimDraw

方法　_process L6 · _draw L11


### [monster_overlay](../game/ui/world/monster_overlay.gd)

路径　game/ui/world/monster_overlay.gd

基类　Node2D

类名引用　Combat、FxLib、Monster、PrimDraw、SceneFeedback

常量　BURN_COLOR L3 · SHOCK_COLOR L4 · ELEM_HINT_GAP L6

方法　_ready L14 · _freeze L20 · _shield L28 · _element L35 · _process L44 · _draw L51 · draw_elements L99


### [TargetMarker](../game/ui/world/target_marker.gd)

路径　game/ui/world/target_marker.gd

基类　Node2D

类名引用　Player

方法　_process L9 · _draw L14


## game/world/act7


### [BonePalace](../game/world/act7/bone_palace.gd)

路径　game/world/act7/bone_palace.gd

基类　Node

类名引用　Combat、CrashTrail、MonsterDefs、Player、SceneFeedback、SpikeTrap

常量　PILES L5 · PILE_PAD L6

方法　attach L18 · _enter_tree L27 · _exit_tree L36 · _build L49 · arm L83 · _fired L89 · _king L102 · _kill L114 · blocked L128 · pile_centers L135


### [BossStage](../game/world/act7/boss_stage.gd)

路径　game/world/act7/boss_stage.gd

基类　Node2D

类名引用　Actor、LightSource、MapGrid

方法　_ready L19 · size_px L23 · point L27 · build L32 · _build_under L58 · _build_tiles L75 · _build_decos L99 · _build_shore L116 · _build_grid L141 · _points L165


### [DemonAvatars](../game/world/act7/demon_avatars.gd)

路径　game/world/act7/demon_avatars.gd

基类　RefCounted

常量　TABLE L5

方法　has L87 · info L91 · of_region L95 · talk L102


### [IceLake](../game/world/act7/ice_lake.gd)

路径　game/world/act7/ice_lake.gd

基类　Node

类名引用　Combat、FrostOverlay

方法　attach L10 · _enter_tree L18 · _exit_tree L29 · gust L38 · _process L47


### [NightTavern](../game/world/act7/night_tavern.gd)

路径　game/world/act7/night_tavern.gd

基类　Node2D

类名引用　FxAtmos、Lighting、MapGrid、SceneFeedback

常量　FLAME L5 · FLAME_FRAMES L6 · FLAME_W L7 · FLAME_H L8 · FLAME_X L9 · FLAME_LIFT L10 · FRAME_T L11 · EMBER_EVERY L12 · SMOKE_EVERY L13 · MIST_EVERY L14 · FLIES L15 · FLY_SPEED L16 · FLY L17 · SMOKE L18 · MIST L19

方法　setup L34 · _near_wall L63 · _new_fly L71 · _process L78 · _draw L112


### [PlagueLand](../game/world/act7/plague_land.gd)

路径　game/world/act7/plague_land.gd

基类　Node

类名引用　Combat、FxArt、FxAtmos、Monster、SceneFeedback

常量　BUBBLE L5 · HAZE_ALPHA L6

方法　attach L21 · _enter_tree L30 · _exit_tree L51 · haze L60 · _process L64 · _water_on_screen L89


### [Shallows](../game/world/act7/shallows.gd)

路径　game/world/act7/shallows.gd

基类　Node2D

类名引用　Actor、BossStage、Combat、FxLib、FxParticles、Monster、Player、PrimDraw、SceneFeedback、WaterFx

信号　flood_over L5

内部类　Raft L41 · FloodEdge L290 · RaftLayer L339 · Wading L389

枚举　Phase L7

常量　DIR L9 · WATER_SHADER L10 · FALL_SHADER L11 · FALL_TEXTURE L12 · RAFT_TEXTURE L13 · DECK L14 · DECK_CENTER L15 · ON_MARGIN L16 · RAFT_SPOTS L18 · EDGE L20 · RAFT_GLOW L21 · RAFT_SAFE L22 · DEEP L291 · RIPPLE_LIFE L390 · STAND_EVERY L391 · WALK_EVERY L392 · SPLASH_SPEED L393 · SPLASH_EVERY L394 · MAX_RIPPLES L395 · FOAM L396 · LIGHT L397 · DARK L398

方法　deck L50 · attach L54 · _enter_tree L63 · _exit_tree L69 · _build L75 · _settle L131 · _fits L140 · raft_under L148 · flooding L155 · flood L159 · stop_flood L168 · _process L175 · _next L213 · _set_level L218 · _rumble L225 · _drift_rafts L234 · _random_spot L257 · _check_drown L267 · setup L297 · _process L308 · _reach L314 · _draw L318 · _process L343 · _draw L355 · _outline L382 · _process L405 · _ring L456 · _splash L461 · _draw L473


### [SpikeTrap](../game/world/act7/spike_trap.gd)

路径　game/world/act7/spike_trap.gd

基类　Node2D

类名引用　Combat、FxLib、Monster、SceneFeedback

内部类　SpikeRow L132

常量　PLATE L7 · ARMED L8 · SPIKE L9 · SIZE L10 · SPIKE_H L11 · RISE L12 · SINK L13

方法　setup L28 · rect L49 · set_armed L53 · free_rows L63 · _process L70 · _set_h L114 · on_screen L124 · _draw L136


### [TavernSage](../game/world/act7/tavern_sage.gd)

路径　game/world/act7/tavern_sage.gd

基类　RefCounted

常量　ID L5 · INFO L6 · GREETING L7 · ASK L8 · BACK L9 · TALKS L10 · ORDER L16 · WEAKNESS L17

方法　talk L71


### [WarPortals](../game/world/act7/war_portals.gd)

路径　game/world/act7/war_portals.gd

基类　Node2D

类名引用　Actor、BossStage、Combat、FxArt、FxLib、FxParticles、LightSource、MapGrid、PrimDraw、SceneFeedback、SoftGlow

信号　hopped L5

常量　KEYS L7 · INWARD L8 · ENTER L9 · EXIT_OUT L10 · COLOR L11 · COLOR_HI L12

方法　attach L29 · _enter_tree L41 · _exit_tree L47 · _build L53 · set_closed L82 · _fade_ring L99 · pick_exit L110 · exit_of L115 · near L120 · portal_at L127 · _physics_process L135 · _hop L149 · _motes L168 · _draw L187


## game/world


### [AdAltar](../game/world/ad_altar.gd)

路径　game/world/ad_altar.gd

基类　Node2D

类名引用　Combat、FxLib、LightSource、SceneFeedback

常量　TEX L5 · W L6 · H L7 · RED L8

方法　_ready L14 · _process L18 · rect L24 · stand L28 · bless L32 · _draw L38


### [AshFall](../game/world/ash_fall.gd)

路径　game/world/ash_fall.gd

基类　Node2D

常量　COUNT L5 · VIEW L6 · DRAW_EVERY L7 · COL_NEAR L8 · COL_FAR L9

方法　_ready L19 · _process L28 · _draw L48


### [Beacon](../game/world/beacon.gd)

路径　game/world/beacon.gd

基类　Node2D

类名引用　Combat、Lighting、MapGrid、SoftGlow

常量　PERIOD L5 · HALF L6 · LAMP_R L7 · LIT_HURT L8 · LIT_SLOW L9 · DARK_ALPHA L10

方法　lit_at L20 · setup L24 · lit L47 · _process L57 · _draw L62 · _enter_tree L76 · _exit_tree L82


### [BellWorks](../game/world/bell_works.gd)

路径　game/world/bell_works.gd

基类　Node2D

类名引用　Combat、LightSource、MapGrid

常量　CELL L5 · KILN L6

方法　setup L16 · _sprite L25 · refresh L36 · _process L45


### [BellowsWorks](../game/world/bellows_works.gd)

路径　game/world/bellows_works.gd

基类　Node2D

类名引用　Combat、LightSource、MapGrid

常量　REDRAW L5 · FRAME_CELL L6 · PIPE_FROM L7 · PIPE_TO L8 · CAGE_CELL L9 · CAGE_SWING L10 · PUMP L11 · VENTS L12 · WARM_VENTS L13 · FIRES L14

方法　setup L32 · _sprite L43 · refresh L54 · _process L83 · _draw L95 · _steam L111 · _flame L119


### [BlockMarker](../game/world/block_marker.gd)

路径　game/world/block_marker.gd

基类　Marker2D

类名引用　Boss

常量　COLORS L6

方法　_draw L22


### [BlockTemplate](../game/world/block_template.gd)

路径　game/world/block_template.gd

基类　Node2D

类名引用　BlockMarker

常量　SIZE L6 · TILE L7

方法　read L16


### [BoundStake](../game/world/bound_stake.gd)

路径　game/world/bound_stake.gd

基类　Node2D

类名引用　Player

信号　freed L5 · drowned L6

常量　HOLD L8 · NEAR L9 · STILL L10 · RUN_TIME L11 · RUN_SPEED L12

方法　setup L22 · _tex L40 · _refresh L46 · tick L61 · interrupt L74 · flood L80 · _free L91 · _run_home L99 · _draw L117


### [Breakable](../game/world/breakable.gd)

路径　game/world/breakable.gd

基类　Node2D

类名引用　BreakableDefs、Combat、FxLib、FxShards、MapProps、SceneFeedback

信号　opened L5

常量　SHAKE_TIME L7

方法　_init L23 · _ready L35 · _origin L54 · special L58 · hit L62 · _process L90


### [BreakableDefs](../game/world/breakable_defs.gd)

路径　game/world/breakable_defs.gd

基类　RefCounted（默认）

常量　KINDS L4

方法　get_def L119 · roll L123


### [Cabin](../game/world/cabin.gd)

路径　game/world/cabin.gd

基类　Node2D

类名引用　MapGrid、SoftGlow

信号　opened L5

常量　ATLAS L7 · LAMP L8 · Q L9 · PIECE L10 · NEAR L11 · MARK L12

方法　setup L27 · center L53 · _process L57 · _draw L66 · _cell L96 · _wall_h L103 · _wall_v L110 · _corner L117 · _quad L128


### [Campfire](../game/world/campfire.gd)

路径　game/world/campfire.gd

基类　Node2D

类名引用　Frost、FxLib、LightSource、Monster、PrimDraw、SceneFeedback

常量　TEX_LIT L5 · TEX_COLD L6 · KILN_LIT L7 · KILN_COLD L8 · SPRING_TEX L9 · LIGHT_R L10 · FIRE L11

方法　_ready L28 · warm_r L32 · make_spring L36 · stand L44 · light_up L48 · extinguish L58 · alive_statues L68 · douse L76 · _process L87 · _draw L108 · _draw_spring L126


### [Currents](../game/world/currents.gd)

路径　game/world/currents.gd

基类　Node2D

类名引用　Combat、MapGenerator、MapGrid、Tide

常量　ATLAS L5 · Q L6 · SPEED L7 · FRAME L8 · BAND L9 · MARGIN L10

方法　at L17 · setup L21 · _near_tide L67 · _enter_tree L77 · _exit_tree L83


### [EchoGate](../game/world/echo_gate.gd)

路径　game/world/echo_gate.gd

基类　Node2D

类名引用　CharacterSession、LightSource

常量　W L5 · H L6 · DOORS L7 · FRAGS_PER_KEY L19 · KEY_ESSENCE L20 · MIST L21

方法　shown L27 · door L31 · door_of_boss L38 · _ready L45 · _process L50 · rect L55 · stand L59 · _draw L63


### [Ferry](../game/world/ferry.gd)

路径　game/world/ferry.gd

基类　Node2D

类名引用　FxLib、MapGrid、Player、SceneFeedback

常量　DOCK L5 · SPEED L6 · BOARD L7 · NEAR L8 · TEX L9

方法　setup L24 · _ready L32 · seat L41 · carrying L46 · _physics_process L50 · _bob L89 · _board L93 · _drop L101


### [FireSeed](../game/world/fire_seed.gd)

路径　game/world/fire_seed.gd

基类　Node2D

类名引用　LightSource

方法　_ready L10 · _process L14 · _draw L23


### [Frost](../game/world/frost.gd)

路径　game/world/frost.gd

基类　Node2D

类名引用　Campfire、Combat、CrashTrail、FireSeed、FrostOverlay、FxLib、IceCrack、IcePillar、LightSource、Lighting、MapGenerator、MapGrid、Monster、Player、PrimDraw、RegionDefs、SceneFeedback、World

信号　fire_lit L5 · taker_wanted L6 · fire_owned L7

内部类　EyesLayer L388

常量　TILE L9 · DRAIN_TIME L11 · FIRE_WARM L12 · FIRE_WARM_R L13 · KILL_WARM L14 · CAST_WARM L15 · SEED_WARM L16 · SEED_PICK L17 · SEED_CHANCE L18 · SEED_BIG L19 · LIGHT_MIN L20 · LIGHT_MAX L21 · LIGHT_ENERGY L22 · SLOW_HALF L23 · SLOW_LOW L24 · FREEZE_DPS L25 · FREEZE_TICK L26 · DARK L27 · DARK_DEFAULT L28 · LIGHT_TIME L30 · LIGHT_NEAR L31 · STATUES L32 · TAKER_GAP L33 · KILN_SCALE L35 · KILN_STATUES L36 · KILN_TAKERS L37 · KILN_WAVE_GAP L38 · KILN_ZONE L39 · SPRING_SCALE L40 · ICE_GRIP L42 · SLICK_GRIP L43 · ICE_KNOCK L44 · CRACK_CHILL L45 · CRACK_KEEP L46 · LIT_K L48 · BOLD_WARMTH L49 · TUT_STORM_AT L51 · TUT_WARN L52 · TUT_HIT L53 · PERIOD L55 · FIRST_CALM L56 · WARN L57 · GUST L58 · GRACE L59 · LEE_FROM L60 · LEE_LEN L61 · LEE_W L62 · FIRE_SAFE L63 · PILLAR_COVER L64 · PILLAR_KEEP L65 · LEE_DRAW_R L66 · WINDS L67

方法　wanted L116 · dark_ambient L124 · _enter_tree L129 · _exit_tree L135 · setup L148 · _place_cracks L224 · _place_cabin L250 · _building_spot L268 · _block_building L278 · _place_rescues L285 · _room L318 · _too_close_r L326 · add_crack L333 · clear_temp_cracks L343 · light_radius L353 · lit_by_fire L357 · in_light L367 · wolves_bold L375 · mark_eyes L379 · _physics_process L393 · _process L398 · _draw L401 · add_fire L412 · on_ice L426 · grip L430 · add_slick L440 · _spread L444 · cold_mult L451 · route_index L457 · _block_center L461 · _clear_cell L465 · _roomy L477 · _block_cell L485 · _place_pillars L491 · _too_close L533 · add_statue L540 · tick L545 · _tick_storm L646 · _process L693 · tick_dead L698 · _begin_warn L719 · _pillar_near L737 · add_pillar L753 · sheltered L766 · _in_lee L773 · _freeze_player L783 · revive_wait L795 · on_kill L799 · chill L807 · on_fire_cast L811 · drop_seed L815 · revived L823 · _draw L831


### [frost_events](../game/world/frost_events.gd)

路径　game/world/frost_events.gd

基类　RefCounted

类名引用　Cabin、Campfire、Frost、FxLib、IcicleRain、LightSource、MapGenerator、MapGrid、Monster、MonsterDefs、QuestDefs、QuestItem、QuestObject、RegionDefs、World

常量　Level L3

方法　_init L8 · _place_cave L12 · _signpost_pillar L44 · _place_shelter L53 · _place_statues L91 · _place_coffins L117 · _free_ice_person L136 · _on_fire_owned L166 · _on_fire_lit L185 · _spawn_taker L200 · _tick_frost L219 · _tick_frost_label L225


### [FrostOverlay](../game/world/frost_overlay.gd)

路径　game/world/frost_overlay.gd

基类　Control

类名引用　Frost、PrimDraw

常量　FLAKES L5 · FROST L6

方法　_ready L17 · _process L24 · _snow_velocity L38 · _draw L50 · _draw_frost L73 · _draw_arrow L87


### [GroundLoot](../game/world/ground_loot.gd)

路径　game/world/ground_loot.gd

基类　Node2D

类名引用　Combat、Items、LightSource、SceneFeedback、UiKit

信号　legend_landed L10

常量　MAGNET L5 · PICK L6 · TOSS_TIME L7 · LEGEND_H L8

方法　_init L19 · auto_pickup L32 · landed L36 · age L40 · item L44 · quality L48 · _process L52 · _draw L74 · _draw_legend L98


### [HearthTown](../game/world/hearth_town.gd)

路径　game/world/hearth_town.gd

基类　Node2D

类名引用　Combat、FrostOverlay、MapGrid

常量　PORTRAIT_AT L5 · SIGN_AT L6 · RESCUED_AT L7

方法　setup L15 · refresh L33 · _sprite L51 · _fit L61 · _exit_tree L66


### [IceCrack](../game/world/ice_crack.gd)

路径　game/world/ice_crack.gd

基类　Node2D

常量　TEX L5 · HALF L6

方法　_ready L13 · covers L18 · _process L23 · _draw L29


### [IcePillar](../game/world/ice_pillar.gd)

路径　game/world/ice_pillar.gd

基类　Node2D

类名引用　LightSource

常量　TEX L5

方法　_ready L10 · _draw L14


### [IcicleRain](../game/world/icicle_rain.gd)

路径　game/world/icicle_rain.gd

基类　Node2D

类名引用　Actor、Combat、FxLib、FxTelegraph、MapGrid、Monster、PrimDraw、SceneFeedback

内部类　Icicle L96

常量　TEX L5 · EVERY L6 · FIGHT_K L7 · FIGHT_R L8 · NEAR L9 · ON_PLAYER L10 · WARN L11 · FALL L12 · R L13 · DAMAGE L14 · MOB_DAMAGE L15 · STEAM_R L16 · FIRST L17

方法　_ready L27 · in_steam L31 · _physics_process L39 · _fighting L63 · _draw L72 · crash L80 · _ready L100 · _physics_process L108 · _draw L116


### [Intro](../game/world/intro.gd)

路径　game/world/intro.gd

基类　Node

类名引用　Actor、ClassDefs、Combat、IntroNarration、Monster、MonsterDefs、TownNpc、World

常量　IMPS L5 · IMP_LEVEL L6 · START_OFFSET L7 · IMP_CENTER L8 · IMP_SPREAD L9 · FADE L10 · WAKE_DELAY L11 · LIA_DELAY L12 · LIA_TRIES L13 · HINT_MOVE L14 · HINT_ATTACK L15

方法　start L26 · _stand_at_gate L35 · _after_narration L43 · _wake_imps L59 · _restart_fight L65 · _spawn_imps L74 · _show_hint L96 · _process L103 · _on_imp_died L119 · _lia_come L132 · _lia_arrived L145 · _finish L161


### [level](../game/world/level.gd)

路径　game/world/level.gd

基类　Node2D

类名引用　AdAltar、Beacon、BonePalace、Boss、BossStage、BoundStake、Cabin、Currents、Ferry、Frost、Hud、IceLake、Lighting、Loot、MapGrid、MapPainter、Monster、MonsterDefs、PlagueLand、QuestObject、RegionDefs、SealedChest、Shallows、Shrine、Tide、TideBell、TideFront、Tiers、TownPortal、WarPortals

常量　Encounter L3

方法　_exit_tree L48 · build_layers L52 · build_stage L66


### [level_encounter](../game/world/level_encounter.gd)

路径　game/world/level_encounter.gd

基类　RefCounted

类名引用　Actor、Boss、CharacterSession、Combat、MapGenerator、MapGrid、MapSpawner、Monster、MonsterAffixes、Player、RegionDefs、Tiers

信号　progressed L3 · completed L4

常量　WAVE_EVERY L6 · SPAWN_BOX L7 · SPAWN_PER_TICK L8 · WAKE_BOX L9 · SLEEP_BOX L10 · SLEEP_EVERY L11 · ELITE_LEVEL_BONUS L12

方法　activate L34 · deactivate L44 · zone_level L58 · register L65 · track_boss L79 · living_monsters L84 · _is_final L93 · final_waves_left L97 · tick_sleep L113 · _tick_pending L134 · _spawn_pending L146 · _build_pending L154 · _spawn_block_pending L174 · tick_waves L183 · _on_region_mob_died L201 · on_mob_died L213 · fire_all_waves L220 · _fire_wave L233 · _spawn_wave L241 · _runtime_ready L257 · _retry_clear L261 · check_clear L266 · _record_clear L281


### [LightSource](../game/world/light_source.gd)

路径　game/world/light_source.gd

基类　Node2D

方法　attach L13 · _enter_tree L24 · sample L28


### [Lighting](../game/world/lighting.gd)

路径　game/world/lighting.gd

基类　Node

类名引用　Combat、GameOptions、LightSource

内部类　Painter L148 · Overlay L205

常量　SCALE L5 · SQUASH L6 · LEVELS L7 · OVERLAY_Z L8 · NIGHT_TINT L11 · NIGHT_TINT_MIX L12 · CORE L15 · FIRE_CORE L18 · FIRE_OUTER_MIX L19 · SHADER L21

方法　_enter_tree L38 · _exit_tree L45 · setup L51 · fade_to L85 · night_k L94 · dark L101 · _set_base L109 · set_ambient L114 · _process L126 · to_map L144 · _ready L153 · _radial L158 · is_fire L178 · _draw L181 · _draw L208


### [MapBreakables](../game/world/map_breakables.gd)

路径　game/world/map_breakables.gd

基类　RefCounted

类名引用　Boss、Breakable、BreakableDefs、MapGenerator、MapGrid、MapProps、RegionDefs

常量　MARKER_GAP L5 · BOSS_GAP L6 · CLUSTER_GAP L7 · SPECIAL_GAP L8

方法　place L11 · _put L79 · _by_wall L94 · _near L102 · _far L109 · _weighted L116


### [MapGenerator](../game/world/map_generator.gd)

路径　game/world/map_generator.gd

基类　RefCounted

类名引用　BlockTemplate、Boss、MapGrid、RegionDefs

常量　BLOCK L5 · DIRS L6 · DIR_NAMES L7 · DIR_ROOT L8 · SIZES L11 · DEFAULT_SIZE L23 · DENSITY L25 · WIDE L29 · WIDE_DEPTH L30 · RANDOM_ELITES L31

方法　density_of L34 · generate L43 · _lake L60 · templates L72 · _pick L91 · _seal L109 · _try L116 · _widen L273 · _find_doors L294 · _depths L307 · _walk L324 · _dfs L333 · _shuffle L352 · _dist L360 · _link L364 · _stamp L372 · _connected L384 · _town L401


### [MapGrid](../game/world/map_grid.gd)

路径　game/world/map_grid.gd

基类　framework/world/tile_grid.gd

类名引用　Breakable

框架依赖　framework/world/tile_grid.gd

常量　SMASH_BUCKET L4 · SMASH_PAD L5

方法　zone_at L28 · add_breakable L35 · remove_breakable L39 · breakables_near L43


### [map_layout](../game/world/map_layout.gd)

路径　game/world/map_layout.gd

基类　RefCounted

类名引用　MapGenerator、MapGrid、TideFront

常量　STACK_CELLS L3 · CABIN_SIZE L4

方法　_place_salt_stacks L7 · _try_stack L41 · _cover L56 · _cut_canals L66 · _canal L92 · _plan_cabins L112 · _spot_near_great L161 · _spot_nth L168 · _spots_apart L177 · _spot_far L206


### [MapPainter](../game/world/map_painter.gd)

路径　game/world/map_painter.gd

基类　Node2D

类名引用　Actor、MapGrid、MapProps

常量　TILE L5 · COLS L6 · ROW_A L7 · ROW_B L8 · ROW_AB L9 · ROW_TOP L10 · ROW_TOP_EXTRA L11 · ROW_FACE_UP L12 · ROW_FACE_LOW L13 · ROW_SHADOW L14 · ROW_LOW L15 · FACE_LEFT L16 · FACE_MID L17 · FACE_RIGHT L18 · FACE_SINGLE L19 · SHADOW_LEFT L20 · SHADOW_MID L21 · SHADOW_RIGHT L22 · SHADOW_SINGLE L23 · TRANS_VARIANTS L24 · TOP_EXTRA L25 · TOP_EXTRA_CHANCE L26 · OUTDOOR_MARGIN L27 · DECAL_MIN_DIST L28 · WATER_SHADER L30 · LAVA_SHADER L33 · ABYSS_SHADER L36

方法　paint L56 · _draw L101 · dim_water L107 · _make_tileset L113 · _layer L128 · _atlas L138 · _weighted L142 · _corners L154 · _paint_ground L158 · _add_shade L192 · _scatter_decals L211 · _is_ground_or_low L245 · _face_kind L249 · _is_top L260 · _paint_walls L264 · _paint_low L295 · _build_collision L309


### [MapProps](../game/world/map_props.gd)

路径　game/world/map_props.gd

基类　RefCounted

类名引用　Breakable、Combat、LightSource、MapGenerator、MapGrid、RegionDefs、SoftGlow

内部类　PropSprite L211 · PropGlow L228

常量　TILE L5 · ROOT L6 · DECO_SKIP L7 · PEAK L229 · SIZE L230

方法　catalog L12 · read_meta L26 · place L32 · _wall_torches L73 · _open_cell L111 · _solid L119 · _smashable L127 · _foot L132 · _put_breakable L138 · put L148 · _weighted L199 · _ready L216 · _process L219 · _ready L236 · _process L239 · _draw L243


### [MapSpawner](../game/world/map_spawner.gd)

路径　game/world/map_spawner.gd

基类　RefCounted

类名引用　MapGenerator、MapGrid、Monster、MonsterDefs

常量　COUNT_MULTS L5 · XP_TOTAL L8 · SCATTER_MIN L22 · SCATTER_MAX L23 · ZONE_MULT L25 · CHAMP_CHANCE L26 · HARD_WEIGHT L27 · DEEP_FOLLOWERS L28 · MAX_PACKS L30 · ENOUGH L31 · STYLES L32 · START_GAP L33 · DOOR_TRIGGER L34 · DOOR_AHEAD L35 · PINCER_TRIGGER L36 · PINCER_SIDE L37

方法　xp_mult L15 · populate L40 · _place L60 · spawn_pending L67 · _extra_elites L74 · _fill L99 · _style L130 · _plan_wave L146 · spawn_wave L168 · _spawn L180 · _spots L198 · _center L216 · _elite_kinds L220 · _pick_kinds L233 · _pick_pack L251


### [region_builder](../game/world/region_builder.gd)

路径　game/world/region_builder.gd

基类　RefCounted

类名引用　AshFall、Beacon、BellWorks、BellowsWorks、Breakable、Cabin、Currents、DemonAvatars、EchoGate、Ferry、Frost、HearthTown、LightSource、MapBreakables、MapGenerator、MapGrid、MapPainter、MapProps、MapSpawner、NightTavern、RegionDefs、RiverLanterns、Shrine、Tide、TideFront、Tiers、TownNpc、World

常量　Level L3

方法　_init L8 · _make_level L12 · _make_stage L235


### [RegionDefs](../game/world/region_defs.gd)

路径　game/world/region_defs.gd

基类　RefCounted（默认）

类名引用　Tiers

常量　CATACOMB_PACKS L4 · CATACOMB_DEEP_ELITE L12 · MONASTERY_PACKS L13 · MONASTERY_2_PACKS L21 · MONASTERY_2_DEEP_ELITE L31 · MONASTERY_DEEP_ELITE L32 · WILDS_BREAKABLES L33 · GRAVEYARD_BREAKABLES L35 · CATACOMB_BREAKABLES L37 · TOMB_BREAKABLES L38 · MONASTERY_BREAKABLES L39 · FLATS_BREAKABLES L41 · CITY_BREAKABLES L43 · DRAIN_BREAKABLES L45 · PALACE_BREAKABLES L46 · LAST_ACT_BOSS L48 · ASH_BREAKABLES L51 · MINE_BREAKABLES L53 · FOUNDRY_BREAKABLES L54 · CLIFF_BREAKABLES L56 · VOID_BREAKABLES L58 · KNIGHT_PACK L59 · PRIEST_PACK L60 · MIXED_A L61 · MIXED_B L62 · OVERSEER_PACK L63 · GIANT_PACK L64 · IRON_PACK L65 · LOT_PACK L67 · WAILER_PACK L68 · GUARD_PACK L69 · SERGEANT_PACK L72 · SERGEANT_BOW_PACK L73 · COLOSSUS_PACK L74 · WARDEN_PACK L75 · ECHO_AMBIENT L76 · ECHO_TINT L77 · ECHO_ACT L78 · REGIONS L80 · ACTS L915 · ORDER L940 · SIDES L950

方法　late_acts_label L956 · is_anthology L968 · act_is_anthology L972 · is_stage L976 · is_town L980 · act_of L984 · town_of L994 · load_town L998 · act_town L1005 · act_name L1009 · has_waypoint L1013 · in_list L1017 · is_echo L1021 · is_side L1025 · side_home L1029 · get_def L1039 · level_range L1043 · map_seed L1055


### [RiverLanterns](../game/world/river_lanterns.gd)

路径　game/world/river_lanterns.gd

基类　Node2D

类名引用　LightSource、MapGrid

常量　COUNT L5 · LIT L6 · REDRAW L7 · DRIFT L8

方法　setup L15 · _process L33 · _draw L41


### [SealedChest](../game/world/sealed_chest.gd)

路径　game/world/sealed_chest.gd

基类　Node2D

类名引用　FxLib、LightSource、SceneFeedback、UiKit

常量　TEX L5 · W L6 · H L7 · TINT L8 · RED L9

方法　_ready L15 · _process L26 · rect L31 · stand L35 · open L39 · _draw L46


### [Shrine](../game/world/shrine.gd)

路径　game/world/shrine.gd

基类　Node2D

类名引用　FxLib、SceneFeedback

常量　RADIUS L5 · DURATION L6 · KINDS L8

方法　_process L19 · roll L25 · use L30 · _draw L37


### [Tide](../game/world/tide.gd)

路径　game/world/tide.gd

基类　Node2D

类名引用　Combat、MapGenerator、MapGrid、MapPainter、Player、RegionDefs

信号　warned L5 · flooded L6 · ebbed L7

常量　PERIOD L9 · FLOOD L10 · WARN L11 · FIRST_DRY L12 · DEPTH L13 · ATLAS L14 · Q L15 · ROW_DEEP L16 · ROW_SHALLOW L17 · ROW_DAMP L18 · COL_FULL L19 · COL_TOP L20 · COL_LEFT L21 · COL_OUTER L22 · COL_INNER L23 · FOAM_FRAME L24 · EBB_FADE L25 · DEEP_FADE L26 · PONTOON_ATLAS L27 · TEACH_NEAR L28 · TEACH_RATE L29 · TEACH_LINE L30

方法　wanted L55 · setup L59 · _pontoon_tileset L115 · _plank_layer L127 · make_tileset L138 · _layer L157 · _process L190 · _enter_tree L218 · _exit_tree L224 · delay L230 · wet L240 · _player_near L244 · phase_at L253 · is_flooded L259 · is_warning L263 · has_cell L267 · drowns L271 · is_mire L275 · link_at L279 · until_flood L286 · until_ebb L292 · revive_wait L296 · hud_text L302 · _apply_alpha L318


### [TideBell](../game/world/tide_bell.gd)

路径　game/world/tide_bell.gd

基类　Breakable

类名引用　Breakable、Combat、FxLib、FxRing、MapGrid、SceneFeedback、Tide

信号　rung L5

常量　SMALL_DELAY L7

方法　make L15 · hit L23 · ring_by_boss L34 · _ring L40 · rearm L61


### [tide_events](../game/world/tide_events.gd)

路径　game/world/tide_events.gd

基类　RefCounted

类名引用　BoundStake、Breakable、Cabin、FxLib、MapBreakables、MapGenerator、MapGrid、MapProps、MonsterDefs、RegionDefs、TideBell、World

常量　Level L3 · MIRE_SLOW L56 · WAVE_NEAR L57 · RIDE_TOAST_MS L61 · STAKE_GAP L179

方法　_init L8 · _tick_tide L12 · _place_small_bells L64 · _place_great_bells L92 · _place_jellies L107 · _tick_front L132 · _on_front_warned L146 · _on_front_swept L156 · _on_ride_refused L160 · _tide_wave L168 · _place_stakes L180 · _stake_line L196 · _on_stake_freed L203 · _on_stake_drowned L213 · _on_cabin_opened L217 · _place_stranded L225 · _place_stranded_chest L252 · _on_tide_warned L278 · _on_tide_flooded L286 · _on_tide_ebbed L293


### [TideFront](../game/world/tide_front.gd)

路径　game/world/tide_front.gd

基类　Node2D

类名引用　MapGrid、MapPainter、Player、RegionDefs、Tide

信号　warned L5 · swept L6 · passed L7

常量　PERIOD L9 · WARN L10 · FIRST_DRY L11 · SPEED L12 · BAND L13 · SAFE_REACH L14 · Q L15 · STACK_TEX L16

方法　wanted L32 · setup L36 · add_stack L57 · set_ground L68 · _process L76 · _phase_at L92 · _front_row L101 · front_row L108 · is_sweeping L112 · is_warning L116 · drowns L120 · until_hits L127 · revive_wait L136 · hud_text L145 · _redraw L156 · _width L190


### [Tips](../game/world/tips.gd)

路径　game/world/tips.gd

基类　RefCounted

类名引用　Boss、CharacterSession、Monster、Progression、SkillDefs、SkillSlots、World

常量　CHECK L5 · TIP_TIME L6 · CROWD_RANGE L7 · CROWD_COUNT L8 · LOW_LIFE L9 · TEXT L11

方法　_init L34 · enabled L38 · seen L42 · reset L46 · event L51 · tick L55 · _try L107


### [TownNpc](../game/world/town_npc.gd)

路径　game/world/town_npc.gd

基类　Node2D

类名引用　MapGrid

常量　WANDER L5 · SPEED L6 · IDLE L7 · TALK_HOLD L8 · RUN_SPEED L9 · SIZE L10

方法　_init L34 · _ready L46 · say L56 · rect L62 · go_to L66 · _arrived L76 · move_home L85 · greet L91 · _process L97 · _pick L146 · _face L161 · _draw L167


### [TownPortal](../game/world/town_portal.gd)

路径　game/world/town_portal.gd

基类　Node2D

类名引用　SoftGlow

常量　W L5 · H L6 · OPEN_TIME L7 · LAYERS_RED L8 · LAYERS_BLUE L9

方法　_ready L17 · _process L25 · _draw L35


### [WaterPatch](../game/world/water_patch.gd)

路径　game/world/water_patch.gd

基类　Node2D

类名引用　Combat、FxLib、MapGrid、MapPainter、SceneFeedback、Tide

常量　Q L5

方法　setup L16 · has_cell L31 · is_flooded L35 · is_warning L39 · idle L43 · drowns L47 · warn L51 · drain L59 · _process L66 · _mid L86 · _paint L93


### [World](../game/world/world.gd)

路径　game/world/world.gd

基类　Node

类名引用　AbyssConfig、Actor、AdAltar、AimPreview、AlchemyScreen、BellWorks、BellowsWorks、Boss、BoundStake、Breakable、BreakableDefs、Cabin、Campfire、CharacterSession、ClassDefs、CodexScreen、Combat、CrashTrail、DeathScreen、DemonAvatars、DialogBox、EchoGate、EchoGateScreen、FollowCamera、Frost、FrostOverlay、FxArt、FxAtmos、FxLib、FxShards、GambleScreen、GameAudio、GroundLoot、HearthTown、Hud、InputActions、Intro、IntroNarration、InventoryScreen、Items、Leaderboard、LeaderboardScreen、LightSource、Lighting、Loot、LootLabels、MapGenerator、MapGrid、MapProps、Merc、MercDefs、MercScreen、MerchantScreen、Minion、Monster、MonsterAffixes、MonsterDefs、PauseMenu、Player、Progression、QuestDefs、QuestItem、QuestObject、Quests、RegionDefs、SceneFeedback、SealedChest、SettingsScreen、Shrine、SkillScreen、StashScreen、StatBlock、TargetMarker、TavernSage、TideBell、Tiers、Tips、TownNpc、TownPortal、UiKit、UiScreen、WaypointList

信号　to_char_select L12 · quit_game L13 · avatar_fight L16

常量　Level L4 · Layout L5 · TownSequence L6 · Endgame L7 · Drops L8 · Merchant L9 · PORTAL_CAST L18 · WAYPOINT_TAP L19 · DOOR_TAP L20 · CLEAR_PORTAL_GAP L21 · DEATH_DELAY L22 · GOLD_LOSS L23 · LOOT_SPREAD L24 · ELITE_LEVEL_BONUS L25 · ARENA_RADIUS L26 · SANCTUM_RADIUS L27 · BOSS_LEVEL_BONUS L28 · HINT_CHECK L29 · PLAYER_LIGHT L30 · PLAYER_LIGHT_RADIUS L31 · PLAYER_LIGHT_ENERGY L33 · FACILITIES L36 · TOWN_KEEPERS L43 · TALKERS L71 · SHRINE_EXP L76 · SHRINE_MF L77 · SHRINE_DAMAGE L78 · SHRINE_SPEED L79 · REVIVE_SAFE L81 · REVIVE_PER_TRIP L82 · REVIVE_PUSH_R L83 · REVIVE_PUSH L84 · BOSS_BONUS_OFFER L85 · BOSS_BONUS_GOLD L86 · BOSS_BONUS_MATS L87 · POWER_AD_OFFER L88 · POWER_AD_BONUS L89 · SEALED_CHANCE L91 · SEALED_ROLLS L92 · SEALED_GOLD L93 · POTION_OFFER_AT L94 · POTION_OFFER L95 · ALTAR_TIME L96 · ALTAR_EXP L97 · ALTAR_MF L98 · POWER_TIME L99 · POWER_MULT L100 · ALTAR_SPOTS L101 · DUMMY_SPOTS L104 · STASH_SPOTS L107 · ALTAR_EXIT_CLEAR L109 · UNIQUE_EXIT_GAP L110 · SIGIL_GUARDS L111 · SIGIL_GUARD_GAP L112 · SLUICE_GUARDS L114 · PICKUP_RANGE L116 · AUTO_ITEM_DELAY L117 · AUTO_ITEM_DELAY_SPECIAL L118 · BOSS_RED L119 · TALK_RANGE L120 · STASH_NEAR L121 · MERC_NPC L122 · RECORDER L123 · RECORDER_TOWNS L124 · RECORDER_BOARD_LINES L125 · RECORDER_SPOTS L126 · MERC_OFFSET L128 · MERC_REVIVE_LINES L129 · ABYSS_RESTART_TEXT L161 · QuestCompletion L177 · ECHO_GATE_SPOTS L604 · ECHO_GATE_CLEAR L605 · ECHO_SHADER L606 · CRADLE_FROM_LU L1013 · MUSIC_OF_TILES L1045 · TALK_CHAIN L1959 · SHOW_GATHER_TIME L2175 · SHOW_WALK L2176 · LOT_FROM L2177 · GATE_FROM L2178 · BARK_NEAR L2485 · BARK_NEAR_CD L2486 · BARK_EVERY L2487 · BARK_MAX L2488 · CHAT_CHANCE L2489 · UP_TEXT L3439 · UP_TIME L3440

方法　_init L184 · _enter_tree L192 · _ready L196 · _exit_tree L203 · after_delay L219 · _run_delayed L224 · _build_view L233 · _build_ui L294 · _make_level L315 · _make_stage L319 · _place_cave L323 · _signpost_pillar L327 · _place_shelter L331 · _place_statues L335 · _place_coffins L339 · _free_ice_person L343 · _on_fire_owned L347 · _on_fire_lit L351 · _spawn_taker L355 · _setup_mob L359 · _tick_shrines L363 · _auto_refill_potions L393 · in_intro_fight L404 · loot_on_screen L408 · zone_level L418 · _spawn_quest_things L422 · _spawn_quest_objects L426 · _dry_spot L430 · _place_sluice L434 · _spawn_sluice_guard L438 · _place_object L442 · _place_page L446 · _spot_near_great L450 · _spot_nth L454 · _spots_apart L458 · _spot_far L462 · _check_quest_objects L466 · _object_locked L470 · _open_damper L474 · _open_sluice L478 · _drop_quest_item L482 · _area_level L486 · _tick_clear L491 · _spawn_unique L515 · _spawn_boss L572 · _on_summoned L600 · _echo_shader L609 · _place_echo_gate L618 · _relocate_stash L624 · _place_altar L667 · _place_dummy L684 · _town_spot L708 · _gate_here L735 · _gate_dist L739 · open_echo_gate L745 · _open_echo_door L754 · enter_echo L761 · _close_echo L783 · _switch L790 · _update_side_spot L907 · _side_of L913 · side_done L918 · _move_merc L922 · _live_minions L938 · _move_minions L946 · _sync_merc L963 · _free_merc L986 · _on_merc_died L995 · _boat_cradle L1016 · _gate_open L1040 · region_music L1053 · go_to L1063 · _roll_bonus L1122 · _mf L1129 · start_intro L1136 · region_title L1147 · _drop_parent_stash L1151 · _discard_stash L1157 · _count_mobs L1165 · _on_encounter_progress L1173 · _update_next_spot L1186 · _refresh_goal L1192 · _update_mob_dots L1198 · _open_clear_portal L1208 · _offer_replay L1246 · _replay_merc_text L1257 · _replay_merc L1264 · _replay_level L1278 · _do_replay L1292 · _take_clear_portal L1306 · _side_cleared L1320 · _side_home_title L1329 · _leave_side L1333 · _next_floor L1352 · _gate_passed L1362 · _gate_text L1367 · _main_step_text L1389 · _next_map L1399 · _leave_town L1408 · _sync_unlocks L1425 · _level_unlocks L1445 · _map_goal L1451 · _physics_process L1468 · _notification L1530 · _on_portal_pressed L1536 · _on_player_damaged L1548 · _cancel_cast L1557 · _finish_cast L1562 · _place_town_portal L1580 · _return_through_portal L1586 · open_waypoints L1604 · _on_travel L1615 · open_inventory L1643 · open_codex L1650 · open_skills L1656 · open_settings L1662 · _open_screen L1666 · open_facility L1671 · _on_town_button L1683 · _town_places L1700 · _on_place_picked L1718 · _on_world_tapped L1733 · _interact_npc L1771 · _nearby_npc L1779 · _waypoint_dist L1794 · _on_talk_pressed L1800 · _talk_target L1822 · _doors L1838 · _nearest_door L1856 · _door_dist L1867 · _use_door L1874 · _sealed_dist L1898 · _stash_dist L1904 · _altar_dist L1911 · _facility_of L1917 · facility L1925 · keeper_name L1931 · _npc_stand L1936 · _talk_to L1940 · _reach_facility L1945 · open_npc L1962 · _open_avatar L2039 · _open_sage L2066 · _toast_on_dialog L2094 · _npc_menu L2099 · _npc_greeting L2122 · _after_talk L2137 · _truth_show L2182 · _town_show L2188 · _show_line L2195 · _show_finish L2213 · _ending L2220 · _act5_ending L2224 · _act6_ending L2228 · _shelter_thaw L2232 · _ending_town L2236 · _credits L2240 · _on_quest_changed L2244 · _flush_quests L2249 · _quest_update L2254 · _sync_quest_view L2261 · _start_socket_guide L2267 · _complete_quest L2274 · _show_quest_completion L2283 · _drop_quest_reward L2325 · _give_unique L2332 · _pickup_quest_items L2342 · _npc_info L2428 · _npc_shown L2442 · _npc_home L2461 · _tick_town_npcs L2473 · _tick_barks L2494 · _bark L2527 · _chat L2538 · open_dialog L2557 · _facility_marker L2572 · _facility_marker_in L2576 · _facility_pos L2584 · _facility_rect L2595 · _quest_text L2606 · _on_quest_tapped L2650 · _here_hint L2690 · _quest_waypoints L2698 · open_pause L2706 · _open_popup L2723 · _close_popup L2733 · _trail_state L2748 · _tick_frost L2769 · _tick_frost_label L2773 · _tick_tide L2777 · _place_salt_stacks L2781 · _try_stack L2785 · _cover L2789 · _cut_canals L2793 · _canal L2797 · _place_small_bells L2801 · _place_great_bells L2805 · _place_jellies L2809 · _tick_front L2813 · _on_front_warned L2817 · _on_front_swept L2821 · _on_ride_refused L2825 · _tide_wave L2829 · _part_spot L2833 · _block_spot L2853 · _place_stakes L2858 · _stake_line L2862 · _on_stake_freed L2866 · _on_stake_drowned L2870 · _plan_cabins L2874 · _on_cabin_opened L2878 · _place_stranded L2882 · _place_stranded_chest L2886 · _on_tide_warned L2890 · _on_tide_flooded L2894 · _on_tide_ebbed L2898 · _on_player_died L2902 · _can_revive_here L2954 · _ad_revive L2961 · _on_revive_ad L2968 · _offer_boss_bonus L3001 · _boss_ad_options L3014 · _choose_boss_ad L3018 · _play_boss_ad L3042 · _on_boss_pity_ad L3049 · _apply_ad_settings L3072 · _maybe_seal_chest L3084 · open_sealed L3100 · _on_sealed_ad L3114 · _check_potion_offer L3140 · _on_potion_ad L3155 · _on_boss_bonus_ad L3171 · altar_left L3191 · open_altar L3195 · power_left L3225 · _on_altar_ad L3229 · _on_monster_died L3253 · _on_breakable_opened L3317 · _ambush L3334 · _search_corpse L3351 · _tier_of L3357 · boss_killed L3361 · _on_stage_boss_died L3367 · _on_boss_died L3371 · _echo_boss_died L3375 · _god_cleared L3379 · _abyss_cleared L3387 · _show_power_gain L3401 · _offer_power_ad L3409 · _play_power_ad L3418 · _on_power_ad L3426 · _layers_text L3443 · _abyss_boss L3447 · _on_boss_hurt L3455 · _abyss_leaving L3460 · _abyss_retreat L3467 · _place_recorder L3492 · _abyss_record_lines L3513 · _check_new_monsters L3547 · drop_loot L3563 · _legend_drop L3577 · _auto_pickup L3590 · _auto_pickup_items L3605 · _nearby_items L3629 · _on_pickup_pressed L3644 · _on_loot_tapped L3657 · _pick_item L3672 · _record_codex L3690 · refresh_stats L3694


## 场景

- [game/main/main.tscn](../game/main/main.tscn)　根节点 Main · 节点数 1 · 脚本 game/main/main.gd
- [game/world/blocks/dungeon/arena_rot_mother.tscn](../game/world/blocks/dungeon/arena_rot_mother.tscn)　根节点 ArenaRotMother · 节点数 11 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/chamber_06.tscn](../game/world/blocks/dungeon/chamber_06.tscn)　根节点 Chamber06 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/cross_07.tscn](../game/world/blocks/dungeon/cross_07.tscn)　根节点 Cross07 · 节点数 10 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/crypt_03.tscn](../game/world/blocks/dungeon/crypt_03.tscn)　根节点 Crypt03 · 节点数 17 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/entry_01.tscn](../game/world/blocks/dungeon/entry_01.tscn)　根节点 Entry01 · 节点数 11 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/exit_01.tscn](../game/world/blocks/dungeon/exit_01.tscn)　根节点 Exit01 · 节点数 16 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/hall_02.tscn](../game/world/blocks/dungeon/hall_02.tscn)　根节点 Hall02 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/nave_08.tscn](../game/world/blocks/dungeon/nave_08.tscn)　根节点 Nave08 · 节点数 17 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/quest_notes.tscn](../game/world/blocks/dungeon/quest_notes.tscn)　根节点 QuestNotes · 节点数 16 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/room_01.tscn](../game/world/blocks/dungeon/room_01.tscn)　根节点 Room01 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/rubble_05.tscn](../game/world/blocks/dungeon/rubble_05.tscn)　根节点 Rubble05 · 节点数 10 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon/seal_e.tscn](../game/world/blocks/dungeon/seal_e.tscn)　根节点 SealE · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon/seal_n.tscn](../game/world/blocks/dungeon/seal_n.tscn)　根节点 SealN · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon/seal_s.tscn](../game/world/blocks/dungeon/seal_s.tscn)　根节点 SealS · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon/seal_w.tscn](../game/world/blocks/dungeon/seal_w.tscn)　根节点 SealW · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon/split_04.tscn](../game/world/blocks/dungeon/split_04.tscn)　根节点 Split04 · 节点数 13 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_drains/arena_iron_jaw.tscn](../game/world/blocks/dungeon_drains/arena_iron_jaw.tscn)　根节点 ArenaIronJaw · 节点数 5 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_drains/channel_01.tscn](../game/world/blocks/dungeon_drains/channel_01.tscn)　根节点 Channel01 · 节点数 13 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_drains/cistern_04.tscn](../game/world/blocks/dungeon_drains/cistern_04.tscn)　根节点 Cistern04 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_drains/cross_03.tscn](../game/world/blocks/dungeon_drains/cross_03.tscn)　根节点 Cross03 · 节点数 10 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_drains/entry_01.tscn](../game/world/blocks/dungeon_drains/entry_01.tscn)　根节点 Entry01 · 节点数 7 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_drains/exit_01.tscn](../game/world/blocks/dungeon_drains/exit_01.tscn)　根节点 Exit01 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_drains/gutters_02.tscn](../game/world/blocks/dungeon_drains/gutters_02.tscn)　根节点 Gutters02 · 节点数 12 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_drains/pipes_06.tscn](../game/world/blocks/dungeon_drains/pipes_06.tscn)　根节点 Pipes06 · 节点数 12 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_drains/seal_e.tscn](../game/world/blocks/dungeon_drains/seal_e.tscn)　根节点 SealE · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon_drains/seal_n.tscn](../game/world/blocks/dungeon_drains/seal_n.tscn)　根节点 SealN · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon_drains/seal_s.tscn](../game/world/blocks/dungeon_drains/seal_s.tscn)　根节点 SealS · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon_drains/seal_w.tscn](../game/world/blocks/dungeon_drains/seal_w.tscn)　根节点 SealW · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon_drains/sludge_05.tscn](../game/world/blocks/dungeon_drains/sludge_05.tscn)　根节点 Sludge05 · 节点数 11 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_halls/aisle_01.tscn](../game/world/blocks/dungeon_halls/aisle_01.tscn)　根节点 Aisle01 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_halls/chamber_06.tscn](../game/world/blocks/dungeon_halls/chamber_06.tscn)　根节点 Chamber06 · 节点数 11 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_halls/colonnade_03.tscn](../game/world/blocks/dungeon_halls/colonnade_03.tscn)　根节点 Colonnade03 · 节点数 17 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_halls/cross_04.tscn](../game/world/blocks/dungeon_halls/cross_04.tscn)　根节点 Cross04 · 节点数 8 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_halls/entry_01.tscn](../game/world/blocks/dungeon_halls/entry_01.tscn)　根节点 Entry01 · 节点数 9 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_halls/exit_01.tscn](../game/world/blocks/dungeon_halls/exit_01.tscn)　根节点 Exit01 · 节点数 16 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_halls/gallery_02.tscn](../game/world/blocks/dungeon_halls/gallery_02.tscn)　根节点 Gallery02 · 节点数 13 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_halls/ossuary_05.tscn](../game/world/blocks/dungeon_halls/ossuary_05.tscn)　根节点 Ossuary05 · 节点数 15 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/dungeon_halls/seal_e.tscn](../game/world/blocks/dungeon_halls/seal_e.tscn)　根节点 SealE · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon_halls/seal_n.tscn](../game/world/blocks/dungeon_halls/seal_n.tscn)　根节点 SealN · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon_halls/seal_s.tscn](../game/world/blocks/dungeon_halls/seal_s.tscn)　根节点 SealS · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/dungeon_halls/seal_w.tscn](../game/world/blocks/dungeon_halls/seal_w.tscn)　根节点 SealW · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/fixed/bone_sanctum.tscn](../game/world/blocks/fixed/bone_sanctum.tscn)　根节点 BoneSanctum · 节点数 21 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/fixed/fire_sanctum.tscn](../game/world/blocks/fixed/fire_sanctum.tscn)　根节点 FireSanctum · 节点数 21 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/fixed/gate_inside.tscn](../game/world/blocks/fixed/gate_inside.tscn)　根节点 GateInside · 节点数 21 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/fixed/sanctum.tscn](../game/world/blocks/fixed/sanctum.tscn)　根节点 Sanctum · 节点数 16 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/fixed/shelter.tscn](../game/world/blocks/fixed/shelter.tscn)　根节点 Shelter · 节点数 29 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/fixed/tide_altar.tscn](../game/world/blocks/fixed/tide_altar.tscn)　根节点 TideAltar · 节点数 13 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/arena_gravedigger.tscn](../game/world/blocks/outdoor/arena_gravedigger.tscn)　根节点 ArenaGravedigger · 节点数 18 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/arena_kamen.tscn](../game/world/blocks/outdoor/arena_kamen.tscn)　根节点 ArenaKamen · 节点数 5 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/arena_tusk.tscn](../game/world/blocks/outdoor/arena_tusk.tscn)　根节点 ArenaTusk · 节点数 9 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/arena_whitethroat.tscn](../game/world/blocks/outdoor/arena_whitethroat.tscn)　根节点 ArenaWhitethroat · 节点数 5 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/bigrock_04.tscn](../game/world/blocks/outdoor/bigrock_04.tscn)　根节点 Bigrock04 · 节点数 15 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/cross_08.tscn](../game/world/blocks/outdoor/cross_08.tscn)　根节点 Cross08 · 节点数 15 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/entry_01.tscn](../game/world/blocks/outdoor/entry_01.tscn)　根节点 Entry01 · 节点数 12 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/exit_01.tscn](../game/world/blocks/outdoor/exit_01.tscn)　根节点 Exit01 · 节点数 15 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/fence_03.tscn](../game/world/blocks/outdoor/fence_03.tscn)　根节点 Fence03 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/field_01.tscn](../game/world/blocks/outdoor/field_01.tscn)　根节点 Field01 · 节点数 16 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/groves_07.tscn](../game/world/blocks/outdoor/groves_07.tscn)　根节点 Groves07 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/outcrops_02.tscn](../game/world/blocks/outdoor/outcrops_02.tscn)　根节点 Outcrops02 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/pass_06.tscn](../game/world/blocks/outdoor/pass_06.tscn)　根节点 Pass06 · 节点数 16 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/ridge_09.tscn](../game/world/blocks/outdoor/ridge_09.tscn)　根节点 Ridge09 · 节点数 13 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/rows_10.tscn](../game/world/blocks/outdoor/rows_10.tscn)　根节点 Rows10 · 节点数 35 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/scrub_05.tscn](../game/world/blocks/outdoor/scrub_05.tscn)　根节点 Scrub05 · 节点数 16 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor/seal_e.tscn](../game/world/blocks/outdoor/seal_e.tscn)　根节点 SealE · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor/seal_n.tscn](../game/world/blocks/outdoor/seal_n.tscn)　根节点 SealN · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor/seal_s.tscn](../game/world/blocks/outdoor/seal_s.tscn)　根节点 SealS · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor/seal_w.tscn](../game/world/blocks/outdoor/seal_w.tscn)　根节点 SealW · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_canals/basin_02.tscn](../game/world/blocks/outdoor_canals/basin_02.tscn)　根节点 Basin02 · 节点数 12 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_canals/bridge_03.tscn](../game/world/blocks/outdoor_canals/bridge_03.tscn)　根节点 Bridge03 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_canals/entry_01.tscn](../game/world/blocks/outdoor_canals/entry_01.tscn)　根节点 Entry01 · 节点数 11 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_canals/exit_01.tscn](../game/world/blocks/outdoor_canals/exit_01.tscn)　根节点 Exit01 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_canals/fork_06.tscn](../game/world/blocks/outdoor_canals/fork_06.tscn)　根节点 Fork06 · 节点数 12 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_canals/island_01.tscn](../game/world/blocks/outdoor_canals/island_01.tscn)　根节点 Island01 · 节点数 16 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_canals/quay_05.tscn](../game/world/blocks/outdoor_canals/quay_05.tscn)　根节点 Quay05 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_canals/seal_e.tscn](../game/world/blocks/outdoor_canals/seal_e.tscn)　根节点 SealE · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_canals/seal_n.tscn](../game/world/blocks/outdoor_canals/seal_n.tscn)　根节点 SealN · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_canals/seal_s.tscn](../game/world/blocks/outdoor_canals/seal_s.tscn)　根节点 SealS · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_canals/seal_w.tscn](../game/world/blocks/outdoor_canals/seal_w.tscn)　根节点 SealW · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_canals/twin_04.tscn](../game/world/blocks/outdoor_canals/twin_04.tscn)　根节点 Twin04 · 节点数 11 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/arena_burn_throat.tscn](../game/world/blocks/outdoor_flats/arena_burn_throat.tscn)　根节点 ArenaBurnThroat · 节点数 5 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/arena_drown_hook.tscn](../game/world/blocks/outdoor_flats/arena_drown_hook.tscn)　根节点 ArenaDrownHook · 节点数 5 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/arena_salt_hag.tscn](../game/world/blocks/outdoor_flats/arena_salt_hag.tscn)　根节点 ArenaSaltHag · 节点数 5 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/arena_thousand_face.tscn](../game/world/blocks/outdoor_flats/arena_thousand_face.tscn)　根节点 ArenaThousandFace · 节点数 5 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/entry_01.tscn](../game/world/blocks/outdoor_flats/entry_01.tscn)　根节点 Entry01 · 节点数 8 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/exit_01.tscn](../game/world/blocks/outdoor_flats/exit_01.tscn)　根节点 Exit01 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/flat_01.tscn](../game/world/blocks/outdoor_flats/flat_01.tscn)　根节点 Flat01 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/inlets_03.tscn](../game/world/blocks/outdoor_flats/inlets_03.tscn)　根节点 Inlets03 · 节点数 11 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/neck_05.tscn](../game/world/blocks/outdoor_flats/neck_05.tscn)　根节点 Neck05 · 节点数 12 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/pond_02.tscn](../game/world/blocks/outdoor_flats/pond_02.tscn)　根节点 Pond02 · 节点数 14 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/ponds_07.tscn](../game/world/blocks/outdoor_flats/ponds_07.tscn)　根节点 Ponds07 · 节点数 13 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/reeds_04.tscn](../game/world/blocks/outdoor_flats/reeds_04.tscn)　根节点 Reeds04 · 节点数 12 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_flats/seal_e.tscn](../game/world/blocks/outdoor_flats/seal_e.tscn)　根节点 SealE · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_flats/seal_n.tscn](../game/world/blocks/outdoor_flats/seal_n.tscn)　根节点 SealN · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_flats/seal_s.tscn](../game/world/blocks/outdoor_flats/seal_s.tscn)　根节点 SealS · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_flats/seal_w.tscn](../game/world/blocks/outdoor_flats/seal_w.tscn)　根节点 SealW · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_flats/wreck_06.tscn](../game/world/blocks/outdoor_flats/wreck_06.tscn)　根节点 Wreck06 · 节点数 13 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/arena_anvil_boss.tscn](../game/world/blocks/outdoor_streets/arena_anvil_boss.tscn)　根节点 ArenaAnvilBoss · 节点数 5 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/arena_tide_caller.tscn](../game/world/blocks/outdoor_streets/arena_tide_caller.tscn)　根节点 ArenaTideCaller · 节点数 8 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/avenue_02.tscn](../game/world/blocks/outdoor_streets/avenue_02.tscn)　根节点 Avenue02 · 节点数 13 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/block_03.tscn](../game/world/blocks/outdoor_streets/block_03.tscn)　根节点 Block03 · 节点数 12 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/boat_05.tscn](../game/world/blocks/outdoor_streets/boat_05.tscn)　根节点 Boat05 · 节点数 13 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/collapse_07.tscn](../game/world/blocks/outdoor_streets/collapse_07.tscn)　根节点 Collapse07 · 节点数 11 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/courts_04.tscn](../game/world/blocks/outdoor_streets/courts_04.tscn)　根节点 Courts04 · 节点数 11 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/entry_01.tscn](../game/world/blocks/outdoor_streets/entry_01.tscn)　根节点 Entry01 · 节点数 9 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/exit_01.tscn](../game/world/blocks/outdoor_streets/exit_01.tscn)　根节点 Exit01 · 节点数 13 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/plaza_01.tscn](../game/world/blocks/outdoor_streets/plaza_01.tscn)　根节点 Plaza01 · 节点数 15 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/outdoor_streets/seal_e.tscn](../game/world/blocks/outdoor_streets/seal_e.tscn)　根节点 SealE · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_streets/seal_n.tscn](../game/world/blocks/outdoor_streets/seal_n.tscn)　根节点 SealN · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_streets/seal_s.tscn](../game/world/blocks/outdoor_streets/seal_s.tscn)　根节点 SealS · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_streets/seal_w.tscn](../game/world/blocks/outdoor_streets/seal_w.tscn)　根节点 SealW · 节点数 4 · 脚本 game/world/block_template.gd
- [game/world/blocks/outdoor_streets/silt_06.tscn](../game/world/blocks/outdoor_streets/silt_06.tscn)　根节点 Silt06 · 节点数 11 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/town/duanqiao.tscn](../game/world/blocks/town/duanqiao.tscn)　根节点 Duanqiao · 节点数 55 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/town/greystone.tscn](../game/world/blocks/town/greystone.tscn)　根节点 Greystone · 节点数 35 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/town/hearth.tscn](../game/world/blocks/town/hearth.tscn)　根节点 Hearth · 节点数 27 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/town/night_tavern.tscn](../game/world/blocks/town/night_tavern.tscn)　根节点 NightTavern · 节点数 32 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/town/roofs.tscn](../game/world/blocks/town/roofs.tscn)　根节点 Roofs · 节点数 42 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/town/wangmen.tscn](../game/world/blocks/town/wangmen.tscn)　根节点 Wangmen · 节点数 39 · 脚本 game/world/block_template.gd、game/world/block_marker.gd
- [game/world/blocks/town/xuantie.tscn](../game/world/blocks/town/xuantie.tscn)　根节点 Xuantie · 节点数 62 · 脚本 game/world/block_template.gd、game/world/block_marker.gd

## 着色器

- [game/actors/anim/actor_body.gdshader](../game/actors/anim/actor_body.gdshader)　参数 art_height、feet_rows、lean、sway、feet、stretch、hat_row、hat、flash、flash_color、tint、wade、wade_color、wade_line
- [game/actors/monsters/act7/berserker_spirit.gdshader](../game/actors/monsters/act7/berserker_spirit.gdshader)　参数 col、strength、band
- [game/actors/monsters/act7/demon_fire.gdshader](../game/actors/monsters/act7/demon_fire.gdshader)　参数 front、flame_length、speed、fps、heat
- [game/actors/monsters/act7/water_lord.gdshader](../game/actors/monsters/act7/water_lord.gdshader)　参数 art_height、feet_rows、lean、sway、feet、stretch、flash、flash_color、tint、flow_map、speed、fps、wobble、solidity、streak_color、shine_color、foam_color
- [game/world/act7/water.gdshader](../game/world/act7/water.gdshader)　参数 size_px、tint、line_color、line_soft、sparkle_color、scale、speed、width、flood、deep
- [game/world/act7/waterfall.gdshader](../game/world/act7/waterfall.gdshader)　参数 body_px、tex_px、speed、phase