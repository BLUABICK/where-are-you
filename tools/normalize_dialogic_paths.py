"""Remove machine-specific imported image UIDs; keep explicit existing resource paths."""
import re
from audit_branch_design import ROOT
changed=0
for path in (ROOT/'godot/addons/dialogic').rglob('*.tscn'):
    text=path.read_text(encoding='utf-8')
    result=re.sub(r'(\[ext_resource type="(?:Texture2D|AudioStream|AudioStreamWAV)") uid="uid://[^"]+"( path="[^"]+"[^\n]*\])',r'\1\2',text)
    if result!=text:
        path.write_text(result,encoding='utf-8');changed+=1
print(f'DIALOGIC_IMAGE_PATHS: {changed} scenes normalized')
