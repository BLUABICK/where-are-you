"""Human-written neutral phone scenes; existing IDs remain valid for old slots."""
import json
from pathlib import Path
root=Path(__file__).resolve().parents[1]
p=root/'godot/resources/phone/demo.json'
d=json.loads(p.read_text(encoding='utf-8'))
def msg(text,sender='contact'):return dict(sender=sender,text=text)
def choice(id,text,next,**effects):return dict(id=id,text=text,reply=text,next=next,effects=effects)
nodes=d['conversations']['meetup']['nodes']
nodes.update({
 'prep_artem':dict(messages=[msg('Ну что, где встречаемся вечером?')],next='prep_places'),
 'prep_alyona':dict(choices=[choice('ask','Мы так и не решили, где встречаемся)','prep_where_reply')]),
 'prep_where_reply':dict(messages=[msg('Точно) Можно у воды, а можно у меня во дворе. Тебе как удобнее?')],next='prep_places'),
 'prep_places':dict(choices=[choice('walk','Давай у перил на набережной, в шесть','prep_agreed',walk_route='walk',walk_ready=True),choice('rest','Давай сначала во дворе, в шесть','prep_agreed',walk_route='rest',walk_ready=True)]),
 'prep_agreed':dict(messages=[msg('В шесть, договорились. Если задержусь — напишу')]),
 'post_plain':dict(messages=[msg('Я уже дома. Спасибо за прогулку :)')],choices=[choice('thanks','И тебе спасибо. Хорошо выбрались','post_done'),choice('again','Надо ещё как-нибудь выбраться','post_again')]),
 'post_photo':dict(messages=[msg('Я дома. Фотографии чуть позже скину, сейчас телефон заряжу')],choices=[choice('photos','Давай) Только тот смазанный тоже оставь','post_photos_reply'),choice('thanks','Спасибо за вечер. Фотки завтра посмотрим','post_done')]),
 'post_photos_reply':dict(messages=[msg('Он, кстати, самый смешной. Ладно, оставлю)')]),
 'post_again':dict(messages=[msg('Давай. Только в следующий раз пораньше, а то опять до темноты гуляем')]),
 'post_done':dict(messages=[msg('Спишемся завтра)')])})
for hero in ['artem','alyona']:
    other='contact' if hero=='artem' else 'self'
    reply='self' if hero=='artem' else 'contact'
    d['calls']['morning_'+hero]=dict(title='Утренняя прогулка',kind='embedded',entry='hello',nodes={
      'hello':dict(speaker=other,text='Привет! Не разбудила?',next='awake'),
      'awake':dict(speaker=reply,text='Не, я уже встал. Что такое?',next='invite'),
      'invite':dict(speaker=other,text='Давай вечером погуляем? Я сегодня наконец свободна.',next='answer'),
      'answer':dict(speaker=reply,text='Да, давай. Часов в шесть нормально?',next='agree'),
      'agree':dict(speaker=other,text='Мне подходит. Тогда попозже напишу, решим где.',next='bye'),
      'bye':dict(speaker=reply,text='Хорошо. До вечера!')})
topics={
 'alyona':('Привет! Ты фотографии со вчера уже посмотрела?','Да, там половина смазанные) Но несколько хороших оставила.','Скинь потом, интересно посмотреть','Скину, как разберу. Только не торопи меня)'),
 'artem':('Привет. Ты сейчас дома?','Ага, собирался что-нибудь приготовить. А что?','Да ничего срочного. Что готовишь?','Пока выбираю между нормальной едой и тем, что быстрее. Кажется, второе победит.'),
 'vadim':('Здорово. Есть минутка?','Да, только Андрей рядом шумит. Если что — это не я.','Чего он там устроил?','Показывает, как надо правильно играть. Конечно, всё лучше меня знает.'),
 'gleb':('Привет. Чем занят?','С Руфи гуляю. Она решила, что нам надо ещё круг сделать.','Передавай ей, что я на её стороне','Не, я этого не скажу. Она и так слишком уверенная.'),
 'dasha':('Привет! Как ты?','Нормально. Кокос лёг на мои вещи, теперь ничего не могу найти.','Это он помогает, получается','Очень. Особенно когда делает вид, что не слышит.'),
 'matvey':('Привет. Не занят?','Да нет. Кошек снимаю. Они опять удачно лежат.','Ну скинь хоть одну фотку','Сейчас выберу. Их уже много.'),
 'yana':('Привет. Можешь говорить?','Могу. Только недолго, я собираюсь выходить.','Тогда не задерживаю. Вечером спишемся?','Да, напиши.'),
 'ira':('Привет! Как день?','Неплохо! Я только что домой добралась. А у тебя как?','Тоже нормально. Хотелось просто поболтать','Ну рассказывай, я чай пока поставлю.'),
 'varya':('Привет. Ты где сейчас?','Дома! Представляешь, решила никуда сегодня не идти.','И как, получается?','Пока да. Но день ещё не закончился)'),
 'alisa':('Привет! Есть минутка?','Есть. Только я параллельно пытаюсь нитку распутать.','Не мешаю твоему серьёзному делу?','Уже можешь мешать. Я её всё равно отложила.'),
 'vanya_senior':('Привет. Как вечер?','Да вот думал выйти проветриться. Ты гуляешь?','Ага, можешь тоже выбраться','Посмотрю, как закончу тут. Напишу.'),
 'vanya_junior':('Здорово. Что делаешь?','Кино выбираю. Пока выбирал, уже мог одно посмотреть.','Бери первое, которое понравилось','Вот я примерно к этому же и пришёл.')}
d['calls_by_contact']={}
for who,(hello,answer,question,response) in topics.items():
    id='contact_'+who
    d['calls_by_contact'][who]=id
    d['calls'][id]=dict(title='Разговор',kind='embedded',entry='hello',nodes={
      'hello':dict(speaker='self',text=hello,next='answer'),'answer':dict(speaker='contact',text=answer,next='topic'),
      'topic':dict(speaker='self',text='Что ответить?',choices=[dict(id='walk',text=question,next='self_reply',effects=dict(outgoing_topic='walk')),dict(id='later',text='Ладно, не отвлекаю. Ещё спишемся',next='bye')]),
      'self_reply':dict(speaker='self',text=question,next='response'),'response':dict(speaker='contact',text=response,next='bye'),
      'bye':dict(speaker='contact',text='Ладно, до связи!')})
# Keep the old default definition ID for the existing Artem/Alyona phone lab fixture.
d['calls']['outgoing_checkin']=d['calls']['contact_alyona']
d['calls_by_contact']['alyona']='outgoing_checkin'
d['conversations']['sister_artem']=dict(title='Сестра',entry='hello',nodes={
 'hello':dict(messages=[msg('Привет! Как ты там? Давно нормально не болтали')],choices=[choice('day','Да всё нормально, вечером гулять собираюсь. А ты как?','day'),choice('america','Нормально. А у тебя как там в Америке, уже привыкла?','america')]),
 'day':dict(messages=[msg('Тоже нормально. Сегодня дел много, но вечером могу созвониться. Напиши, когда вернёшься')]),
 'america':dict(messages=[msg('Потихоньку) К разнице во времени ещё привыкаю. Хочу тебе нормально рассказать, давай на выходных созвонимся?')],choices=[choice('yes','Давай! Только время заранее напиши','done')]),
 'done':dict(messages=[msg('Хорошо. И ты не пропадай)')])})
d['conversations']['meetup']['scenario_entries']=['prep_artem','prep_alyona','post_plain','post_photo']
d['calls_by_contact']['alyona']='contact_alyona'
d['calls']['outgoing_checkin']=dict(title='Разговор',kind='embedded',entry='hello',nodes={
 'hello':dict(speaker='self',text='Привет! Можешь сейчас говорить?',next='reply'),
 'reply':dict(speaker='contact',text='Привет. Да, что у тебя?',next='answer'),
 'answer':dict(speaker='self',text='Да ничего срочного, хотел узнать, как дела.',next='bye'),
 'bye':dict(speaker='contact',text='Всё хорошо. Потом ещё спишемся?')})
p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
p=root/'godot/resources/story/ambient_cast.json';fam=json.loads(p.read_text(encoding='utf-8'))
fam['draft_private_threads']['artem']['messages']=[dict(sender='Сестра Артёма',body='Привет! Как ты там? Давно нормально не болтали')]
p.write_text(json.dumps(fam,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
# Update the performed dialogue too; greetings no longer pretend this is a chance encounter.
p=root/'godot/resources/story/demo_walk.json';walk=json.loads(p.read_text(encoding='utf-8'));n=walk['nodes']
n['meet_walk']['text']={'artem':'Ты приходишь к перилам чуть раньше шести. Алёна уже здесь: убирает телефон и машет тебе рукой.','alyona':'У перил ты видишь Артёма. Он замечает тебя и идёт навстречу.'}
n['hello']['text']={'artem':'Привет! Ну что, до вечера мы всё-таки дожили.','alyona':'Привет! Вовремя пришла. Я как раз только подошёл.'}
n['greeting']['text']='Привет) Хорошо здесь сегодня. Пойдём?'
n['hello_rest']['text']={'artem':'Привет! Я на той скамейке, как и написала.','alyona':'Привет! Садись, я тут минут пять всего.'}
n['plan']['text']={'artem':'Я бы сначала воды купила. Хотя тут свет хороший… Можно ещё пару фоток сделать. Ты как?','alyona':'Ну что, куда теперь? Можно воды купить, а можно тут ещё посидеть.'}
n['bench_offer']['text']='Давай сначала присядем. Я пока сюда шёл, уже находился.'
n['bench_offer']['text']={'artem':'Давай сначала присядем. Я пока сюда шёл, уже находился.','alyona':'Давай сначала присядем. Я пока сюда шла, уже находилась.'}
n['bench_answer']['text']={'artem':'Я утром хотела фотографии разобрать. Потом застряла на одной и час куда-то делся. Так что спасибо, что вытащил меня из дома.','alyona':'Да ничего особенного. Только весь день собирался выйти. Хорошо, что позвонила, а то так бы и просидел.'}
p.write_text(json.dumps(walk,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('HUMAN_PHONE_CONTENT_READY')
