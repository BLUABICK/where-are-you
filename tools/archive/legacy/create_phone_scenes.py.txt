from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]/'godot'
for name,script in [('home','ui/home'),('messenger','ui/messenger'),('chat','ui/chat'),('news','ui/news'),('calls','ui/calls'),('call','ui/call'),('utilities','ui/utilities'),('phone','phone_view')]:
    path=ROOT/f'scenes/phone/{name}.tscn'
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(f'''[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/phone/{script}.gd" id="1"]

[node name="{name.title()}" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")
''',encoding='utf-8')
print('PHONE_SCENES_CREATED: 8 reusable scenes')
