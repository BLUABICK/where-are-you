"""Export with installed matching Godot templates and verify the actual executable."""
import subprocess,json,hashlib,shutil,sys
import re
from pathlib import Path
from verify_game import ROOT,ENGINE,TEMP,runtime_env
BUILD=ROOT/'godot/builds/windows'
def command(name,args,marker,timeout=120,cwd=None,engine_data=None):
    result=subprocess.run(args,cwd=cwd,capture_output=True,text=True,encoding='utf-8',errors='replace',timeout=timeout,env=runtime_env(engine_data))
    text=re.sub(r'\x1b\[[0-9;]*m','',result.stdout+result.stderr)
    (TEMP/f'{name}.stdout.txt').write_text(text,encoding='utf-8')
    errors=[line for line in text.splitlines() if line.startswith('ERROR:')]
    if result.returncode or marker not in text or 'SCRIPT ERROR' in text or errors:
        print(text[-12000:]);raise SystemExit(f'{name}: FAILED')
    print(f'{name}: PASS')

def export():
    BUILD.mkdir(parents=True,exist_ok=True)
    command('windows_export',[str(ENGINE),'--headless','--path',str(ROOT/'godot'),'--log-file',str(TEMP/'windows_export.log'),'--export-release','Windows Portable',str(BUILD/'WhereAreYou.exe')],'[ DONE ] savepack',180)
    license_root=Path('C:/Program Files (x86)/Steam/steamapps/common/Godot Engine')
    for source,name in [(license_root/'LICENSE.txt','GODOT_LICENSE.txt'),(license_root/'COPYRIGHT.txt','GODOT_THIRD_PARTY.txt'),(ROOT/'godot/dialogic-2.0-alpha-20/LICENSE','DIALOGIC_LICENSE.txt'),(ROOT/'godot/addons/dialogic/Example Assets/Fonts/LICENSE.txt','ROBOTO_LICENSE.txt'),(ROOT/'godot/assets/ui/fonts/OFL.txt','TINY5_LICENSE.txt'),(ROOT/'godot/assets/ui/fonts/PIXELIFY_OFL.txt','PIXELIFY_LICENSE.txt'),(ROOT/'godot/addons/dialogic/Example Assets/sound-effects/LICENSE.txt','DIALOGIC_SOUND_LICENSE.txt')]:
        shutil.copy2(source,BUILD/name)
    shutil.copy2(ROOT/'godot/resources/audio/CREDITS.txt',BUILD/'MUSIC_CREDITS.txt')
    (BUILD/'StartGame.cmd').write_bytes(b'@echo off\r\nsetlocal\r\npushd "%~dp0"\r\nif not exist "user_data" mkdir "user_data"\r\nset "APPDATA=%~dp0user_data\\engine"\r\nset "LOCALAPPDATA=%APPDATA%"\r\nif not exist "%APPDATA%" mkdir "%APPDATA%"\r\n"%~dp0WhereAreYou.exe" --log-file "%~dp0user_data/game.log" %*\r\npopd\r\nendlocal\r\n')
    (BUILD/'README.txt').write_text('''Вы где? — тестовая версия, Windows x64

Запуск: StartGame.cmd. Переносить всю папку вместе с WhereAreYou.pck.
Сохранения и настройки — user_data рядом с игрой. В архиве сохранений нет.

Меню: Играть / Коллекция / Настройки / Выйти.
Играть → одна из четырёх ячеек → персонаж → Начать.
Ячейка с прогрессом продолжает прохождение. Удаление требует подтверждения.
У героев без спрайтов начало временно отключено.
Сейчас доступны Артём и Алёна: тестовый разговор с тремя ветками и двумя завершениями; полные акты ещё в работе.
Телефон появляется после первого выбора, записи — позднее.
Коллекция хранит увиденные ветки и заработанные концовки отдельно от слотов.
Пересмотр сцен будет добавлен позднее. В телефонах Артёма и Алёны → Игры работают миниигры.
Настройки: звук печати можно выключить, «Уменьшить анимацию» убирает дыхание спрайтов.

Esc — назад / пауза. Пробел — раскрыть текст. Стрелки / колесо — карусель.
В настройках: звук, текст, окно/полный экран, VSync, сила CRT и зерна.
Музыка: Kevin MacLeod, CC BY 4.0; природа: RandomMind и pauliuw, CC0. Источники — MUSIC_CREDITS.txt и «Музыка и авторы» в настройках.
Стенды разработчика открываются через F6 в редакторе: tests/phone_lab.tscn и tests/sprite_lab.tscn.
Сюжетные заметки и исходники изображений в сборку не включены.
''',encoding='utf-8-sig')
    (BUILD/'ASSET_NOTICES.txt').write_text('Godot Engine: MIT, see GODOT_LICENSE.txt and GODOT_THIRD_PARTY.txt.\nPixelify Sans UI font: SIL OFL 1.1, see PIXELIFY_LICENSE.txt; official google/fonts/ofl/pixelifysans. Tiny5 archived font: SIL OFL 1.1, see TINY5_LICENSE.txt; official google/fonts/ofl/tiny5. Generated title art: built-in imagegen, source_assets/art/menu/title_v2_generation.json.\nDialogic 2.0 Alpha 20: MIT, see DIALOGIC_LICENSE.txt.\nRoboto bundled with Dialogic: Apache License 2.0, see ROBOTO_LICENSE.txt.\nDialogic typing effects: Copyright (c) 2020 Tim Krief; CC BY-SA 4.0 International. Unmodified copies bundled with Dialogic. See DIALOGIC_SOUND_LICENSE.txt and https://creativecommons.org/licenses/by-sa/4.0/ .\nBackground score: 12 tracks by Kevin MacLeod (incompetech.com), CC BY 4.0. Nature recordings: RandomMind and pauliuw, CC0 1.0. See MUSIC_CREDITS.txt for individual titles, source links, licenses and playback modifications. Old synthetic background loops are excluded. UI tap is original procedural synthesis.\nPhone ring/notice audio: original procedural synthesis, tools/assets/make_phone_audio.py, 28 November 2026.\nNine phone case sprites: built-in imagegen, 28 November 2026; exact prompts and sources retained in source_assets/art/phone/generation_manifest.json of the editable project. Phone wallpapers reuse project backgrounds.\nProject artwork: existing author-provided and AI-generated assets; source/provenance retained in the editable project. No blanket stock license asserted.\nUlan Ude meme: supplied by project author, reproduced unchanged as requested. No third-party ownership claim made.\n',encoding='utf-8')
    (BUILD/'FEEDBACK_CREDITS.txt').write_text('Typing, hover and success WAVs: original procedural synthesis, tools/assets/make_feedback_audio.py, 29 November 2026. No external samples. Minigame art: native Godot drawing and existing project sea_evening background. No third-party stock pack used.\n',encoding='utf-8')
    shutil.copy2(ROOT/'godot/assets/ui/fonts/UNIFONT_LICENSE.txt',BUILD/'UNIFONT_LICENSE.txt')
    (BUILD/'UNIFONT_NOTICE.txt').write_text('Current UI: GNU Unifont 17.0.03, unmodified OTF, dual SIL OFL 1.1 / GPL2+ with font embedding exception. Official source https://unifoundry.com/unifont/ . Previous Pixelify/Tiny5 files are archived. Two walk photos: built-in imagegen; prompts in source_assets/art/phone/walk_photos.json of the editable project.\n',encoding='utf-8')
    files={p.name:dict(bytes=p.stat().st_size,sha256=hashlib.sha256(p.read_bytes()).hexdigest()) for p in BUILD.iterdir() if p.is_file() and p.name!='manifest.json'}
    (BUILD/'manifest.json').write_text(json.dumps(dict(engine='4.7.2.stable.steam.ed1daf0bf',target='Windows x86_64 release export / GL Compatibility',files=files),ensure_ascii=False,indent=2),encoding='utf-8')

def verify(graphical=False):
    data=TEMP/('export_graphical_data' if graphical else 'export_data')
    data.mkdir(parents=True,exist_ok=True)
    args=[str(BUILD/'WhereAreYou.exe'),'--log-file',str(data/'game.log'),'--max-fps','120','--quit-after','2400']
    if not graphical: args.append('--headless')
    args+=['--','--verify-build',f'--data-dir={data}']
    command('windows_graphical' if graphical else 'windows_smoke',args,'BUILD_SMOKE_PASS',60,cwd=TEMP)
    if not graphical:
        args[-2:-2]=['--verify-resume']
        # Keep all game flags after the '--' separator.
        command('windows_resume',args,'BUILD_RESUME_PASS',60,cwd=TEMP)

def portable_copy():
    target=TEMP/'portable path'/'Where are you'
    target.mkdir(parents=True,exist_ok=True)
    for name in ['WhereAreYou.exe','WhereAreYou.pck','StartGame.cmd']:shutil.copy2(BUILD/name,target/name)
    args=[str(target/'WhereAreYou.exe'),'--headless','--max-fps','120','--quit-after','600','--','--verify-build']
    launcher_literal="'"+str(target/'StartGame.cmd').replace("'","''")+"'"
    launcher_command='& '+launcher_literal+' --headless --max-fps 120 --quit-after 600 -- --verify-build\nexit $LASTEXITCODE'
    command('portable_copy',['C:/Windows/System32/WindowsPowerShell/v1.0/powershell.exe','-NoProfile','-Command',launcher_command],'BUILD_SMOKE_PASS',60,cwd=TEMP)
    command('portable_resume',args+['--verify-resume'],'BUILD_RESUME_PASS',60,cwd=TEMP,engine_data=target/'user_data/engine')
    if not (target/'user_data/slot_1.json').exists():raise SystemExit('Default portable save path failed')

def archive():
    import zipfile
    path=BUILD.parent/'where-are-you-windows.zip'
    with zipfile.ZipFile(path,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as bundle:
        for file in BUILD.rglob('*'):
            if file.is_file() and 'user_data' not in file.relative_to(BUILD).parts:
                bundle.write(file,'where-are-you/'+file.relative_to(BUILD).as_posix())
    print(f'ARCHIVE_PASS: {path.stat().st_size} bytes; saves excluded')

if __name__=='__main__':
    if '--portable' in sys.argv:
        portable_copy();sys.exit()
    if '--zip' in sys.argv:
        archive();sys.exit()
    if '--verify' not in sys.argv and '--graphical' not in sys.argv: export()
    verify('--graphical' in sys.argv)
