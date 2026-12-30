"""Assemble the offline index and Markdown reference from the local project."""
import json, re, sys
from pathlib import Path
from collections import defaultdict
sys.stdout.reconfigure(encoding='utf8')
here=Path(__file__).resolve().parent
docs=here.parent
root=docs.parent
read=lambda f:f.read_text(encoding='utf-8-sig')
dump=lambda obj:json.dumps(obj,ensure_ascii=False,separators=(',',':'))
x=json.loads(read(here/'snapshot.json'))
t={p.stem:json.loads(read(p)) for p in (root/'data/items').glob('*.json')}
groups={}
def add(group,name,key,tag,rows,src,raw=None,icon=''):
    if isinstance(src,str):src=[src]
    src=list(dict.fromkeys(i.replace('res://','') for i in src if i))
    for path in src:assert (root/path).is_file(),path
    if icon and not (root/icon).is_file():icon=''
    groups.setdefault(group,[]).append(dict(name=name,key=key,tag=tag,rows=[[str(a),str(b)] for a,b in rows if b!='' and b is not None],src=src,raw=raw,icon=icon))
def num(v):
    return str(round(v,5)).removesuffix('.0') if type(v)==float else str(v)
def join(v):return '、'.join(map(str,v))
def data(k):return 'data/items/'+k+'.json'
def pct(n):return num(100*n)+'%'
def name(k,d,field='name'):return d.get(k,{}).get(field,k)
def label(k):
    if k=='cost_reduction':return '技能消耗减免'
    if k.startswith('skill_') and k[6:] in skills:return skills[k[6:]]['name']+'等级'
    return x['stats'].get(k,[k])[0]
def mod(m):
    key=m['stat']
    a=m.get('value',m.get('min'))
    b=m.get('max',a)
    unit=m.get('unit','')
    if not unit and '%%' in x['stats'].get(key,['',''])[1]:unit='%'
    return label(key)+' '+num(a)+('～'+num(b) if b!=a else '')+(' '+unit if unit else '')
def mods(ms):return ' · '.join(map(mod,ms))
def named(k):return names.get(k,k)
def reg(k):return name(k,x['regions'],'title')
def detail(k):return (named(k)+' / '+k) if named(k)!=k else k
def npc_name(k):return (npc.get(k,{}).get('who',k)+' / '+k) if k else '无指定 NPC'
def fact(k,v):return f'{k} {num(v)}'
skills={k:d for c in x['skills'].values() for k,d in c['list'].items()}
base={i['id']:i for i in t['bases']}
pieces=[p for s in t['sets'] for p in s['pieces']]
names={d['id']:d['name'] for tab in ['uniques','bases','runes','gems','runewords'] for d in t[tab]+([] if tab!='bases' else pieces)}
names.update(x['keys'])
names.update({'ess_magic':'魔法精华','ess_rare':'稀有精华','ess_legend':'传奇精华'})
for tab in ['monsters','quest_items','classes']:names.update({k:v.get('name',k) for k,v in x[tab].items()})
counters={'damper':'开启风门','sluice':'开启水闸','ice_saved':'救出冰中人','stele':'阅读碑文','relic':'职业遗物进度'}
names.update({k:v for k,v in counters.items() if not names.get(k)})
npc=x['actors'].copy()
for d in [x['facilities'],*x['keepers'].values()]:
    for a in d.values():
        if a.get('npc'):npc[a['npc']]=a
npc.setdefault('reg',{'who':'老雷格','role':'佣兵队长'})
npc.setdefault('wend',{'who':'温德','role':'记录员'})
for n,k in x['faces'].items():npc.setdefault(k,{'who':n})
items='game/items/items.gd'
stat='game/core/stat_block.gd'
player='game/actors/player/player.gd'
quest='game/quests/quest_defs.gd'
region='game/world/region_defs.gd'
monster='game/actors/monsters/monster_defs.gd'
world='game/world/world.gd'
loot=t['loot']
def origin(k):
    out=[]
    for tab,rule in loot['tables'].items():
        for ty,cn in [('favored','偏好'),('exclusive','专属')]:
            if k in rule.get(ty,[]):out.append(tab+' '+cn+' '+pct(rule.get(ty+'_chance',loot['rules']['boss'][ty])))
        for ty in ['set_drops','mat_drops','tier_mats']:
            for key,ch in rule.get(ty,[]):
                if k==key:out.append(tab+' '+pct(ch))
    for q in x['quests'].values():
        if k==q.get('reward',{}).get('unique'):out.append('任务 '+q['title'])
    for c in x['chains'].values():
        if k==c.get('final'):out.append(c['title'])
    return join(out)
scripts={p.relative_to(root).as_posix():read(p) for folder in ['framework','game'] for p in sorted((root/folder).rglob('*.gd'))}
# Index explicit effect reads and registrations. Quest IDs and monster
# parameter names can collide with effect IDs such as late_bell.
effect_sites=defaultdict(list)
effect_lookup=re.compile(r'\b(?:has_effect|effect_level|_hero_has|stats\.has)\("(\w+)"')
effect_registration=re.compile(r'\brules\.register\((.*?),\s*"(\w+)"\s*,')
for path,body in scripts.items():
    if not path.startswith('game/') or path.startswith(('game/ui/','game/fx/')):
        continue
    for lineno,line in enumerate(body.splitlines(),1):
        if line.lstrip().startswith('#'):
            continue
        entry=effect_registration.search(line)
        if entry:
            event=entry[1].replace('&"','"').strip('"') if entry[1].startswith('&"') else entry[1]
            effect_sites[entry[2]].append((path,lineno,event))
        for k in set(effect_lookup.findall(line)):
            effect_sites[k].append((path,lineno,''))
def consumers(k):
    return list(dict.fromkeys(p for p,_,_ in effect_sites[k]))
configured={a['effect'] for obj in t['uniques']+t['runewords']+t['sets']
            for a in obj.get('bonuses',[obj]) if a.get('effect')}
for k in sorted(configured):
    assert k in x['effects'], 'Missing effect description: '+k
    assert consumers(k), 'Missing effect lookup or registration: '+k
def statrow(a):return ' · '.join(fact(label(k),v) for k,v in a)
def srcfile(c):return f'game/actors/player/skills/{c}_skills.gd'
for c,a in x['skills'].items():
    d=x['classes'][c]
    r=d['resource']
    add('职业',d['name'],c,d['tag'],[('定位',d['blurb']),('初始装备',join(map(named,d['starter'].values()))),('技能页',join(a['pages'])),('资源',r['name']+' '+num(r['base'])+'，每级 +'+num(r['per_level'])+'，每秒自然回复 '+pct(r['regen'])),('可用武器',join(d['weapons']))],['game/actors/player/class_defs.gd',srcfile(c)],d)
    for i,ids in enumerate(a['ids']):
        for k in ids:
            s=a['list'][k]
            role='基础' if s.get('basic') else '被动' if s.get('passive') else '主动'
            tag=d['name']+' / '+a['pages'][i]+' / '+role
            rows=[('说明',s.get('desc')),('消耗',s.get('cost')),('标签',join(s.get('tags',[])))]
            labels={z[1]:z[0] for z in s.get('grow',[])}
            if s.get('vals'):rows.append(('等级样本','Lv.1   /   Lv.10   /   Lv.20（原始参数）' if role!='基础' else '基础攻击固定 Lv.1'))
            for stat_id,v in x['skill_values'][k].items():
                rows.append((labels.get(stat_id,stat_id)+(' · '+stat_id if stat_id in labels else ''),'   /   '.join(num(z) for z in (v[:1] if role=='基础' else v))))
            add('技能',s['name'],k,tag,rows,[srcfile(c),a['scripts'].get(k,player)],s,'assets/icons/skills/'+k+'.png')
for st in t['sets']:
    rows=[]
    for p in st['pieces']:
        b=base[p['base']]
        rows.append((p['name'],x['slots'][b['slot']]+' · '+b['name']+' · 需求基准 '+str(p['req_level'])+' · '+p['id']+'\n'+mods(p['mods'])+('\n定向掉落 '+origin(p['id']) if origin(p['id']) else '')))
    impl=[]
    for a in st['bonuses']:
        fx=a.get('effect','')
        if fx:impl+=consumers(fx)
        rows.append((str(a['count'])+' 件',a.get('text','')+('\n'+fx+' · 效果等级 '+str(a.get('effect_level',2)) if fx else '')))
    for pid,slot,ms in x['samples'][st['id']]:
        rows.append((named(pid)+' · 70级',mods(ms)))
    for count,values in x['set_deltas'][st['id']].items():
        effects=[k+' Lv.'+num(v) for k,v in values['effects'].items()]
        attrs=[mod(dict(stat=k,value=v)) for k,v in values['attrs'].items()]
        rows.append((count+' 件累计 · 70级',' · '.join(attrs+effects)))
    add('套装',st['name'],st['id'],str(len(st['pieces']))+' 件 / '+('专属' if st.get('exclusive') else '常规池'),rows,[data('sets'),stat,items]+impl,st)
for a in t['uniques']:
    k=a['id'];fx=a.get('effect','')
    add('暗金',a['name'],k,x['slots'][base[a['base']]['slot']]+' / '+('专属' if a.get('exclusive') else '常规池'),[('底材',detail(a['base'])),('需求基准',a['req_level']),('原始区间',mods(a['mods'])),('特效',x['effects'].get(fx,fx)),('标注来源',a.get('source')),('定向来源',origin(k))],[data('uniques')]+(consumers(fx) if fx else []),a)
for b in t['bases']:
    k=b['id']
    rows=[('门槛','qlvl '+str(b['qlvl'])+' · 最大孔数 '+str(b.get('max_sockets',0))),('标签',join(b['tags'])),('基础攻速',b.get('atk_speed')),('基础暴击',pct(b['crit']) if 'crit' in b else ''),('基础格挡',pct(b['block']) if 'block' in b else ''),('关联特殊装备',join(p['name'] for p in pieces+t['uniques'] if p['base']==k))]
    for lv,ph,sp in x['weapon_examples'].get(k,[]):rows.append((f'物等 {lv}','物理 '+ph+' · 法术 '+sp+'（公式样例）'))
    add('底材',b['name'],k,x['slots'][b['slot']]+' / '+b['tier'],rows,[data('bases'),items],b)
for a in t['affixes']:
    add('词缀',a['name'],a['id'],('前缀' if a['kind']=='prefix' else '后缀')+' / T'+str(a['tier']),[('属性',mods(a['mods'])),('分组',a['group']),('入池','物等 ≥ '+str(a['alvl'])+' · 权重 '+str(a['weight'])+(' · 回响' if a['tier']>=5 else '')),('适用标签',join(a['tags_allow'])),('职业',join(map(named,a.get('classes',[]))) or '未指定 classes')],[data('affixes'),items],a)
for a in t['runewords']:
    add('符文之语',a['name'],a['id'],str(a['sockets'])+' 孔 / '+join(a['tags']),[('顺序',' → '.join(map(named,a['runes']))),('需求基准',a['req_level']),('额外属性',mods(a['mods'])),('效果',x['effects'].get(a.get('effect')))], [data('runewords'),items]+consumers(a.get('effect')),a)
for tb,tag in [('runes','符文'),('gems','宝石')]:
    for a in t[tb]:
        add('镶嵌材料',a['name'],a['id'],tag,[('掉落等级',a['drop_level']),('武器',mod(a['weapon'])),('防具',mod(a['armor'])),('副手',mod(a['shield']))],data(tb),a)
for a in x['recipes']:
    add('炼金',a['name'],a['id'],'初始开放' if a['id'] in ['rune','salvage'] else '完成 notes',[('做法',a['desc']),('基础价格单位',num(a['cost']))],['game/ui/screens/alchemy_screen.gd',items],a)
for k,v in x['stats'].items():
    add('属性字典',v[0],k,x['units'].get(k,'属性'),[('游戏格式',v[1]),('相关词缀',join(a['id'] for a in t['affixes'] if any(m['stat']==k for m in a['mods'])))],[items,stat])
for k,v in x['effects'].items():
    refs=[a['name'] for a in t['uniques']+t['runewords'] if a.get('effect')==k]+[s['name'] for s in t['sets'] if any(b.get('effect')==k for b in s['bonuses'])]
    sites=[(('事件 ' + event) if event else '条件或等级读取',f'{path} 第 {ln} 行') for path,ln,event in effect_sites[k]]
    add('装备特效',join(refs) or k,k,'效果标识' if refs else '当前装备表未使用',[('说明',v)]+sites,[items]+consumers(k))
for k,v in loot['tables'].items():
    boss=k.removeprefix('boss_').removeprefix('echo_')
    rows=[('抽取次数',v.get('picks')),('类别权重',join(fact(*a) for a in v['entries'])),('保证',v.get('guarantee')),('品质参数',join(fact(i,pct(j)) for i,j in loot['quality'].get(v.get('quality','monster'),{}).items()) if 'picks' in v else '')]
    for ty,cn in [('exclusive','专属'),('favored','偏好')]:
        if ty in v:rows.append((cn+'逐件 '+pct(v.get(ty+'_chance',loot['rules']['boss'][ty])),join(detail(i) for i in v[ty])))
    for ty,cn in [('tier_mats','难度材料'),('set_drops','套装追加'),('mat_drops','材料追加')]:
        if ty in v:rows.append((cn,join(fact(detail(i),pct(n)) for i,n in v[ty])))
    add('掉落表',named(boss) if boss in x['monsters'] else {'monster':'普通怪','champion':'冠军','elite':'精英','chest':'宝箱','pot':'罐子','relic':'遗物','mats':'材料'}.get(k,k),k,'回响' if k.startswith('echo') else '掉落',rows,[data('loot'),'game/items/loot.gd'],v)

rewards={'tusk':'300 金币、200 经验、至少魔法品质武器','gravedigger':'300 金币、200 经验、烬和霆','sigil':'永久全抗 +10','notes':'开放全部炼金配方与打孔引导','queen':'技能点 +1','relic':'见职业遗物链'}
chains=dict(x['chain_parts'],diary={'list':x['diary']},letters={'list':x['letters']})
def regions_of(k,a):
    if k in chains:return [p['region'] for p in chains[k]['list']]
    if k=='relic':return list(dict.fromkeys(p['region'] for c in x['chains'].values() for p in c['pieces']))
    r=a.get('region',[])
    return [r] if isinstance(r,str) else r
terms={'gold':'金币单位','exp':'经验单位','skill':'技能点','res':'永久全抗','life':'永久生命基值','unique':'暗金','weapon':'武器','discount':'折扣百分比','shop':'商人','item':'任务物'}
for line in ['main','side']:
    for ix,k in enumerate(x[line],1):
        a=x['quests'][k]
        r=regions_of(k,a)
        tag=('主线' if line=='main' else ('收集链' if a['kind']=='chain' else '支线'))+f' {ix:02}'
        need=join(('计数' if n[1] in counters else {'flag':'标记','item':'物品','boss':'击杀'}[n[0]])+' '+detail(n[1])+' ×'+str(n[2] if len(n)>2 else 1) for n in a['need'])
        reward=join([rewards[k]] if k in rewards else []) or join(fact(terms.get(i,i),named(j)) for i,j in a.get('reward',{}).items())
        rows=[('目标',a.get('goal') or '按职业替换，见职业遗物'),('地点',join(reg(z) for z in r)),('发布 → 交付',npc_name(a.get('giver'))+' → '+npc_name(a.get('turn_in'))),('条件',need),('奖励',reward or '无通用 reward，见事件脚本'),('主线阶段门槛',a.get('requires'))]
        if k in chains:
            default_to=chains[k].get('to',x['bellows_to']) if k in x['chain_parts'] else a.get('turn_in')
            rows[2]=('交付方式','逐封交给对应收信人' if k=='letters' else npc_name(default_to))
            for ix2,part in enumerate(chains[k]['list'],1):
                rows.append((part.get('name') or part.get('title') or '日记第 '+str(ix2)+' 页',part.get('where') or reg(part['region'])))
                if part.get('to'):rows[-1]=(rows[-1][0],rows[-1][1]+' → '+npc_name(part['to']))
        add('任务',a['title'],k,tag,rows,[quest,'game/quests/quests.gd','game/quests/quest_objects.gd','game/quests/quest_rewards.gd',world],{**a,**chains.get(k,{})})
for k,v in x['chains'].items():
    add('职业遗物',v['title'],k,named(k),[('目标',v['goal'])]+[(p['name'],reg(p['region'])+' · '+p['from']+' · '+statrow(p.get('mods',{}).items())) for p in v['pieces']]+[('最终奖励',detail(v['final']))],quest,v)
for k,v in x['quest_items'].items():
    add('任务物品',named(k),k,'进度计数（说明名）' if k in counters else '任务道具',[('提示',v.get('toast')),('关联',join(a['title'] for a in x['quests'].values() if any(n[0]=='item' and n[1]==k for n in a['need'])) or '特殊事件或收集')],quest,v)
for k,v in npc.items():
    add('角色与对话',v['who'],k,v.get('role','肖像'),[('发布',join(a['title'] for a in x['quests'].values() if a.get('giver')==k)),('交付',join(a['title'] for a in x['quests'].values() if a.get('turn_in')==k)),('出现条件',dump(v['show_if']) if 'show_if' in v else ''),('身份',v.get('role','查看对话肖像定义'))],[quest,world,'game/ui/screens/dialog_box.gd'],{**v,'stories':x['stories'].get(k,[])},'assets/placeholder/characters/portrait_'+k+'.png')
for i,a in enumerate(x['acts'],1):
    add('幕与路线',a['name'],a['town'],reg(a['town']),[('路线',' → '.join(map(reg,a['order']))),('前置任务',name(a.get('unlock_quest',''),x['quests'],'title')),('类型','外传，另需等级或难度条件' if a.get('anthology') else '剧情')],[region,'game/quests/campaign_ending.gd'],a)
for k in x['order']+x['sides']+[k for k in x['regions'] if k.startswith('echo_')]:
    a=x['regions'][k]
    tag=next((d['name'] for d in x['acts'] if k in d['order']),'支线' if k in x['sides'] else '回响')
    tag+=' / '+{'town':'城镇','outdoor':'野外','fixed':'固定','dungeon':'地牢','stage':'首领战'}[a['kind']]
    boss=a.get('boss',a.get('stage_boss',''))
    q=join(d['title'] for z,d in x['quests'].items() if k in regions_of(z,d))
    rows=[('定义等级','～'.join(map(str,a.get('level',[])))),('下一站',reg(a.get('next',''))),('支路',reg(a.get('side',''))),('首领',detail(boss)),('相关任务',q),('具名敌人',a.get('unique',{}).get('name') if isinstance(a.get('unique'),dict) else ''),('地图资源',a.get('template',a.get('stage',a.get('tiles'))))]
    add('区域',a['title'],k,tag,rows,[region,'game/world/map_generator.gd','game/world/region_builder.gd'],a)
for k,a in x['monsters'].items():
    ai=a['ai']
    tag='第七幕' if '/act7/' in ai else '首领' if '/bosses/' in ai else '精英' if a.get('elite') else '常规与变体'
    zones=join(z['title'] for z in x['regions'].values() if '"'+k+'"' in dump(z))
    rows=[('提示',a.get('hint')),('数值',join(fact(b,a[u]) for u,b in [('life','生命系数'),('speed','速度'),('aggro','警戒'),('damage','攻击比例'),('cooldown','间隔')] if u in a)),('元素倍率',dump(a['elem_mult']) if 'elem_mult' in a else ''),('区域表引用',zones),('行为脚本',ai.split('/')[-1])]
    add('怪物与首领',a['name'],k,tag,rows,[ai,monster],a)
for k,a in x['merc'].items():
    add('佣兵',a['name'],k,a['tag'],[('职责',a['role']),('武器',join(a['weapons'])),('属性',statrow([(i,a[i]) for i in ['life','dmg','armor','block']]))]+a['skills'],'game/actors/allies/merc_defs.gd',a)
for k,a in x['powers'].items():
    add('深渊之力',a['name'],k,named(k),[('每点',statrow(a['stats'])),('100 点',statrow([(i,v*100) for i,v in a['stats']]))],['data/abyss.txt','game/core/abyss_config.gd','game/core/endgame_rewards.gd'],a)
for a in x['doors']:
    add('回响之门',a['name'],a['id'],named(a['boss']),[('入口',reg(a['first'])),('合成',named(a['frag'])+' ×3 + 传奇精华 ×1' if a['frag'] else '四种回响之心各一枚'),('钥匙',named(a['key'])),('心',named(a['heart']))],'game/world/echo_gate.gd',a)
for k,settings in x['settings'].items():
    for a in settings:
        if a[0]:
            default=a[4][a[3]] if a[2]=='seg' else str(a[3])+'%' if a[2]=='slider' else ''
            add('系统设置',a[1],a[0],k,[('默认',default),('范围或选项',join(a[4]) if isinstance(a[4],list) else a[4] or '按钮')],'game/ui/screens/settings_screen.gd',a)
for k,v in x['shrine'].items():add('神龛',v['name'],k,'120 秒',[('效果',v['desc'])],'game/world/shrine.gd',v)
for k,n in x['elite'].items():
    add('怪物词缀',n,k,'精英与冠军',[('标识',k),('处理','抽取与静态加成见 MonsterAffixes，战斗中触发见 Monster。')],['game/actors/monsters/monster_affixes.gd','game/actors/monsters/monster.gd'])
for a in x['weapons']:
    add('武器动作',a['name'],a['id'],'武器原型',[('基础间隔',num(a['interval'])+' 秒'),('距离',num(a['reach'])+' px'),('说明','物品生效后由 Player.apply_stats 覆盖伤害与暴击，间隔另受攻速影响。')],['game/items/weapon_defs.gd',player],a)
for part,n,u in x['gamble']:add('赌博',n,part,'部位价格',[('价格单位',num(u)),('抽取','gamble 品质表，最低魔法，MF 为 0')],'game/ui/screens/gamble_screen.gd')
for label1,rows,headers,src in [
('等级成长',x['levels'],'等级 基础生命 参考一击 怪物基准生命 白武均伤 参考法伤 同级普怪经验 升级经验 金币单位 雇佣费 复活费','game/core/progression.gd'),
('深渊曲线',x['abyss'],'层数 怪物等级 生命倍率 伤害倍率 掉落步数 精英词缀 冠军词缀','game/core/abyss_config.gd')]:
    for row in rows:
        add(label1,('角色 '+str(row[0])+'级' if label1=='等级成长' else '深渊第 '+str(row[0])+'层'),str(row[0]),'引擎采样',list(zip(headers.split()[1:],map(num,row[1:]))),src)
code=['# 脚本和场景索引','','[阅读系统说明](SYSTEMS.md) · [查询图鉴](index.html)','','按文件夹排序。数字是声明所在行，包含内部类方法。符号引用为静态文本检索，动态加载与信号调用需结合正文。']
cls={}
for path,s in scripts.items():
    m=re.search(r'^class_name (\w+)',s,re.M)
    if m:cls[m[1]]=path
last=''
for p,s in scripts.items():
    folder=Path(p).parent.as_posix()
    if folder!=last:code+=['','## '+folder,''];last=folder
    decl=defaultdict(list)
    for ln,line in enumerate(s.splitlines(),1):
        m=re.match(r'^\s*(?:static )?(func|class_name|signal|const|extends|class|enum)\s+(\w+)',line)
        if m:decl[m[1]].append((m[2],ln))
    title=decl['class_name'][0][0] if decl['class_name'] else Path(p).stem
    deps=[c for c in sorted(set(re.findall(r'\b[A-Z]\w*',s))) if c in cls and cls[c]!=p]
    base=re.search(r'^extends "res://([^"]+)"',s,re.M)
    parent=base[1] if base else (decl['extends'][0][0] if decl['extends'] else 'RefCounted（默认）')
    imports=sorted(set(re.findall(r'"res://(framework/[^"]+\.gd)"',s)))
    rows=[('路径',p),('基类',parent),('类名引用',join(deps))]
    if imports:rows.append(('框架依赖',join(imports)))
    for ty,cn in [('signal','信号'),('class','内部类'),('enum','枚举'),('const','常量'),('func','方法')]:
        if decl[ty]:rows.append((cn,' · '.join(f'{v} L{i}' for v,i in decl[ty])))
    add('脚本',title,Path(p).name,folder,rows,p)
    code+=['','### ['+title+'](../'+p+')','']+[k+'　'+v+'\n' for k,v in rows if v]
for p in sorted((root/'game').rglob('*.tscn')):
    rel=p.relative_to(root).as_posix()
    scene=read(p)
    refs=re.findall(r'^\[ext_resource type="Script".*?path="res://([^"]+)"',scene,re.M)
    nodes=re.findall(r'^\[node name="([^"]+)"',scene,re.M)
    add('场景',p.stem,p.name,p.parent.name,[('路径',rel),('根节点',nodes[0]),('节点数',len(nodes)),('脚本',join(refs))],[rel]+refs)
for p in sorted((root/'game').rglob('*.gdshader')):
    rel=p.relative_to(root).as_posix()
    uniforms=re.findall(r'^\s*uniform\s+\w+\s+(\w+)',read(p),re.M)
    add('着色器',p.stem,p.name,p.parent.name,[('路径',rel),('参数',join(uniforms))],rel)
for g in ['场景','着色器']:
    code+=['','## '+g,'']+['- ['+a['src'][0]+'](../'+a['src'][0]+')　'+' · '.join(k+' '+v for k,v in a['rows'][1:]) for a in groups[g]]
(docs/'CODE.md').write_text('\n'.join(code),'utf8')
guide=read(docs/'SYSTEMS.md')
chapters=[]
for part in re.split(r'^## ',guide,flags=re.M)[1:]:
    title,body=part.strip().split('\n',1)
    chapters.append([title,body.strip()])
def clean(v):return str(v).replace('|','\\|').replace('\n','<br>')
md=['# 游戏规则与数据清单','','[系统手册](SYSTEMS.md) · [脚本索引](CODE.md) · [离线搜索](index.html)','','技能数值为参数原值。hit、life、armor 需要换算。装备按配置区间列出，70 级单件属性取自固定种子的物等样例。件数累计行只列套装额外加成，角色和物等均为 70，各档不能相加。默认查看顺序区域的配置等级，实际等级另受难度影响。','']
md+=[' · '.join(f'[{g}](#{g})' for g in groups if g not in ['脚本','场景','着色器'])]
for g,recs in groups.items():
    if g in ['脚本','场景','着色器']:continue
    md+=['','## '+g,'']
    if g in ['等级成长','深渊曲线']:
        md+=['|'+('等级' if g=='等级成长' else '层数')+'|'+'|'.join(k for k,_ in recs[0]['rows'])+'|','|'+ '---|'*(1+len(recs[0]['rows']))]+['|'+a['key']+'|'+'|'.join(v for _,v in a['rows'])+'|' for a in recs]
    else:
        md+=['|名称 / ID|分类|规则与参数|','|---|---|---|']
        for a in recs:
            md+=['|['+clean(a['name'])+'](../'+a['src'][0]+')<br>'+a['key']+'|'+clean(a['tag'])+'|'+'<br>'.join(clean(k)+'　'+clean(v) for k,v in a['rows'])+'|']
(docs/'CATALOG.md').write_text('\n'.join(md)+'\n','utf8')
payload={'groups':groups,'chapters':chapters}
if (here/'reader.html').exists():
    page=read(here/'reader.html').replace('__PAYLOAD__',dump(payload).replace('<','\\u003c'))
    (docs/'index.html').write_text(page,'utf8')
print({k:len(v) for k,v in groups.items()})

