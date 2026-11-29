"""Author the spoiler-free test walk and outgoing phone check-in as editable JSON."""
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
nodes={}
def line(id,speaker,text,next='',bg='embankment_evening',artem=1,alyona=1,choices=None,cast=True):
    node=dict(speaker=speaker,text=text,background=bg,poses=dict(artem=artem,alyona=alyona) if cast else {})
    if next: node['next']=next
    if choices: node['choices']=choices
    nodes[id]=node
def option(id,text,next,kind='speech'):
    return dict(id=id,text=text,next=next,kind=kind)
def pov(artem,alyona):return dict(artem=artem,alyona=alyona)

line('intro','narrator','За окном ещё светло. Можно выйти к воде или начать вечер с тихого двора.',cast=False,choices=[option('walk','Выйти к набережной','meet_walk','action'),option('rest','Заглянуть в тихий двор','meet_rest','action')])
line('meet_walk','narrator',pov('У перил стоит Алёна и пытается поймать в кадр свет между ветками. Она замечает тебя раньше, чем успеваешь поздороваться.','У воды ты замечаешь Артёма. Он уже собирается идти дальше, но, увидев тебя, останавливается.'),'hello',artem=6,alyona=8)
line('meet_rest','narrator',pov('Алёна сидит на краю лавочки. Рядом лежит сумка; она сразу сдвигает её, освобождая место.','Во дворе Артём пытается устроиться на скамейке так, чтобы солнце не светило в глаза. Получается не очень.'),'hello_rest',bg='quiet_courtyard_evening',artem=5,alyona=6)
line('hello_rest','partner',pov('О, привет! Я думала, ты сегодня вообще не выберешься. Дойдём до воды?','Привет! Слушай, тут лавочка победила. Давай всё-таки прогуляемся?'),'greeting',bg='quiet_courtyard_evening',artem=12,alyona=7)
line('hello','partner',pov('О, привет! Ты гулять или тоже вышел за одним нормальным снимком?','Привет! Я как раз думал, куда дальше. Есть предложения?'),'greeting',artem=7,alyona=3)
line('greeting','self',pov('Привет. Вообще вышел без особого плана.','Привет. Хотелось немного пройтись, а дальше — как получится.'),'plan',artem=6,alyona=6)
line('plan','partner',pov('Отлично. Тогда у нас очень подробный план. Осталось решить: ходим или сидим?','Тогда выбирай: пройтись по набережной или сначала занять нормальную скамейку?'),artem=7,alyona=12,choices=[option('photo','Давай сделаем пару фотографий.','photo_offer'),option('quiet','Давай сначала немного посидим.','bench_offer'),option('wander','Предлагаю идти, пока не захочется остановиться.','wander_offer')])
line('photo_offer','self',pov('Давай сделаем пару фотографий. Только командуй понятно.','Давай сделаем пару фотографий. Тебе нужно просто постоять три секунды.'),'photo_reply',artem=12,alyona=7)
line('photo_reply','partner',pov('Понятно — это не двигаться ровно три секунды. Справишься?','Три секунды стоять спокойно я, наверное, смогу. А что потом?'),'photo_action',artem=3,alyona=3)
line('photo_action','narrator','На воде вытягивается золотая дорожка. Стоит отойти на шаг — и она прячется за перилами.',artem=8,alyona=5,choices=[option('pose','Остановиться у перил','photo_pose','action'),option('joke','Три секунды? Серьёзное испытание.','photo_joke')])
line('photo_pose','narrator',pov('Ты замираешь у перил. Алёна делает снимок и сразу улыбается результату.','Артём послушно останавливается у перил. Ты успеваешь снять кадр до того, как он начинает смеяться.'),'photo_end',artem=8,alyona=2)
line('photo_joke','self','Три секунды? Серьёзное испытание. Можно с перерывом?','photo_laugh',artem=12,alyona=12)
line('photo_laugh','partner',pov('Всё, поздно. Именно это выражение лица и оставляем.','Конечно. Две секунды работы — и заслуженный отдых на весь вечер.'),'photo_end',artem=6,alyona=3)
line('photo_end','partner',pov('Вот. Этот не удаляй, если я потом скину. Мне нравится.','Слушай, получилось здорово. Скинешь потом?'),'settle',artem=6,alyona=2)
line('bench_offer','self','Давай сначала немного посидим. Сегодня весь день куда-то спешили.','bench_reply',artem=5,alyona=5)
line('bench_reply','partner',pov('Да. А тут хотя бы никто не требует успеть ещё что-нибудь до вечера.','Поддерживаю. Можно пять минут вообще ничего не решать.'),'bench_action',artem=6,alyona=6)
line('bench_action','narrator','Вы находите скамейку чуть в стороне. Между деревьями видна вода, а разговоры прохожих почти не слышны.',bg='quiet_courtyard_evening',artem=6,alyona=6,choices=[option('listen','Помолчать и послушать двор','bench_silence','action'),option('ask','Что у тебя сегодня было хорошего?','bench_question')])
line('bench_silence','narrator','Пару минут никто не пытается заполнить тишину. Где-то наверху открывают окно; за оградой звякает велосипедный звонок.','bench_end',bg='quiet_courtyard_evening',artem=8,alyona=8)
line('bench_question','self','Что у тебя сегодня было хорошего?','bench_answer',bg='quiet_courtyard_evening',artem=5,alyona=5)
line('bench_answer','partner',pov('Сначала казалось — ничего особенного. А сейчас, кажется, уже есть что вспомнить.','Вот это и было. Вышел ненадолго, встретил тебя — и день сразу стал получше.'),'bench_end',bg='quiet_courtyard_evening',artem=2,alyona=2)
line('bench_end','partner','Ну что, теперь всё-таки к воде? Пока совсем не стемнело.','settle',bg='quiet_courtyard_evening',artem=12,alyona=12)
line('wander_offer','self','Предлагаю идти, пока не захочется остановиться.','wander_reply',artem=12,alyona=12)
line('wander_reply','partner',pov('Наконец-то маршрут, который невозможно испортить.','Отлично. Только если свернём не туда — это тоже часть маршрута.'),'wander_choice',artem=7,alyona=7)
line('wander_choice','narrator','У развилки пахнет свежим хлебом. Справа тянется дорожка вдоль воды, слева светятся окна небольшого магазина.',artem=6,alyona=6,choices=[option('shop','Заглянуть за чем-нибудь перекусить','shop','action'),option('water','Пойти дальше вдоль воды','water','action')])
line('shop','narrator','В магазине вы долго выбираете между двумя почти одинаковыми упаковками печенья. В итоге берёте ту, которая смешнее шуршит.','shop_reply',bg='convenience_store',artem=5,alyona=3)
line('shop_reply','partner','Ничего не говори. Это был очень серьёзный выбор.','settle',bg='convenience_store',artem=4,alyona=4)
line('water','partner',pov('Знаешь, иногда приятно просто выйти без списка дел.','Вот бы почаще вспоминать, что прогулку тоже можно никуда не торопить.'),'settle',artem=6,alyona=6)
line('settle','narrator','Вы снова выходите на набережную. Фонари уже зажглись, но над домами ещё держится розовая полоса неба.','last_plan',artem=8,alyona=8)
line('last_plan','partner',pov('Останемся ещё немного или проводишь меня до двора?','Ещё кружок сделаем? Или уже потихоньку домой?'),artem=5,alyona=5,choices=[option('stay','Давай ещё немного побудем здесь.','stay_reply'),option('home','Пойдём. Я пока не тороплюсь.','home_reply')])
line('stay_reply','self','Давай ещё немного побудем здесь.','stay_end',artem=2,alyona=2)
line('stay_end','partner',pov('Давай. Телефон только уберу, а то опять начну всё фотографировать.','Давай. Редкий случай, когда хороший план — ничего в нём не менять.'),'finish',artem=6,alyona=6)
line('home_reply','self','Пойдём. Я пока не тороплюсь.','home_end',artem=6,alyona=6)
line('home_end','partner',pov('Тогда договорились. Напишу тебе чуть позже.','Тогда идём. В следующий раз можно выбраться чуть раньше.'),'finish_home',bg='quiet_courtyard_evening',artem=2,alyona=2)
line('finish','narrator','Вечер незаметно становится тише. Вы ещё немного стоите у воды, прежде чем решаете возвращаться.',artem=8,alyona=8)
line('finish_home','narrator','Во дворе уже горят окна. Вы прощаетесь у знакомой дорожки — без спешки, как и собирались.',bg='quiet_courtyard_evening',artem=8,alyona=8)
# Scene continuity: dialogue never changes location; travel is an explicit narrator beat.
nodes['intro']['text']=pov('Вы с Алёной договорились встретиться вечером и немного пройтись перед тем, как разойтись по домам. Она предложила встретиться у воды или во дворе рядом. Куда пойдёшь?','Вы с Артёмом договорились встретиться вечером и немного пройтись перед тем, как разойтись по домам. Можно встретиться у воды или во дворе рядом. Куда пойдёшь?')
nodes['hello']['text']=pov('Привет! Я тут пока тебя ждала, пару кадров сделала. Пройдёмся по набережной?','Привет! Хорошо, что выбрались. Пройдёмся по набережной?')
nodes['hello_rest']['text']=pov('Привет! Я уже здесь. Немного посидим или сразу к воде?','Привет! Я нам место занял. Немного посидим или сразу к воде?')
nodes['hello_rest']['next']='greeting_rest'
nodes['meet_rest']['transition']=True
line('greeting_rest','self','Привет! Давай сначала дойдём до набережной, а там решим.','courtyard_depart',bg='quiet_courtyard_evening',artem=6,alyona=6)
line('courtyard_depart','narrator','Вы выходите из двора и идёте к воде. Через несколько минут дорожка выводит вас на набережную. Здесь ещё светло и почти нет ветра.','plan',artem=8,alyona=8)
nodes['courtyard_depart']['transition']=True
nodes['greeting']['text']='Привет! Да, давай. До темноты ещё успеем погулять.'
nodes['plan']['text']=pov('Давай здесь ненадолго остановимся. Хочешь сфотографироваться, посидеть или пройтись до магазина?','Мы уже у воды. Что делаем: пару фотографий, посидим или пройдёмся до магазина?')
nodes['plan']['choices'][2]['text']='Давай пройдёмся до магазина.'
nodes['photo_reply']['text']=pov('Тогда встань у перил. Я сниму тебя на фоне воды. Только не двигайся, пока я не скажу.','Хорошо. Встану у перил, а ты скажешь, когда можно двигаться.')
nodes['photo_offer']['text']=pov('Давай сделаем пару фотографий. Покажешь, куда встать?','Давай сделаем пару фотографий. Встань у перил, я тебя сниму.')
nodes['photo_action']['text']='Вы выбираете место у перил, чтобы вода и фонари попали в кадр.'
nodes['photo_action']['choices'][1]['text']='Только один кадр. Потом моя очередь снимать.'
nodes['photo_joke']['text']='Только один кадр. Потом моя очередь снимать.'
nodes['photo_laugh']['text']='Договорились. Сейчас сниму — и поменяемся.'
nodes['photo_laugh']['next']='photo_pose'
nodes['photo_end']['text']=pov('Готово. Смотри, лицо хорошо видно и вода красиво получилась. Дома скину тебе снимок.','Мне нравится! Теперь давай я тебя сниму, а потом уберём телефон и просто погуляем.')
nodes['photo_end']['next']='photo_done'
line('photo_done','narrator','Вы меняетесь местами и делаете ещё один снимок. Затем убираете телефон и продолжаете прогулку.','settle',artem=6,alyona=6)
nodes['bench_reply']['text']='Давай. В соседнем дворе есть свободная скамейка. Там потише.'
nodes['bench_reply']['next']='bench_arrival'
line('bench_arrival','narrator','Вы сворачиваете с набережной в соседний двор и садитесь на свободную скамейку. Здесь можно спокойно поговорить.','bench_action',bg='quiet_courtyard_evening',artem=6,alyona=6)
nodes['bench_arrival']['transition']=True
nodes['bench_action']['text']='На скамейке удобно. Можно немного помолчать или спросить, как прошёл день.'
nodes['bench_answer']['text']=pov('Успела разобрать фотографии с прошлой прогулки. Там есть хороший кадр, где вы все смеётесь. Потом скину в общий чат.','Закончил дела пораньше, поэтому и предложил встретиться. Не хотелось весь вечер дома сидеть.')
nodes['bench_end']['text']='Отдохнули? Давай вернёмся к воде и пройдёмся ещё немного.'
nodes['bench_end']['next']='return_from_bench'
line('return_from_bench','narrator','Вы встаёте со скамейки и возвращаетесь той же дорожкой к набережной. У воды уже зажглись фонари.','settle',artem=8,alyona=8)
nodes['return_from_bench']['transition']=True
nodes['wander_offer']['text']='Давай пройдёмся до магазина. Можно взять воды и что-нибудь перекусить.'
nodes['wander_reply']['text']='Пойдём. Он рядом, за поворотом. А потом вернёмся к набережной.'
nodes['shop']['text']='Вы сворачиваете к магазину и заходите внутрь. Берёте бутылку воды и печенье к прогулке.'
nodes['shop']['transition']=True
nodes['shop_reply']['text']='Всё взяли? Тогда обратно к воде. Там и откроем печенье.'
nodes['shop_reply']['next']='shop_exit'
line('shop_exit','narrator','Вы расплачиваетесь, выходите из магазина и возвращаетесь к воде. Покупки несёте с собой.','settle',artem=6,alyona=6)
nodes['shop_exit']['transition']=True
nodes['water']['speaker']='narrator'
nodes['water']['text']='Вы решаете не сворачивать в магазин и идёте дальше по набережной.'
nodes['settle']['text']='Вы останавливаетесь у воды. Начинает темнеть; пора решить, задержаться ещё немного или идти домой.'
nodes['last_plan']['text']='Ещё пять минут здесь побудем или уже до двора дойдём?'
nodes['stay_end']['text']='Хорошо, пять минут посидим у воды. А потом вместе до двора.'
nodes['finish']['text']='Вы ещё пять минут сидите у воды, затем идёте обратно во двор. Там прощаетесь и расходитесь по домам. Прогулка закончилась.'
nodes['finish']['background']='quiet_courtyard_evening'
nodes['finish']['poses']={}
nodes['finish']['transition']=True
nodes['home_reply']['text']='Пойдём до двора. На сегодня, думаю, хватит.'
nodes['home_end']['text']='Хорошо, идём. В следующий раз можно встретиться пораньше.'
nodes['home_end']['background']='embankment_evening'
nodes['home_end']['next']='walk_home'
line('walk_home','narrator','Вы уходите с набережной и вместе возвращаетесь во двор. У знакомой дорожки останавливаетесь попрощаться.','finish_home',bg='quiet_courtyard_evening',artem=8,alyona=8)
nodes['walk_home']['transition']=True
nodes['finish_home']['text']='Вы прощаетесь и расходитесь по домам. Прогулка закончилась.'
nodes['finish_home']['poses']={}
path=ROOT/'godot/resources/story/demo_walk.json'
path.write_text(json.dumps(dict(version=1,note='Нейтральный тест интерфейса; не сюжетный акт.',nodes=nodes),ensure_ascii=False,indent=2)+'\n',encoding='utf-8')

path=ROOT/'godot/resources/phone/demo.json'
phone=json.loads(path.read_text(encoding='utf-8'))
phone['calls']['outgoing_checkin']=dict(title='Короткий звонок',kind='embedded',entry='hello',nodes={
 'hello':dict(speaker='self',text='Привет! Удобно сейчас минутку поговорить?',next='reply'),
 'reply':dict(speaker='contact',text='Привет. Да, я слушаю. Что у тебя?',next='plan'),
 'plan':dict(speaker='self',text='Выбрать ответ',choices=[dict(id='walk',text='Я гуляю. Как у тебя вечер?',next='walk_self',effects=dict(outgoing_topic='walk')),dict(id='check',text='Просто хотелось узнать, как ты.',next='check_self',effects=dict(outgoing_topic='check'))]),
 'walk_self':dict(speaker='self',text='Я гуляю. Как у тебя вечер?',next='walk_reply'),
 'walk_reply':dict(speaker='contact',text='Спокойно. Хорошо, что позвонил. Потом ещё спишемся?',next='bye'),
 'check_self':dict(speaker='self',text='Просто хотелось узнать, как ты.',next='check_reply'),
 'check_reply':dict(speaker='contact',text='У меня всё нормально. Спасибо. Давай вечером ещё спишемся.',next='bye'),
 'bye':dict(speaker='self',text='Хорошо. Тогда до связи!')})
# Gender-neutral phrasing suits all nine perspectives.
phone['calls']['outgoing_checkin']['nodes']['walk_reply']['text']='Спокойно. Хорошо, что мы созвонились. Потом ещё спишемся?'
path.write_text(json.dumps(phone,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')

print(f'WALK_CONTENT_WRITTEN: {len(nodes)} nodes, 3 middle routes, 2 closing variants, outgoing call')
