extends Node
# Состояние игры между сменами (автозагрузка Game): день, касса, улучшения, сохранение.

const SAVE_PATH := "user://save.json"  # слот 1 (старые сейвы остаются в нём)
const SLOTS := 5
var slot := 1  # текущий слот сохранения 1..5
var tut_replay := false  # обучение, запущенное заново из меню: ничего не сохраняет
const VERSION := "0.32.2"
# демоверсия: экспорт с фичей "demo" (пресеты "* Demo") или запуск с --demo
const DEMO_DAYS := 3
const STORE_APP_ID := 0  # App ID полной версии в Steam, когда появится
var demo_over_pending := false


func _ready() -> void:
	slot = int(clamp(Settings.last_slot, 1, SLOTS))


func set_slot(i: int) -> void:
	slot = int(clamp(i, 1, SLOTS))
	Settings.last_slot = slot
	Settings.save_cfg()


# смена 0: обучение — без денег, статистики, заданий, событий и магазина
func is_tut() -> bool:
	return mode == "career" and day == 0


func is_demo() -> bool:
	return OS.has_feature("demo") or "--demo" in OS.get_cmdline_args()


func demo_locked() -> bool:
	return is_demo() and mode != "chaos" and day > DEMO_DAYS

# id: [название, описание, макс. уровень, цены по уровням]
const UPGRADES := {
	"cart": ["Тележка", "+1 коробка в руки за раз", 2, [90, 210]],
	"patience": ["Табличка «Мы стараемся»", "Клиенты ждут на 20% дольше", 2, [75, 180]],
	"sorter": ["Волшебная подсветка", "Нужная посылка светится: 3 раза за смену, с уровнями 4 и 5", 3, [135, 180, 240]],
	"amulet": ["Амулет от проклятий", "Проклятые прыгают в 3 раза реже", 1, [105]],
	"shoes": ["Кроссовки скорохода", "Бегаешь на 25% быстрее", 2, [90, 195]],
	"bell": ["Медный колокольчик", "Злые клиенты штрафуют на 2 меньше", 1, [60]],
	"window": ["Окно выдачи", "+1 окно: больше клиентов и денег", 2, [120, 255]],
	"shelf": ["Новый стеллаж", "+12 мест на складе", 5, [75, 165, 270, 330, 390]],
	"expand": ["Склад: назад", "Стена склада отодвигается на 2,7 м назад, +1 место под стеллаж", 2, [120, 165]],
	"wing_l": ["Склад: влево", "Ниша слева в глубине склада, +1 место под стеллаж", 1, [150]],
	"wing_r": ["Склад: вправо", "Ниша справа в глубине склада, +1 место под стеллаж", 1, [150]],
	"freezer": ["Морозильный ларь", "Замороженные посылки (дороже)", 1, [150]],
	"golem": ["Голем-охранник", "Ловит вора и гоблина-воришку, потом спит (3:00, с каждым уровнем на 30 с меньше), держит проклятые", 5, [300, 180, 240, 300, 360]],
	"helper": ["Гоблин-помощник", "Раскладывает посылки с ленты по полкам (раз в 20 с, с уровнями до 5 с). Иногда пакостит", 6, [330, 150, 200, 250, 320, 400]],
	"belt": ["Быстрая лента", "Посылки с портала едут вдвое быстрее", 1, [120]],
	"coffee": ["Кофемашина", "Оглушение вдвое короче + чашка за смену: 15 с бега", 1, [105]],
	"camera": ["Камера наблюдения", "Каждые 20 с сканирует зал: воры и мимики мигают красным. Раскрывает мошенников: 1 за смену, с уровнями до 3", 3, [135, 200, 280]],
	"catbed": ["Лежанка для кота", "Кот успокаивает клиентов сильнее и чаще", 1, [60]],
	"letters": ["Таблички с буквами", "Буквы на стеллажах: +2 за каждую посылку на своей полке", 1, [60]],
	"paints": ["Краски для стеллажей", "Перекрашивай секции в свои цвета: клик по табличке, пока закрыто", 1, [75]],
}
const ORDER := ["letters", "window", "shelf", "expand", "wing_l", "wing_r", "cart", "shoes", "patience", "sorter", "freezer",
	"amulet", "bell", "golem", "helper", "belt", "coffee", "camera", "catbed", "paints"]

var day := 1
var bank := 0
var upgrades := {}
var seen_kinds := []
var tutorial_done := false
var splash_done := false  # заставка студии показана в этом запуске
var event := ""  # событие текущей смены
# 0.31: карточка перед сменой (одна из трёх), действует только эту смену
var card := ""
var shame_last := ""  # 0.31.1: доска позора на стене (итоги прошлой смены, до выхода из игры)
const CARDS := {
	"fragile": ["Хрупкий день", "Целая хрупкая коробка платит x2."],
	"full": ["Аншлаг", "Клиентов на 40% больше. Оплата x1.3."],
	"nohints": ["Без подсказок", "Подсветка и камера не работают. Оплата x1.3."],
	"calm": ["Тихая смена", "Клиентов на 30% меньше. Оплата x0.9."],
	"night": ["Ночная поставка", "Портал выплюнет кучу коробок. Оплата x1.2."],
	"scam": ["День мошенников", "Каждый третий — мошенник. За разоблачение x3."],
	"dragon": ["Щедрый дракон", "Бонус за скорость x2, но злой клиент штрафует втрое."],
	"silence": ["Тишина", "Никаких редких событий. Оплата x0.9."],
}


func card_pay() -> float:
	return {"full": 1.3, "nohints": 1.3, "calm": 0.9, "night": 1.2, "silence": 0.9}.get(card, 1.0)
var mode := "career"  # career / chaos
var rep := 50  # репутация пункта 0..100
var tokens := 0  # жетоны за задания дня
# v0.31: квота Златочешую — каждые 3 смены дань из кассы
const QUOTA_EVERY := 3
const QUOTA := [150, 250, 400, 550, 700, 900]  # по районам
var quota_debt := 0
var quota_miss := 0
var decor := {}  # купленный декор: id -> true
var record := ""  # пластинка на проигрывателе ("" = обычная музыка)
var tasks := []  # задания текущей смены
var tasks_day := 0
var career_done := false
var hardcore := false  # хардкор: 3 злых клиента за смену — уволен, карьера сначала
var hc_best := 0  # рекорд хардкора: до какой смены дошёл
var phase := "open"  # closed = пункт закрыт между сменами
var decor_pos := {}  # куда игрок переставил декор: ключ -> [x, y, z]
var shelf_pos := {}  # куда передвинут стеллаж: "номер" -> [x, z] (JSON-ключи — строки)
var letter_colors := {}  # перекрашенные секции: "буква" -> номер цвета в палитре
var last_reviews := []  # отзывы прошлой смены (для доски объявлений)
var chaos_best := 0
var carry_parcels := {}  # посылки на время перестройки пункта (покупка стеллажа и т.п.), не сохраняется
var tampered := false  # сейв правили руками: достижения и рекорды выключены (сама игра работает)
const SAVE_SALT := "np-ledger-7f3a"
var _backup := {}

const CAREER_DAYS := 30
# Районы по 5 смен: название, музыка, свет, туман, любимые клиенты, частые посылки, частое событие
const DISTRICTS := [
	{"name": "Деревня Тихие Ухабы", "music": "music_game", "amb": Color(0.55, 0.5, 0.6),
		"fog": Color(0.12, 0.09, 0.1), "kinds": [], "boxes": [], "event": ""},
	{"name": "Гнилое Болото", "music": "music_swamp", "amb": Color(0.45, 0.62, 0.42),
		"fog": Color(0.07, 0.13, 0.06), "kinds": ["witch", "goblin", "troll", "dragon"],
		"boxes": ["cursed", "living"], "event": "rush"},
	{"name": "Старое Кладбище", "music": "music_crypt", "amb": Color(0.42, 0.44, 0.66),
		"fog": Color(0.05, 0.05, 0.12), "kinds": ["skeleton", "ghost", "vampire", "werewolf"],
		"boxes": ["mimic", "timer", "teleport"], "event": "blackout"},
	{"name": "Королевский Замок", "music": "music_castle", "amb": Color(0.7, 0.6, 0.45),
		"fog": Color(0.14, 0.1, 0.05), "kinds": ["king", "dwarf", "thief", "orc"],
		"boxes": ["gift", "chest"], "event": "inspector"},
	{"name": "Ледяные Горы", "music": "music_ice", "amb": Color(0.55, 0.66, 0.82),
		"fog": Color(0.12, 0.15, 0.2), "kinds": ["giant", "dwarf", "troll", "orc"],
		"boxes": ["frozen", "heavy"], "event": ""},
	{"name": "Логово Тёмного Почтмейстера", "music": "music_boss", "amb": Color(0.6, 0.36, 0.52),
		"fog": Color(0.1, 0.02, 0.06), "kinds": ["vampire", "thief", "werewolf", "king"],
		"boxes": ["cursed", "explosive", "mimic", "teleport"], "event": "blackout"},
]


func lvl(id: String) -> int:
	var l := int(upgrades.get(id, 0))
	if id == "freezer" and district_idx() == 4:
		l = int(max(l, 1))  # в Ледяных Горах ларь выдают бесплатно
	return l


# номер посылки для показа: в английской версии латиницей
func disp(code: String) -> String:
	if not Settings.latin() or code.length() < 1:
		return code
	var m := {"А": "A", "Б": "B", "В": "V", "Г": "G", "Д": "D", "К": "K", "М": "M"}
	var first: String = code.substr(0, 1)
	return m.get(first, first) + code.substr(1)


# таблички с буквами (улучшение): без них нет букв на полках и бонуса за сортировку
func letters_on() -> bool:
	return mode == "chaos" or lvl("letters") > 0


func bought(id: String) -> int:
	return int(upgrades.get(id, 0))


func district_idx() -> int:
	if mode == "chaos":
		return 5
	return int(min(DISTRICTS.size() - 1, (day - 1) / 5))


func district() -> Dictionary:
	return DISTRICTS[district_idx()]


func is_boss_day() -> bool:
	return mode == "career" and day == CAREER_DAYS


func pay_mult() -> float:
	if mode == "chaos":
		return 1.0
	return 0.8 + rep * 0.004


# репутация после смены; true = пункт закрыли
func add_rep(d: int) -> bool:
	rep = int(clamp(rep + d, 0, 100))
	if rep <= 0 and mode == "career":
		day = int(max(1, district_idx() * 5 + 1))
		rep = 30
		return true
	return false


func start_chaos() -> void:
	_backup = {"day": day, "bank": bank, "upgrades": upgrades.duplicate(), "event": event, "rep": rep,
		"tasks": tasks.duplicate(), "tasks_day": tasks_day}
	mode = "chaos"
	day = 12
	bank = 0
	upgrades = {"window": 2, "shelf": 3, "expand": 2, "cart": 2, "shoes": 2, "freezer": 1, "sorter": 1}
	event = "rush"
	tasks = []


func end_chaos(score: int) -> void:
	if mode != "chaos":
		return
	mode = "career"
	for k in _backup:
		set(k, _backup[k])
	_backup = {}
	if records_ok():
		chaos_best = int(max(chaos_best, score))
	save_game()


# v0.19: экономика строже — улучшения и декор дороже, за посылку платят меньше, жетоны копятся медленнее
const ECON_UP := 3.25  # v0.31: улучшения на 30% дороже (было 2.5)
const ECON_DECOR := 3.0  # v0.31: декор на 20% дороже (было 2.5)
const ECON_DECOR_TOKENS := 2
const ECON_PAY := 0.45
const TOKEN_PARTS := 2  # столько выполненных заданий = 1 жетон
var token_parts := 0


func price(id: String) -> int:
	var l := bought(id)
	var prices: Array = UPGRADES[id][3]
	if l >= prices.size():
		return -1
	return int(round(prices[l] * ECON_UP / 5.0)) * 5


# [монеты, жетоны] за декор
func decor_cost(id: String) -> Array:
	var d: Array = load("res://scripts/career.gd").DECOR[id]
	return [int(round(d[2] * ECON_DECOR / 5.0)) * 5, int(d[3]) * ECON_DECOR_TOKENS]


# за выполненные задания: жетон за каждые TOKEN_PARTS, остаток копится; вернёт, сколько жетонов дали
func add_task_tokens(n: int) -> int:
	token_parts += n
	var t := token_parts / TOKEN_PARTS
	token_parts -= t * TOKEN_PARTS
	tokens += t
	return t


# оплата посылки: в карьере тариф гильдии, в хаосе счёт как раньше
func pay_rate() -> float:
	return 1.0 if mode == "chaos" else ECON_PAY


# что мешает купить (пустая строка, если можно)
func blocked(id: String) -> String:
	if id == "shelf" and lvl("shelf") + 1 >= shelf_cap():
		return tr("сначала расширь склад")
	if id in ["wing_l", "wing_r"] and lvl("expand") == 0:
		return tr("сначала расширь склад назад")
	if id == "paints" and lvl("letters") == 0:
		return tr("сначала купи таблички с буквами")
	return ""


func windows() -> int:
	return 1 + lvl("window")


# склад кусками (v0.21): задняя стена и ниши слева/справа
const WING_W := 2.6  # ширина ниши
const WING_FRONT := -3.55  # ниша начинается за доской объявлений и порталом


func wh_back() -> float:
	return [-5.6, -8.3, -11.0][int(clamp(lvl("expand"), 0, 2))]


func wh_left() -> float:
	return -7.0 - (WING_W if lvl("wing_l") > 0 else 0.0)


func wh_right() -> float:
	return 7.0 + (WING_W if lvl("wing_r") > 0 else 0.0)


# сколько стеллажей помещается: 2 + по одному за каждый кусок
func shelf_cap() -> int:
	return 2 + lvl("expand") + lvl("wing_l") + lvl("wing_r")


func shelves() -> int:
	return int(min(1 + lvl("shelf"), shelf_cap()))


func buy(id: String) -> bool:
	var p := price(id)
	if p < 0 or bank < p or blocked(id) != "":
		return false
	bank -= p
	upgrades[id] = bought(id) + 1
	save_game()
	return true


func quota_on() -> bool:
	return mode == "career" and not is_tut() and not career_done


# смена, в конце которой платим ближайшую дань
func quota_day() -> int:
	var d := max(1, day)
	return int(ceil(float(d) / QUOTA_EVERY)) * QUOTA_EVERY


func quota_due() -> int:
	var di := int(clamp((quota_day() - 1) / 5, 0, QUOTA.size() - 1))
	return QUOTA[di] + quota_debt


func customers_total() -> int:
	if mode == "chaos":
		return 24
	if is_tut():
		return 3  # обучение: два честных клиента и мошенник
	# с каждым днём клиентов больше, а смена всегда 9:00–21:00 — значит, идут чаще
	# v0.27: поздние смены заметно плотнее (к 30-й ~40 клиентов, а не ~23)
	# v0.31: база растёт без потолка (быстрее в первые смены), плюс случайный разброс ±2.
	# Разброс зависит от смены и слота, чтобы перезагрузка смены не меняла число
	var d := max(1, day)
	# 0.32.1: игрок просил плотнее с самого начала: ~8 в 1-ю, ~21 к 10-й, ~37 к 20-й, ~57 к 30-й
	var base: float = 8.0 + (d - 1) * 1.4 + max(0, d - 12) * 0.5
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%d:%d" % [slot, d, bank])
	var n := int(round(base)) + rng.randi_range(-2, 2 + d / 8) + 3 * (windows() - 1)
	n = max(5, n)
	if event == "rush":
		n += 4
	return n


func max_at_once() -> int:
	return windows()


func patience() -> float:
	if mode == "chaos":
		return 32.0  # хаос: суета от посылок, а не от нервных клиентов
	var p: float = max(22.0, 50.0 - day * 4.0) * (1.0 + 0.2 * lvl("patience"))
	if event == "rush":
		p *= 0.8
	return p


func carry_capacity() -> int:
	return 1 + lvl("cart")


func roll_event() -> void:
	event = ""
	if mode == "chaos" or is_boss_day():
		return
	var fav: String = district()["event"]
	if day >= 2 and randf() < 0.55:
		event = ["blackout", "rush", "inspector"][randi() % 3]
		if fav != "" and randf() < 0.4:
			event = fav


func new_game(p_hardcore := false) -> void:
	hardcore = p_hardcore
	tampered = false  # новая карьера — честный лист
	var dck := Directory.new()
	if dck.file_exists(save_path() + ".ckpt"):
		dck.remove(save_path() + ".ckpt")
	day = 0  # смена 0 — обучение
	bank = 0
	upgrades = {}
	seen_kinds = []
	tutorial_done = false
	event = ""
	mode = "career"
	rep = 50
	tokens = 0
	quota_debt = 0
	quota_miss = 0
	token_parts = 0
	decor = {}
	record = ""
	tasks = []
	tasks_day = 0
	career_done = false
	decor_pos = {}
	shelf_pos = {}
	letter_colors = {}
	last_reviews = []


# можно ли засчитывать достижения и рекорды: без модов, меняющих игру, и без правки сейва
func records_ok() -> bool:
	return not tampered and not Mods.affects_play()


func save_path(i := 0) -> String:
	if i <= 0:
		i = slot
	return SAVE_PATH if i == 1 else "user://save_%d.json" % i


func has_save(i := 0) -> bool:
	return File.new().file_exists(save_path(i))


# короткая сводка слота для меню: {} — пусто
func slot_info(i: int) -> Dictionary:
	var f := File.new()
	if not f.file_exists(save_path(i)) or f.open(save_path(i), File.READ) != OK:
		return {}
	var raw := f.get_as_text()
	f.close()
	var cut := raw.rfind("\n#")
	var d = parse_json(raw.substr(0, cut) if cut >= 0 else raw)
	return d if typeof(d) == TYPE_DICTIONARY else {}


func slot_text(i: int) -> String:
	var d := slot_info(i)
	if d.empty():
		return tr("Слот %d — пусто") % i
	var t: String = tr("Слот %d — смена %d, %d монет") % [i, int(d.get("day", 1)), int(d.get("bank", 0))]
	if int(d.get("day", 1)) == 0:
		t = tr("Слот %d — обучение") % i
	if bool(d.get("hardcore", false)):
		t += ", " + tr("хардкор")
	if bool(d.get("career_done", false)):
		t += ", " + tr("пройдена")
	return t


# хаос открывается после полного прохождения карьеры (в любом слоте)
func chaos_unlocked() -> bool:
	if career_done or chaos_best > 0:
		return true
	for i in range(1, SLOTS + 1):
		if bool(slot_info(i).get("career_done", false)):
			return true
	return false


func delete_slot(i: int) -> void:
	var d := Directory.new()
	if d.file_exists(save_path(i)):
		d.remove(save_path(i))


func save_game() -> void:
	if Net.active and not Net.is_host:
		return  # в гостях у хоста свой сейв не трогаем
	if mode == "chaos" or tut_replay:
		return  # хаос и повтор обучения не трогают карьеру
	var f := File.new()
	if f.open(save_path(), File.WRITE) != OK:
		return
	var txt := to_json({"day": day, "bank": bank, "upgrades": upgrades,
		"seen_kinds": seen_kinds, "tutorial_done": tutorial_done, "rep": rep, "tokens": tokens, "token_parts": token_parts, "quota_debt": quota_debt, "quota_miss": quota_miss,
		"decor": decor, "record": record, "tasks": tasks, "tasks_day": tasks_day,
		"career_done": career_done, "chaos_best": chaos_best, "decor_pos": decor_pos,
		"shelf_pos": shelf_pos, "letter_colors": letter_colors,
		"last_reviews": last_reviews, "hardcore": hardcore, "hc_best": hc_best, "tampered": tampered, "v16": true, "v21": true})
	# подпись в конце файла: если сейв подправят руками, игра заметит (и ничего не сломает)
	f.store_string(txt + "\n#" + (txt + SAVE_SALT).sha256_text())
	f.close()


# 0.32: копия сейва в начале смены перед данью (переиграть, если дань не собрал третий раз)
func save_checkpoint() -> void:
	var d := Directory.new()
	if d.file_exists(save_path()):
		d.copy(save_path(), save_path() + ".ckpt")


func restore_checkpoint() -> bool:
	var d := Directory.new()
	if not d.file_exists(save_path() + ".ckpt"):
		return false
	d.copy(save_path() + ".ckpt", save_path())
	return load_game()


func load_game() -> bool:
	var f := File.new()
	if not f.file_exists(save_path()) or f.open(save_path(), File.READ) != OK:
		return false
	var raw := f.get_as_text()
	f.close()
	var txt := raw
	var sig := ""
	var cut := raw.rfind("\n#")
	if cut >= 0:
		txt = raw.substr(0, cut)
		sig = raw.substr(cut + 2).strip_edges()
	var d = parse_json(txt)
	if typeof(d) != TYPE_DICTIONARY:
		return false
	tampered = bool(d.get("tampered", false))
	if sig != "" and sig != (txt + SAVE_SALT).sha256_text():
		tampered = true
	elif sig == "" and bool(d.get("tampered", null) != null):
		tampered = true  # подписанный раньше сейв без подписи: подпись стёрли
	day = int(d.get("day", 1))
	bank = int(d.get("bank", 0))
	upgrades = d.get("upgrades", {})
	seen_kinds = d.get("seen_kinds", [])
	tutorial_done = bool(d.get("tutorial_done", false))
	rep = int(d.get("rep", 50))
	tokens = int(d.get("tokens", 0))
	quota_debt = int(d.get("quota_debt", 0))
	quota_miss = int(d.get("quota_miss", 0))
	token_parts = int(d.get("token_parts", 0))
	decor = d.get("decor", {})
	record = str(d.get("record", ""))
	tasks = d.get("tasks", [])
	tasks_day = int(d.get("tasks_day", 0))
	career_done = bool(d.get("career_done", false))
	chaos_best = int(d.get("chaos_best", 0))
	decor_pos = d.get("decor_pos", {})
	shelf_pos = d.get("shelf_pos", {})
	letter_colors = d.get("letter_colors", {})
	last_reviews = d.get("last_reviews", [])
	hardcore = bool(d.get("hardcore", false))
	hc_best = int(d.get("hc_best", 0))
	if not d.has("v21") and int(upgrades.get("expand", 0)) == 1:
		upgrades["expand"] = 2  # «снести стену» = оба шага назад
	if not d.has("v16") and (day > 1 or tutorial_done):
		upgrades["letters"] = 1  # буквы стали улучшением в 0.16: старым сейвам — даром
	mode = "career"
	return true
