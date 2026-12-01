"""Repeat the complete source regression after integration."""
import subprocess,sys,json,datetime,time
from verify_game import ROOT,TEMP,fixtures,run

def main():
    for script in ['audit_branch_design.py','build_story_catalog.py','lint_phone_content.py']:
        args=[sys.executable,str(ROOT/'tools'/script)]
        if script=='build_story_catalog.py':args.append('--check')
        subprocess.run(args,check=True)
    fixtures()
    run('import',['--editor','--import','--quit'],'Godot Engine')
    modes=['architecture','systems','heroes','saves','menu','presentation','walk','morning','consistency','minigames','journal','phone','phone_model','phone_ui','phone_dialogic','outcomes','corruption','flow','navigation','audio','graphics']
    run_id=str(time.time_ns())
    for mode in modes:
        run(mode,(['--quit-after','1200'] if mode=='audio' else [])+['--script',f'res://tests/{mode}_test.gd','--',f'--data-dir={TEMP/(mode+"_data_"+run_id)}'],f'{mode.upper()}_PASS')
    run('lab',['res://tests/sprite_lab.tscn','--quit-after','360','--','--lab-verify'],'SPRITE_LAB_PASS')
    run('dialogic',['res://tests/dialogic_smoke.tscn','--quit-after','360'],'DIALOGIC_SMOKE_PASS')
    summary=dict(result='PASS',utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),engine='Godot 4.7.2.stable.steam.ed1daf0bf',checks=['design audit','catalog sync','phone content','import',*modes,'lab','dialogic'])
    (TEMP/'regression_summary.json').write_text(json.dumps(summary,indent=2),encoding='utf-8')
    print(f'FULL_REGRESSION_PASS: {len(summary["checks"])} source checks')

if __name__=='__main__':main()
