"""Run real Godot checks; exit codes alone are not a success signal."""
import itertools,json,subprocess,sys,time,re,os
from pathlib import Path
from audit_branch_design import ROOT,primary,pair
ENGINE=ROOT/'godot/temp/tools/godot/Godot.exe'
if not ENGINE.exists():
    ENGINE=Path('C:/Program Files (x86)/Steam/steamapps/common/Godot Engine/godot.windows.opt.tools.64.exe')
TEMP=ROOT/'godot/temp/verification'

def runtime_env(root=None):
    root=Path(root) if root else TEMP/'engine_data'
    root.mkdir(parents=True,exist_ok=True)
    env=os.environ.copy()
    env['APPDATA']=str(root)
    env['LOCALAPPDATA']=str(root)
    return env

def fixtures():
    cases=[]
    keys=['serious_incident','coercion_active','repeat','evidence_sufficient','contact','project_continues','question_open','source_preserved']
    for values in itertools.product([False,True],[False,True],['none','all','split'],[False,True],['common','circles','lost'],[False,True],[False,True],[False,True]):
        s=dict(zip(keys,values));cases.append(dict(facts=s,expected=primary(s)))
    pairs=[]
    for p in ['AA','VA','DG']:
        wishes=['first_step','friend','later','distance','undecided'] if p=='DG' else ['continue','pause','end','undecided']
        for a,b,pressure,independent,ready in itertools.product(wishes,wishes,[False,True],[False,True],[False,True]):
            pairs.append(dict(prefix=p,a=a,b=b,pressure=pressure,independent=independent,ready=ready,expected=pair(p,a,b,pressure,independent,ready)))
    path=ROOT/'godot/tests/branch_fixtures.json'
    path.write_text(json.dumps(dict(primary=cases,pairs=pairs)),encoding='utf-8')

def run(name,args,marker,timeout=120):
    TEMP.mkdir(parents=True,exist_ok=True)
    cmd=[str(ENGINE),'--headless','--path',str(ROOT/'godot'),'--log-file',str(TEMP/f'{name}.log'),'--quit-after','300','--max-fps','120',*args]
    try:
        result=subprocess.run(cmd,capture_output=True,text=True,encoding='utf-8',errors='replace',timeout=60 if name in ['walk','flow'] else 30 if name not in ['import','lab','dialogic'] else timeout,env=runtime_env())
    except subprocess.TimeoutExpired:
        print((TEMP/f'{name}.log').read_text(encoding='utf-8')[-10000:]);raise SystemExit(f'{name}: TIMEOUT')
    output=re.sub(r'\x1b\[[0-9;]*m','',result.stdout+result.stderr)
    (TEMP/f'{name}.stdout.txt').write_text(output,encoding='utf-8')
    errors=[line for line in output.splitlines() if 'SCRIPT ERROR' in line or 'Parse Error' in line]
    errors += [line for line in output.splitlines() if line.startswith('ERROR:')]
    if result.returncode or marker not in output or errors:
        print(output[-12000:]);raise SystemExit(f'{name}: FAILED ({result.returncode}, marker={marker in output})')
    print(f'{name}: PASS')

if __name__=='__main__':
    fixtures()
    mode=sys.argv[1] if len(sys.argv)>1 else 'systems'
    if mode=='import':run('import',['--editor','--import','--quit'],'Godot Engine')
    elif mode=='lab':run('lab',['res://tests/sprite_lab.tscn','--quit-after','360','--','--lab-verify'],'SPRITE_LAB_PASS')
    elif mode=='dialogic':run('dialogic',['res://tests/dialogic_smoke.tscn','--quit-after','360'],'DIALOGIC_SMOKE_PASS')
    else:run(mode,(['--quit-after','1200'] if mode=='audio' else [])+['--script',f'res://tests/{mode}_test.gd','--',f'--data-dir={TEMP / (mode+"_data_"+str(time.time_ns()))}'],f'{mode.upper()}_PASS')
