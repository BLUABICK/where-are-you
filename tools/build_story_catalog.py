"""Compile identifiers, options and effects; keep full author prose outside the game."""
import json,re,sys
from pathlib import Path
from audit_branch_design import ROOT,WRITER,HEROES,PLAYABLE

OUTPUT=ROOT/'godot/resources/story/branch_catalog.json'
def build():
    text=(WRITER/'14_key_choices.md').read_text(encoding='utf-8')
    endings_text=(WRITER/'15_ending_catalog.md').read_text(encoding='utf-8')
    names=['Артём','Алёна','Вадим','Ваня старший','Алиса','Глеб','Даша','Матвей','Ваня маленький','Яна','Ира','Варя']
    chars=[dict(id=id,name=name,playable=id in PLAYABLE,prefix=p) for (p,id),name in zip(HEROES.items(),names)]
    nodes=[]
    common_effects={
      1:[{'proposal.participation':'ask'},{'proposal.participation':'assume'},{'proposal.participation':'open'}],
      2:[{'disclosure_requested':True},{'public_accusation':True},{'checking_deferred':True}],
      3:[{'activity':'group'},{'activity':'personal'},{'activity':'own'}],
      4:[{'publication':'agreed'},{'publication':'private'},{'publication':'unagreed'}],
      5:[{'location_plan':'coast'},{'location_plan':'city'}],
      6:[{'date_explained':True,'responsibility':True},{'date_explained':True,'checking_done':True},{'date_explained':True,'blame_shift':True}],
      7:[{'time_fact_requested':True},{'private_chat_demanded':True},{'time_fact_declined':True}],
      8:[{'listening':'private'},{'listening':'joint'},{'blame_assumed':True}],
      9:[{'evidence_review':'independent'},{'evidence_review':'copies'},{'evidence_review':'declined'}],
      10:[{'correction':'public'},{'correction':'private'},{'accusation_continues':True}],
      11:[{'help':'agreed'},{'help':'unsolicited'},{'help':'declined'}],
      12:[{'time_choice':'close'},{'time_choice':'own'},{'time_choice':'research'}],
      13:[{'meeting':'agreed'},{'meeting':'mandatory'},{'meeting':'small_groups'}],
      14:[{'archive':'originals'},{'archive':'compilation'},{'archive':'delegated'}],
      15:[{'repair_requested':True},{'apology_only':True},{'responsibility_refused':True}],
      16:[{'safety_plan':'safe'},{'safety_plan':'absent'},{'safety_plan':'risk'}],
      17:[{'repeat_position':'stop'},{'repeat_position':'continue'},{'coercion_active':True}],
      18:[{'future_project':'common'},{'future_project':'friends_without_album'},{'future_project':'separate'}]}
    for line in text.splitlines():
        if re.match(r'^\| G-\d{2} \|',line):
            cells=[c.strip() for c in line.strip('|').split('|')]
            id,phase,alternatives=cells[:3];n=int(id[2:])
            act=int(re.search(r'A(\d)-',phase)[1])
            labels=[v.strip() for v in alternatives.split(';')]
            effects=common_effects[n]
            assert len(labels)==len(effects),(id,labels,effects)
            nodes.append(dict(id=id,act=1 if n==6 else act,latest_act=act,actors=['gleb'] if n==6 else list(HEROES.values()),mode='choice',options=[dict(id=f'{id}.{i+1}',label=label,effects=[dict(op='actor_flag',key=k,value=v) for k,v in effect.items()]) for i,(label,effect) in enumerate(zip(labels,effects))]))
    for p,id in HEROES.items():
        for n in range(1,4):
            node=f'{p}-{n:02}'
            if n<3:
                options=[dict(id=f'{node}.1',label='Первое направление линии',effects=[dict(op='personal',axis=n-1,value=True)]),dict(id=f'{node}.2',label='Другое направление линии',effects=[dict(op='personal',axis=n-1,value=False)])]
            else:
                options=[dict(id=f'{node}.1',label='Подтвердить прожитое',effects=[]),dict(id=f'{node}.2',label='Попытаться изменить первый аспект действием',effects=[dict(op='repair_request',axis=0)]),dict(id=f'{node}.3',label='Попытаться изменить второй аспект действием',effects=[dict(op='repair_request',axis=1)])]
            if p=='DS' and n==1:
                options=[dict(id=f'{node}.{i+1}',label=label,effects=[dict(op='actor_flag',key='previous_relationship_ended',value=True)]) for i,label in enumerate(['Самостоятельный разговор','Принять предложенную поддержку'])]
            if p=='GL' and n==1:
                for option in options: option['effects'].append(dict(op='actor_flag',key='date_explained',value=True))
            nodes.append(dict(id=node,act={1:1 if p not in ['AS','VR'] else 2,2:3,3:4}[n],latest_act=5 if n==3 else (3 if p=='VR' and n==1 else 2 if n==1 else 4),actors=[id],mode='choice' if id in PLAYABLE else 'autonomous',options=options))
    participants={'RA':['artem','alyona'],'RV':['vanya_senior','alisa'],'RD':['dasha','gleb']}
    pair_ids={'RA':'AA','RV':'VA','RD':'DG'}
    for p,actors in participants.items():
        for n in range(1,4):
            node=f'{p}-{n:02}';pair=pair_ids[p]
            if n==3:
                values=['first_step','friend','later','distance'] if p=='RD' else ['continue','pause','end']
                options=[dict(id=f'{node}.{i+1}',label=v,effects=[dict(op='relationship_wish',pair=pair,value=v)]) for i,v in enumerate(values)]
            else:
                line=next(line for line in text.splitlines() if line.startswith(f'| {node} |'))
                labels=[label.strip() for label in line.strip('|').split('|')[3].split(';')]
                agreement={'RA':{1:[True,False,True],2:[True,True,False]},'RV':{1:[True,False,True],2:[True,True,False]},'RD':{1:[True,True,False],2:[True,True,True]}}[p][n]
                assert len(labels)==3
                options=[dict(id=f'{node}.{i+1}',label=label,effects=[dict(op='actor_flag',key=f'{pair}.agreed_{n}',value=agreement[i])]) for i,label in enumerate(labels)]
            nodes.append(dict(id=node,act={1:1,2:3,3:5}[n],latest_act={1:2,2:4,3:5}[n],actors=actors,mode='choice',options=options))
    endings={}
    for line in endings_text.splitlines():
        m=re.match(r'^\| ((?:E\d{2})|(?:(?:AA|VA|DG)-\d{2})) \| (.*?) \|',line)
        if m:
            id,title=m.groups();endings[id]=dict(id=id,title=title,layer='primary' if id.startswith('E') else 'pair')
        for id,title in re.findall(r'\b((?:P-[A-Z]{2}|F-[A-Z]{2})-[1-4]) ([^|\n]+)',line):
            if id not in endings: endings[id]=dict(id=id,title=title.split(':')[0].strip(),layer='personal' if id.startswith('P') else 'friendship')
    evidence={
      'original_photo':dict(owner='alyona',group='photo',kind='original',shareable=True),
      'work_time':dict(owner='vanya_senior',group='external_time',kind='time',shareable=True),
      'dasha_notes':dict(owner='dasha',group='dasha',kind='ending',shareable=True),
      'matvey_account':dict(owner='matvey',group='matvey',kind='ending',shareable=True),
      'matvey_message':dict(owner='matvey',group='matvey',kind='ending',shareable=True),
      'yana_report':dict(owner='yana',group='matvey',kind='ending',shareable=True),
      'vadim_account':dict(owner='vadim',group='vadim',kind='ending',shareable=True),
      'private_work_chat':dict(owner='vanya_senior',group='external_time',kind='private',shareable=False),
      'demo_note':dict(owner='',group='demo',kind='demo',shareable=True)}
    result=dict(schema_version=1,characters=chars,nodes=nodes,endings=endings,evidence=evidence,pairs={'AA':['artem','alyona'],'VA':['vanya_senior','alisa'],'DG':['dasha','gleb']},friendships={'VM':['vadim','matvey'],'AI':['alyona','ira'],'AY':['alyona','yana'],'AV':['artem','vanya_junior'],'AG':['alyona','gleb']},base_endings={'E11':'E02','E12':'E01','E13':'E08','E14':'E10'},authoring_level='high_level_only')
    assert len(nodes)==63 and len(endings)==90,(len(nodes),len(endings))
    return json.dumps(result,ensure_ascii=False,indent=2)+'\n'

if __name__=='__main__':
    payload=build()
    if '--check' in sys.argv:
        assert OUTPUT.read_text(encoding='utf-8')==payload,'Catalog is stale: run tools/build_story_catalog.py'
        print('CATALOG_SYNC_PASS')
    else:
        OUTPUT.parent.mkdir(parents=True,exist_ok=True);OUTPUT.write_text(payload,encoding='utf-8')
        print('CATALOG_BUILT: 63 decision nodes / 90 outcome components / 9 playable / 3 autonomous')
