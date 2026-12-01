extends RefCounted
var hero := "artem"
var running := false
var score := 0
var round := 0
var time := 0.0
var heat: Array[float] = [0.0, 0.14]
var sides: Array[int] = [0, 0]
var quality: Array[int] = [0, 0]
var served := 0
var frame := Vector2(0.5, 0.5)
var target := Vector2(0.3, 0.4)
var note := ""

func start(id: String) -> void:
	hero = id
	running = true
	score = 0
	round = 0
	time = 0
	heat = [0.0, 0.14]
	sides = [0, 0]
	quality = [0, 0]
	served = 0
	frame = Vector2(.5, .5)
	target = Vector2(.3, .4)
	note = ""

func light() -> float: return .5+.5*sin(time*.9)

func tick(delta: float) -> void:
	if not running: return
	time += delta
	if hero != "artem": return
	for i: int in range(2):
		if sides[i] == 2: continue
		heat[i] += delta/6.0
		if heat[i]>1:
			heat[i] = 0.0
			sides[i] = 0
			quality[i] = 0
			note = "Подгорел. Новый тост уже на сковородке."

func flip(i: int) -> bool:
	if not running or hero != "artem" or i not in [0, 1] or sides[i] == 2: return false
	if heat[i]<.5:
		note = "Ещё рано. Дождись золотистой полоски."
		return false
	quality[i] += 50 if heat[i] <= .85 else 25
	sides[i] += 1
	heat[i] = 0.0
	note = "Перевёрнут! Ещё одна сторона." if sides[i] == 1 else "Готово — на тарелку!"
	if sides[i] == 2:
		served += 1
		score += quality[i]
	if served == 6: running = false
	elif sides[0] == 2 and sides[1] == 2:
		round += 1
		heat = [0.0, 0.14]
		sides = [0, 0]
		quality = [0, 0]
	return true

func move_frame(value: Vector2) -> void:
	frame = value.clamp(Vector2(.16, .18), Vector2(.84, .82))

func shoot() -> bool:
	if not running or hero != "alyona": return false
	var alignment: float = clampf(1-frame.distance_to(target)/.3, 0, 1)
	var quality: int = roundi(70*alignment+30*light())
	if quality<70 or alignment<.7 or light()<.55:
		note = "Подведи рамку к метке и дождись света."
		return false
	score += quality
	round += 1
	note = "Кадр сохранён: %d / 100" % quality
	target = [Vector2(.7, .36), Vector2(.48, .7), Vector2(.3, .4)][mini(round-1, 2)]
	if round == 3: running = false
	return true
