import subprocess
from verify_game import ENGINE,ROOT,TEMP,runtime_env
TEMP.mkdir(parents=True,exist_ok=True)
cmd=[str(ENGINE),'--path',str(ROOT/'godot'),'--rendering-method','gl_compatibility','--rendering-driver','opengl3','--log-file',str(TEMP/'capture.log'),'--script','res://tests/capture_test.gd','--quit-after','600','--',f'--data-dir={TEMP / "capture_data"}']
r=subprocess.run(cmd,capture_output=True,text=True,encoding='utf-8',errors='replace',timeout=60,env=runtime_env())
output=r.stdout+r.stderr
(TEMP/'capture.stdout.txt').write_text(output,encoding='utf-8')
if r.returncode or 'CAPTURE_PASS' not in output or 'SCRIPT ERROR' in output:
 print(output[-10000:]);raise SystemExit(1)
print('CAPTURE_PASS: nine OpenGL application screenshots and eight pose sheets')
