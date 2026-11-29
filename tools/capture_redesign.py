from verify_game import ENGINE,ROOT,TEMP,runtime_env
import subprocess,time
TEMP.mkdir(parents=True,exist_ok=True)
cmd=[str(ENGINE),'--path',str(ROOT/'godot'),'--rendering-method','gl_compatibility','--rendering-driver','opengl3','--log-file',str(TEMP/'redesign_capture.log'),'--quit-after','1200','--max-fps','120','--script','res://tests/redesign_capture.gd','--',f'--data-dir={TEMP/("redesign_capture_"+str(time.time_ns()))}']
r=subprocess.run(cmd,capture_output=True,text=True,encoding='utf-8',errors='replace',timeout=60,env=runtime_env())
output=r.stdout+r.stderr
(TEMP/'redesign_capture.stdout.txt').write_text(output,encoding='utf-8')
if r.returncode or 'REDESIGN_CAPTURE_PASS' not in output or 'SCRIPT ERROR' in output or '\nERROR:' in output:
 print(output[-10000:]);raise SystemExit(1)
print('REDESIGN_CAPTURE_PASS')
