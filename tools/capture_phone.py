import subprocess,sys
from verify_game import ROOT,TEMP,ENGINE,runtime_env
cmd=[str(ENGINE),'--path',str(ROOT/'godot'),'--rendering-method','gl_compatibility','--rendering-driver','opengl3','--log-file',str(TEMP/'phone_capture.log'),'--quit-after','900','--script','res://tests/phone_capture.gd','--','--data-dir='+str(TEMP/'phone_capture_data')]
r=subprocess.run(cmd,capture_output=True,text=True,encoding='utf-8',errors='replace',timeout=90,env=runtime_env())
output=r.stdout+r.stderr
(TEMP/'phone_capture.stdout.txt').write_text(output,encoding='utf-8')
if r.returncode or 'PHONE_CAPTURE_PASS' not in output or 'SCRIPT ERROR' in output or '\nERROR:' in output:
 print(output[-10000:]);sys.exit(1)
print('PHONE_CAPTURE_PASS: real phone UI and all nine generated cases')
