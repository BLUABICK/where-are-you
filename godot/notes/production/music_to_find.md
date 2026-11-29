# Музыкальная подборка — установлено в игре

28 ноября 2026. Подобраны и скачаны 12 музыкальных записей Kevin MacLeod с официального Incompetech и две записи природы CC0. Старые четыре синтезированных фоновых WAV больше не вызываются и исключены из сборки; короткий UI-клик оставлен.

| Случай | Запись | Автор / лицензия |
|---|---|---|
| Главное меню и слоты | [Midsummer Sky](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100158) | Kevin MacLeod / CC BY 4.0 |
| Выбор персонажа | [Meditation Impromptu 02](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100162) | Kevin MacLeod / CC BY 4.0 |
| Обычное лето, прогулки | [Easy Lemon](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1200076) | Kevin MacLeod / CC BY 4.0 |
| Компания, сборы, оживлённые разговоры | [Montauk Point](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1400013) | Kevin MacLeod / CC BY 4.0 |
| Тихая близость и поддержка | [Meditation Impromptu 01](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100163) | Kevin MacLeod / CC BY 4.0 |
| Море и простор | [Dream Culture](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1300046) | Kevin MacLeod / CC BY 4.0 |
| Дорога и ожидание | [Dreamer](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1600043) | Kevin MacLeod / CC BY 4.0 |
| Вечер и одиночество | [Evening Fall (Harp)](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100236) | Kevin MacLeod / CC BY 4.0 |
| Первые странности | [Comfortable Mystery](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100287) | Kevin MacLeod / CC BY 4.0 |
| Неизвестное место | [Floating Cities](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1600018) | Kevin MacLeod / CC BY 4.0 |
| Напряжённый разговор | [Measured Paces](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100164) | Kevin MacLeod / CC BY 4.0 |
| После важного разговора | [Clean Soul](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1300033) | Kevin MacLeod / CC BY 4.0 |
| Тихое плескание воды | [Sea and river wave sounds](https://opengameart.org/content/sea-and-river-wave-sounds) | RandomMind / CC0 1.0 |
| Редкие птицы за городом | [Forest bird sounds](https://opengameart.org/content/forest-bird-sounds) | pauliuw / CC0 1.0 |

Громкость каждой записи задана отдельно после декодирования контрольных участков. Музыка и природа остаются разными шинами. Природа значительно тише музыки; в меню её нет. Между треками и на повторе применяются плавные переходы. Переход меню → слоты не перезапускает мелодию.

Все 25 текущих фонов получают подходящую спокойную музыку через `resources/audio/scene_presets.json`. Мистическая или напряжённая музыка включается только явной командой `Audio.mood("uncanny")`, `Audio.mood("exploration")` или `Audio.mood("tension")`: название локации само не сообщает игроку об опасности. `Audio.location(id, mood_override)` позволяет постановщику выбрать настроение сцены.

Полный реестр: `godot/resources/audio/soundtrack.json`. Источники, авторы и указание обработки: `godot/resources/audio/CREDITS.txt`, в Windows — `MUSIC_CREDITS.txt`, в игре — «Настройки → Музыка и авторы». Исходные музыкальные MP3 сохранены; изменяются только громкость и повтор при воспроизведении.

Техническая проверка: 14 файлов декодированы, измерены peak/RMS в распределённых контрольных окнах; проверены реальный повтор с перекрытием, переходы, громкости, пауза и отключение звука. Это инструментальная проверка, а не утверждение о субъективной оценке каждого момента каждой записи.

Звуки шагов, транспорта, дверей и отдельные событийные эффекты остаются задачей будущих игровых сцен. Они не подменены постоянно играющим шумом.
