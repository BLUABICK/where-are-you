"""Neutral phone authoring fixtures; unrelated to the closed plot outline."""
import json,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
DEST=ROOT/'godot/resources/phone'
PROFILES=[
 ('artem','Артём','223247','8ed7c1','embankment_evening','На сковородке','Короткая игра на время: переворачивать тосты и собирать простые тарелки.'),
 ('alyona','Алёна','b8a1c0','c5a7ef','lower_lake','В одном кадре','Поймать свет, выбрать момент и собрать композицию небольшого снимка.'),
 ('vadim','Вадим','693743','edaf8b','sea_evening','До берега','Небольшие маршрутные головоломки: соединить остановки ограниченным числом ходов.'),
 ('vanya_senior','Ваня старший','3d4e5c','a5bdd5','quiet_courtyard_evening','Свободный вечер','Спокойная головоломка: укладывать блоки занятий в свободные промежутки времени.'),
 ('alisa','Алиса','8c9c7b','b9d5a0','coastal_village_path','Стежок за стежком','Соединять точки рисунка последовательностью стежков и получать небольшой узор.'),
 ('gleb','Глеб','173a65','74c9f3','lake_bridge','Замкни цепь','Поворачивать условные элементы схемы и соединять игровые узлы в цепь.'),
 ('dasha','Даша','cb8e87','f1b6b8','cathedral_square','Цветной лист','Подбирать сочетания красок и дополнять маленькую открытку. Свободное рисование без оценки правильности.'),
 ('matvey','Матвей','5c8e8b','8fd1c7','sea_muted','Кошачий кадр','Спокойная игра на поиск пар и деталей на будущих фотографиях кошек.'),
 ('vanya_junior','Ваня маленький','bb6c25','f3b45f','brick_gate','Монтажная','Расположить короткие вымышленные кадры в понятную последовательность и собрать смешной эпизод.')
]

def build():
    DEST.mkdir(parents=True,exist_ok=True)
    if (DEST/'profiles.json').exists() and (DEST/'demo.json').exists() and '--force' not in sys.argv:
        print('Phone content exists; edit JSON directly. --force explicitly replaces generated fixtures.')
        return
    profiles=[]
    for id,name,case,accent,wall,title,idea in PROFILES:
        profiles.append(dict(id=id,name=name,case_color=case,accent=accent,wallpaper=f'res://assets/backgrounds/{wall}.png',case_sprite=f'res://assets/ui/phone/cases/{id}.png',minigame=dict(title=title,concept=idea,implemented=False)))
    payload=dict(schema_version=1,profiles=profiles,wallpaper_source='Existing generated project artwork; portrait crop at runtime',fictional_demo=True)
    (DEST/'profiles.json').write_text(json.dumps(payload,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    demo={
      'schema_version':1,
      'contacts':[
        {'id':'noticeboard','name':'Объявления двора','accent':'99b6a4','callable':False},
        {'id':'yana','name':'Яна','accent':'b6865b'},
        {'id':'ira','name':'Ира','accent':'83bce1'},
        {'id':'varya','name':'Варя','accent':'da93bc'}
      ],
      'threads':[{'id':'read_only_demo','owners':['*'],'contact':'noticeboard','title':'Объявления двора','subtitle':'Только объявления','messages':[
        {'sender':'contact','author':'Объявления двора','body':'Вечером во дворе будет небольшая уборка. Кто захочет — подходите.'},
        {'sender':'contact','author':'Объявления двора','body':'Пакеты и перчатки принесём. Без обязательной записи.'}
      ]}],
      'conversations':{
        'meetup':{'title':'Прогулка','entry':'greeting','nodes':{
          'greeting':{'messages':[{'sender':'contact','text':'Привет! Есть минутка решить, как проведём вечер?'}],'next':'plan'},
          'plan':{'choices':[
            {'id':'walk','text':'Давай немного пройдёмся','reply':'Давай немного пройдёмся.','next':'walk_reply','effects':{'evening_plan':'walk'}},
            {'id':'rest','text':'Сегодня хочу отдохнуть дома','reply':'Сегодня хочу отдохнуть дома.','next':'rest_reply','effects':{'evening_plan':'rest'}},
            {'id':'later','text':'Напишу чуть позже','reply':'Напишу чуть позже.','next':'later_reply','effects':{'evening_plan':'later'}}]},
          'walk_reply':{'messages':[{'sender':'contact','text':'Хорошо. Можем спокойно пройтись у воды.'}],'next':'walk_time'},
          'walk_time':{'choices':[
            {'id':'now','text':'Я скоро буду','reply':'Я скоро буду.','next':'done','effects':{'meeting_time':'soon'}},
            {'id':'after','text':'Давай немного позднее','reply':'Давай немного позднее.','next':'done','effects':{'meeting_time':'later'}}]},
          'rest_reply':{'messages':[{'sender':'contact','text':'Конечно. Отдыхай, ещё спишемся.'}],'next':'done'},
          'later_reply':{'messages':[{'sender':'contact','text':'Без проблем. Напиши, когда будет удобно.'}],'next':'done'},
          'done':{'messages':[{'sender':'contact','text':'Договорились.'}]}
        }}
      },
      'calls':{
        'free_call':{'title':'Обычный звонок','kind':'free'},
        'evening_call':{'title':'Вечерний звонок','kind':'embedded','entry':'hello','nodes':{
          'hello':{'speaker':'contact','text':'Привет. Я ненадолго. У тебя всё нормально?','next':'answer'},
          'answer':{'choices':[
            {'id':'fine','text':'Да, просто отдыхаю','next':'fine','effects':{'call_answer':'fine'}},
            {'id':'later','text':'Давай созвонимся позже','next':'later','effects':{'call_answer':'later'}}]},
          'fine':{'speaker':'contact','text':'Тогда не отвлекаю. Хорошего вечера!'},
          'later':{'speaker':'contact','text':'Хорошо. Напишу перед звонком.'}
        }},
        'dialogic_call':{'title':'Звонок с диалогом','kind':'dialogic','timeline':'res://dialogue/timelines/phone/demo_call.dtl'}
      },
      'events':{
        'news_story':{'kind':'news','title':'Вечерний маршрут изменён','body':'В тестовом районе временно изменён путь к остановке. Уточните план перед выходом.','source':'Город рядом','category':'Город','story':True},
        'news_filler':{'kind':'news','title':'Открытая встреча у воды','body':'В субботу обещают небольшую выставку любительских фотографий. Вход свободный.','source':'Афиша района','category':'Афиша','story':False},
        'self_message':{'kind':'message','thread':'meetup','sender':'self','text':'Ты уже здесь?','provenance':'scripted_unconfirmed'},
        'denied_message':{'kind':'message','thread':'meetup','sender':'contact','text':'Это сообщение не от меня. Давай лучше созвонимся.','provenance':'scripted_claim'},
        'battery_drop':{'kind':'battery','value':2},
        'blackout':{'kind':'power','value':False},
        'incoming_call':{'kind':'call','call':'evening_call'},
        'dialogic_call':{'kind':'call','call':'dialogic_call'}
      },
      'news_seed':[
        {'id':'summer','title':'Лето в городе','body':'Идеи для спокойной прогулки: набережная, двор и знакомая дорожка к воде.','source':'Город рядом','category':'Город','story':False},
        {'id':'photos','title':'Сохраняйте хорошие моменты','body':'Небольшая подборка любительских снимков нашего города.','source':'Афиша района','category':'Фото','story':False}
      ]
    }
    (DEST/'demo.json').write_text(json.dumps(demo,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print('PHONE_CONTENT_PASS: 9 themes, 9 concepts, branching messages, 2 call modes, 8 scripted events')

if __name__=='__main__':build()
