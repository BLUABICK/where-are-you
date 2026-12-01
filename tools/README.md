# Инструменты проекта

Запускать из корня репозитория. Текущие команды оставлены в этой папке, чтобы не ломать существующие рабочие команды и импорты.

| Команда | Назначение |
| --- | --- |
| `python tools/verify_all.py` | Полная регрессия, 27 проверок |
| `python tools/verify_game.py <mode>` | Одна проверка, например `morning`, `phone_ui`, `architecture` |
| `python tools/lint_phone_content.py` | Контакты, графы, ссылки и типы данных телефона |
| `python tools/audit_branch_design.py` | Авторские правила веток и итогов |
| `python tools/build_story_catalog.py --check` | Проверить синхронизацию каталога с авторскими документами |
| `python tools/build_story_catalog.py` | Обновить каталог после изменения авторских документов |
| `python tools/capture_redesign.py` | Получить реальные снимки текущих экранов через OpenGL |
| `python tools/capture_phone.py` / `capture_game.py` | Дополнительные графические стенды |
| `python tools/build_windows.py` | Экспорт и проверка запуска/возобновления |
| `python tools/build_windows.py --graphical` | Графическая проверка собранной игры |
| `python tools/build_windows.py --portable` | Копия в другой путь и проверка переносных сохранений |
| `python tools/build_windows.py --zip` | Архив без пользовательских сохранений |
| `python tools/write_playtest_report.py` | Отчёт после готовой и проверенной сборки |

`assets/` — действующие инструменты подготовки исходных ассетов: музыка, шрифт, оригинальные звуки, нарезка листа поз. Они меняют файлы; при обычной работе над текстом запускать их не нужно.

`archive/legacy/` — прежние одноразовые генераторы и интеграционные правки. `archive/architecture_migration/` — история перевода на нативные сцены. Они сохранены как `.txt`, чтобы не запускаться случайно. Текущие `.tscn` и JSON являются источником истины; старый генератор не восстановит новую версию. Исходные и итоговые пути перечислены в `archive/relocations.json`.
