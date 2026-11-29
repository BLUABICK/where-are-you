from pathlib import Path
import json
p=Path(__file__).resolve().parents[1]/'godot/resources/phone/demo.json'
d=json.loads(p.read_text(encoding='utf-8'))
d['calls']['morning_artem_return']=dict(title='Перезвонить Алёне',kind='embedded',entry='hello',nodes={
 'hello':dict(speaker='self',text='Привет! Я твой звонок пропустил. Что хотела?',next='invite'),
 'invite':dict(speaker='contact',text='Да хотела вечером погулять предложить. Ты свободен?',next='time'),
 'time':dict(speaker='self',text='Да, давай. Часов в шесть?',next='agree'),
 'agree':dict(speaker='contact',text='Давай. Потом напишу, решим где встретиться.',next='bye'),
 'bye':dict(speaker='self',text='Хорошо. До вечера!')})
p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
