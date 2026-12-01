"""Use Godot's conventional tabs consistently instead of mixing one-space levels and tabs."""
from pathlib import Path
path=Path(__file__).resolve().parents[1]/'godot/scripts/ui/app.gd'
source=path.read_text(encoding='utf-8').splitlines(keepends=True)
if not any(line.startswith(' ') for line in source):
    print('APP_INDENT_OK: already uses tabs')
    raise SystemExit(0)
lines=[]
for line in source:
    prefix=line[:len(line)-len(line.lstrip(' \t'))]
    # Legacy source used one space per level; its tabbed fourth levels were four spaces.
    level=len(prefix.expandtabs(4)) if ' ' in prefix or not prefix else len(prefix)*4
    lines.append('\t'*level+line[len(prefix):])
path.write_text(''.join(lines),encoding='utf-8')
print('APP_INDENT_NORMALIZED: tabs throughout')
