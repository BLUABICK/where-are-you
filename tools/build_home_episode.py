from pathlib import Path
import json
root=Path(__file__).resolve().parents[1]
p=root/'godot/scripts/novel/morning.gd'
p.write_text('extends RefCounted\nconst Home = preload("res://scripts/novel/home_episode.gd")\nstatic func render(app): Home.render(app)\nstatic func act(app): Home.act(app,"call")\nstatic func sync(app): Home.sync(app)\nstatic func after_walk(app): Home.after_walk(app)\n',encoding='utf-8')
p=root/'godot/resources/phone/demo.json';d=json.loads(p.read_text(encoding='utf-8'))
n=d['calls']['morning_artem']['nodes']
n['awake']=dict(speaker='self',text='Что ответить?',choices=[dict(id='woke',text='Да, разбудила. Я ещё лежу',next='woke_self'),dict(id='fine',text='Не, всё нормально. Я уже встал',next='fine_self')])
n['woke_self']=dict(speaker='self',text='Да, разбудила. Я ещё лежу.',next='sorry')
n['sorry']=dict(speaker='contact',text='Ой, извини. Я думала, ты уже встал. Если хочешь, попозже наберу?',next='invite')
n['fine_self']=dict(speaker='self',text='Не, всё нормально. Я уже встал.',next='okay')
n['okay']=dict(speaker='contact',text='А, хорошо. Тогда слушай, что я придумала.',next='invite')
d['calls']['line_busy']=dict(title='Занято',kind='embedded',entry='busy',nodes=dict(busy=dict(text='Занято. Попробуйте позже.')))
d['calls']['ask_photos']=dict(title='Фотографии',kind='embedded',entry='hello',nodes={
 'hello':dict(speaker='self',text='Привет ещё раз. Ты уже дома?',next='reply'),
 'reply':dict(speaker='contact',text='Ага, только пришла. Ты тоже добрался?',next='ask'),
 'ask':dict(speaker='self',text='Что ответить?',choices=[dict(id='photos',text='Да. Скинешь фотки с прогулки?',next='self',effects=dict(photos_requested=True))]),
 'self':dict(speaker='self',text='Да. Скинешь фотки с прогулки?',next='send'),
 'send':dict(speaker='contact',text='Конечно. Сейчас в чат отправлю. И тот смешной тоже)',next='bye'),
 'bye':dict(speaker='self',text='Давай, спасибо!')})
m=d['conversations']['meetup']['nodes']
m['prep_artem']['messages']=[dict(sender='contact',text='Я уже поела) Во сколько встречаемся и куда идём?')]
m['prep_alyona']['choices'][0]['text']='Так, а во сколько и где встречаемся?'
m['prep_alyona']['choices'][0]['reply']='Так, а во сколько и где встречаемся?'
m['send_offer']=dict(choices=[dict(id='offer',text='Фотки тебе скинуть?',reply='Фотки тебе скинуть?',next='send_yes')])
m['send_yes']=dict(messages=[dict(sender='contact',text='Да, давай! Хочу посмотреть, что там получилось')],choices=[dict(id='send',text='Отправить фотографии',reply='Сейчас пришлю)',next='send_done',effects=dict(send_photos=True))])
m['send_done']=dict(messages=[])
d['conversations']['meetup']['scenario_entries']+=['send_offer']
p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
p=root/'godot/resources/story/demo_walk.json';d=json.loads(p.read_text(encoding='utf-8'))
d['nodes']['settle']['text']='Вы останавливаетесь у воды. Алёна делает ещё пару снимков — теперь фотографии с вечера точно останутся. Уже темнеет: пора решать, задержаться или идти домой.'
p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
