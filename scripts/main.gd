extends Spatial
# Пункт выдачи: прототип (Godot 3.6, GLES2). Мир строится кодом, арт из art_src (tools/import_art.py).

const Parcel = preload("res://scripts/parcel.gd")
const Player = preload("res://scripts/player.gd")
const Customer = preload("res://scripts/customer.gd")

# Номера и виды совпадают с tools/box_codes.json и текстурами assets/boxes/box_XX.png
const CODES := ["В-20", "Г-84", "А-10", "М-69", "А-47", "Д-08", "Д-28", "А-12", "Г-54", "А-31", "А-71", "Г-08",
	"М-73", "А-29", "К-81", "Д-75", "Г-07", "Б-06", "Д-18", "В-54", "Б-70", "А-74", "В-72", "М-88",
	"Г-72", "М-60", "Г-66", "М-76", "Б-24", "М-66", "Г-81", "Д-24", "А-58", "В-19", "А-69", "М-89",
	"Б-41", "К-37"]
const BOX_TYPES := ["cursed", "cursed", "cursed", "cursed", "explosive", "explosive", "explosive", "heavy", "heavy",
	"heavy", "gift", "gift", "gift", "fragile", "fragile", "fragile", "normal", "normal",
	"normal", "normal", "normal", "normal", "normal", "normal", "mimic", "mimic", "timer",
	"timer", "chest", "chest", "frozen", "frozen", "living", "living", "normal", "normal", "teleport", "teleport"]
const KINDS := {
	"witch": ["Ведьма", ["Котёл пришёл? %s", "Мне зелья, номер %s", "Метла, заказ %s"]],
	"orc": ["Орк", ["ОРК ЗАБРАТЬ %s!", "Топор. %s. Быстро.", "Где %s?! Я ждать!"]],
	"skeleton": ["Скелет", ["Кхе... заказ %s", "Мне кости... то есть %s", "Номер %s, я не спешу"]],
	"goblin": ["Гоблин", ["Хи-хи, %s мой!", "Дай %s, дай-дай!", "Заказ %s, без вскрытия!"]],
	"vampire": ["Вампир", ["Прошу, без света... %s", "Посылка %s. Я подожду в тени", "Номер %s, и выключите лампу"]],
	"dragon": ["Дракончик", ["Р-р-р! %s мой!", "Мама сказала забрать %s", "%s! Быстро, а то подожгу!"]],
	"ghost": ["Призрак", ["Ууу... посылка %s...", "Я тут с 1847 года жду %s", "%s... ууу... пожалуйста"]],
	"dwarf": ["Гном", ["Курьер я, но %s заберу сам", "Номер %s, борода не ждёт!", "Где мой %s? Тащи!"]],
	"thief": ["Вор", ["Посылочка %s... моя, честно", "Э-э, %s. Быстренько", "Мне %s, я тут постою"]],
	"king": ["Король", ["КОРОЛЮ — %s! Немедля!", "Мы требуем %s!", "%s. Король ждать не привык!"]],
	"troll": ["Тролль-малыш", ["Хочу %s! ХОЧУ!", "Мама дала чек: %s", "%s! А это что за кнопка?"]],
	"werewolf": ["Оборотень", ["Добрый день, я человек. %s", "Посылка %s. Ауу... то есть, алло", "Мой заказ %s, я точно не волк"]],
	"giant": ["Ледяной великан", ["МНЕ %s. ХОЛОДНЫЙ.", "%s... НЕ РАСТОПИ.", "ВЕЛИКАН ЗАБРАТЬ %s"]],
	"maga": ["Мага", ["Я за посылкой от Королевы Мышей. %s — розовая, с ушками, пищит!",
		"Couldn't take the box out!.. Шучу. Мне %s", "Рошка или картошка? А пока дай %s",
		"Полки по буквам? Я же говорил! Мне %s", "Пи-пи! Это не я пищу, это %s у тебя на складе",
		"Маленькая, да удаленькая, как наша Королева. Заказ %s"]],
	# v0.26: свои клиенты районов (листы 88-102) и приспешники босса (лист 103).
	# Приходят, только если их картинки уже нарезаны (см. has_art)
	"farmer": ["Фермер", ["Курочка клюёт, а я за %s", "Мне %s, пока коровы не разбежались", "Семена пришли? Номер %s"]],
	"granny": ["Бабка-травница", ["Внучек, мне посылочку %s", "Не торопись, милок. %s", "Травки мои, номер %s"]],
	"bard": ["Бард", ["О, посылка %s, о-о-о!", "Новые струны, %s. Спою за скидку!", "Балладу о %s сложу потом"]],
	"miller": ["Мельник", ["Мука не ждёт! %s", "Жернова мои, номер %s", "Отряхнусь потом. Мне %s"]],
	"shepherd": ["Пастушка", ["Бе-е! Это не я, это ягнёнок. %s", "Колокольчик для овечки, %s", "Мне %s, стадо одно в поле"]],
	"frogprince": ["Лягушачий принц", ["Ква. Королевский заказ %s", "Поцелуи не нужны, нужен %s", "Мой %s, ква-ква!"]],
	"kikimora": ["Кикимора", ["Хи-хи, тина пришла? %s", "Мне %s, а то утащу кого", "Болотный заказ %s"]],
	"shroom": ["Грибник", ["Мне... %s... я посплю пока", "Споры не трогай. %s", "Номер %s, во влажном месте"]],
	"leshy": ["Леший", ["Лес шумит... отдай %s", "Заблудилась посылка %s?", "Мне %s. Корни ждут"]],
	"lizard": ["Ящер-торговец", ["Сс-сделка! Заказ %s", "За %s заплачу чешуйкой", "Товар %s, ссс... быстро"]],
	"mummy": ["Мумия", ["Мм-мф... %s", "Бинты новые, номер %s", "Три тысячи лет ждал %s"]],
	"necro": ["Некромант", ["Мне %s. Для учёбы, честно", "Свечи и черепок, %s", "Восстань, посылка %s!"]],
	"undertaker": ["Гробовщик", ["Мерки снял... шучу. %s", "Спешить некуда. %s", "Лопату заказывал, %s"]],
	"banshee": ["Баньши", ["А-а-а-а! %s! А-а-а!", "Тише... мне %s", "Я плачу не от горя, а за %s"]],
	"zombie": ["Зомби", ["Мо-о-озги... то есть %s", "Мне %s. И ботинок, если есть", "Ы-ы... %s"]],
	"knight": ["Рыцарь", ["Во имя короля, %s!", "Новый щит, номер %s", "Подайте %s, сударь!"]],
	"princess": ["Принцесса", ["Фи, как тут пыльно. %s", "Папа сказал, %s срочно!", "Мне %s. Розовую, надеюсь?"]],
	"jester": ["Шут", ["Тук-тук! Кто там? %s!", "Дзынь-дзынь! Мне %s", "Посылка %s — лучшая шутка дня"]],
	"wizard": ["Придворный маг", ["Хм, магия подсказывает: %s", "Кристалл треснул, нужен %s", "Номер %s. Бороду не прищеми"]],
	"guard": ["Стражник", ["По службе. %s", "Смена кончается, давай %s", "Алебарда не для красоты. %s"]],
	"yeti": ["Йети", ["Уф-уф! %s!", "Мне %s. Обниму за скорость!", "Шарфик новый, номер %s"]],
	"snowman": ["Снеговик", ["Быстрее, я таю! %s", "Морковку прислали? %s", "Хоп-хоп, заказ %s"]],
	"icewitch": ["Ледяная колдунья", ["Холодно? Это я. %s", "Мне %s. Не заморозь руки", "Сосулька к сосульке. %s"]],
	"polarbear": ["Полярный медведь", ["Здрасьте! Я с севера, за %s", "Свитер от бабушки, %s", "Мне %s, и рыбки бы"]],
	"berserker": ["Берсерк", ["ДАЙ %s! ДАЙ!", "Топор точить, номер %s", "%s. А потом в бой!"]],
	"cultist": ["Культист", ["Великий ждёт %s...", "Свечи для ритуала, %s", "Шш... мне %s"]],
	"imp": ["Бесёнок", ["Хе-хе! Мне %s, живо!", "Шеф велел забрать %s", "%s! А что тут горит?"]],
	"darkknight": ["Тёмный рыцарь", ["...%s.", "Тьма требует %s", "Не заставляй меня ждать. %s"]],
	"gargoyle": ["Горгулья", ["Я сто лет сидел на крыше. %s", "Каменный заказ %s", "Хрр... %s"]],
	"puppet": ["Марионетка", ["Мне... велели... взять... %s", "Ниточки путаются. %s", "Хи. Хи. %s"]],
	"minion_a": ["Курьер Почтмейстера", ["Шеф велел: %s! Быстро!", "Хе-хе-хе, %s", "Тёмная почта, заказ %s"]],
	"minion_b": ["Носильщик Почтмейстера", ["Тяжело... давай %s", "Мешок не резиновый. %s", "Хрусть. Ой. %s"]],
}
const SLOTS := [-3.0, 0.0, 3.0]  # места у стойки
const KIND_HINTS := {
	"maga": "Секретный гость! Его посылка М-01 розовая, с ушками и прячется на складе. Ищи по писку.",
	"orc": "Орк уважает сильный бросок. Попадёшь в лицо — он только рад!",
	"vampire": "Вампир не любит свет. Сбей коробкой фонарь над стойкой!",
	"skeleton": "Скелет никуда не спешит: ждёт дольше всех.",
	"ghost": "Призрак ждёт вечно, но платит мало. Коробки пролетают сквозь него.",
	"dwarf": "Гном ловит свою посылку на лету. Кидай смело!",
	"goblin": "Гоблин торгуется: быстро отдашь — даст сверху, долго — потребует скидку.",
	"witch": "Ведьма обожает проклятые посылки: за них доплачивает.",
	"dragon": "Дракончик нетерпеливый: заждётся — подпалит стойку!",
	"granny": "Бабка-травница никуда не спешит: ждёт долго.",
	"undertaker": "Гробовщику спешить некуда: ждёт долго.",
	"shroom": "Грибник дремлет в очереди: ждёт дольше всех на болоте.",
	"princess": "Принцесса капризная: терпения совсем мало!",
	"snowman": "Снеговик тает: обслужи его побыстрее!",
	"berserker": "Берсерк вспыльчивый: долго ждать не станет.",
}
const PATIENCE_MULT := {"maga": 2.5, "skeleton": 1.4, "ghost": 1.8, "king": 0.7, "troll": 0.8, "giant": 1.2,
	"granny": 1.5, "undertaker": 1.5, "mummy": 1.4, "shroom": 1.6, "princess": 0.65, "snowman": 0.75, "berserker": 0.8}
# v0.26: по 5 своих клиентов на район (по номеру района), они ходят только там
const DISTRICT_KINDS := [["farmer", "granny", "bard", "miller", "shepherd"],
	["frogprince", "kikimora", "shroom", "leshy", "lizard"],
	["mummy", "necro", "undertaker", "banshee", "zombie"],
	["knight", "princess", "jester", "wizard", "guard"],
	["yeti", "snowman", "icewitch", "polarbear", "berserker"],
	["cultist", "imp", "darkknight", "gargoyle", "puppet"]]
const EVENTS := {
	"blackout": "СВЕТ ВЫРУБИЛИ! Ищи с фонариком. Вампиры в восторге.",
	"rush": "ЧЁРНАЯ ПЯТНИЦА! Толпа клиентов, мало терпения, но платят в 1.5 раза больше.",
	"inspector": "ИНСПЕКТОР! Удар в лицо -15. Смена без злых клиентов и ударов: +50.",
}
const DOOR := Vector3(5.2, 0, 4.2)
const LETTERS := ["А", "Б", "В", "Г", "Д", "К", "М"]
const LETTER_ORDER := [0, 3, 6, 4, 2, 1, 5]  # в каком порядке буквы появляются: А, Г, М, Д, В, Б, К
const LETTER_COLORS := [Color(0.85, 0.2, 0.15), Color(0.95, 0.55, 0.1), Color(0.2, 0.5, 0.95), Color(0.2, 0.7, 0.25),
	Color(0.65, 0.3, 0.85), Color(0.95, 0.85, 0.2), Color(0.1, 0.75, 0.75)]
const SHELF_POS := [Vector3(-4, 0, -4), Vector3(4, 0, -4), Vector3(-4, 0, -7.5), Vector3(4, 0, -7.5)]
const OPEN_SLOTS := [[1], [0, 1], [0, 1, 2]]
const PORTAL := Vector3(-6.8, 1.3, -2.4)
const FREEZER := Vector3(6.3, 0, -2.2)
const NPC = preload("res://scripts/npc.gd")
const COW_IDX := 32  # «живая» посылка, которая в коопе становится коровой
const PAY := {"chest": 8, "mimic": 6, "living": 4, "frozen": 7, "heavy": 4, "gift": 7, "cow": 18}  # v0.31: ~0.7 от прежнего
const Career = preload("res://scripts/career.gd")
const UiTheme = preload("res://scripts/ui_theme.gd")
const SAFE := Vector3(6.45, 0, -3.45)  # у правой стены за ларём, проход у стойки свободен
const CAGE := Vector3(-6.48, 0, -3.25)  # у левой стены между лентой портала и стеллажом

var mats := {}
var parcels := []
var shelf_slots := []
var shelf_units := []  # стеллажи: центр и все их узлы (чтобы двигать целиком)
var rail_mats := {}  # буква -> материал кромки (перекраска)
var carry_kind := ""  # что несём: floor / surface / shelf
var carry_from := Vector3.ZERO
var carry_ok := false
var carry_shelf := -1
var carry_from_rot := 0  # поворот стеллажа до того, как взяли (для отмены)
var carry_net_t := 0.0  # кооп: как часто слать напарникам, где сейчас переносимое
var carry_parcels := []
var carry_marker: MeshInstance
var money := 0
var served := 0
var failed := 0
var spawned := 0
# v0.19: смена идёт по часам 9:00–21:00 (в карьере). Клиенты приходят по расписанию и встают в очередь
const SHIFT_SEC := 360.0  # реальных секунд на смену: 30 с на игровой час
const QUEUE_MAX := 5
var shift_t := 0.0
var next_spawn := 0.0
var spawn_gap := 30.0
var burst_left := 0  # сколько ещё клиентов придут подряд (наплыв)
var queue := []  # клиенты в очереди у окна (по порядку)
var queue_n := 0  # длина очереди для HUD (у гостя приходит от хоста)
var customers := []
var total_customers := 8
var shift_over := false
var evening := false
var pause_coop_btn: Button
var coop_host_panel: PanelContainer
var coop_host_status: Label
var coop_host_start: Button
var coop_host_invite: Button
var players_panel: PanelContainer
var players_label: Label  # после смены: ходим по пункту, утро — через раскладушку
var player
var counter_area: Area

var font_big: DynamicFont
var font_small: DynamicFont
var hud_stats: Label
var hud_hint: Label
var hud_order: Label
var hud_center: Label
var hud_bubbles := []
var hide_nicks := false  # съёмка трейлера: без ников над игроками
var hud_meters := []  # шкалы терпения под репликами (рамка, заливка, рожица)
var hud_event: Label
var hud_tut: Label
var hud_help: Label
var cat  # кот на стойке (scripts/cat.gd)
const HATCH_W := 1.3
var hatch: StaticBody
var hatch_wall: StaticBody
var hatch_flap: MeshInstance
var returns  # стол возвратов (scripts/returns.gd)
var extras  # кофемашина, камера, лежанка (scripts/extras.gd)
var story  # письма владельца (scripts/story.gd)
var rare  # редкие события смены (scripts/rare.gd)
var _pad_was := false
var pause_panel: PanelContainer
var shop_panel: PanelContainer
var shop_box: VBoxContainer
var end_buttons: HBoxContainer
var lanterns := []  # [sprite, light, off_timer]
var lamps := []
var flashlight: SpotLight
var hits := 0
var tut_step := -1  # 0-3 обучение в смене; 10 — «пункт закрыт», 11 — новый день
var tut_arrow: Sprite3D
var mirror
var bell_rings := []  # время последних звонков (пасхалка)
var maga_parcel = null
var maga_c = null
var maga_pending := false
var _squeak_t := 0.0
var hud_power: Label
var power_meter: Control  # шкала силы броска из листа 79 (если картинок нет — старая текстовая)
var power_fill: Control
var power_mark: TextureRect
var power_icon: TextureRect
var power_icons := []
var power_slot := Vector3()  # x, y прорези в рамке и её ширина
var hud_panel: PanelContainer
var hud_panel_text: Label
var _flash_id := 0
var shelves := []  # [{pos, slots, letters}]
var incoming := []  # посылки, которые ещё придут через портал
var portal_sprite: Sprite3D
var portal_open_t := 0.0
var portal_light: OmniLight
var conv_mat: SpatialMaterial
var belt_area: Area
var lever: Sprite3D
var lever_cd := 0.0
var alarm_bell: Sprite3D
var avatars := {}  # id игрока -> узел аватара
var remote_hold := {}  # (хост) id -> коробки в руках у этого игрока
var _net_t := 0.0
var _net_alive_t := 0.0
var wave2_done := false
var freezer_area: Area
var lid_pivot: Spatial
var lid_open := false
var golem = null
var golem_rest := 0.0  # голем поймал вора и отдыхает: следующего ловить тебе
const GOLEM_POST := Vector3(6.05, 0, 4.2)  # в углу у двери, не на пути клиентов
const GOLEM_REST := [180.0, 150.0, 120.0, 90.0, 60.0]  # отдых по уровням улучшения: 3:00 → 1:00
var helper = null
var credits_pending := false  # 0.29: после победы над боссом показать титры
var helper_cd := 15.0
var kick_buttons := {}
var stats := {}  # счётчики смены: задания и книга жалоб
var streak := 0
var hud_tasks: Label
var hud_panel_side: Label
var boss = null
var boss_left := 0
var boss_phase := 0  # 1 — первая посылка, 2 — приспешники, 3 — финальные посылки на время
var minions_left := 0
var minion_mode := false
# 0.31: характер клиента (не у всех)
const TRAITS := {"hurry": "торопыга", "chatty": "болтун", "stingy": "скряга", "clumsy": "растяпа"}
const TRAIT_LINES := {"hurry": "Быстрее, я спешу!", "chatty": "Ой, а вы слышали, что вчера на рынке...",
	"stingy": "Надеюсь, доставка бесплатная?", "clumsy": "Ой, номер забыл... Он на чеке!"}
const MINION_KINDS := ["skeleton", "ghost", "vampire", "werewolf", "thief"]
var safe_code := [0, 0, 0]
var safe_digits := []  # Sprite3D колёсиков
var safe_door: Spatial
var cage_area: Area
var cage_root: Spatial
var safe_root: Spatial
var vinyl_disc: Spatial
var chaos_t := 6.0
var chaos_over := false
var no_day_inc := false
var is_open := false
var admin = null  # меню отладки (F10), только в debug-сборке или с --admin
var fun  # кооп/стрим-фишки (scripts/fun.gd)
var movables := []
var carrying = null  # декор в руках (режим «закрыто»)
var ui_block := false
var board_open := false
var sign_spr: Sprite3D
var structural_bought := false
var deliveries := 0
var pile := []
var shop_sort := "def"  # def / name / price
var shop_hide_bought := false
var shop_tab := "up"


func _ready() -> void:
	# HUD (реплики над головами) считаем последним, когда камера уже сдвинута в этом кадре,
	# иначе подписи отстают на кадр и дрожат
	process_priority = 100
	add_child(EscCatcher.new(self))
	if Net.active:
		seed(Net.seed_value)  # у всех одинаковый склад
	else:
		randomize()
	if "--allup" in OS.get_cmdline_args():
		for id in Game.UPGRADES:
			Game.upgrades[id] = Game.UPGRADES[id][2]
	for a in OS.get_cmdline_args():
		if a.begins_with("--up="):  # тест: --up=expand:1,wing_l:1,shelf:3
			Game.upgrades = {}
			for kv in a.substr(5).split(","):
				var pr: PoolStringArray = kv.split(":")
				Game.upgrades[pr[0]] = int(pr[1])
		if a.begins_with("--day="):
			Game.day = int(a.substr(6))
		if a.begins_with("--event="):
			Game.event = a.substr(8)
		if a == "--tut":
			Game.tutorial_done = false
		if a == "--newtut" and not Engine.has_meta("tuttest"):
			Game.new_game()
			Game.phase = "closed"
		if a == "--decor":
			for id in Career.DECOR:
				Game.decor[id] = true
			Game.record = "rec_jazz"
		if a.begins_with("--record="):
			Game.record = a.substr(9)
		if a == "--chaos":
			Game.start_chaos()
		if a == "--closed":
			Game.phase = "closed"
		if a.begins_with("--bank="):
			Game.bank = int(a.substr(7))
		if a.begins_with("--up="):  # для тестов: --up=window:2,shelf:3
			for kv in a.substr(5).split(","):
				var parts: PoolStringArray = kv.split(":")
				Game.upgrades[parts[0]] = int(parts[1])
	if Game.phase != "open":
		Game.card = ""
	total_customers = Game.customers_total()
	if clock_mode():
		# 0.32.4: по часам клиентов не считаем заранее — идут до 21:00, всё чаще (см. _spawn_gap_now)
		total_customers = OPEN_END
	_setup_input()
	_make_env()
	_build_room()
	_build_shelves()
	_build_portal()
	_build_freezer()
	_build_safe()
	_build_cage()
	_setup_minigame()
	_build_decor()
	_build_windows()
	_spawn_parcels()
	_build_hud()

	player = Player.new()
	player.translation = Vector3(0, 0.05, -2.0)
	add_child(player)
	player.connect("look_changed", self, "_on_look_changed")
	fun = load("res://scripts/fun.gd").new()
	add_child(fun)
	fun.setup(self)
	returns = load("res://scripts/returns.gd").new()
	returns.name = "Returns"
	add_child(returns)
	returns.setup(self)
	for a in OS.get_cmdline_args():
		if a.begins_with("--upg="):  # тесты: включить улучшения (--upg=coffee,camera или camera:3)
			for u in a.substr(6).split(","):
				var uu: PoolStringArray = u.split(":")
				Game.upgrades[uu[0]] = int(uu[1]) if uu.size() > 1 else 1
		if a.begins_with("--decor="):  # тесты: декор (--decor=lamp,barrel)
			for d in a.substr(8).split(","):
				Game.decor[d] = true
	extras = load("res://scripts/extras.gd").new()
	add_child(extras)
	extras.setup(self)
	story = load("res://scripts/story.gd").new()
	add_child(story)
	story.setup(self)
	rare = load("res://scripts/rare.gd").new()
	rare.name = "Rare"  # одно имя у хоста и гостей, чтобы ходили rpc
	add_child(rare)
	rare.setup(self)
	var adm_s = load("res://scripts/admin.gd")
	if adm_s.allowed():
		admin = adm_s.new()
		admin.setup(self)
		add_child(admin)
		if "--shotadmin" in OS.get_cmdline_args():
			_admintest()

	_play_music()
	Sfx.set_ambient(true)
	if Game.mode == "career" and Game.tasks_day != Game.day and not Game.is_tut():
		Game.tasks = Career.pick_tasks(Game.day, Game.lvl("freezer") > 0, Game.letters_on())
		Game.tasks_day = Game.day
	if Game.mode == "chaos":
		Game.tasks = []
	if Game.event == "blackout":
		_blackout()
	_build_helpers()
	if net_client():
		for p in parcels:
			p.mode = RigidBody.MODE_KINEMATIC
	if Game.mode == "chaos":
		Game.phase = "open"
	elif Net.active:
		Game.phase = Net.coop_phase  # кооп: сначала «закрыто», хост переставляет декор, все видят
	_build_closed_props()
	_build_mirror()
	if Game.phase == "closed":
		_enter_closed()
	else:
		_begin_shift()
	Mods.on_level(self)
	if net_client():
		rpc_id(1, "net_mods", Mods.signature())  # сверяем моды с хостом
	if Game.tampered and Game.mode == "career" and not Game.has_meta("tamper_told"):
		Game.set_meta("tamper_told", true)
		_flash(tr("Дракон Златочешуй листает книгу учёта: «Хм, цифры какие-то подозрительные...»\nСейв правили вручную: играть можно, но достижения и рекорды выключены."), 6.0)
	if Net.active:
		hud_event.text = (tr("ХОСТ") if Net.is_host else tr("КООП")) + tr(": игроков %d") % (Net.peers.size() + 1)
		_send_look_later()
		_hook_net_peers()

	if Game.has_meta("respawn"):
		var rs: Array = Game.get_meta("respawn")
		Game.remove_meta("respawn")
		player.global_transform.origin = rs[0]
		player.rotation.y = rs[1]
		player.cam.rotation.x = rs[2]
	if Settings.reopen_settings:
		Settings.reopen_settings = false
		call_deferred("_reopen_settings")
	if "--shot" in OS.get_cmdline_args():
		_screenshot_mode()
	if "--rejointest" in OS.get_cmdline_args():
		_rejoin_test()
	if "--cooptest" in OS.get_cmdline_args():
		_coop_test()
	if "--ordertest" in OS.get_cmdline_args():
		_order_test()
	if "--quotatest" in OS.get_cmdline_args():
		_quota_test()
	if "--countertest" in OS.get_cmdline_args():
		_counter_test()
	if "--flowtest" in OS.get_cmdline_args():
		_flow_test()
	if "--shelfcoop" in OS.get_cmdline_args():
		_shelf_coop_test()
	if "--painttest" in OS.get_cmdline_args():
		_paint_test()
	if "--uicheck" in OS.get_cmdline_args():
		_ui_check()
	if "--raretest29" in OS.get_cmdline_args():
		_rare_coop_test()
	if "--cagetest29" in OS.get_cmdline_args():
		_cage_test29()
	if "--hctest" in OS.get_cmdline_args():
		_hc_test()
	if "--cattest" in OS.get_cmdline_args():
		_cat_test()
	if "--rettest" in OS.get_cmdline_args():
		_ret_test()
	if "--cardtest" in OS.get_cmdline_args():
		_card_test()
	if "--mgtest" in OS.get_cmdline_args():
		_mg_test()
	if "--glowtest" in OS.get_cmdline_args():
		_glow_test()
	if "--shametest" in OS.get_cmdline_args():
		_shame_test()
	if "--traittest" in OS.get_cmdline_args():
		_trait_test()
	if "--uptest" in OS.get_cmdline_args():
		_up_test()
	if "--storytest" in OS.get_cmdline_args():
		_story_test()
	for a in OS.get_cmdline_args():
		if a.begins_with("--rare=") and not "--raretest29" in OS.get_cmdline_args():
			_rare_test(a.substr(7))
	for a in OS.get_cmdline_args():
		if a.begins_with("--showcase="):
			var sc = load("res://scripts/showcase.gd").new()
			add_child(sc)
			sc.run(self, a.substr(11))
	if "--test2" in OS.get_cmdline_args():
		_test2()
	if "--test3" in OS.get_cmdline_args():
		_test3()
	if "--test4" in OS.get_cmdline_args():
		_test4()
	if "--test5" in OS.get_cmdline_args():
		_test5()
	if "--test6" in OS.get_cmdline_args():
		_test6()
	if "--shotsafe" in OS.get_cmdline_args():
		_safetest()
	if "--shot29" in OS.get_cmdline_args():
		_test29()
	if "--shotcredits" in OS.get_cmdline_args():
		_creditstest()
	if "--test7" in OS.get_cmdline_args():
		_test7()
	if "--test8" in OS.get_cmdline_args():
		_test8()
	if "--test9" in OS.get_cmdline_args():
		_test9()
	if "--test10" in OS.get_cmdline_args():
		_test10()
	if "--test11" in OS.get_cmdline_args():
		_test11()
	if "--relangtest" in OS.get_cmdline_args():
		_relangtest()
	if "--shelftest" in OS.get_cmdline_args():
		_shelftest()
	if "--decortest" in OS.get_cmdline_args():
		_decortest()
	if "--movetest" in OS.get_cmdline_args():
		_movetest()
	if "--presstest" in OS.get_cmdline_args():
		_presstest()
	if "--settingsshot" in OS.get_cmdline_args():
		_settings_shot()
	for a in OS.get_cmdline_args():
		if a.begins_with("--look="):
			_look_shots(a.substr(7))
	if "--shotlook" in OS.get_cmdline_args():
		_looktest()
	if "--mirrortest" in OS.get_cmdline_args():
		_mirrortest()
	if "--shotlow" in OS.get_cmdline_args():
		_lowtest()
	if "--bbcoop" in OS.get_cmdline_args():
		_bbcooptest()
	if "--shotcoffee" in OS.get_cmdline_args():
		_coffeetest()
	if "--shotboombox" in OS.get_cmdline_args():
		_boomboxtest()
	if "--shotthrow" in OS.get_cmdline_args():
		_throwtest()
	if "--shotpower" in OS.get_cmdline_args():
		_powertest()
	if "--shotwing" in OS.get_cmdline_args():
		_wingtest()
	if "--shotcoophost" in OS.get_cmdline_args():
		_coophosttest()
	if "--shottut" in OS.get_cmdline_args():
		_tuttest()
	if "--shotevening" in OS.get_cmdline_args():
		_eveningtest()
	if "--shothatch" in OS.get_cmdline_args():
		_hatchtest()
	if "--shotqueue" in OS.get_cmdline_args():
		_queuetest()
	if "--shotshop" in OS.get_cmdline_args():
		_shoptest()
	if "--shotfit" in OS.get_cmdline_args():
		_fittest()
	if "--shotfix" in OS.get_cmdline_args():
		_shotfix()
	if "--test13" in OS.get_cmdline_args():
		_test13()
	if "--test12" in OS.get_cmdline_args():
		_test12()


func pick(arr: Array):
	return arr[randi() % arr.size()]


# ---------------------------------------------------------------- input
func _setup_input() -> void:
	Settings.apply_keys()


# Esc закрывает любое открытое окно. Ловим раньше интерфейса и даже на паузе
# (ноутбук ставит игру на паузу, и обычный ввод сцены тогда не приходит)
class EscCatcher extends Node:
	var main
	func _init(m) -> void:
		main = m
		pause_mode = Node.PAUSE_MODE_PROCESS
	func _input(event: InputEvent) -> void:
		if event.is_action_pressed("ui_cancel") and main._esc():
			get_tree().set_input_as_handled()


func _esc() -> bool:
	if card_panel and is_instance_valid(card_panel):
		return true  # карточку надо выбрать
	if story and story.is_open():
		story.close()
		return true
	if mirror and mirror.is_open():
		mirror.close()
		return true
	if board_open:
		ui_click(null)
		return true
	if shop_panel.visible and not shift_over:
		_close_laptop()
		return true
	if carrying:
		_drop_carry(true)  # вернуть декор/стеллаж на место
		return true
	if coop_host_panel and coop_host_panel.visible:
		_coop_host_cancel()
		return true
	if pause_panel.visible and get_tree().paused:
		for ch in pause_panel.get_parent().get_children():
			if ch.has_method("_close") and ch.get_script() == preload("res://scripts/settings_panel.gd") and ch.visible:
				return false  # открыты настройки: их закроет сама панель
		_set_paused(false)
		return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	# 1–8: эмоция-облачко над головой (в коопе видят напарники)
	if event is InputEventKey and event.pressed and not event.echo and not get_tree().paused:
		var k: int = event.physical_scancode if event.physical_scancode != 0 else event.scancode
		if k >= KEY_1 and k <= KEY_8 and (not shift_over or evening):
			_emote(k - KEY_1 + 1)
			get_tree().set_input_as_handled()
			return
	if carrying and event.is_action_pressed("restart"):
		_rotate_carried()  # R — повернуть стеллаж поперёк / обратно, декор — на 90°
		return
	if event is InputEventKey and event.scancode == KEY_TAB and not event.echo and Net.active:
		_show_players(event.pressed)
		return
	if event.is_action_pressed("ui_cancel") and (not shift_over or evening):
		_set_paused(not get_tree().paused)
		return
	if not shift_over or shop_panel.visible or net_client():
		return
	if event.is_action_pressed("restart"):
		if evening or hc_fired or (hardcore_on() and not chaos_over):
			return
		if chaos_over:
			_open_shop()
		else:
			get_tree().reload_current_scene()
	elif event.is_action_pressed("shop"):
		_open_shop()


# ---------------------------------------------------------------- world
func tex(name: String, repeat := true) -> Texture:
	var t: Texture = load("res://assets/%s.png" % name)
	t.flags = Texture.FLAG_REPEAT if repeat else 0
	return t


func mat(name: String, scale := 1.0, col := Color(1, 1, 1)) -> SpatialMaterial:
	var key := "%s_%s_%s" % [name, scale, col]
	if mats.has(key):
		return mats[key]
	var m := SpatialMaterial.new()
	m.albedo_texture = tex(name)
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * scale
	m.albedo_color = col
	mats[key] = m
	return m


func solid(size: Vector3, pos: Vector3, m: Material, layer := 1) -> StaticBody:
	var b := StaticBody.new()
	b.translation = pos
	b.collision_layer = layer
	b.collision_mask = 0
	var cs := CollisionShape.new()
	var sh := BoxShape.new()
	sh.extents = size / 2.0
	cs.shape = sh
	b.add_child(cs)
	if m:
		var mi := MeshInstance.new()
		var cm := CubeMesh.new()
		cm.size = size
		mi.mesh = cm
		mi.material_override = m
		b.add_child(mi)
	add_child(b)
	return b


func deco(size: Vector3, pos: Vector3, m: Material) -> MeshInstance:
	var mi := MeshInstance.new()
	var cm := CubeMesh.new()
	cm.size = size
	mi.mesh = cm
	mi.material_override = m
	mi.translation = pos
	add_child(mi)
	return mi


func make_sign(name: String, pos: Vector3, rot_y: float, px := 0.008) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = tex("sign_" + name + ("_en" if Settings.latin() else ""), false)
	# на табличках мелкий текст: сглаживание и мипмапы, иначе буквы рябят при движении камеры
	s.texture.flags = Texture.FLAG_FILTER | Texture.FLAG_MIPMAPS
	s.pixel_size = px
	s.double_sided = false
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.translation = pos
	s.rotation.y = rot_y
	add_child(s)
	return s


func unshaded(col: Color) -> SpatialMaterial:
	var m := SpatialMaterial.new()
	m.flags_unshaded = true
	m.albedo_color = col
	return m


func _make_env() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.04, 0.05)
	env.ambient_light_color = Game.district()["amb"]
	env.ambient_light_energy = 0.45
	env.fog_enabled = true
	env.fog_color = Game.district()["fog"]
	env.background_color = Game.district()["fog"].darkened(0.5)
	env.fog_depth_begin = 3.0
	env.fog_depth_end = 16.0
	we.environment = env
	we.name = "WorldEnv"
	add_child(we)


func lamp(pos: Vector3, col: Color, energy := 1.6, rng := 7.0) -> OmniLight:
	var l := OmniLight.new()
	lamps.append(l)
	l.translation = pos
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	add_child(l)
	# светильник прижат к потолку: тёмный корпус + тёплая панель
	deco(Vector3(0.62, 0.05, 0.62), Vector3(pos.x, 3.175, pos.z), unshaded(Color(0.18, 0.13, 0.1)))
	deco(Vector3(0.46, 0.03, 0.46), Vector3(pos.x, 3.14, pos.z), unshaded(col.darkened(0.05)))
	return l


# текстура района, если она уже нарисована (env_wall_swamp и т.д.)
func _dtex(base: String) -> String:
	var suf: String = ["", "_swamp", "_crypt", "_castle", "_ice", "_lair"][Game.district_idx()]
	if suf != "" and ResourceLoader.exists("res://assets/%s%s.png" % [base, suf]):
		return base + suf
	return base


func _build_room() -> void:
	var wood := mat("env_wood", 0.8, Color(0.72, 0.6, 0.52))
	var fl_name := _dtex("env_floor")
	var wl_name := _dtex("env_wall")
	solid(Vector3(14, 0.2, 16), Vector3(0, -0.1, -3), mat(fl_name, 0.5))
	solid(Vector3(14, 0.2, 16), Vector3(0, 3.3, -3), mat("env_ceiling", 0.5, Color(0.7, 0.65, 0.65)))
	var wall := mat(wl_name, 0.5)
	solid(Vector3(14, 3.4, 0.2), Vector3(0, 1.6, -11), wall)
	solid(Vector3(14, 3.4, 0.2), Vector3(0, 1.6, 5), wall)
	# боковые стены: спереди всегда, в глубине — если там нет купленной ниши
	var wf: float = Game.WING_FRONT
	solid(Vector3(0.2, 3.4, 5 - wf), Vector3(-7, 1.6, (5 + wf) / 2.0), wall)
	solid(Vector3(0.2, 3.4, 5 - wf), Vector3(7, 1.6, (5 + wf) / 2.0), wall)
	for sd in [-1, 1]:
		var has_wing: bool = Game.lvl("wing_l" if sd < 0 else "wing_r") > 0
		if not has_wing:
			solid(Vector3(0.2, 3.4, wf + 11), Vector3(7 * sd, 1.6, (wf - 11) / 2.0), wall)
		else:
			_build_wing(sd, wall)

	# Стойка выдачи на всю ширину + невидимая стенка, чтобы игрок не перелез.
	# Справа откидная доска (v0.20): пока пункт закрыт, через неё можно выйти в зал
	var top_m := mat("env_wood", 0.8, Color(0.8, 0.68, 0.6))
	solid(Vector3(14 - HATCH_W, 0.95, 0.8), Vector3(-HATCH_W / 2.0, 0.475, 0), wood)
	solid(Vector3(14 - HATCH_W, 3.2, 0.1), Vector3(-HATCH_W / 2.0, 2.55, 0.45), null, 2)
	deco(Vector3(14 - HATCH_W, 0.05, 0.9), Vector3(-HATCH_W / 2.0, 0.975, 0), top_m)
	hatch = solid(Vector3(HATCH_W, 0.95, 0.8), Vector3(7 - HATCH_W / 2.0, 0.475, 0), wood)
	var ht := MeshInstance.new()
	var htm := CubeMesh.new()
	htm.size = Vector3(HATCH_W, 0.05, 0.9)
	ht.mesh = htm
	ht.material_override = top_m
	ht.translation = Vector3(0, 0.5, 0)
	hatch.add_child(ht)
	hatch_wall = solid(Vector3(HATCH_W, 3.2, 0.1), Vector3(7 - HATCH_W / 2.0, 2.55, 0.45), null, 2)
	# поднятая доска: стоит торчком у стены, когда проход открыт
	hatch_flap = deco(Vector3(0.06, 0.95, 0.8), Vector3(6.86, 1.45, 0), top_m)
	hatch_flap.visible = false

	counter_area = Area.new()
	counter_area.collision_layer = 0
	counter_area.collision_mask = 8
	var cs := CollisionShape.new()
	var sh := BoxShape.new()
	sh.extents = Vector3(7, 0.35, 0.43)
	cs.shape = sh
	counter_area.add_child(cs)
	counter_area.translation = Vector3(0, 1.3, 0)
	add_child(counter_area)

	# Дверь для клиентов
	var door := MeshInstance.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.4, 2.3)
	door.mesh = qm
	var dm := SpatialMaterial.new()
	dm.albedo_texture = tex("env_door", false)
	door.material_override = dm
	door.translation = Vector3(DOOR.x, 1.15, 4.88)
	door.rotation.y = PI
	add_child(door)
	deco(Vector3(1.6, 0.15, 0.1), Vector3(DOOR.x, 2.35, 4.86), wood)

	make_sign("front", Vector3(0, 2.6, 0.52), 0)
	make_sign("back", Vector3(0, 2.6, 0.38), PI)
	make_sign("sklad", Vector3(0, 2.5, -10.88), 0, 0.012)
	make_sign("rules", Vector3(-4.5, 1.9, 4.88), PI, 0.016)

	_build_props()

	lamp(Vector3(-3, 2.9, -3), Color(1.0, 0.8, 0.55))
	lamp(Vector3(3, 2.9, -3), Color(1.0, 0.8, 0.55))
	lamp(Vector3(0, 2.9, -8), Color(1.0, 0.75, 0.5), 1.6, 8.0)
	lamp(Vector3(0, 2.9, -0.8), Color(1.0, 0.85, 0.6), 1.4, 5.0)
	lamp(Vector3(0, 2.9, 2.6), Color(0.55, 0.65, 1.0), 1.4)


# ниша склада сбоку (v0.21): пол, потолок, стены и свой светильник
func _build_wing(sd: int, wall: Material) -> void:
	var ww: float = Game.WING_W
	var wf: float = Game.WING_FRONT
	var back: float = Game.wh_back()
	var cx: float = sd * (7 + ww / 2.0)
	var depth: float = wf - back
	var cz: float = (wf + back) / 2.0
	solid(Vector3(ww, 0.2, depth), Vector3(cx, -0.1, cz), mat(_dtex("env_floor"), 0.5))
	solid(Vector3(ww, 0.2, depth), Vector3(cx, 3.3, cz), mat("env_ceiling", 0.5, Color(0.7, 0.65, 0.65)))
	solid(Vector3(0.2, 3.4, depth + 0.2), Vector3(sd * (7 + ww + 0.1), 1.6, cz), wall)
	solid(Vector3(ww + 0.2, 3.4, 0.2), Vector3(cx, 1.6, wf + 0.1), wall)
	solid(Vector3(ww + 0.2, 3.4, 0.2), Vector3(cx, 1.6, back - 0.1), wall)
	# свежие доски на стыке — видно, что пристройка
	deco(Vector3(0.12, 0.02, depth), Vector3(sd * 7.0, 0.01, cz), mat("env_wood", 0.8, Color(0.9, 0.78, 0.6)))
	lamp(Vector3(cx, 2.9, cz), Color(1.0, 0.8, 0.55), 1.3, 5.5)


func prop(name: String, pos: Vector3, rot_y: float, height_m: float, billboard := false, flip := false) -> Sprite3D:
	var s := Sprite3D.new()
	var t := tex("props/" + name, false)
	s.texture = t
	s.pixel_size = height_m / t.get_height()
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = not billboard
	s.double_sided = billboard
	s.flip_h = flip
	if billboard:
		s.billboard = SpatialMaterial.BILLBOARD_FIXED_Y
	s.translation = pos + Vector3(0, height_m / 2.0, 0)
	s.rotation.y = rot_y
	add_child(s)
	return s


func _build_props() -> void:
	# Фонари на цепях над открытыми окнами: их можно сбить коробкой (вампиру нравится темнота)
	for i in OPEN_SLOTS[Game.windows() - 1]:
		var lx: float = SLOTS[i] - 0.9
		var ls := prop("lantern", Vector3(lx, 2.2, 0.0), 0, 0.7, true)
		deco(Vector3(0.03, 0.4, 0.03), Vector3(lx, 3.0, 0.0), unshaded(Color(0.2, 0.18, 0.16)))
		_clickable(ls, Vector3(0.18, 0.3, 0.18), tr("Фонарь на цепи: сбей его коробкой, если клиенту мешает свет"), "")
		var ll := OmniLight.new()
		ll.light_color = Color(1.0, 0.75, 0.4)
		ll.light_energy = 0.9
		ll.omni_range = 3.5 if Settings.lights_q > 0 else 2.2  # низкая графика: свет фонаря задевает меньше всего
		ll.translation = Vector3(lx, 2.45, 0.25)
		add_child(ll)
		lanterns.append([ls, ll, 0.0])
	prop("plant", Vector3(-6.0, 0.98, -0.05), 0, 0.7, true)
	var cat_name := "cat"
	if Game.decor.has("cat_hat") and ResourceLoader.exists("res://assets/props/cat_hat.png"):
		cat_name = "cat_hat"
	var cat_spr := prop(cat_name, Vector3(4.8, 0.98, -0.1), 0, 0.3 if cat_name == "cat" else 0.6, true)
	cat = load("res://scripts/cat.gd").new()
	add_child(cat)
	cat.setup(self, cat_spr, cat_name != "cat")
	prop("clock", Vector3(-4.0, 2.25, -10.88), 0, 0.75)
	prop("cobweb", Vector3(-6.45, 2.55, -10.88), 0, 0.7)
	prop("cobweb", Vector3(6.45, 2.55, -10.88), 0, 0.7, false, true)
	prop("cobweb", Vector3(-6.45, 2.55, 4.88), PI, 0.7, false, true)
	prop("poster", Vector3(6.88, 1.3, -0.7), -PI / 2, 0.8)
	alarm_bell = prop("bell_ring", Vector3(-6.84, 2.05, -0.8), PI / 2, 0.38)
	deco(Vector3(0.04, 0.5, 0.36), Vector3(-6.88, 2.22, -0.8), mat("env_wood", 0.8, Color(0.5, 0.38, 0.3)))
	prop("poster", Vector3(-2.5, 1.4, 4.88), PI, 0.8)
	# на складе декоративных коробок больше нет: мешали ставить стеллажи к стенам
	prop("boxstack", Vector3(-6.0, 0.0, 4.2), 0, 0.8, true)


func _build_shelves() -> void:
	var metal := mat("env_metal", 1.0)
	var wood := mat("env_wood", 0.8, Color(0.85, 0.75, 0.65))
	var n: int = Game.shelves()
	if Game.lvl("expand") < 2:
		# задняя стена склада: пока он не расширен до конца
		var bz: float = Game.wh_back()
		solid(Vector3(14, 3.4, 0.2), Vector3(0, 1.6, bz), mat(_dtex("env_wall"), 0.5))
		make_sign("sklad", Vector3(0, 2.5, bz + 0.12), 0, 0.012)
	# Буквы: в начале 4, по ходу карьеры больше (хаос — все). Каждая буква — своя секция стеллажа
	# со своей табличкой и цветной кромкой.
	var active := active_letters()
	var units := []
	for si in n:
		units.append([])
	for k in active.size():
		units[int(k * n / active.size())].append(active[k])
	shelf_units = []
	for si in n:
		var c: Vector3 = shelf_center(si)
		var nodes0 := get_child_count()
		var x := c.x
		var z := c.z
		var w := 4.4
		var d := 0.7
		for px in [-w / 2, w / 2]:
			for pz in [-d / 2, d / 2]:
				solid(Vector3(0.08, 2.4, 0.08), Vector3(x + px, 1.2, z + pz), metal)
		for y in [0.1, 0.9, 1.7]:
			solid(Vector3(w, 0.06, d), Vector3(x, y, z), wood)
		# секции: 4 колонки по 1.1 м делим между буквами этого стеллажа
		var lets: Array = units[si]
		var nsec := int(min(lets.size(), 4))
		if nsec == 0:
			nsec = 1
		var cols := []
		for k in nsec:
			cols.append(int(4 / nsec))
		for k in 4 - int(4 / nsec) * nsec:
			cols[k] += 1
		var col0 := 0
		for k in nsec:
			var sec_lets := []
			for li in lets.size():
				if li % nsec == k:
					sec_lets.append(lets[li])
			var x0 := x - w / 2 + col0 * 1.1
			var sw: float = cols[k] * 1.1
			var cx := x0 + sw / 2.0
			var slots := []
			for y in [0.1, 0.9, 1.7]:
				for ci in cols[k]:
					slots.append(Vector3(x0 + 0.55 + ci * 1.1, y + 0.35, z))
			slots.shuffle()
			var col: Color = letter_color(sec_lets[0]) if not sec_lets.empty() and Game.letters_on() else Color(0.5, 0.5, 0.5)
			var rail := unshaded(col)
			if not sec_lets.empty():
				rail_mats[sec_lets[0]] = rail
			for y in [0.1, 0.9, 1.7]:
				# бортики цвета буквы, чтобы коробки не соскальзывали и секцию было видно издалека
				for side in [-1, 1]:
					solid(Vector3(sw - 0.04, 0.07, 0.03), Vector3(cx, y + 0.065, z + side * (d / 2 - 0.015)), rail)
			if k > 0:
				# перегородка между секциями
				solid(Vector3(0.05, 1.7, d), Vector3(x0, 0.95, z), wood)
			shelves.append({"pos": Vector3(cx, 0, z), "half": sw / 2.0, "slots": slots, "letters": sec_lets, "unit": si})
			col0 += cols[k]
		var unit := {"c": c, "nodes": [], "r": 0, "want_r": shelf_rot(si)}
		for ci in range(nodes0, get_child_count()):
			var nd: Node = get_child(ci)
			unit["nodes"].append(nd)
			if nd is StaticBody:
				nd.set_meta("shelf", si)
		shelf_units.append(unit)
		# ручки на торцах: стеллаж можно перекатить, пока пункт закрыт (в коопе — нет, склад общий)
		if not net_client() and Game.mode == "career":
			for side in [-1, 1]:
				var hnd := Spatial.new()
				hnd.translation = Vector3(x + side * (w / 2 + 0.02), 1.2, z)
				add_child(hnd)
				var hb := _clickable(hnd, Vector3(0.1, 1.2, d / 2 + 0.05), tr("[ЛКМ/E] Передвинуть стеллаж (пока пункт закрыт)"), "_pick_shelf")
				hb.set_meta("shelf", si)
				unit["nodes"].append(hnd)
	# таблички с буквами над каждой секцией (с двух сторон), цвет как у кромки.
	# Это улучшение «Таблички с буквами»: без него стеллажи безымянные
	for sh in shelves:
		if not Game.letters_on():
			break
		var lets: Array = sh["letters"]
		if lets.empty():
			continue
		var wpl := lets.size() * 0.4 + 0.14
		var col: Color = letter_color(lets[0])
		var sign0 := get_child_count()
		for side in [1, -1]:
			var zz: float = sh["pos"].z + 0.38 * side
			deco(Vector3(wpl, 0.5, 0.04), Vector3(sh["pos"].x, 2.62, zz - 0.03 * side), wood)
			var stripe := deco(Vector3(wpl + 0.06, 0.06, 0.05), Vector3(sh["pos"].x, 2.34, zz - 0.03 * side), rail_mats.get(lets[0], unshaded(col)))
			if side == 1 and Game.lvl("paints") > 0 and not net_client():
				# табличка — кнопка перекраски секции
				var pb := _clickable(stripe, Vector3(wpl / 2.0, 0.3, 0.06), tr("[ЛКМ/E] Перекрасить секцию (пока пункт закрыт)"), "_paint_section")
				pb.translation = Vector3(0, 0.28, 0)
				pb.set_meta("letter", lets[0])
			for k in lets.size():
				var s := Sprite3D.new()
				s.texture = tex(("ui/let_en_%d" if Settings.latin() else "ui/let_%d") % lets[k], false)
				s.pixel_size = 0.38 / 28.0
				s.shaded = false
				s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
				var ox: float = (k - (lets.size() - 1) / 2.0) * 0.4
				s.translation = Vector3(sh["pos"].x + ox * side, 2.64, zz)
				s.rotation.y = 0.0 if side == 1 else PI
				add_child(s)
		for ci in range(sign0, get_child_count()):
			shelf_units[sh["unit"]]["nodes"].append(get_child(ci))
	# стеллажи, которые игрок повернул поперёк (R при переноске)
	for si in shelf_units.size():
		if shelf_units[si]["want_r"] == 1:
			_turn_shelf(si)


# палитра перекраски секций (улучшение «Краски для стеллажей»)
const PAINT_COLORS := [Color(0.85, 0.2, 0.15), Color(0.95, 0.55, 0.1), Color(0.95, 0.85, 0.2), Color(0.55, 0.85, 0.2),
	Color(0.2, 0.7, 0.25), Color(0.1, 0.75, 0.75), Color(0.2, 0.5, 0.95), Color(0.35, 0.3, 0.9),
	Color(0.65, 0.3, 0.85), Color(0.95, 0.4, 0.7), Color(0.95, 0.95, 0.95), Color(0.45, 0.3, 0.2)]


func letter_color(li: int) -> Color:
	var ci = Game.letter_colors.get(str(li))
	if ci != null and Game.lvl("paints") > 0:
		return PAINT_COLORS[int(ci) % PAINT_COLORS.size()]
	# 0.30: таблички сами не красят стеллажи — цвет только от «Красок», по выбору игрока
	return Color(0.5, 0.5, 0.5)


func _paint_section(b) -> void:
	if is_open:
		_flash(tr("Красить можно, когда пункт закрыт."), 1.5)
		return
	if carrying:
		return
	var li := int(b.get_meta("letter"))
	var cur: Color = letter_color(li)
	var ci := -1
	for k in PAINT_COLORS.size():
		if PAINT_COLORS[k].is_equal_approx(cur):
			ci = k
	ci = (ci + 1) % PAINT_COLORS.size()
	net_paint(li, ci)
	if Net.active:
		rpc("net_paint", li, ci)
	Game.save_game()


remote func net_paint(li: int, ci: int) -> void:
	if Net.active and not (get_tree().get_rpc_sender_id() in [0, 1]):
		return  # красит только хост
	Game.letter_colors[str(li)] = ci
	if rail_mats.has(li):
		rail_mats[li].albedo_color = PAINT_COLORS[ci]
	Sfx.play("splash", 0.15, -8.0)


# какие буквы сегодня в ходу (индексы в LETTERS)
func active_letters() -> Array:
	var cnt := 7
	if Game.mode == "career":
		cnt = [4, 5, 5, 6, 7, 7][Game.district_idx()]
	var out := []
	for k in cnt:
		out.append(LETTER_ORDER[k])
	return out


func shelf_for(code: String) -> int:
	var li := LETTERS.find(code.substr(0, 1))
	for si in shelves.size():
		if li in shelves[si]["letters"]:
			return si
	return 0


func _shelf_at(pos: Vector3) -> int:
	for si in shelves.size():
		var o: Vector3 = pos - shelves[si]["pos"]
		if shelves[si].get("rot", 0) == 1:
			o = Vector3(o.z, o.y, o.x)
		if abs(o.x) < shelves[si]["half"] + 0.05 and abs(o.z) < 0.45 and pos.y > 0.1 and pos.y < 2.3:
			return si
	return -1


func _build_portal() -> void:
	# Магический портал поставок на левой стене + лента под ним + рычаг
	portal_sprite = prop("portal_0", PORTAL - Vector3(0, 0.8, 0) + Vector3(0.05, 0, 0), PI / 2, 1.6)
	portal_light = OmniLight.new()
	portal_light.light_color = Color(0.7, 0.4, 1.0)
	portal_light.light_energy = 0.6
	portal_light.omni_range = 3.5
	portal_light.translation = PORTAL + Vector3(0.6, 0, 0)
	add_child(portal_light)
	# лента: везёт коробки от портала в склад
	conv_mat = SpatialMaterial.new()
	conv_mat.albedo_texture = tex("env_conveyor_x")
	conv_mat.uv1_triplanar = true
	conv_mat.uv1_scale = Vector3.ONE * 1.2
	solid(Vector3(2.6, 0.3, 0.9), Vector3(-5.55, 0.15, PORTAL.z), conv_mat)
	var side := mat("env_metal", 1.0)
	deco(Vector3(2.6, 0.1, 0.05), Vector3(-5.55, 0.33, PORTAL.z + 0.47), side)
	deco(Vector3(2.6, 0.1, 0.05), Vector3(-5.55, 0.33, PORTAL.z - 0.47), side)
	belt_area = Area.new()
	belt_area.collision_layer = 0
	belt_area.collision_mask = 8
	var cs := CollisionShape.new()
	var sh := BoxShape.new()
	sh.extents = Vector3(1.3, 0.3, 0.45)
	cs.shape = sh
	belt_area.add_child(cs)
	belt_area.translation = Vector3(-5.55, 0.55, PORTAL.z)
	add_child(belt_area)
	lever = prop("lever_up", Vector3(-6.86, 1.35, -0.95), PI / 2, 0.45)  # выше ноутбука и проигрывателя
	_clickable(lever, Vector3(0.1, 0.25, 0.2), tr("[ЛКМ/E] Рычаг портала: вызвать поставку сейчас"), "_pull_lever")


func _clickable(spr: Spatial, ext: Vector3, look: String, press: String) -> StaticBody:
	var body := StaticBody.new()
	body.collision_layer = 16
	body.collision_mask = 0
	var cs := CollisionShape.new()
	var sh := BoxShape.new()
	sh.extents = ext
	cs.shape = sh
	body.add_child(cs)
	body.set_meta("look", look)
	if press != "":
		body.set_meta("press", press)
	spr.add_child(body)
	return body


func _pull_lever(_b) -> void:
	if net_client():
		rpc_id(1, "net_req_lever")
		return
	if lever_cd > 0.0:
		return
	lever_cd = 1.2
	lever.texture = tex("props/lever_down", false)
	Sfx.play_at("lid", lever.global_transform.origin, 0.2, 0.0)
	if incoming.empty():
		_flash(tr("Поставок на сегодня больше нет."), 1.5)
	else:
		wave2_done = true
		_portal_wave(incoming.size())
	yield(get_tree().create_timer(1.0, false), "timeout")
	lever.texture = tex("props/lever_up", false)


func _ring_alarm() -> void:
	if alarm_bell == null:
		return
	Sfx.play_at("doorbell", alarm_bell.global_transform.origin, 0.3, 4.0)
	var tw := create_tween()
	for k in 6:
		tw.tween_property(alarm_bell, "rotation:z", 0.25 if k % 2 == 0 else -0.25, 0.06)
	tw.tween_property(alarm_bell, "rotation:z", 0.0, 0.06)


func _tex_mat(name: String, tint := Color(1, 1, 1)) -> SpatialMaterial:
	var m := SpatialMaterial.new()
	m.albedo_texture = tex(name, false)
	m.albedo_color = tint
	return m


func _quad(parent: Spatial, size: Vector2, pos: Vector3, rot: Vector3, m: Material) -> void:
	var mi := MeshInstance.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	if m is SpatialMaterial:
		m.params_cull_mode = SpatialMaterial.CULL_DISABLED
	mi.material_override = m
	mi.translation = pos
	mi.rotation = rot
	parent.add_child(mi)


func _box_body(parent: Spatial, size: Vector3, pos: Vector3) -> void:
	var b := StaticBody.new()
	b.collision_layer = 1
	b.collision_mask = 0
	b.translation = pos
	var cs := CollisionShape.new()
	var sh := BoxShape.new()
	sh.extents = size / 2.0
	cs.shape = sh
	b.add_child(cs)
	parent.add_child(b)


func _build_freezer() -> void:
	if Game.lvl("freezer") == 0:
		return
	# Ларь стоит задней стенкой к правой стене, крышка открывается к стене
	var fz := Spatial.new()
	fz.translation = FREEZER
	fz.rotation.y = -PI / 2
	add_child(fz)
	var has_art := ResourceLoader.exists("res://assets/env_freezer_side.png")
	var side: Material = _tex_mat("env_freezer_side") if has_art else unshaded(Color(0.6, 0.8, 1.0))
	var inner: Material = _tex_mat("env_freezer_in") if has_art else unshaded(Color(0.8, 0.92, 1.0))
	var lidm: Material = _tex_mat("env_freezer_lid") if has_art else side
	var W := 1.4
	var D := 0.9
	var H := 0.9
	# наружные стенки (сосульки сверху)
	_quad(fz, Vector2(W, H), Vector3(0, H / 2, D / 2), Vector3.ZERO, side)
	_quad(fz, Vector2(W, H), Vector3(0, H / 2, -D / 2), Vector3(0, PI, 0), side)
	_quad(fz, Vector2(D, H), Vector3(W / 2, H / 2, 0), Vector3(0, PI / 2, 0), side)
	_quad(fz, Vector2(D, H), Vector3(-W / 2, H / 2, 0), Vector3(0, -PI / 2, 0), side)
	# внутри иней
	var t := 0.06
	_quad(fz, Vector2(W - t * 2, H - 0.12), Vector3(0, 0.12 + (H - 0.12) / 2, D / 2 - t), Vector3(0, PI, 0), inner)
	_quad(fz, Vector2(W - t * 2, H - 0.12), Vector3(0, 0.12 + (H - 0.12) / 2, -D / 2 + t), Vector3.ZERO, inner)
	_quad(fz, Vector2(D - t * 2, H - 0.12), Vector3(W / 2 - t, 0.12 + (H - 0.12) / 2, 0), Vector3(0, -PI / 2, 0), inner)
	_quad(fz, Vector2(D - t * 2, H - 0.12), Vector3(-W / 2 + t, 0.12 + (H - 0.12) / 2, 0), Vector3(0, PI / 2, 0), inner)
	_quad(fz, Vector2(W - t * 2, D - t * 2), Vector3(0, 0.12, 0), Vector3(-PI / 2, 0, 0), inner)
	# кромка сверху
	var rim := unshaded(Color(0.55, 0.7, 0.85))
	_quad(fz, Vector2(W, t), Vector3(0, H, D / 2 - t / 2), Vector3(-PI / 2, 0, 0), rim)
	_quad(fz, Vector2(W, t), Vector3(0, H, -D / 2 + t / 2), Vector3(-PI / 2, 0, 0), rim)
	_quad(fz, Vector2(t, D), Vector3(W / 2 - t / 2, H, 0), Vector3(-PI / 2, 0, 0), rim)
	_quad(fz, Vector2(t, D), Vector3(-W / 2 + t / 2, H, 0), Vector3(-PI / 2, 0, 0), rim)
	# физика стенок и дна
	_box_body(fz, Vector3(W, 0.12, D), Vector3(0, 0.06, 0))
	_box_body(fz, Vector3(W, H, t), Vector3(0, H / 2, D / 2 - t / 2))
	_box_body(fz, Vector3(W, H, t), Vector3(0, H / 2, -D / 2 + t / 2))
	_box_body(fz, Vector3(t, H, D), Vector3(W / 2 - t / 2, H / 2, 0))
	_box_body(fz, Vector3(t, H, D), Vector3(-W / 2 + t / 2, H / 2, 0))
	# крышка на шарнире у задней стенки (у стены)
	lid_pivot = Spatial.new()
	lid_pivot.translation = Vector3(0, H, -D / 2)
	fz.add_child(lid_pivot)
	var lb := StaticBody.new()
	lb.collision_layer = 1
	lb.collision_mask = 0
	lb.translation = Vector3(0, 0.03, D / 2)
	var cs := CollisionShape.new()
	var sh := BoxShape.new()
	sh.extents = Vector3(W / 2 + 0.02, 0.03, D / 2 + 0.01)
	cs.shape = sh
	lb.add_child(cs)
	lid_pivot.add_child(lb)
	_quad(lb, Vector2(W + 0.04, D + 0.02), Vector3(0, 0.031, 0), Vector3(-PI / 2, 0, 0), lidm)
	_quad(lb, Vector2(W + 0.04, D + 0.02), Vector3(0, -0.031, 0), Vector3(PI / 2, 0, 0), inner)
	var edge := unshaded(Color(0.45, 0.6, 0.75))
	_quad(lb, Vector2(W + 0.04, 0.06), Vector3(0, 0, D / 2 + 0.01), Vector3.ZERO, edge)
	var cold := OmniLight.new()
	cold.light_color = Color(0.6, 0.85, 1.0)
	cold.light_energy = 0.5
	cold.omni_range = 2.0
	cold.translation = Vector3(0, 0.7, 0)
	fz.add_child(cold)
	freezer_area = Area.new()
	freezer_area.collision_layer = 0
	freezer_area.collision_mask = 8
	var cs2 := CollisionShape.new()
	var sh2 := BoxShape.new()
	sh2.extents = Vector3(W / 2 - 0.08, 0.35, D / 2 - 0.08)
	cs2.shape = sh2
	freezer_area.add_child(cs2)
	freezer_area.translation = Vector3(0, 0.5, 0)
	fz.add_child(freezer_area)


func _set_lid(open: bool) -> void:
	if lid_pivot == null or open == lid_open:
		return
	lid_open = open
	Sfx.play_at("lid", lid_pivot.global_transform.origin, 0.1, -2.0)
	var tw := create_tween()
	tw.tween_property(lid_pivot, "rotation:x", deg2rad(-86.0) if open else 0.0, 0.35)


func _build_windows() -> void:
	var open: Array = OPEN_SLOTS[Game.windows() - 1]
	var wood := mat("env_wood", 0.8, Color(0.6, 0.48, 0.4))
	for i in SLOTS.size():
		var x: float = SLOTS[i]
		if not i in open:
			# закрытое окно: доски
			# окно заколочено: перегородка от стойки до потолка, на ней ставни
			solid(Vector3(2.9, 2.25, 0.1), Vector3(x, 0.98 + 1.125, 0.35), mat("env_wood", 0.8, Color(0.5, 0.4, 0.33)))
			var shut := prop("shutters_closed", Vector3(x, 1.25, 0.29), PI, 1.5)
			shut.double_sided = true
			continue
		var b := prop("button_up", Vector3(x + 1.15, 0.98, -0.3), PI, 0.3)
		var body := StaticBody.new()
		body.collision_layer = 16
		body.collision_mask = 0
		var cs := CollisionShape.new()
		var sh := BoxShape.new()
		sh.extents = Vector3(0.14, 0.14, 0.1)
		cs.shape = sh
		body.add_child(cs)
		body.set_meta("look", tr("[ЛКМ/E] Кнопка «ВОН!»: выгнать клиента (мошенник +15, честный -10)"))
		body.set_meta("press", "_press_kick")
		body.set_meta("slot", i)
		b.add_child(body)
		kick_buttons[i] = b


func _build_helpers() -> void:
	if Game.lvl("golem") > 0:
		golem = NPC.new()
		golem.setup(_char_frames("golem"))
		golem.hop_counter = true
		golem.translation = GOLEM_POST
		add_child(golem)
	if Game.lvl("helper") > 0:
		helper = NPC.new()
		helper.setup(_char_frames("helper"))
		helper.translation = HELPER_HOME
		add_child(helper)
		helper_cd = helper_cd_sec()
		var hb := _clickable(helper, Vector3(0.25, 0.45, 0.25), tr("Гоблин-помощник. Несёт коробку не туда? [ЛКМ/E] отобрать"), "_poke_helper")
		hb.translation = Vector3(0, 0.45, 0)


func _new_parcel(i: int):
	var sizes := [Vector3(0.5, 0.4, 0.5), Vector3(0.45, 0.35, 0.45), Vector3(0.55, 0.45, 0.5), Vector3(0.4, 0.4, 0.4)]
	var p = Parcel.new()
	var t := tex(("boxes_en/box_%02d" if Settings.latin() else "boxes/box_%02d") % i, false)
	var typ: String = BOX_TYPES[i]
	var sz: Vector3 = pick(sizes)
	# кооп: сундук огромный, а одна «живая» посылка — корова в ящике; несут только вдвоём
	var duo := false
	if Net.active and typ == "chest":
		duo = true
	elif Net.active and i == COW_IDX:
		typ = "cow"
		duo = true
	match typ:
		"heavy":
			sz = Vector3(0.55, 0.5, 0.55)
		"gift", "frozen":
			sz = Vector3(0.38, 0.38, 0.38)
		"chest":
			sz = Vector3(1.0, 0.6, 0.6) if duo else Vector3(0.7, 0.5, 0.5)
		"cow":
			sz = Vector3(1.1, 0.75, 0.6)
	p.setup(CODES[i], typ == "cursed", sz, t)
	p.box_type = typ
	if typ == "teleport":
		p.tele_left = 1 + randi() % 2  # прыгает 1–2 раза, потом «устаёт»
		p.set_meta("tex_idx", i)
	p.duo = duo
	if typ == "cow":
		p.mass = 16.0
		var cow_tex := tex("props/cow_crate", false) if ResourceLoader.exists("res://assets/props/cow_crate.png") else null
		if cow_tex:
			var cs := Sprite3D.new()
			cs.texture = cow_tex
			cs.pixel_size = 0.9 / cow_tex.get_width()
			cs.billboard = SpatialMaterial.BILLBOARD_FIXED_Y
			cs.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			cs.translation.y = sz.y * 0.5
			cs.offset = Vector2(0, cow_tex.get_height() / 2.0)
			p.add_child(cs)
			p.set_meta("cow", cs)
	if typ == "heavy":
		p.mass = 6.0  # тяжеленный ящик: далеко не швырнёшь
	elif typ == "chest":
		p.mass = 20.0 if duo else 9.0
	p.rotation.y = rand_range(-0.2, 0.2)
	p.connect("exploded", self, "_on_parcel_exploded")
	p.connect("cracked", self, "_on_parcel_cracked")
	p.connect("melted", self, "_on_parcel_melted")
	return p


# перед перестройкой пункта запоминаем все посылки как есть, чтобы после неё они остались на местах
func _remember_parcels() -> void:
	var lst := []
	for p in parcels:
		if not is_instance_valid(p) or p.delivered:
			continue
		var i: int = CODES.find(p.code)
		if i < 0:
			continue
		var o: Vector3 = p.global_transform.origin
		lst.append([i, [o.x, o.y, o.z], p.sorted, p in pile, p.in_safe, p.from_portal])
	var inc := []
	for p in incoming:
		if is_instance_valid(p):
			var i2: int = CODES.find(p.code)
			if i2 >= 0:
				inc.append(i2)
	Game.carry_parcels = {"day": Game.day, "total": total_customers, "list": lst, "incoming": inc}


func _restore_parcels() -> bool:
	var c: Dictionary = Game.carry_parcels
	Game.carry_parcels = {}
	if c.empty() or int(c.get("day", -1)) != Game.day or Net.active:
		return false
	total_customers = int(c["total"])
	for e in c["list"]:
		var p = _new_parcel(int(e[0]))
		p.translation = Vector3(e[1][0], e[1][1] + 0.02, e[1][2])
		p.home = p.translation
		p.sorted = e[2]
		p.from_portal = e[5]
		add_child(p)
		parcels.append(p)
		if e[3]:
			pile.append(p)
		if e[4]:
			_lock_in_safe(p)
		else:
			# место на полке занято этой коробкой
			for sh in shelves:
				for sl in sh["slots"].duplicate():
					if sl.distance_to(p.translation) < 0.25:
						sh["slots"].erase(sl)
	for i in c["incoming"]:
		incoming.append(_new_parcel(int(i)))
	return true


func _spawn_parcels() -> void:
	if _restore_parcels():
		return
	# Какие посылки бывают сегодня
	var allowed := []
	var act := active_letters()
	for i in CODES.size():
		var typ: String = BOX_TYPES[i]
		if typ == "frozen" and Game.lvl("freezer") == 0:
			continue
		if typ == "chest" and Game.day < 3 and not Net.active:
			continue
		if typ == "living" and Net.active and i == COW_IDX:
			pass  # корова в коопе с первого дня
		elif typ in ["mimic", "timer", "living"] and Game.day < 2:
			continue
		elif typ == "teleport" and Game.day < 6 and Game.mode != "chaos":
			continue
		var duo_item: bool = Net.active and (typ == "chest" or i == COW_IDX)
		if not LETTERS.find(CODES[i].substr(0, 1)) in act and not duo_item:
			continue
		allowed.append(i)
	allowed.shuffle()
	var fav: Array = Game.district()["boxes"]
	if not fav.empty():
		var front := []
		var back := []
		for i in allowed:
			if BOX_TYPES[i] in fav and randf() < 0.75:
				front.append(i)
			else:
				back.append(i)
		allowed = front + back
	if Net.active:
		# в коопе ноши на двоих — почти всегда в начале списка
		var duo_first := []
		for i in allowed.duplicate():
			if i == COW_IDX or (BOX_TYPES[i] == "chest" and randf() < 0.7):
				allowed.erase(i)
				duo_first.append(i)
		allowed = duo_first + allowed
	var count := int(min(allowed.size(), total_customers + 3))
	if not clock_mode():
		total_customers = int(min(total_customers, count))
	var pre := int(ceil(count / 2.0))
	var fz := 0
	var duo_k := 0
	for n in count:
		var i: int = allowed[n]
		var p = _new_parcel(i)
		if p.box_type == "frozen":
			# замороженные лежат в ларе
			p.translation = FREEZER + Vector3(0, 0.55, -0.35 + fz * 0.7)
			p.home = p.translation
			fz += 1
			add_child(p)
			parcels.append(p)
		elif n < pre and Game.mode == "career" and (Net.coop_pile if Net.active else Game.phase == "closed"):
			# утренняя поставка: свалена кучей у портала, надо разложить до открытия
			p.translation = Vector3(rand_range(-4.2, -2.4), 0.3 + (n % 3) * 0.45, rand_range(-3.2, -1.6))
			p.home = p.translation
			p.from_portal = true
			pile.append(p)
			add_child(p)
			parcels.append(p)
		elif p.duo and n < pre:
			# ноша на двоих стоит на полу склада, на полку не влезает
			p.translation = [Vector3(1.8, 0.5, -2.7), Vector3(-1.8, 0.5, -2.7), Vector3(0.0, 0.5, -5.75)][duo_k % 3]
			p.home = p.translation
			duo_k += 1
			add_child(p)
			parcels.append(p)
		elif n < pre:
			var spot = _free_spot(p.code)
			p.translation = spot
			p.home = spot
			p.sorted = true
			add_child(p)
			parcels.append(p)
		else:
			incoming.append(p)
	# ценные посылки заперты в сейфе
	if safe_door:
		var cand := []
		for p in parcels:
			if (p.sorted or p in pile) and p.box_type in ["normal", "gift", "fragile"]:
				cand.append(p)
		cand.shuffle()
		for k in int(min(cand.size(), 2 if Game.day >= 10 else 1)):
			_lock_in_safe(cand[k])


func _free_spot(code: String) -> Vector3:
	# сначала свой стеллаж по букве, потом любой, потом пол
	var own: Array = shelves[shelf_for(code)]["slots"]
	if not own.empty():
		return own.pop_back()
	for sh in shelves:
		if not sh["slots"].empty():
			return sh["slots"].pop_back()
	return Vector3(rand_range(-1.0, 1.0), 0.4, rand_range(-3.0, -1.5))


func _portal_wave_later(sec: float, n: int) -> void:
	yield(get_tree().create_timer(sec, false), "timeout")
	_portal_wave(n)


func _portal_wave(n: int) -> void:
	if shift_over or incoming.empty() or n <= 0:
		return
	if not "hint_portal" in Game.seen_kinds:
		Game.seen_kinds.append("hint_portal")
		if Game.letters_on():
			_flash(tr("ПОСТАВКА через портал!\nРазложи коробки по стеллажам: буква номера = табличка. +2 за каждую"), 6.0)
		else:
			_flash(tr("ПОСТАВКА через портал!\nРазложи коробки по стеллажам, чтобы потом найти."), 6.0)
	else:
		_flash(tr("Новая поставка!"), 2.0)
		_tip_later("lever", 3.0)
	Sfx.play_at("portal", PORTAL, 0.0, 4.0)
	portal_open_t = 1.0 + n * 0.45
	var tw := create_tween()
	tw.tween_property(portal_light, "light_energy", 3.0, 0.3)
	tw.tween_property(portal_light, "light_energy", 0.6, 1.5)
	for k in n:
		if incoming.empty() or shift_over:
			break
		var p = incoming.pop_front()
		if Net.active:
			rpc("net_portal_add", p.code)
		p.translation = PORTAL + Vector3(0.45, rand_range(-0.2, 0.2), rand_range(-0.3, 0.3))
		p.home = Vector3(-5.5, 0.7, PORTAL.z)
		p.from_portal = true
		add_child(p)
		parcels.append(p)
		p.apply_central_impulse(Vector3(rand_range(0.8, 1.4), 0.5, rand_range(-0.2, 0.2)) * p.mass)
		Sfx.play_at("whoosh", PORTAL, 0.2, 0.0)
		yield(get_tree().create_timer(0.45, false), "timeout")


# ---------------------------------------------------------------- customers
func clock_mode() -> bool:
	return Game.mode == "career" and not Game.is_tut()


# игровые часы: 9:00 в начале смены, 21:00 — закрытие дверей
func clock_text() -> String:
	var m := int(9 * 60 + 12 * 60 * min(1.0, shift_t / SHIFT_SEC))
	return "%02d:%02d" % [m / 60, (m % 60) / 10 * 10]


func _update_clock(delta: float) -> void:
	if not clock_mode() or not is_open or shift_over or net_client():
		return
	var was_open := shift_t < SHIFT_SEC
	shift_t += delta
	var hour_before := int((shift_t - delta) / (SHIFT_SEC / 12.0))
	if int(shift_t / (SHIFT_SEC / 12.0)) != hour_before:
		_refresh_hud()
	_refill_t -= delta
	if _refill_t <= 0.0:
		_refill_t = 3.0
		_refill_parcels()
	if shift_t < SHIFT_SEC:
		if spawned < total_customers and shift_t >= next_spawn:
			if _spawn_customer():
				# 0.32.4: поток без лимита — следующий через _spawn_gap_now() (к вечеру и к 30-й смене всё чаще)
				var gap: float = _spawn_gap_now()
				next_spawn = shift_t + gap * rand_range(0.75, 1.25)
				# наплыв (0.32.1 сильнее): со 2-й смены толпы по 2–7 человек подряд, к концу карьеры чаще.
				# Плюс обеденный (12–13) и вечерний (17:30–19) час пик: люди идут вдвое чаще
				var hr: float = 9.0 + 12.0 * shift_t / SHIFT_SEC
				if Game.mode == "career" and ((hr >= 12.0 and hr < 13.0) or (hr >= 17.5 and hr < 19.0)) and Game.day >= 3:
					next_spawn = min(next_spawn, shift_t + max(1.6, gap * 0.5))
				if burst_left > 0:
					burst_left -= 1
					next_spawn = shift_t + rand_range(1.5, 3.0)
				elif Game.mode == "career" and Game.day >= 2 and randf() < 0.07 + Game.day * 0.006:
					burst_left = 1 + randi() % (2 + Game.day / 6)
					next_spawn = shift_t + rand_range(1.5, 3.0)
					if burst_left >= 3 and not net_client():
						_flash(tr("Наплыв клиентов!"), 1.5)
			else:
				next_spawn = shift_t + 2.0
	elif was_open:
		# 21:00: двери закрываются, ждём тех, кто уже внутри
		if Game.is_boss_day() and boss == null:
			total_customers = spawned + 1
			_spawn_customer()
		if boss_phase != 2:
			total_customers = spawned
		_flash(tr("21:00 — двери закрыты. Обслужи тех, кто уже пришёл."), 3.0)
		_refresh_hud()
		if customers.empty():
			_end_shift()


const OPEN_END := 99999  # «сколько клиентов» в режиме часов: пока не 21:00


# 0.32.4: средний промежуток между клиентами. 1-я смена ~58 с (≈9 за день), 10-я ~30 с (≈17),
# 20-я ~15 с (≈33), 30-я ~7 с (≈75). За смену к 21:00 промежуток сжимается вдвое.
# Больше окон — чаще, «чёрная пятница» и карточки тоже влияют
func _spawn_gap_now() -> float:
	var d: float = max(1, Game.day)
	var g: float = 58.0 * exp(-0.0729 * (d - 1.0))
	g *= 1.0 - 0.55 * clamp(shift_t / SHIFT_SEC, 0.0, 1.0)
	g /= 1.0 + 0.35 * (Game.windows() - 1)
	if Game.event == "rush":
		g *= 0.65
	if Game.card == "full":
		g *= 0.7
	elif Game.card == "calm":
		g *= 1.45
	return max(g, 1.8)


var _refill_t := 0.0
var _refill_n := 0


# 0.32.4: посылок на складе ~25–38 штук, а клиенты идут без лимита. Когда свободных посылок мало,
# портал привозит новую поставку: те же коробки, что уже выдали сегодня, возвращаются с новыми заказами
func _refill_parcels() -> void:
	if shift_over or shift_t >= SHIFT_SEC or net_client():
		return
	var ordered := []
	for c in customers:
		if is_instance_valid(c):
			ordered.append(c.order)
	var alive := []
	var free_n := 0
	for p in parcels:
		if is_instance_valid(p) and not p.delivered:
			alive.append(p.code)
			if not p.stolen and not p.code in ordered and not p.in_safe:
				free_n += 1
	for p in incoming:
		alive.append(p.code)
	var want: int = 6 + 2 * Game.windows()
	if free_n + incoming.size() < want:
		var act := active_letters()
		var cand := []
		for i in CODES.size():
			var typ: String = BOX_TYPES[i]
			if CODES[i] in alive or i == COW_IDX or typ in ["frozen", "chest"]:
				continue
			if typ in ["mimic", "timer", "living"] and Game.day < 2:
				continue
			if typ == "teleport" and Game.day < 6:
				continue
			if not LETTERS.find(CODES[i].substr(0, 1)) in act:
				continue
			cand.append(i)
		cand.shuffle()
		for k in int(min(cand.size(), want - free_n - incoming.size())):
			incoming.append(_new_parcel(cand[k]))
	if free_n < 4 + Game.windows() and not incoming.empty() and portal_open_t <= 0.0:
		_portal_wave(int(min(incoming.size(), 3 + Game.windows())))


func _at_window() -> int:
	var n := 0
	for c in customers:
		if is_instance_valid(c) and not c.state in ["queued", "aside"]:
			n += 1
	return n


func _queue_pos(i: int) -> Vector3:
	var mid: float = SLOTS[OPEN_SLOTS[Game.windows() - 1][0]] if Game.windows() == 1 else 0.0
	if i < 3:
		return Vector3(mid + 1.3, 0, 1.9 + i * 0.8)
	return Vector3(mid + 1.3 + 0.85 * (i - 2), 0, 3.5)


func _restack_queue() -> void:
	for i in queue.size():
		var c = queue[i]
		if is_instance_valid(c) and c.state == "queued":
			c.walk_to(_queue_pos(i), "_in_queue")


# освободилось окно: первый из очереди идёт к нему
func _promote_queue() -> void:
	for c in queue.duplicate():
		if not is_instance_valid(c) or c.state != "queued":
			queue.erase(c)
	while not queue.empty():
		var slot := _free_slot()
		if slot < 0:
			break
		var c = queue.pop_front()
		var target := Vector3(SLOTS[slot] + rand_range(-0.4, 0.4), 0, 0.9)
		c.set_meta("target", target)
		c.go_to_slot(slot, target)
		if Net.active:
			rpc("net_customer_move", c.net_id, slot, target)
	_restack_queue()


remote func net_customer_move(id: int, slot: int, target: Vector3) -> void:
	for c in customers:
		if is_instance_valid(c) and c.net_id == id:
			if c.state == "queued":
				c.go_to_slot(slot, target)
			else:
				c.slot = slot
				c.walk_to(target, "arrive")


func _spawn_customer_later(sec: float) -> void:
	yield(get_tree().create_timer(sec, false), "timeout")
	_spawn_customer()


func _free_slot() -> int:
	var used := []
	for c in customers:
		if not c.state in ["queued", "aside"]:
			used.append(c.slot)
	var free := []
	for i in OPEN_SLOTS[Game.windows() - 1]:
		if not i in used:
			free.append(i)
	if free.empty():
		return -1
	return pick(free)


func _spawn_customer() -> bool:
	if shift_over or spawned >= total_customers:
		return false
	var to_queue := false
	if _at_window() >= Game.max_at_once():
		if not clock_mode() or queue.size() >= QUEUE_MAX:
			return false
		to_queue = true
	var ordered := []
	for c in customers:
		ordered.append(c.order)
	var avail := []
	for p in parcels:
		if is_instance_valid(p) and not p.delivered and not p.stolen and not p.code in ordered:
			avail.append(p)
	if maga_parcel and is_instance_valid(maga_parcel):
		avail.erase(maga_parcel)
	var slot := _free_slot()
	if slot < 0:
		if not clock_mode() or queue.size() >= QUEUE_MAX:
			return false
		to_queue = true
	var maga_now: bool = maga_pending and maga_c == null and maga_parcel and is_instance_valid(maga_parcel)
	if maga_now:
		avail = [maga_parcel]
	if avail.empty():
		if clock_mode():
			_refill_t = 0.0  # посылки кончились — портал привезёт ещё, клиент придёт чуть позже
			return false
		if incoming.empty() and customers.empty():
			# посылки кончились: смена закончится
			total_customers = spawned
			_end_shift()
		elif not clock_mode():
			_spawn_customer_later(2.0)
		return false
	spawned += 1
	var kind: String = _pick_kind()
	if minion_mode:
		kind = pick(minion_kinds())
	var is_boss: bool = Game.is_boss_day() and boss == null and spawned >= total_customers and not minion_mode
	if "--boss" in OS.get_cmdline_args() and spawned == 1:
		is_boss = true
	if is_boss:
		kind = "king"
	for a in OS.get_cmdline_args():
		if a.begins_with("--kind=") and spawned == 1:
			kind = a.substr(7)
	if maga_now:
		kind = "maga"
	var p = pick(avail)
	# кооп: ношу на двоих заказывают пораньше (иначе может не дойти очередь)
	for q in avail:
		if q.duo and (randf() < 0.45 or ("--cowfirst" in OS.get_cmdline_args() and q.box_type == "cow")):
			p = q
			break
	if kind == "giant":
		# великан любит холодное
		for q in avail:
			if q.box_type == "frozen" and not q.melted:
				p = q
	var c = Customer.new()
	# Мошенник: оборотень почти всегда, остальные иногда (с 3-й смены)
	# 0.31: мошенником может быть любой обычный клиент; оборотни, гоблины и воры — чаще
	var scam_chance := 0.0
	var no_scam: bool = kind in ["king", "maga", "minion_a", "minion_b"] or is_boss or minion_mode
	if no_scam or Game.day < 2:
		scam_chance = 0.0
	elif kind == "werewolf":
		scam_chance = 0.6
	elif kind in ["goblin", "thief"]:
		scam_chance = 0.25
	else:
		scam_chance = 0.05 if Game.day < 3 else 0.1
	for a in OS.get_cmdline_args():
		if a == "--scam" and spawned == 1:
			scam_chance = 1.0
	if Game.card == "scam" and spawned % 3 == 0 and not kind in ["king", "inspector"] and not is_boss:
		scam_chance = 1.0
	if Game.is_tut():
		scam_chance = 1.0 if spawned == 3 else 0.0  # обучение: третий — мошенник
	c.scammer = randf() < scam_chance
	c.receipt_code = p.code
	if c.scammer:
		c.fake = pick(["seal", "code"])
		if c.fake == "code":
			var other: String = pick(CODES)
			while other == p.code:
				other = pick(CODES)
			c.receipt_code = other
	c.grabber = kind == "thief" and (randf() < 0.5 or "--grab" in OS.get_cmdline_args()) and not Game.is_tut()
	if p.valuable:
		c.safe_pin = p.get_meta("pin")
		if c.scammer:
			c.safe_pin = str(100 + randi() % 900)
	c.mischief = rand_range(3.0, 5.0)
	if maga_now:
		c.scammer = false
		c.fake = ""
		c.receipt_code = p.code
		c.grabber = false
		maga_c = c
	if is_boss:
		c.scammer = false
		c.fake = ""
		c.receipt_code = p.code
		c.grabber = false
	var opts := []
	for l in KINDS[kind][1]:
		opts.append(tr(l))
	opts += Mods.lines_for(kind, Settings.lang)
	# 0.32.3: одна и та же фраза два раза подряд у одного вида (Мага приходит редко — повтор бросался в глаза)
	var last_key := "last_line_" + kind
	if opts.size() > 1 and Game.has_meta(last_key):
		opts.erase(Game.get_meta(last_key))
	var fmt: String = pick(opts)
	Game.set_meta(last_key, fmt)
	var line: String = fmt % disp(p.code)
	if is_boss:
		line = tr("Я — Тёмный Почтмейстер. Мне %s. И это только начало.") % disp(p.code)
	var pat: float = Game.patience() * rand_range(0.85, 1.15) * PATIENCE_MULT.get(kind, 1.0)
	if is_boss:
		pat *= 2.5
	if Game.decor.has("plant"):
		pat *= 1.05
	var boss_art := is_boss and ResourceLoader.exists("res://assets/chars/boss_idle.png")
	if p.duo:
		pat *= 1.8  # вдвоём тащить долго: клиент готов подождать
	var trait := ""
	if Game.mode == "career" and Game.day >= 2 and not Net.active and not Game.is_tut() and not is_boss \
			and not minion_mode and not kind in ["king", "maga"] and randf() < 0.35:
		trait = pick(TRAITS.keys())
	if trait != "":
		c.set_meta("trait", trait)
		pat *= {"hurry": 0.65, "chatty": 1.4, "stingy": 1.2, "clumsy": 1.0}[trait]
	c.setup(kind, _char_frames("boss" if boss_art else kind), p.code, line, pat)
	if is_boss:
		boss = c
		boss_left = 3
		boss_phase = 1
		c.scale = Vector3.ONE * (1.15 if boss_art else 1.3)
		if not boss_art:
			c.sprite.modulate = Color(0.45, 0.28, 0.6)  # пока нет своего спрайта: тёмный король
		Sfx.play_music("music_boss")
	if not kind in Game.seen_kinds:
		Game.seen_kinds.append(kind)
		if KIND_HINTS.has(kind) and tut_step < 0:
			_flash(tr("Новый клиент: %s\n%s") % [tr(KINDS[kind][0]), tr(KIND_HINTS[kind])], 5.0)
	c.door = DOOR
	c.slot = slot
	c.translation = DOOR
	add_child(c)
	customers.append(c)
	Sfx.play("doorbell", 0.03, -3.0)
	c.connect("left", self, "_on_customer_left", [c])
	c.connect("arrived", self, "_on_customer_arrived", [c])
	c.connect("escaped", self, "_on_thief_escaped", [c])
	var target := Vector3(SLOTS[max(slot, 0)] + rand_range(-0.4, 0.4), 0, 0.9)
	if to_queue:
		c.slot = -1
		target = _queue_pos(queue.size())
		queue.append(c)
	c.set_meta("target", target)
	returns.maybe_mark(c, kind)
	rare.on_spawn(c)
	if to_queue:
		c.queue_at(target)
	else:
		c.walk_to(target, "arrive")
	c.net_id = spawned
	Mods.emit_signal("customer_spawned", self, c)
	if Net.active:
		rpc("net_customer", c.net_id, kind, p.code, line, c.slot, pat, target, c.scammer, c.fake, c.receipt_code)
		if c.has_meta("vip"):
			rare.rpc("net_vip", c.net_id)
	_refresh_hud()
	# следующий подтянется сам, если есть свободное место (по часам — по расписанию)
	if not clock_mode() and customers.size() < Game.max_at_once():
		if Game.event == "rush":
			_spawn_customer_later(rand_range(2.0, 4.0))
		else:
			_spawn_customer_later(rand_range(4.0, 8.0))
	# вторая поставка в середине смены
	if not wave2_done and (spawned >= total_customers / 2 or (clock_mode() and shift_t >= SHIFT_SEC * 0.5)):
		wave2_done = true
		_portal_wave_later(3.0, incoming.size())
	return true


func _char_frames(kind: String) -> Dictionary:
	var fr := {}
	for f in ["idle", "happy", "angry", "walk", "walk2", "back", "back_walk", "back_walk2", "run",
			"hold", "point", "carry", "carry2", "back_carry", "back_carry2", "steal", "sleep", "sleep2", "wake", "zzz",
			"jump_crouch", "jump_air", "jump_land"]:
		var path := "res://assets/chars/%s_%s.png" % [kind, f]
		if ResourceLoader.exists(path):
			var t: Texture = load(path)
			t.flags = 0
			fr[f] = t
	return fr


func _on_customer_left(happy: bool, c) -> void:
	if Net.active:
		rpc("net_customer_leave", c.net_id, happy, c.bubble_text)
	_drop_receipt(c)
	returns.on_left(c)
	if c == maga_c:
		maga_pending = false
		if happy:
			_maga_reward()
	if c.kicked:
		pass  # штраф/награда уже посчитаны у кнопки
	elif not happy and c.scammer:
		if tut_step == 4:
			tut_step = 5
		_flash(tr("Мошенник ушёл ни с чем."), 2.0)
	elif not happy:
		failed += 1
		stat("angry")
		streak = 0
		var fine := 5 - 2 * Game.lvl("bell")
		if Game.card == "dragon":
			fine *= 3
		_fine(fine)
		_flash(tr("Клиент ушёл злой. -%d монет") % fine, 2.0)
		if not Net.active:
			fun._count(Net.my_id(), "oops")  # в одиночке злой клиент — косяк
		_hardcore_check()
	_customer_gone(c)


func _customer_gone(c) -> void:
	customers.erase(c)
	_on_minion_gone(c)
	if c in queue:
		queue.erase(c)
	if clock_mode():
		_promote_queue()
	_refresh_hud()
	if spawned >= total_customers and (not clock_mode() or shift_t >= SHIFT_SEC):
		if customers.empty():
			yield(get_tree().create_timer(2.0, false), "timeout")
			if customers.empty():
				_end_shift()
	elif not clock_mode():
		_spawn_customer_later(rand_range(2.0, 4.0))


func _on_customer_arrived(c) -> void:
	_refresh_hud()
	if c.has_meta("ret"):
		returns.on_arrived(c)
		return
	_make_receipt(c)
	if c.has_meta("trait"):
		c._say(tr(TRAIT_LINES[c.get_meta("trait")]), Color(0.85, 0.95, 1.0), 3.0)
	if served >= 1 or spawned >= 2:
		_tip("receipt")
	if c.safe_pin != "":
		_tip("safe")
	if c.kind == "thief":
		_tip("golem" if golem else "thief")
	var op = _parcel_by_code(c.order)
	if op and op.box_type in ["living", "mimic"] and cage_area:
		_tip("cage")
	if Game.lvl("sorter") > 0 and _use_sorter():
		for q in parcels:
			if is_instance_valid(q) and q.code == c.order:
				q.set_highlight(true)
	if c.kind == "king":
		for w in waiting():
			if w != c:
				w.patience -= 6.0
				w._say(tr("Эй! Король без очереди?!"), Color(1, 0.6, 0.3), 2.0)
	if c.scammer and tut_step >= 0 and Game.is_tut():
		tut_step = 4
	elif c.scammer and not "hint_receipt" in Game.seen_kinds:
		Game.seen_kinds.append("hint_receipt")
		_flash(tr("Посмотри на ЧЕК на стойке! Подделка (кривая печать или чужой номер)?\nЖми красную кнопку «ВОН!» у окна"), 6.0)
	if tut_step == 0:
		tut_step = 1


func _make_receipt(c) -> void:
	var x: float = c.global_transform.origin.x
	var r := prop("receipt_fake" if c.fake == "seal" else "receipt", Vector3(x + 0.55, 0.98, 0.15), PI, 0.36)
	r.rotation.x = 0.15
	var body := StaticBody.new()
	body.collision_layer = 16
	body.collision_mask = 0
	var cs := CollisionShape.new()
	var sh := BoxShape.new()
	sh.extents = Vector3(0.16, 0.2, 0.1)
	cs.shape = sh
	body.add_child(cs)
	var who: String = _who(c)
	var t := tr("ЧЕК (%s): заказ %s. Печать на месте.") % [who, disp(c.receipt_code)]
	if c.fake == "seal":
		t = tr("ЧЕК (%s): заказ %s. Печать какая-то КРИВАЯ...") % [who, disp(c.receipt_code)]
	# номер, который клиент назвал, рядом с номером на чеке: липовый номер видно сразу, если сравнить
	t += "\n" + tr("Клиент просит посылку %s") % disp(c.order)
	if c.safe_pin != "":
		t += "  " + tr("Код сейфа: %s") % ("%s-%s-%s" % [c.safe_pin[0], c.safe_pin[1], c.safe_pin[2]])
	body.set_meta("look", t)
	body.set_meta("receipt_of", c)
	r.add_child(body)
	c.receipt = r


func _drop_receipt(c) -> void:
	if c.receipt and is_instance_valid(c.receipt):
		c.receipt.queue_free()
	c.receipt = null


func _button_up(spr) -> void:
	if is_instance_valid(spr):
		spr.texture = tex("props/button_up", false)


func _press_kick(btn) -> void:
	if net_client():
		rpc_id(1, "net_req_kick", btn.get_meta("slot"))
		return
	var slot: int = btn.get_meta("slot")
	var spr = kick_buttons.get(slot)
	if spr:
		spr.texture = tex("props/button_down", false)
		get_tree().create_timer(0.35, false).connect("timeout", self, "_button_up", [spr])
	Sfx.play("kick", 0.0, -2.0)
	var c = null
	for w in waiting():
		if w.slot == slot:
			c = w
	if c == null:
		_flash(tr("У этого окна никого нет."), 1.5)
		return
	if returns.on_kick(c):
		return
	if c.scammer:
		if tut_step == 4:
			tut_step = 5
		stat("scam")
		Ach.add("kicked")
		var rw := 45 if Game.card == "scam" else 15
		money += rw
		_flash(tr("Мошенник разоблачён! +%d монет") % rw, 2.5)
		c.leave_kicked(tr("Р-р-р... Ладно, ухожу!"))
	else:
		_fine(10)
		failed += 1
		stat("kicked_honest")
		streak = 0
		_flash(tr("Это был честный клиент! -10 монет"), 2.5)
		fun._count(kick_by if kick_by > 0 else Net.my_id(), "oops")
		c.leave_kicked(tr("За что?! Я с настоящим чеком!"))
		_hardcore_check()
	_refresh_hud()


func _on_thief_escaped(c) -> void:
	if Net.active:
		rpc("net_customer_leave", c.net_id, true, tr("Пока, лохи!"))
	var b = c.drop_loot()
	if b and is_instance_valid(b):
		b.stolen = true
		parcels.erase(b)
		var owner_c = _customer_for(b.code)
		b.queue_free()
		if owner_c:
			owner_c._say(tr("Это же была МОЯ посылка!"), Color(1, 0.35, 0.3), 2.0)
			owner_c.leave(false)
	_fine(10)
	stat("stolen")
	_flash(tr("Вор утащил посылку! -10 монет"), 2.5)
	_customer_gone(c)


# волшебная подсветка: 3/4/5 раз за смену по уровню
var sorter_used := 0


func sorter_max() -> int:
	return [3, 4, 5][int(clamp(Game.lvl("sorter"), 1, 3)) - 1]


func _use_sorter() -> bool:
	if Game.card == "nohints":
		_flash(tr("Сегодня без подсказок (карточка смены)."), 1.5)
		return false
	if sorter_used >= sorter_max():
		return false
	sorter_used += 1
	var left := sorter_max() - sorter_used
	_flash(tr("Подсветка: осталось %d на смену") % left if left > 0 else tr("Подсветка: последняя на эту смену"), 1.5)
	return true


func golem_rest_sec() -> float:
	return GOLEM_REST[int(clamp(Game.lvl("golem"), 1, GOLEM_REST.size())) - 1]


func _golem_to_sleep() -> void:
	if not golem:
		return
	golem.pose = ""
	golem.go(_golem_route(GOLEM_POST), 2.0)
	golem.say(tr("Уф... Голем отдыхает. Следующего лови сам!"), Color(0.8, 0.9, 1.0), 3.0)
	yield(golem, "arrived")
	if golem and golem_rest > 0.0:
		golem.pose = "sleep"  # сидит и храпит (лист 108)


func _golem_wake() -> void:
	golem.pose = "wake"
	if is_open:
		golem.say(tr("Голем снова на посту!"), Color(1, 0.8, 0.4), 2.0)
	yield(get_tree().create_timer(1.2, false), "timeout")
	if golem and golem.pose == "wake":
		golem.pose = ""


func _thief_drop(c, by_golem: bool) -> void:
	var b = c.drop_loot()
	if b and is_instance_valid(b):
		b.held = false
		_toss_back(b)
	if by_golem:
		money += 5
		_flash(tr("Голем поймал вора! +5 монет"), 2.5)
	else:
		money += 5
		_flash(tr("Попал в вора! Посылка спасена. +5 монет"), 2.5)
	c.leave_kicked(tr("Ай-ай! Отпусти!"))
	_refresh_hud()


func _thief_grab(c, b) -> void:
	_drop_receipt(c)
	b.held = true
	b.mode = RigidBody.MODE_KINEMATIC
	c.run_off_with(b)
	_ring_alarm()
	if golem and golem_rest <= 0.0:
		_flash(tr("ВОР! Голем, держи его!"), 2.0)
		golem.go([Vector3(4.6, 0, 2.6)], 4.0)
		golem.say(tr("СТОЯТЬ!"), Color(1, 0.8, 0.4), 2.0)
		yield(get_tree().create_timer(1.0, false), "timeout")
		if is_instance_valid(c) and c.state == "running":
			golem.pose = "hold"
			_thief_drop(c, true)
			golem_rest = golem_rest_sec()
			yield(get_tree().create_timer(1.5, false), "timeout")
			_golem_to_sleep()
	elif golem:
		golem.say(tr("Хр-р-р... (отдыхает ещё %d с)") % int(ceil(golem_rest)), Color(0.8, 0.9, 1.0), 2.5)
		_flash(tr("ВОР! Голем отдыхает — попади в вора коробкой!"), 2.5)
	else:
		_flash(tr("ВОР схватил посылку! Попади в него коробкой!"), 2.5)


func _on_mimic_bite(p) -> void:
	stat("mimic")
	_tip("mimic")
	_fine(2)
	_flash(tr("Мимик укусил! -2 монеты. Он успокоится через пару секунд"), 2.0)
	_refresh_hud()


func _on_parcel_melted(p) -> void:
	stat("melted")
	_flash(tr("Замороженная посылка %s растаяла! Держи такие в ларе") % disp(p.code), 2.5)


func waiting() -> Array:
	var r := []
	for c in customers:
		if is_instance_valid(c) and c.state == "at_counter":
			r.append(c)
	return r


func _customer_for(code: String):
	for c in waiting():
		if c.order == code:
			return c
	return null


func _nearest_waiting(x: float, max_dx := 99.0):
	var best = null
	var bd := max_dx
	for c in waiting():
		var d: float = abs(c.global_transform.origin.x - x)
		if d < bd:
			bd = d
			best = c
	return best


func _physics_process(delta: float) -> void:
	_net_tick(delta)
	if net_client():
		_update_warehouse()
		return
	_update_rules(delta)
	_update_warehouse()
	for b in parcels:
		if not is_instance_valid(b) or b.held or b.delivered:
			continue
		var pos: Vector3 = b.global_transform.origin
		# Попадание коробкой в лицо любому клиенту
		if b.thrown and not b.hit_done and b.linear_velocity.length() > 3.0:
			if fun.check_ff(b, pos):
				continue
			for c in customers:
				if not is_instance_valid(c) or c.state == "leaving" or c.kind == "ghost":
					continue
				if _hits_customer(c, pos):
					b.hit_done = true
					if c.state == "running":
						c.on_hit()
						_thief_drop(c, false)
						break
					if c.kind == "dwarf" and c.order == b.code and c.state == "at_counter":
						b.bonus_catch = true
						_deliver(b, c, 0)
						return
					var v: Vector3 = b.linear_velocity
					b.linear_velocity = Vector3(v.x * 0.2, 1.5, -abs(v.z) * 0.35 - 1.0)
					fun.on_oops(b)
					_on_face_hit(c, float(b.get_meta("power")) if b.has_meta("power") else 0.5)
					break
		# Сбить фонарь броском
		if b.thrown and b.linear_velocity.length() > 3.0:
			for ln in lanterns:
				if ln[2] <= 0.0 and pos.distance_to(ln[0].global_transform.origin) < 0.55:
					_lantern_off(ln)
					b.set_meta("grace", OS.get_ticks_msec() + 4000)  # упала на стойку: не «чужая посылка»
		# Коробка улетела в зал: хозяин забирает, остальные кидают обратно
		if pos.z > 0.55 and pos.y < 0.8 and b.mode == RigidBody.MODE_RIGID:
			b.hall_time += delta
			if b.hall_time > 1.2:
				b.hall_time = 0.0
				var owner_c = _customer_for(b.code)
				if owner_c:
					_deliver(b, owner_c, 5)
					return
				_toss_back(b)
		else:
			b.hall_time = 0.0

	for b in counter_area.get_overlapping_bodies():
		if not b.is_in_group("parcel") or b.held or b.delivered or b.has_meta("ret") or b.has_meta("tossed"):
			continue
		if b.linear_velocity.length() > 0.6:
			continue
		var owner_c = _customer_for(b.code)
		if owner_c:
			_deliver(b, owner_c, 0)
			return
		var near = _nearest_waiting(b.global_transform.origin.x, 2.2)
		if b.has_meta("grace") and OS.get_ticks_msec() < int(b.get_meta("grace")):
			if near:
				b.rejected_by = near.get_instance_id()
			continue
		if near and b.rejected_by != near.get_instance_id():
			b.rejected_by = near.get_instance_id()
			# коробка давно лежит на стойке (её никто не трогал): клиент на неё не претендует и не ругается
			if OS.get_ticks_msec() - int(b.dropped_ms) < 4000:
				near.reject()


func _hits_customer(c, pos: Vector3) -> bool:
	# хитбокс клиента: столбик по спрайту от плеч до макушки (раньше был шар у головы,
	# и коробка, попавшая в грудь или в макушку высокого клиента, пролетала насквозь)
	var o: Vector3 = c.global_transform.origin
	var flat := Vector2(pos.x - o.x, pos.z - o.z).length()
	return flat < 0.45 and pos.y > o.y + c.base_y * 0.95 and pos.y < o.y + c.base_y * 2.0 + 0.15


const THROW_WEAK := 0.35  # ниже — слабый бросок (как на шкале)
const THROW_STRONG := 0.75  # выше — сильный


func _on_face_hit(c, power := 0.5) -> void:
	hits += 1
	Ach.unlock("ACH_FACE_HIT")
	stat("orc_hit" if c.kind == "orc" else "hit")
	# кого броском не выгнать: орк (ему нравится), босс, Мага и клиенты обучения
	var stays: bool = c.kind == "orc" or c == boss or c == maga_c or Game.is_tut()
	if not stays and power >= THROW_STRONG:
		# сильный бросок: клиента откидывает, и он убегает (штраф как за злого клиента)
		c.on_hit()
		fun.shake(0.25, 0.0)
		c.flee_hit(pick([tr("АААА! Убивают!"), tr("Да ну вас, ухожу отсюда!"), tr("Я в другой пункт пойду!")]), true)
		return
	c.on_hit()
	if not stays:
		c.hit_count += 1
		if c.hit_count >= 2:
			c.flee_hit(pick([tr("Всё, с меня хватит!"), tr("Второй раз?! Я ухожу!")]), false)
			return
	if rare.on_face_hit():
		pass
	elif Game.event == "inspector":
		_fine(15)
		_flash(tr("Инспектор всё видел! -15 монет"), 2.0)
	elif c.kind == "orc":
		money += 5
		_flash(tr("Орк оценил бросок. +5 монет"), 2.0)
	else:
		_fine(3)
		_flash(tr("Прямо в лицо! -3 монеты"), 2.0)
	_refresh_hud()


func _on_parcel_exploded(p) -> void:
	var pos: Vector3 = p.global_transform.origin
	fun.on_oops(p)
	Sfx.play_at("boom", pos, 0.05, 8.0)
	# вспышка
	var fl := OmniLight.new()
	fl.light_color = Color(1, 0.6, 0.2)
	fl.light_energy = 6.0
	fl.omni_range = 7.0
	fl.translation = pos
	add_child(fl)
	var ball := MeshInstance.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 8
	sm.rings = 4
	ball.mesh = sm
	var bm := unshaded(Color(1, 0.65, 0.2))
	bm.flags_transparent = true
	ball.material_override = bm
	ball.translation = pos
	add_child(ball)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(ball, "scale", Vector3.ONE * 4.0, 0.35)
	tw.tween_property(bm, "albedo_color:a", 0.0, 0.35)
	tw.tween_property(fl, "light_energy", 0.0, 0.5)
	tw.chain().tween_callback(ball, "queue_free")
	tw.tween_callback(fl, "queue_free")
	# раскидывает коробки вокруг
	for q in parcels:
		if is_instance_valid(q) and q != p and not q.held and not q.delivered and q.mode == RigidBody.MODE_RIGID:
			var d: Vector3 = q.global_transform.origin - pos
			if d.length() < 3.0:
				q.sleeping = false
				q.apply_central_impulse((d.normalized() + Vector3.UP * 0.6) * (3.0 - d.length()) * 3.0 * q.mass)
	# игрока толкает
	var pd: Vector3 = player.global_transform.origin - pos
	if pd.length() < 3.0:
		player.velocity += (pd.normalized() + Vector3.UP * 0.3) * (3.0 - pd.length()) * 3.0
	# клиенты рядом в шоке
	for c in customers:
		if is_instance_valid(c) and c.global_transform.origin.distance_to(pos) < 4.0:
			c.scare()
	_fine(10)
	stat("boom")
	_flash(tr("БАБАХ! Осторожнее со взрывными! -10 монет"), 2.5)
	_refresh_hud()
	if p.box_type == "timer" and not p.delivered and not net_client():
		# бомба с таймером разносит саму себя: посылки больше нет, клиент уходит ни с чем
		if p in player.stack:
			player.stack.erase(p)
		p.held = false
		p.delivered = true
		p.mode = RigidBody.MODE_STATIC
		p.collision_layer = 0
		var tw2 := create_tween()
		tw2.tween_property(p, "scale", Vector3.ONE * 0.05, 0.25)
		tw2.tween_callback(self, "_free_parcel", [p])
		for c in customers:
			if is_instance_valid(c) and c.order == p.code and c.state in ["walking_in", "at_counter"]:
				c._say(tr("Моя посылка... взорвалась?!"), Color(1, 0.4, 0.3), 2.5)
				c.patience = min(c.patience, 2.5)


func _on_parcel_cracked(p) -> void:
	if p.cracks == 1:
		_flash(tr("Хрусь! Хрупкая посылка треснула..."), 2.0)
	if Net.active and Net.is_host:
		rpc("net_crack", p.code, p.cracks)


remote func net_crack(code: String, n: int) -> void:
	if get_tree().get_rpc_sender_id() != 1:
		return
	var p = _parcel_by_code(code)
	if p and p.cracks < n:
		p.cracks = n
		p._add_crack()
		Sfx.play_at("crack", p.global_transform.origin, 0.1, 2.0)


func _toss_back(b) -> void:
	# Клиент закидывает коробку обратно на стойку. Сама она никому не уходит: выдать её можно, только взяв в руки
	b.mode = RigidBody.MODE_KINEMATIC
	b.set_meta("tossed", true)
	var x: float = clamp(b.global_transform.origin.x, -6.0, 6.0)
	var near = _nearest_waiting(x)
	if near:
		x = near.global_transform.origin.x + rand_range(-0.6, 0.6)
	var tw := create_tween()
	tw.tween_property(b, "global_transform:origin", Vector3(x, 2.2, 0.2), 0.35)
	tw.tween_property(b, "global_transform:origin", Vector3(x, 1.3, -0.15), 0.25)
	tw.tween_callback(self, "_unfreeze", [b])
	if near:
		near._say(tr("Держи своё обратно!"), Color(1, 0.8, 0.4), 1.5)


func _unfreeze(b) -> void:
	if is_instance_valid(b):
		b.mode = RigidBody.MODE_RIGID
		b.sleeping = false
		b.linear_velocity = Vector3.ZERO


# выданная посылка исчезает: убираем и из списка, чтобы циклы не наткнулись на удалённый объект
func _free_parcel(p) -> void:
	parcels.erase(p)
	if is_instance_valid(p):
		p.queue_free()


func _deliver(p, c, penalty: int) -> void:
	if c.kind == "thief" and c.grabber and c.state == "at_counter":
		# вор хватает посылку и сбегает, не заплатив
		_thief_grab(c, p)
		return
	p.delivered = true
	p.mode = RigidBody.MODE_STATIC
	var fuse_was: float = p.fuse
	p.fuse = -1.0
	var tw := create_tween()
	tw.tween_property(p, "global_transform:origin", c.global_transform.origin + Vector3(0, 1.0, 0), 0.4)
	tw.tween_callback(self, "_free_parcel", [p])
	Mods.emit_signal("parcel_delivered", self, p, c)
	if tut_step >= 0 and tut_step < 3:
		tut_step = 3
	if c.scammer:
		# отдали посылку мошеннику
		fun.on_scam(p)
		_fine(20)
		Sfx.play("reject", 0.0, -2.0)
		_flash(tr("Это был МОШЕННИК! Чужая посылка уплыла. -20 монет"), 2.5)
		streak = 0
		c.leave_with(tr("Хе-хе, спасибо, растяпа!"), true)
		_refresh_hud()
		return
	fun.on_served(p)
	# v0.31: деньги копятся медленнее (было 10 + до 15 за скорость)
	var bonus := int(c.patience / c.max_patience * 10.0)
	if Game.card == "dragon":
		bonus *= 2
	var trait: String = c.get_meta("trait") if c.has_meta("trait") else ""
	if trait == "hurry":
		bonus *= 2
	var earned := int(max(1, 7 + bonus - penalty))
	var extra := ""
	if p.cursed:
		earned += 10
		extra += tr("  (за проклятую +10)")
	if penalty > 0:
		extra += tr("  (поднял с пола, -%d)") % penalty
	if PAY.has(p.box_type) and not p.melted:
		earned += PAY[p.box_type] + (15 if p.duo and p.box_type == "chest" else 0)
		var names := {"chest": tr("сундук"), "mimic": tr("мимик"), "living": tr("живая"), "frozen": tr("холодная"), "heavy": tr("тяжёлая"), "gift": tr("чаевые за подарок"), "cow": tr("корова")}
		extra += "  (%s +%d)" % [names[p.box_type], PAY[p.box_type]]
	if p.box_type == "timer" and fuse_was != 0.0:
		earned += 10
		extra += tr("  (успел до взрыва +10)")
	if c.kind == "witch" and p.cursed:
		earned += 10
		extra += tr("  (ведьма в восторге +10)")
	if c.kind == "goblin":
		if c.patience > c.max_patience * 0.7:
			earned += 5
			extra += tr("  (гоблин доволен +5)")
		elif c.patience < c.max_patience * 0.3:
			earned -= 5
			extra += tr("  (гоблин выторговал -5)")
	if p.get("bonus_catch"):
		earned += 5
		extra += tr("  (гном поймал +5)")
	if c.kind == "ghost":
		earned = int(earned * 0.6)
		extra += tr("  (призраки платят мало)")
	if c.kind == "king":
		earned *= 2
		extra += tr("  (король платит x2)")
	if c.kind == "giant" and p.box_type == "frozen" and not p.melted:
		earned *= 2
		extra += tr("  (великан доволен холодным x2)")
	if Game.event == "rush":
		earned = int(earned * 1.5)
		extra += "  (x1.5)"
	var pm := Game.pay_mult()
	if abs(pm - 1.0) > 0.02:
		earned = int(round(earned * pm))
		extra += "  (" + tr("репутация") + " x%.2f)" % pm
	if Game.pay_rate() < 1.0:
		earned = int(round(earned * Game.pay_rate()))
		extra += "  (" + tr("тариф гильдии") + " x%.2f)" % Game.pay_rate()
	if trait == "stingy":
		earned = int(round(earned * 0.7))
		extra += "  (" + tr("скряга") + " x0.7)"
	elif trait == "chatty":
		earned -= 2
		extra += "  (" + tr("болтун заговорил зубы") + " -2)"
	elif trait == "clumsy":
		earned += 4
		extra += "  (" + tr("растяпа извиняется") + " +4)"
	if Game.card == "fragile" and p.box_type == "fragile" and p.cracks == 0:
		earned *= 2
		extra += "  (" + tr("Хрупкий день") + " x2)"
	if abs(Game.card_pay() - 1.0) > 0.01:
		earned = int(round(earned * Game.card_pay()))
		extra += "  (" + tr(Game.CARDS[Game.card][0]) + " x%.1f)" % Game.card_pay()
	var broken := ""
	if p.box_type == "fragile" and p.cracks > 0:
		broken = tr("Оно же РАЗБИТО!")
	elif p.melted:
		broken = tr("Оно же РАСТАЯЛО! Лужа какая-то...")
	elif p.box_type == "timer" and fuse_was == 0.0:
		broken = tr("Оно... дымится?!")
	if broken != "":
		earned = 2
		extra = tr("  (испорчено, почти ничего)")
		fun.on_oops(p)  # доска позора: испорченная посылка
	earned = int(max(1, earned))
	var vipb: int = rare.vip_bonus(c, earned)
	if vipb > 0:
		earned += vipb
		extra += tr("  (VIP: втройне!)")
	money += earned
	served += 1
	Ach.add("delivered")
	if c.max_patience - c.patience < 5.0:
		Ach.unlock("ACH_FAST")
	if Game.mode == "career" and Game.bank + money >= 2000:
		Ach.unlock("ACH_BANK_2000")
	if broken != "":
		stat("broken")
	else:
		if p.cursed:
			stat("cursed")
		if p.box_type in ["heavy", "chest"]:
			stat("heavy")
		if p.box_type == "gift":
			stat("gift")
		if p.box_type == "frozen":
			stat("frozen")
		if c.patience > c.max_patience * 0.7:
			stat("fast")
		if c.kind == "king":
			stat("king")
	streak += 1
	stats["streak"] = int(max(stats.get("streak", 0), streak))
	if c == boss:
		boss_left -= 1
		if boss_phase == 1:
			_boss_phase2(c)
			_refresh_hud()
			return
		if boss_left > 0:
			_boss_next(c)
			_refresh_hud()
			return
	Sfx.play("coin", 0.05, -2.0)
	var msg: String = tr("+%d монет%s") % [earned, extra]
	_flash(msg, 2.0)
	if p.get("bonus_catch"):
		c.leave_with(tr("Ловко! Курьер курьера видит издалека!"), true)
	elif broken != "":
		c.leave_with(broken, false)
	elif p.box_type == "gift":
		c.leave_with(tr("Ой, подарочек! Держи на чай!"), true)
	elif c.kind == "king":
		c.leave_with(tr("Королевская щедрость! Держи золото!"), true)
	else:
		c.leave(true)
	_refresh_hud()


# v0.31: дань Златочешую в конце каждой третьей смены. Платим из заработка смены, потом из кассы
func _settle_quota() -> String:
	if not Game.quota_on() or Game.day != Game.quota_day() or Net.active and not Net.is_host:
		return ""
	var due := Game.quota_due()
	var avail: int = Game.bank + money
	var pay: int = min(due, max(0, avail))
	var from_m: int = min(pay, max(0, money))
	money -= from_m
	Game.bank -= pay - from_m
	if pay >= due:
		Game.quota_debt = 0
		Game.quota_miss = 0
		var t := tr("ДАНЬ ЗЛАТОЧЕШУЮ: %d монет уплачено.") % due
		if avail - due >= due:
			Game.tokens += 1
			t += "\n" + tr("Дракон доволен: в кассе ещё столько же. +1 жетон")
		Sfx.play("coin", 0.0, 0.0)
		return t
	# не хватило
	if hardcore_on():
		_hardcore_fired(tr("УВОЛЕН!\n\nНе собрал дань Златочешую. Дракон забрал ключи.\nТы дошёл до смены %d."))
		return "FIRED"
	var short: int = due - pay
	Game.quota_debt = int(ceil(short * 1.25))
	Game.quota_miss += 1
	Game.add_rep(-10)
	var t2 := tr("ДАНЬ ЗЛАТОЧЕШУЮ: не хватило %d монет!\nДолг с надбавкой (%d) добавлен к следующей дани. Репутация -10.") % [short, Game.quota_debt]
	if Game.quota_miss >= 3:
		# 0.31.1: третий раз подряд без дани — конец карьеры
		_hardcore_fired(tr("КОНЕЦ ИГРЫ!\n\nТретий раз подряд без дани. Златочешуй забрал пункт.\nТы дошёл до смены %d."), false)
		return "FIRED"
	if Game.quota_miss == 2:
		var best := ""
		var best_p := -1
		for id in Game.upgrades:
			var lv := Game.bought(id)
			if lv <= 0 or not Game.UPGRADES.has(id):
				continue
			var p: int = Game.UPGRADES[id][3][min(lv - 1, Game.UPGRADES[id][3].size() - 1)]
			if p > best_p:
				best_p = p
				best = id
		if best != "":
			Game.upgrades[best] = Game.bought(best) - 1
			t2 += "\n" + tr("Второй раз подряд! Дракон забрал улучшение: %s (уровень -1).") % tr(Game.UPGRADES[best][0])
		else:
			# 0.32: улучшений нет — забирает самый дорогой декор, а нет и декора — репутацию
			var dbest := ""
			var dp := -1
			for id in Game.decor:
				if Career.DECOR.has(id) and int(Career.DECOR[id][2]) > dp:
					dp = int(Career.DECOR[id][2])
					dbest = id
			if dbest != "":
				Game.decor.erase(dbest)
				Game.decor_pos.erase(dbest)
				t2 += "\n" + tr("Второй раз подряд! Дракон забрал декор: %s.") % tr(Career.DECOR[dbest][0])
			else:
				Game.add_rep(-20)
				t2 += "\n" + tr("Второй раз подряд! Забрать нечего — дракон ославил пункт. Репутация -20.")
		t2 += "\n" + tr("Третий раз — и пункт отберут!")
	Sfx.play("reject", 0.0, -2.0)
	return t2


func _quota_line() -> String:
	if not Game.quota_on():
		return ""
	var left := Game.quota_day() - Game.day
	var when := tr("в конце этой смены")
	if left == 1:
		when = tr("в конце следующей смены")
	elif left > 1:
		when = tr("в конце смены %d") % Game.quota_day()
	return tr("Дань Златочешую: %d монет, %s (в кассе %d)") % [Game.quota_due(), when, Game.bank + money]


func _end_shift() -> void:
	Game.card = ""
	if shift_over or net_client():
		return
	shift_over = true
	Mods.emit_signal("shift_ended", self)
	Sfx.play("shift_end", 0.0, -2.0)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var stars := 3
	if failed > 2:
		stars = 1
	elif failed > 0:
		stars = 2
	var rating := ""
	for k in 3:
		rating += "★" if k < stars else "☆"
	if Game.event == "inspector" and failed == 0 and hits == 0:
		money += 50
	hud_tut.visible = false
	end_buttons.visible = true
	var txt := ""
	var side := []
	if Game.is_tut():
		_end_tutorial()
		return
	if Game.mode == "chaos":
		var best_before := Game.chaos_best
		var score := money
		Game.end_chaos(score)
		chaos_over = true
		txt = tr("ХАОС ОКОНЧЕН\n\nВыдано: %d из %d\nЗлых клиентов: %d\nСчёт: %d\nРекорд: %d") % [served, spawned, failed, score, Game.chaos_best]
		if score >= 1500:
			Ach.unlock("ACH_CHAOS_1500")
		if score > best_before:
			txt += "\n\n" + tr("НОВЫЙ РЕКОРД!")
		end_buttons.get_child(0).text = tr("Ещё раз")
		end_buttons.get_child(1).text = tr("В меню")
		end_buttons.get_child(2).visible = false
	else:
		# задания дня
		var done_n := 0
		if not Game.tasks.empty():
			side.append(tr("ЗАДАНИЯ ДНЯ"))
			for id in Game.tasks:
				var ok := Career.task_done(id, stats, served)
				if ok:
					done_n += 1
				side.append(Career.task_text(id, stats, served, ok))
		var got_tokens: int = Game.add_task_tokens(done_n)
		if not Game.tasks.empty():
			if done_n > 0:
				side.append(tr("Награда: +%d жетон., +%d монет") % [got_tokens, done_n * Career.TASK_COINS])
				if Game.token_parts > 0:
					side.append(tr("До следующего жетона: %d/%d заданий") % [Game.token_parts, Game.TOKEN_PARTS])
			side.append("")
		money += done_n * Career.TASK_COINS
		# книга жалоб
		var revs := Career.reviews(stats, failed, served)
		Game.last_reviews = []
		var rv := 0
		if not revs.empty():
			side.append(tr("КНИГА ЖАЛОБ И ПРЕДЛОЖЕНИЙ"))
			for r in revs:
				var st := ""
				for k in 5:
					st += "★" if k < r[1] else "☆"
				side.append("%s %s: «%s»" % [st, tr(r[2]), tr(r[3])])
				Game.last_reviews.append("%s %s: «%s»" % [st, tr(r[2]), tr(r[3])])
				rv += 1 if r[1] >= 4 else (-1 if r[1] <= 2 else 0)
		var drep: int = {3: 6, 2: 1, 1: -5}[stars] + rv
		var rep_before := Game.rep
		var closed := Game.add_rep(drep)
		var beaten: bool = Game.is_boss_day() and boss != null and boss_left <= 0 and boss_phase == 3
		if beaten:
			Ach.unlock("ACH_BOSS")
		if failed == 0 and served >= 5:
			Ach.unlock("ACH_NO_COMPLAINTS")
		if Game.rep >= 100:
			Ach.unlock("ACH_REP_100")
		if not Game.tasks.empty() and done_n == Game.tasks.size():
			Ach.unlock("ACH_ALL_TASKS")
		if Game.bank + money >= 2000:
			Ach.unlock("ACH_BANK_2000")
		txt = tr("СМЕНА %d ОКОНЧЕНА\n\nВыдано: %d из %d\nЗлых клиентов: %d\nЗаработано: %d монет\nВсего в кассе: %d\nРейтинг: %s\nРепутация: %d → %d\nЖетоны: %d") % [Game.day, served, spawned, failed, money, Game.bank + money, rating, rep_before, Game.rep, Game.tokens]
		if closed:
			no_day_inc = true
			txt += "\n\n" + tr("Гильдия закрыла пункт за плохие отзывы!\nПереезд в начало района.")
		elif Game.is_boss_day() and not beaten:
			no_day_inc = true
			txt += "\n\n" + tr("Почтмейстер ушёл ни с чем.\nПопробуй последнюю смену ещё раз!")
		var qtxt := _settle_quota()
		if qtxt == "FIRED":
			return
		if qtxt != "":
			txt += "\n\n" + qtxt
		if beaten:
			Game.career_done = true
			credits_pending = true
			side = [tr("ФИНАЛ"), "", tr("Тёмный Почтмейстер получил все свои посылки и... улыбнулся. Впервые за тысячу лет."),
				tr("«Ладно, работник. Этот пункт — лучший во всех королевствах». Он отдал тебе ключи от Гильдии."),
				"", tr("Карьера пройдена! Можно работать дальше в бесконечном режиме."), "",
				tr("Спасибо за игру!") + "  2peaK's Studio", tr("Тестировщик: Мага")]
		Game.save_game()
	var shame: String = fun.board_text()
	Game.shame_last = shame.strip_edges()
	_update_shame_board()
	if shame != "" and Net.active:
		side.append(shame)
		rpc("net_shame", Game.shame_last)
	hud_panel_text.text = txt
	hud_panel_side.text = PoolStringArray(side).join("\n")
	hud_panel.visible = true
	if credits_pending:
		credits_pending = false
		_credits_later()
	if Net.active:
		Ach.unlock("ACH_COOP")
		# личный кошелёк каждому: 10% заработка смены на внешность (касса остаётся общей)
		var w := int(max(0, money) * 0.1)
		_add_wallet(w)
		hud_panel_text.text = txt + _wallet_line(w)
		rpc("net_end_shift", txt + ("\n" + shame if shame != "" else ""), w)


# ---------------------------------------------------------------- rules / events
func _update_rules(delta: float) -> void:
	# фонари снова зажигаются через время
	for ln in lanterns:
		if ln[2] > 0.0:
			ln[2] -= delta
			if ln[2] <= 0.0 and Game.event != "blackout":
				ln[1].visible = true
				ln[0].modulate = Color(1, 1, 1)
	for c in customers:
		if not is_instance_valid(c) or c.state != "at_counter":
			continue
		# Вампир на свету
		if c.kind == "vampire":
			var lit := false
			if Game.event != "blackout":
				for ln in lanterns:
					if ln[1].visible and abs(ln[0].global_transform.origin.x - c.global_transform.origin.x) < 3.2:
						lit = true
			c.drain_mult = 1.7 if lit else 0.7
			if lit and randf() < delta * 0.15:
				c._say(tr("Слишком светло!.. Сбей фонарь!"), Color(1, 0.7, 0.7), 1.5)
		# Дракончик заждался: огонь
		if c.kind == "dragon" and not c.fired and c.patience < c.max_patience * 0.35:
			c.fired = true
			_dragon_fire(c)
		# Вор хватает коробку со стойки
		if c.kind == "thief" and c.grabber:
			c.mischief -= delta
			if c.mischief <= 0.0:
				var b = _counter_box_near(c.global_transform.origin.x, c.order)
				if b:
					_thief_grab(c, b)
				else:
					c.mischief = 1.0
		# Тролль-малыш сшибает коробки со стойки
		if c.kind == "troll":
			c.mischief -= delta
			if c.mischief <= 0.0:
				c.mischief = rand_range(6.0, 9.0)
				var b2 = _counter_box_near(c.global_transform.origin.x, c.order)
				if b2:
					b2.sleeping = false
					b2.apply_central_impulse(Vector3(rand_range(-1, 1), 2.5, -3.0) * b2.mass * 0.5)
					c._say(tr("БУМ! Хи-хи-хи!"), Color(1, 0.9, 0.4), 1.5)
					Sfx.play_at("boing", b2.global_transform.origin, 0.2, 0.0)
				else:
					c._say(pick([tr("А чё это у вас?"), tr("Скучно! Быстрее!"), tr("Мама, смотри, коробки!")]), Color(1, 0.9, 0.6), 1.5)


func _counter_box_near(x: float, except_code: String):
	for b in parcels:
		if not is_instance_valid(b) or b.held or b.delivered or b.code == except_code or b.mode != RigidBody.MODE_RIGID:
			continue
		var p: Vector3 = b.global_transform.origin
		if p.y > 0.95 and p.y < 1.7 and abs(p.z) < 0.5 and abs(p.x - x) < 2.0:
			return b
	return null


func _update_warehouse() -> void:
	var dt := get_physics_process_delta_time()
	lever_cd -= dt
	if conv_mat:
		var bs: float = fun.belt_speed() if fun else 0.9
		conv_mat.uv1_offset.x -= dt * bs * 1.2
		for b in belt_area.get_overlapping_bodies():
			if b.is_in_group("parcel") and not b.held and b.mode == RigidBody.MODE_RIGID:
				b.sleeping = false
				b.linear_velocity.x = max(b.linear_velocity.x, bs)
	if portal_sprite:
		if portal_open_t > 0.0:
			portal_open_t -= dt
			portal_sprite.texture = tex("props/portal_%d" % (1 + int(portal_open_t / 0.15) % 2), false)
		elif portal_sprite.texture.resource_path.find("portal_0") < 0:
			portal_sprite.texture = tex("props/portal_0", false)
	if net_client():
		if freezer_area:
			var pd2: Vector3 = player.global_transform.origin - FREEZER
			pd2.y = 0
			_set_lid(pd2.length() < 2.4)
		return
	# сортировка: коробка из портала легла на свой стеллаж
	for p in parcels:
		if not is_instance_valid(p) or p.held or p.delivered or p.sorted or not p.from_portal:
			continue
		if p.linear_velocity.length() > 0.3:
			continue
		var si := _shelf_at(p.global_transform.origin)
		if si >= 0 and si == shelf_for(p.code) and Game.letters_on():
			p.sorted = true
			money += 2
			stat("sort")
			Ach.add("sorted")
			Sfx.play("coin", 0.1, -10.0)
			_flash(tr("Разложено по букве: +2"), 1.2)
			_tip("sort")
			_refresh_hud()
	# морозилка
	if freezer_area:
		var inside := freezer_area.get_overlapping_bodies()
		for p in parcels:
			if is_instance_valid(p) and p.box_type == "frozen":
				p.in_freezer = p in inside
		var pd: Vector3 = player.global_transform.origin - FREEZER
		pd.y = 0
		_set_lid(pd.length() < 2.4)
	if cage_area:
		for b in cage_area.get_overlapping_bodies():
			if b.is_in_group("parcel") and b.box_type in ["living", "mimic", "cursed"]:
				b.calm = max(b.calm, 1.0)
				if b.box_type != "cursed" and not b.held:
					Ach.unlock("ACH_TAMER")
	if helper:
		_update_helper()
	if Game.mode == "chaos" and not shift_over:
		chaos_t -= dt
		if chaos_t <= 0.0:
			chaos_t = rand_range(8.0, 13.0)
			_chaos_brawl()


const HELPER_CD := [20.0, 15.0, 12.0, 10.0, 7.0, 5.0]  # раз в сколько секунд берёт коробку, по уровням
const HELPER_HOME := Vector3(-1.2, 0, -1.3)


func helper_cd_sec() -> float:
	return HELPER_CD[int(clamp(Game.lvl("helper"), 1, HELPER_CD.size())) - 1]


# 0.29: гоблин раскладывает коробки с ленты/пола по полкам (по буквам, если они куплены).
# Иногда пакостит: кладёт не на ту букву или тащит коробку к себе в угол.
func _update_helper() -> void:
	if helper.busy or shift_over:
		return
	helper_cd -= get_physics_process_delta_time()
	if helper_cd > 0.0:
		return
	helper_cd = helper_cd_sec()
	var cand := []
	for p in parcels:
		if not is_instance_valid(p) or p.held or p.delivered or p.sorted or p.mode != RigidBody.MODE_RIGID:
			continue
		if p.in_safe or p.box_type in ["chest", "frozen"] or p.duo:
			continue
		if p.linear_velocity.length() > 0.3 or _shelf_at(p.global_transform.origin) >= 0:
			continue
		if p.global_transform.origin.z > -0.8:
			continue  # у стойки и в зале не трогает
		cand.append(p)
	if cand.empty():
		helper_cd = 3.0
		return
	var p = pick(cand)
	var r := randf()
	var mode := "sort"
	if r < 0.05:
		mode = "steal"
	elif r < 0.17 and Game.letters_on() and shelves.size() > 1:
		mode = "wrong"
	_helper_job(p, mode)


func _helper_target_shelf(p, mode: String) -> int:
	var own := shelf_for(p.code) if Game.letters_on() else -1
	var order := []
	for si in shelves.size():
		order.append(si)
	order.shuffle()
	if mode == "sort" and own >= 0:
		order.erase(own)
		order.push_front(own)
	elif mode == "wrong" and own >= 0:
		order.erase(own)
	return order[0] if not order.empty() else -1


func _helper_spot(si: int):
	# свободное место на полке: перебираем ячейки по ярусам, занятые коробками пропускаем
	if si < 0 or si >= shelves.size():
		return null
	var sh: Dictionary = shelves[si]
	var rot: bool = sh.get("rot", 0) == 1
	var half: float = sh["half"]
	for y in [0.9, 0.1, 1.7]:
		var off := -half + 0.25
		while off <= half - 0.2:
			var at: Vector3 = sh["pos"] + (Vector3(0, 0, off) if rot else Vector3(off, 0, 0)) + Vector3(0, y + 0.32, 0)
			var busy := false
			for q in parcels:
				if is_instance_valid(q) and not q.held:
					var d: Vector3 = q.global_transform.origin - at
					if abs(d.y) < 0.35 and Vector2(d.x, d.z).length() < 0.42:
						busy = true
						break
			if not busy:
				return at
			off += 0.45
	return null


func _helper_path(to: Vector3) -> Array:
	# по центральному проходу (x = 0), чтобы не ходить сквозь стеллажи.
	# К стойке ближе z=-0.9 не подходит: спрайт широкий и влезал в саму стойку
	to.z = min(to.z, -0.9)
	return [Vector3(0, 0, helper.translation.z), Vector3(0, 0, to.z), to]


func _helper_job(p, mode: String) -> void:
	helper.busy = true
	var pp: Vector3 = p.global_transform.origin
	var stand := Vector3(pp.x, 0, pp.z + 0.6)
	helper.go(_helper_path(stand), 2.6)
	yield(helper, "arrived")
	if not helper or not is_instance_valid(p) or p.held or p.delivered or p.sorted or shift_over:
		_helper_home()
		return
	p.held = true
	p.mode = RigidBody.MODE_KINEMATIC
	helper.carry = p
	if mode == "steal":
		helper.pose = "steal"
		helper.say(tr("Хи-хи... никто не видел"), Color(1, 0.9, 0.5), 2.0)
		if golem and golem_rest <= 0.0:
			_golem_catch_helper()
		helper.go(_helper_path(HELPER_HOME), 1.8)  # медленнее: можно догнать и отобрать
		yield(helper, "arrived")
		if not helper or helper.carry != p:
			helper.busy = false
			return
		yield(get_tree().create_timer(1.5, false), "timeout")
		if not helper or helper.carry != p:
			helper.busy = false
			return
		stat("helper_steal")
		if is_instance_valid(p):
			parcels.erase(p)
			p.stolen = true
			p.queue_free()
		helper.carry = null
		helper.pose = ""
		_fine(3)
		_flash(tr("Гоблин-помощник стащил посылку! -3"), 2.0)
		_refresh_hud()
		helper.busy = false
		return
	var si := _helper_target_shelf(p, mode)
	var spot = _helper_spot(si)
	if spot == null:
		# всё занято: кладёт обратно и ждёт
		helper.carry = null
		_helper_drop(p)
		helper.say(tr("Места нет!"), Color(1, 0.8, 0.6), 1.5)
		_helper_home()
		return
	helper.say(tr("Хи-хи, сюда сойдёт") if mode == "wrong" else tr("Раскладываю!"), Color(1, 0.9, 0.5) if mode == "wrong" else Color(0.7, 1, 0.7), 1.5)
	var rot: bool = shelves[si].get("rot", 0) == 1
	var front: Vector3 = spot + (Vector3(0.7, 0, 0) if rot else Vector3(0, 0, 0.7))
	front.y = 0
	helper.go(_helper_path(front), 2.6)
	yield(helper, "arrived")
	if not helper or helper.carry != p:
		helper.busy = false
		return
	helper.carry = null
	if is_instance_valid(p) and not p.delivered:
		p.global_transform.origin = spot
		p.held = false
		p.mode = RigidBody.MODE_RIGID
		p.sleeping = false
		p.linear_velocity = Vector3.ZERO
		if OS.is_debug_build() and "--shot29" in OS.get_cmdline_args():
			print("  helper put ", p.code, " at ", spot, " shelf ", si, " mode ", mode)
			_dbg_pos_later(p)
	_helper_home()


func _dbg_pos_later(p) -> void:
	yield(get_tree().create_timer(1.5, false), "timeout")
	if is_instance_valid(p):
		print("  later ", p.code, " at ", p.global_transform.origin, " shelf_at=", _shelf_at(p.global_transform.origin), " held=", p.held)


# ---------------------------------------------------------------- посылка-телепорт
func _tele_grab(p) -> void:
	if net_client() or p.tele_left <= 0:
		return
	p.tele_left -= 1
	var i: int = int(p.get_meta("tex_idx")) if p.has_meta("tex_idx") else 36
	var base := ("boxes_en/box_%02d" if Settings.latin() else "boxes/box_%02d") % i
	if p._mat and ResourceLoader.exists("res://assets/%s_b.png" % base):
		p._mat.albedo_texture = tex(base + "_b", false)
	Sfx.play_at("portal", p.global_transform.origin, 0.2, -6.0)
	_tip("teleport")
	yield(get_tree().create_timer(0.7, false), "timeout")
	if not is_instance_valid(p) or p.delivered:
		return
	if p._mat:
		p._mat.albedo_texture = tex(base, false)
	if not p in player.stack:
		return  # успели отдать или положить
	player.stack.erase(p)
	player.held = player.stack.back() if not player.stack.empty() else null
	player.remove_collision_exception_with(p)
	p.remove_collision_exception_with(player)
	_tele_flash(p.global_transform.origin)
	var order := []
	for si in shelves.size():
		order.append(si)
	order.shuffle()
	var spot = null
	for si in order:
		spot = _helper_spot(si)
		if spot != null:
			break
	if spot == null:
		spot = Vector3(rand_range(-3.0, 3.0), 0.6, rand_range(-6.0, -2.0))
	p.held = false
	p.mode = RigidBody.MODE_RIGID
	p.sleeping = false
	p.linear_velocity = Vector3.ZERO
	p.global_transform.origin = spot
	_tele_flash(spot)
	_flash(tr("Посылка-телепорт сбежала на полку!") + (" " + tr("Ещё прыжок — и устанет.") if p.tele_left > 0 else " " + tr("Всё, устала: теперь не убежит.")), 2.5)


func _tele_flash(at: Vector3) -> void:
	if not ResourceLoader.exists("res://assets/props/tele_flash.png"):
		return
	var s := prop("tele_flash", at - Vector3(0, 0.3, 0), 0, 0.6, true)
	s.shaded = false
	var tw := create_tween()
	tw.tween_property(s, "modulate:a", 0.0, 0.6)
	tw.tween_callback(s, "queue_free")


func _helper_drop(p) -> void:
	if not is_instance_valid(p):
		return
	p.global_transform.origin = helper.global_transform.origin + Vector3(0, 0.5, 0.3)
	p.held = false
	p.mode = RigidBody.MODE_RIGID
	p.sleeping = false


func _helper_home() -> void:
	helper.pose = ""
	helper.go(_helper_path(HELPER_HOME), 2.6)
	yield(helper, "arrived")
	if helper:
		helper.busy = false


# клик по гоблину, пока он несёт коробку: роняет её
func _poke_helper(_b = null) -> void:
	if net_client():
		rpc_id(1, "net_poke_helper")
		return
	net_poke_helper()


remote func net_poke_helper() -> void:
	if not helper or helper.carry == null:
		return
	var p = helper.carry
	helper.carry = null
	_helper_drop(p)
	helper.say(tr("Ой! Да я просто... переставлял!"), Color(1, 0.7, 0.5), 2.0)
	helper.pose = ""
	Sfx.play_at("whoosh", helper.global_transform.origin, 0.1, -4.0)
	_helper_home()


# 0.32.1: голем не проходит сквозь стойку — подходит к ней и перепрыгивает (прыжок рисует npc.gd)
func _golem_route(to: Vector3) -> Array:
	var from: Vector3 = golem.translation
	if sign(from.z) == sign(to.z) or abs(from.z) < 0.01:
		return [to]
	var x: float = clamp(to.x, -6.2, 5.0)
	var near_z: float = 0.85 * sign(from.z)
	return [Vector3(x, 0, near_z), Vector3(x, 0, -near_z), to]


func _golem_catch_helper() -> void:
	golem.pose = ""
	golem.say(tr("Стоять, мелкий!"), Color(1, 0.8, 0.4), 2.0)
	golem.go(_golem_route(helper.translation + Vector3(0.5, 0, 0)), 3.5)
	yield(golem, "arrived")
	if helper and helper.carry != null:
		golem.pose = "hold"
		net_poke_helper()
		golem_rest = golem_rest_sec()
		yield(get_tree().create_timer(1.2, false), "timeout")
	_golem_to_sleep()


func _lantern_off(ln) -> void:
	ln[2] = 25.0
	ln[1].visible = false
	ln[0].modulate = Color(0.35, 0.3, 0.3)
	Sfx.play_at("crack", ln[0].global_transform.origin, 0.1, 4.0)
	for c in waiting():
		if c.kind == "vampire":
			c._say(tr("Ах... темнота. Благодарю."), Color(0.7, 0.8, 1), 2.0)


func _dragon_fire(c) -> void:
	stat("fire")
	var pos: Vector3 = c.global_transform.origin + Vector3(0, 1.2, -0.6)
	Sfx.play_at("boom", pos, 0.3, -2.0)
	c._say(tr("ПФФФ!!! *огонь*"), Color(1, 0.6, 0.2), 2.0)
	var fl := OmniLight.new()
	fl.light_color = Color(1, 0.5, 0.1)
	fl.light_energy = 5.0
	fl.omni_range = 5.0
	fl.translation = pos
	add_child(fl)
	var tw := create_tween()
	tw.tween_property(fl, "light_energy", 0.0, 0.8)
	tw.tween_callback(fl, "queue_free")
	# подпаливает коробки на стойке рядом
	for q in parcels:
		if is_instance_valid(q) and not q.delivered and q.global_transform.origin.distance_to(pos) < 1.8:
			q._mat.albedo_color = q._mat.albedo_color.darkened(0.4)
	_fine(5)
	_flash(tr("Дракончик заждался и подпалил стойку! -5 монет"), 2.5)
	_refresh_hud()


func _blackout() -> void:
	for l in lamps:
		l.light_energy *= 0.05
	for ln in lanterns:
		ln[1].visible = false
		ln[0].modulate = Color(0.35, 0.3, 0.3)
	# 0.29: по-настоящему темно. Всё вне луча фонарика почти чёрное (затемнение экрана с дыркой посередине),
	# HUD и реплики клиентов видно, так что играть можно
	var we = get_node_or_null("WorldEnv")
	if we and we.environment:
		we.environment.ambient_light_energy *= 0.06
	var dl := CanvasLayer.new()
	dl.layer = 0
	add_child(dl)
	var cr := ColorRect.new()
	cr.anchor_right = 1.0
	cr.anchor_bottom = 1.0
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform float dark = 0.985;
uniform float r = 0.2;
void fragment() {
	vec2 uv = SCREEN_UV - vec2(0.5);
	uv.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float a = smoothstep(r * 0.45, r, length(uv)) * dark;
	COLOR = vec4(0.01, 0.01, 0.03, a);
}"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	cr.material = sm
	dl.add_child(cr)
	flashlight = SpotLight.new()
	flashlight.light_energy = 2.2
	flashlight.spot_range = 12.0
	flashlight.spot_angle = 28.0
	flashlight.light_color = Color(1, 0.95, 0.8)
	player.cam.add_child(flashlight)
	# 0.32: особые коробки светятся в темноте (поверх затемнения), если их не загораживает стена
	var gl := CanvasLayer.new()
	gl.layer = 1
	add_child(gl)
	var gd := GlowDots.new()
	gd.main = self
	gl.add_child(gd)
	_tip_later("glow", 3.0)


class GlowDots extends Control:
	var main
	var _t := 0.0
	var _vis := {}
	var _check := 0.0
	const COL := {"cursed": Color(0.75, 0.3, 1.0), "living": Color(0.4, 1.0, 0.4), "mimic": Color(1.0, 0.3, 0.25),
		"frozen": Color(0.45, 0.85, 1.0), "timer": Color(1.0, 0.25, 0.1), "gift": Color(1.0, 0.85, 0.3),
		"cow": Color(1.0, 1.0, 0.85), "teleport": Color(0.6, 0.5, 1.0)}

	func _init() -> void:
		anchor_right = 1.0
		anchor_bottom = 1.0
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _kind(p) -> String:
		if p.cursed:
			return "cursed"
		return p.box_type if COL.has(p.box_type) else ""

	func _process(delta: float) -> void:
		_t += delta
		_check -= delta
		if _check <= 0.0 and main.player:
			_check = 0.25
			_vis.clear()
			var cam: Camera = main.player.cam
			var ss = cam.get_world().direct_space_state
			var eye: Vector3 = cam.global_transform.origin
			for p in main.parcels:
				if not is_instance_valid(p) or p.delivered or p.held or _kind(p) == "":
					continue
				var at: Vector3 = p.global_transform.origin
				if eye.distance_to(at) > 14.0 or cam.is_position_behind(at):
					continue
				var hit = ss.intersect_ray(eye, at, [main.player, p], 1 | 2)
				if hit.empty():
					_vis[p] = true
		update()

	func _draw() -> void:
		if main.player == null:
			return
		var cam: Camera = main.player.cam
		var k: float = rect_size.y / max(1.0, get_viewport().get_visible_rect().size.y)
		for p in _vis:
			if not is_instance_valid(p):
				continue
			var c: Color = COL[_kind(p)]
			var at: Vector3 = p.global_transform.origin
			if cam.is_position_behind(at):
				continue
			var sp: Vector2 = cam.unproject_position(at) * k
			var d: float = cam.global_transform.origin.distance_to(at)
			var r: float = clamp(26.0 / max(d, 0.5), 3.0, 18.0)
			var pulse: float = 0.75 + 0.25 * sin(_t * 4.0 + float(p.get_instance_id() % 10))
			if p.box_type == "timer" and fmod(_t, 0.6) > 0.3:
				pulse *= 0.3
			for i in 3:
				var a: float = [0.12, 0.22, 0.5][i] * pulse
				draw_circle(sp, r * [2.2, 1.4, 0.7][i], Color(c.r, c.g, c.b, a))


# ---------------------------------------------------------------- tutorial
func _update_tutorial() -> void:
	if tut_step < 0:
		hud_tut.text = Pad.prompt(tip_text)
		return
	var t := ""
	match tut_step:
		10:
			t = tr("ОБУЧЕНИЕ: пункт пока ЗАКРЫТ, клиентов нет. Чтобы начать смену, подойди к табличке «CLOSED» над стойкой (жёлтая стрелка) и кликни по ней (ЛКМ или E).")
		11:
			t = tr("Новый день! Пока закрыто: ноутбук — магазин, доска — задания, раскладушка — сохраниться (выйти — через ESC). Через откидную доску в стойке можно выйти в зал. Готов — переверни табличку (стрелка).")
		0:
			t = tr("ОБУЧЕНИЕ: пункт открыт! Клиенты приходят сами, звонить не надо (звонок на стойке — позвать следующего быстрее). Первый уже идёт...")
		1:
			var w := waiting()
			var code: String = w[0].order if not w.empty() else "?"
			t = tr("Клиент назвал номер %s. Найди коробку с этим номером на полках и возьми её (ЛКМ или E).") % disp(code)
			if player.held and not w.empty() and player.held.code == code:
				tut_step = 2
		2:
			t = tr("Неси к стойке. ПКМ — положить аккуратно, зажать ЛКМ — швырнуть (сильнее держишь — дальше летит).")
		3:
			if Game.is_tut():
				t = tr("Отлично! Из портала у склада прилетают новые посылки — разложи их по полкам (ПКМ — поставить). Следи за терпением клиентов: полоска над головой.")
			else:
				t = tr("Отлично! Дальше сам. Следи за терпением клиентов (полоска над головой). Когда все уйдут, смена закончится. Удачи!")
		4:
			t = tr("Этот клиент — МОШЕННИК! Посмотри на чек на стойке: кривая печать или чужой номер. Жми красную кнопку «ВОН!» у окна.")
		5:
			t = tr("Мошенник разоблачён! Обучение почти пройдено: выдай оставшимся их посылки, и смена закончится.")
	hud_tut.text = Pad.prompt(t)
	if tut_step == 3 and not Game.tutorial_done and not Game.is_tut():
		Game.tutorial_done = true
		Game.save_game()
		yield(get_tree().create_timer(6.0, false), "timeout")
		tut_step = -1


# ---------------------------------------------------------------- pause & shop
func _set_paused(on: bool) -> void:
	if net_client():
		# гость: меню паузы без остановки мира (мир крутит хост)
		if net_paused and not on:
			return
		pause_panel.visible = on
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED)
		return
	get_tree().paused = on
	pause_panel.visible = on
	if pause_coop_btn:
		pause_coop_btn.visible = can_host_coop()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED)
	if Net.active and Net.is_host:
		drop_wait = false
		rpc("net_pause", on)


# 0.30: строка магазина переносит длинное описание на новые строки, а не обрезает его
func _wrap_row(b: Button, f: Font) -> void:
	var txt := b.text
	b.text = ""
	b.align = Button.ALIGN_LEFT
	var ix := 8.0
	var ic: TextureRect = null
	if b.icon:
		ic = TextureRect.new()
		ic.texture = b.icon
		ic.expand = true
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.rect_size = Vector2(26, 26)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if b.disabled:
			ic.modulate = Color(1, 1, 1, 0.6)
		b.icon = null
		b.add_child(ic)
		ix = 38.0
	var w: float = 516.0 - ix - 10.0
	var l := Label.new()
	l.text = txt
	l.autowrap = true
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_font_override("font", f)
	var col: Color = b.get_color("font_color_disabled" if b.disabled else "font_color")
	l.add_color_override("font_color", col)
	l.rect_position = Vector2(ix, 3)
	l.rect_size = Vector2(w, 0)
	var lines := 0
	for para in txt.split("\n"):
		lines += 1
		var cur := ""
		for wd in para.split(" "):
			var t: String = wd if cur == "" else cur + " " + wd
			if cur != "" and f.get_string_size(t).x > w - 2.0:
				lines += 1
				cur = wd
			else:
				cur = t
	var h: float = lines * (f.get_height() + 1.0) + 6.0
	l.rect_size.y = h - 6.0
	b.add_child(l)
	b.rect_min_size = Vector2(516, max(34.0, h))
	if ic:
		ic.rect_position = Vector2(6, (max(34.0, h) - 26.0) / 2.0)


func _button(parent: Control, text: String, target: String, args := []) -> Button:
	var b := Button.new()
	b.text = text
	b.add_font_override("font", font_big)
	b.add_color_override("font_color_disabled", Color(0.92, 0.9, 0.86))
	b.connect("pressed", self, target, args)
	parent.add_child(b)
	return b


func _open_settings() -> void:
	var sp = load("res://scripts/settings_panel.gd").new()
	sp.build(font_big)
	sp.connect("closed", sp, "queue_free")
	pause_panel.get_parent().add_child(sp)


# смена языка в паузе: пока пункт закрыт — перезагружаем пункт, чтобы всё перевелось
func relang() -> bool:
	if is_open or Net.active or Game.mode == "chaos" or carrying:
		return false
	Game.phase = "closed"
	_remember_parcels()
	# после перезагрузки игрок остаётся там же, где стоял
	Game.set_meta("respawn", [player.global_transform.origin, player.rotation.y, player.cam.rotation.x])
	Game.save_game()
	get_tree().paused = false
	get_tree().reload_current_scene()
	return true


func _reopen_settings() -> void:
	_set_paused(true)
	_open_settings()


func _credits_later() -> void:
	yield(get_tree().create_timer(2.5), "timeout")  # сначала видно «ФИНАЛ» в итогах смены
	hud_panel.visible = false
	var cr = load("res://scripts/credits.gd").new()
	add_child(cr)
	cr.connect("finished", self, "_credits_done")
	cr.setup(self)


func _credits_done(to_menu: bool) -> void:
	if to_menu:
		_to_menu()
		return
	hud_panel.visible = true
	_play_music()


func _to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene("res://menu.tscn")


func _quit() -> void:
	get_tree().quit()


func _retry() -> void:
	if hc_fired or hardcore_on():
		return
	if chaos_over:
		_to_menu()
		return
	if Net.active and Net.is_host:
		Net.start_shift()
		return
	get_tree().reload_current_scene()


func _open_shop() -> void:
	if Game.tut_replay:
		Game.tut_replay = false
		Game.mode = "career"
		_to_menu()
		return
	if chaos_over:
		Game.start_chaos()
		get_tree().reload_current_scene()
		return
	# смена окончена: деньги в кассу, день +1, пункт закрыт до утра
	Game.bank += money
	money = 0
	if not no_day_inc:
		Game.day += 1
	Game.roll_event()
	Game.phase = "closed"
	Game.save_game()
	if Game.quota_on() and not Game.hardcore and Game.day == Game.quota_day() - 1:
		Game.save_checkpoint()  # 0.32: точка, с которой можно переиграть, если дань не соберёшь
	if Game.demo_locked() and not Net.active:
		# демо закончилось: дальше только в полной версии
		Game.demo_over_pending = true
		get_tree().paused = false
		get_tree().change_scene("res://menu.tscn")
		return
	if Net.active and Net.is_host:
		Net.start_shift()
		return
	get_tree().paused = false
	get_tree().reload_current_scene()


func _refresh_shop() -> void:
	for ch in shop_box.get_children():
		ch.queue_free()
	var title := Label.new()
	title.add_font_override("font", font_big)
	title.align = Label.ALIGN_CENTER
	title.text = tr("МАГАЗИН      В кассе: %d монет      Жетоны: %d") % [Game.bank, Game.tokens]
	shop_box.add_child(title)
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGN_CENTER
	shop_box.add_child(tabs)
	var t1 := _button(tabs, tr("Улучшения"), "_shop_tab", ["up"])
	var t2 := _button(tabs, tr("Декор пункта"), "_shop_tab", ["decor"])
	t1.disabled = shop_tab == "up"
	t2.disabled = shop_tab == "decor"
	UiTheme.tab_style(t1, shop_tab == "up")
	UiTheme.tab_style(t2, shop_tab == "decor")
	UiTheme.banner(title)
	_shop_sort_row()
	if shop_tab == "decor":
		_refresh_decor_shop()
		return
	var grid := GridContainer.new()
	grid.columns = 1  # в одну колонку: названия и цены влезают целиком
	# улучшений много: список прокручивается (колесо, стик, перетаскивание)
	var sc := ScrollContainer.new()
	sc.rect_min_size = Vector2(530, 186)
	sc.scroll_horizontal_enabled = false
	shop_box.add_child(sc)
	sc.add_child(grid)
	var fsm: DynamicFont = font_big.duplicate()
	fsm.size = 10
	for id in _shop_sorted(Game.ORDER, false):
		var u: Array = Game.UPGRADES[id]
		var lv := Game.bought(id)
		var pr := Game.price(id)
		var why: String = Game.blocked(id)
		var txt: String
		if pr < 0:
			txt = tr("%s (куплено)\n%s") % [tr(u[0]), tr(u[1])]
		elif why != "":
			txt = tr("%s  ур.%d/%d  %d мон.\n(%s)") % [tr(u[0]), lv, u[2], pr, why]
		else:
			txt = tr("%s  ур.%d/%d  %d мон.\n%s") % [tr(u[0]), lv, u[2], pr, tr(u[1])]
		var b := _button(grid, txt, "_buy", [id])
		b.add_font_override("font", fsm)
		var ip: String = "res://assets/ui/up_%s.png" % id
		if not ResourceLoader.exists(ip) and id.begins_with("wing"):
			ip = "res://assets/ui/up_expand.png"  # пока нет своих значков (лист 77)
		if ResourceLoader.exists(ip):
			b.icon = load(ip)
		b.disabled = pr < 0 or Game.bank < pr or why != ""
		_wrap_row(b, fsm)
	_shop_bottom()


# сортировка магазина и галочка «скрыть купленное»
func _shop_sort_row() -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGN_CENTER
	shop_box.add_child(row)
	for m in [["def", tr("По порядку")], ["name", tr("По алфавиту")], ["price", tr("По цене")]]:
		var b := _button(row, m[1], "_shop_set_sort", [m[0]])
		b.disabled = shop_sort == m[0]
		UiTheme.tab_style(b, shop_sort == m[0])
	var cb := CheckBox.new()
	cb.text = tr("Скрыть купленное")
	cb.pressed = shop_hide_bought
	cb.add_font_override("font", font_big)
	cb.connect("toggled", self, "_shop_set_hide")
	row.add_child(cb)


func _shop_set_sort(m: String) -> void:
	shop_sort = m
	_refresh_shop()


func _shop_set_hide(on: bool) -> void:
	shop_hide_bought = on
	_refresh_shop()


func _shop_bought(id: String, is_decor: bool) -> bool:
	return Game.decor.has(id) if is_decor else Game.price(id) < 0


func _shop_cost(id: String, is_decor: bool) -> int:
	if is_decor:
		var dc: Array = Game.decor_cost(id)
		return dc[0] + dc[1] * 100  # жетон считаем как 100 монет, чтобы декор за жетоны шёл после дешёвого
	return Game.price(id)


func _shop_name(id: String, is_decor: bool) -> String:
	return tr(Career.DECOR[id][0] if is_decor else Game.UPGRADES[id][0]).to_lower()


func _shop_sorted(ids: Array, is_decor: bool) -> Array:
	var out := []
	for id in ids:
		if shop_hide_bought and _shop_bought(id, is_decor):
			continue
		out.append(id)
	if shop_sort == "def":
		return out
	# простая сортировка вставками: элементов мало, а sort_custom с параметрами в Godot 3 неудобен
	for i in range(1, out.size()):
		var j := i
		while j > 0 and _shop_less(out[j], out[j - 1], is_decor):
			var t = out[j]
			out[j] = out[j - 1]
			out[j - 1] = t
			j -= 1
	return out


func _shop_less(a: String, b: String, is_decor: bool) -> bool:
	var ba := _shop_bought(a, is_decor)
	var bb := _shop_bought(b, is_decor)
	if ba != bb:
		return bb  # купленное — в конец
	if shop_sort == "price":
		var ca := _shop_cost(a, is_decor)
		var cb := _shop_cost(b, is_decor)
		if ca != cb:
			return ca < cb
	return _shop_name(a, is_decor) < _shop_name(b, is_decor)


func _shop_bottom() -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGN_CENTER
	shop_box.add_child(row)
	_button(row, tr("Закрыть ноутбук"), "_close_laptop")


func _shop_tab(t: String) -> void:
	shop_tab = t
	_refresh_shop()


func _refresh_decor_shop() -> void:
	var grid := GridContainer.new()
	grid.columns = 1  # в одну колонку: названия и цены влезают целиком
	var sc := ScrollContainer.new()
	sc.rect_min_size = Vector2(530, 186)
	sc.scroll_horizontal_enabled = false
	shop_box.add_child(sc)
	sc.add_child(grid)
	var fsm: DynamicFont = font_big.duplicate()
	fsm.size = 10
	for id in _shop_sorted(Career.DECOR_ORDER, true):
		if not Career.decor_available(id):
			continue
		var d: Array = Career.DECOR[id]
		var dc: Array = Game.decor_cost(id)
		var cost: String = (tr("%d мон.") % dc[0]) if dc[0] > 0 else (tr("%d жет.") % dc[1])
		var txt: String
		var can := true
		if Game.decor.has(id):
			txt = "%s (%s)\n%s" % [tr(d[0]), tr("куплено"), tr(d[1])]
			can = false
		elif d[4] != "" and not Game.decor.has(d[4]):
			txt = "%s  %s\n(%s)" % [tr(d[0]), cost, tr("сначала проигрыватель")]
			can = false
		else:
			txt = "%s  %s\n%s" % [tr(d[0]), cost, tr(d[1])]
			can = Game.bank >= dc[0] and Game.tokens >= dc[1]
		var b := _button(grid, txt, "_buy_decor", [id])
		b.add_font_override("font", fsm)
		var ip: String = "res://assets/decor/icon_%s.png" % id
		if ResourceLoader.exists(ip):
			b.icon = load(ip)
		b.disabled = not can
		_wrap_row(b, fsm)
	_shop_bottom()


func _buy_decor(id: String) -> void:
	var dc: Array = Game.decor_cost(id)
	if Game.decor.has(id) or Game.bank < dc[0] or Game.tokens < dc[1]:
		return
	Game.bank -= dc[0]
	Game.tokens -= dc[1]
	Game.decor[id] = true
	if Game.decor.size() >= 5:
		Ach.unlock("ACH_DECOR_5")
	if id.begins_with("rec_") or id == "vinyl":
		Game.record = "rec_jazz" if id == "vinyl" else id
	Game.save_game()
	if not id.begins_with("rec_"):
		_deliver_decor(id)
	elif vinyl_disc:
		_play_music()
		_vinyl_skin()
	Sfx.play("coin", 0.05, 0.0)
	_refresh_shop()


func _buy(id: String) -> void:
	if id in ["window", "shelf", "expand", "wing_l", "wing_r", "freezer", "golem", "helper", "paints", "letters"] and Game.price(id) >= 0 and Game.bank >= Game.price(id):
		structural_bought = true
	if Game.buy(id):
		Sfx.play("coin", 0.05, 0.0)
		if id == "paints":
			_flash(tr("Краски куплены! Закрой ноутбук, подойди к стеллажу и кликни по табличке с буквой наверху — секция перекрасится."), 4.0)
	_refresh_shop()


# ---------------------------------------------------------------- HUD
func _build_hud() -> void:
	font_big = DynamicFont.new()
	font_big.font_data = load("res://fonts/DejaVuSans-Bold.ttf")
	font_big.size = 13
	font_big.outline_size = 1
	font_big.outline_color = Color(0, 0, 0)
	font_small = font_big.duplicate()
	font_small.size = 9

	var layer := CanvasLayer.new()
	layer.pause_mode = Node.PAUSE_MODE_PROCESS
	add_child(layer)
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	Settings.fit_ui(root)  # интерфейс 640x360 по центру при любом соотношении сторон

	var cross := _label(root, font_big, Vector2(316, 170))
	cross.text = "+"

	var coin := TextureRect.new()
	coin.texture = tex("ui/coin", false)
	coin.rect_position = Vector2(6, 5)
	root.add_child(coin)
	hud_stats = _label(root, font_big, Vector2(26, 6))
	hud_order = _label(root, font_big, Vector2(8, 24))
	hud_order.add_color_override("font_color", Color(1, 0.85, 0.4))

	var fh: DynamicFont = font_big.duplicate()
	fh.size = 11
	hud_hint = _label(root, fh, Vector2(20, 290))
	hud_hint.rect_size = Vector2(600, 44)
	hud_hint.align = Label.ALIGN_CENTER
	hud_hint.valign = Label.VALIGN_BOTTOM
	hud_hint.autowrap = true

	hud_help = _label(root, font_small, Vector2(8, 344))
	hud_help.text = tr("WASD — ходить   мышь — смотреть   ESC — пауза")
	var help := hud_help
	help.modulate = Color(1, 1, 1, 0.6)

	hud_center = _label(root, font_big, Vector2(20, 72))
	hud_center.rect_size = Vector2(600, 60)
	hud_center.align = Label.ALIGN_CENTER
	hud_center.autowrap = true

	hud_power = _label(root, font_big, Vector2(20, 190))
	hud_power.rect_size = Vector2(600, 20)
	hud_power.align = Label.ALIGN_CENTER
	_build_power_meter(root)

	for i in 5:
		var fm: DynamicFont = font_big.duplicate()
		fm.size = 11
		var bl := _label(root, fm, Vector2.ZERO)
		bl.align = Label.ALIGN_CENTER
		bl.valign = Label.VALIGN_BOTTOM
		bl.autowrap = true
		bl.rect_size = Vector2(150, 50)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.03, 0.05, 0.6)
		sb.set_corner_radius_all(3)
		sb.content_margin_left = 3
		sb.content_margin_right = 3
		sb.content_margin_top = 1
		sb.content_margin_bottom = 1
		bl.add_stylebox_override("normal", sb)
		hud_bubbles.append(bl)
		hud_meters.append(_patience_meter(root))

	hud_event = _label(root, font_big, Vector2(400, 6))
	hud_event.rect_size = Vector2(232, 20)
	hud_event.align = Label.ALIGN_RIGHT
	hud_event.add_color_override("font_color", Color(1, 0.5, 0.4))

	var ft: DynamicFont = font_big.duplicate()
	ft.size = 9
	hud_tasks = _label(root, ft, Vector2(332, 24))
	hud_tasks.align = Label.ALIGN_RIGHT
	hud_tasks.add_color_override("font_color", Color(1, 0.95, 0.75))

	hud_tut = _label(root, font_big, Vector2(20, 220))
	hud_tut.rect_size = Vector2(600, 60)
	hud_tut.autowrap = true
	hud_tut.align = Label.ALIGN_CENTER
	hud_tut.add_color_override("font_color", Color(0.75, 1, 0.8))
	for l in [hud_tut, hud_center, hud_hint]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.04, 0.03, 0.05, 0.62)
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		l.add_stylebox_override("normal", sb)

	hud_panel = PanelContainer.new()
	hud_panel.rect_position = Vector2(20, 12)
	hud_panel.rect_min_size = Vector2(600, 270)
	hud_panel.visible = false
	root.add_child(hud_panel)
	# кнопки конца смены живут внутри окна под текстом: длинный итог больше не залезает под них,
	# а если окно не влезает в экран — сторож ужимает его целиком вместе с кнопками
	var hud_vb := VBoxContainer.new()
	hud_vb.add_constant_override("separation", 8)
	hud_panel.add_child(hud_vb)
	hud_vb.connect("minimum_size_changed", self, "_hud_fit")
	var ph := HBoxContainer.new()
	ph.add_constant_override("separation", 10)
	ph.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hud_vb.add_child(ph)
	var fpanel: DynamicFont = font_big.duplicate()
	fpanel.outline_size = 0
	hud_panel_text = Label.new()
	hud_panel_text.add_font_override("font", fpanel)
	hud_panel_text.align = Label.ALIGN_CENTER
	hud_panel_text.valign = Label.VALIGN_CENTER
	hud_panel_text.rect_min_size = Vector2(230, 0)
	# длинные строки (подсказки обучения) переносим, иначе окно растягивается за край экрана
	hud_panel_text.autowrap = true
	hud_panel_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ph.add_child(hud_panel_text)
	var fs: DynamicFont = font_big.duplicate()
	fs.size = 12
	fs.outline_size = 0
	fs.use_filter = true  # на части видеокарт мелкий шрифт при нецелом масштабе терял верхние палочки (Т, Г, п)
	hud_panel_side = Label.new()
	hud_panel_side.add_font_override("font", fs)
	hud_panel_side.autowrap = true
	hud_panel_side.valign = Label.VALIGN_TOP
	hud_panel_side.rect_min_size = Vector2(350, 0)
	hud_panel_side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ph.add_child(hud_panel_side)

	end_buttons = HBoxContainer.new()
	end_buttons.rect_min_size = Vector2(340, 30)
	end_buttons.alignment = BoxContainer.ALIGN_CENTER
	end_buttons.visible = false
	hud_vb.add_child(end_buttons)
	_button(end_buttons, tr("Закрыть пункт [N]"), "_open_shop")
	_button(end_buttons, tr("Переиграть [R]"), "_retry")
	_button(end_buttons, tr("Остаться на вечер"), "_stay_evening")

	shop_panel = PanelContainer.new()
	shop_panel.rect_position = Vector2(48, 14)
	shop_panel.rect_min_size = Vector2(544, 330)
	shop_panel.visible = false
	root.add_child(shop_panel)
	shop_box = VBoxContainer.new()
	shop_panel.add_child(shop_box)

	pause_panel = PanelContainer.new()
	pause_panel.rect_position = Vector2(220, 110)
	pause_panel.rect_min_size = Vector2(200, 140)
	pause_panel.visible = false
	root.add_child(pause_panel)
	var pv := VBoxContainer.new()
	pause_panel.add_child(pv)
	var pl := Label.new()
	pl.add_font_override("font", font_big)
	pl.align = Label.ALIGN_CENTER
	pl.text = tr("ПАУЗА")
	UiTheme.banner(pl)
	pv.add_child(pl)
	_button(pv, tr("Продолжить"), "_set_paused", [false])
	pause_coop_btn = _button(pv, tr("Позвать друзей (кооп)"), "_open_coop_host")
	_button(pv, tr("Настройки"), "_open_settings")
	_button(pv, tr("Выйти в меню"), "_to_menu")
	_button(pv, tr("Выйти из игры"), "_quit")
	var th := UiTheme.make()
	for c in [pause_panel, shop_panel, hud_panel, end_buttons]:
		c.theme = th


func _label(parent: Control, f: Font, pos: Vector2) -> Label:
	var l := Label.new()
	l.rect_position = pos
	l.add_font_override("font", f)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _on_look_changed(t: String) -> void:
	hud_hint.text = Pad.prompt(t)


var _heard_t := 0.0


# 0.31: номер заказа в углу появляется, только когда клиента услышал (стоишь у стойки) или посмотрел на чек
func _update_heard(delta: float) -> void:
	_heard_t -= delta
	if _heard_t > 0.0 or player == null:
		return
	_heard_t = 0.25
	var changed := false
	var pp: Vector3 = player.global_transform.origin
	var lt = player.looked_thing()
	for c in waiting():
		if c.has_meta("heard"):
			continue
		var cp: Vector3 = c.global_transform.origin
		var near: bool = pp.z > -1.9 and Vector2(pp.x - cp.x, pp.z - cp.z).length() < 3.6
		if c.has_meta("trait") and c.get_meta("trait") == "clumsy":
			near = false  # растяпа номер забыл: только по чеку
		if near or (lt and lt.has_meta("receipt_of") and lt.get_meta("receipt_of") == c):
			c.set_meta("heard", true)
			changed = true
			if Net.active:
				rpc("net_heard", c.net_id)
	if changed:
		_refresh_hud()


# кооп: номер услышал или прочитал один — видят все
remote func net_heard(id: int) -> void:
	for c in customers:
		if is_instance_valid(c) and c.net_id == id:
			c.set_meta("heard", true)
	_refresh_hud()


func _fine(n: int) -> void:
	# штраф сначала из кассы смены; если там пусто — остаток из банка (в соло-карьере),
	# иначе при пустой кассе наказаний не было вовсе
	var from_m: int = int(min(money, n))
	money -= from_m
	var rest: int = n - from_m
	if rest > 0 and not Net.active and Game.mode == "career":
		Game.bank = int(max(0, Game.bank - rest))


func _hud_fit() -> void:
	# окно итогов само не сжимается после длинного текста — подгоняем под содержимое
	if hud_panel:
		hud_panel.call_deferred("set_size", Vector2.ZERO)


func _process(_delta: float) -> void:
	_update_carry()
	_update_heard(_delta)
	if golem_rest > 0.0 and not get_tree().paused:
		golem_rest -= _delta
		if golem_rest <= 0.0 and golem:
			_golem_wake()
	_update_clock(_delta)
	_update_tips(_delta)
	_update_decor(_delta)
	_update_tutorial()
	_update_tut_arrow()
	_update_new_marks()
	_update_maga(_delta)
	if Pad.active != _pad_was:
		_pad_was = Pad.active
		hud_help.text = Pad.prompt(tr("WASD — ходить   мышь — смотреть   ESC — пауза"))
	# подложки под текстом: только когда текст есть, высота по тексту
	for l in [hud_tut, hud_center, hud_hint]:
		l.visible = l.text != ""
		l.rect_size = Vector2(l.rect_size.x, 0)
	hud_hint.rect_position.y = 336 - hud_hint.rect_size.y
	# Шкала силы броска
	if power_meter:
		power_meter.visible = player != null and player.charging
		if power_meter.visible:
			var ch: float = clamp(player.charge, 0.0, 1.0)
			power_fill.rect_size.x = max(1.0, power_slot.z * ch)
			power_mark.rect_position.x = power_slot.x + power_slot.z * ch - power_mark.rect_size.x / 2.0
			power_icon.texture = power_icons[0 if ch < 0.35 else (2 if ch > 0.75 else 1)]
		hud_power.text = ""
	elif player and player.charging:
		var n := int(round(player.charge * 10.0))
		var bar := ""
		for i in 10:
			bar += "▮" if i < n else "▯"
		hud_power.text = tr("СИЛА ") + bar
		hud_power.add_color_override("font_color", Color(1, 1, 0.4).linear_interpolate(Color(1, 0.3, 0.2), player.charge))
	else:
		hud_power.text = ""
	# Реплики клиентов над головами
	var i := 0
	var talkers := customers.duplicate()
	for n in [golem, helper]:
		if n and n.bubble_text != "":
			talkers.append(n)
	if not hide_nicks:
		for av in avatars.values():
			talkers.append(av)
	for c in talkers:
		if i >= hud_bubbles.size():
			break
		if not is_instance_valid(c) or player == null:
			continue
		var bl: Label = hud_bubbles[i]
		var head: Vector3 = c.global_transform.origin + Vector3(0, c.base_y * 2.0 + 0.45, 0)
		if player.cam.is_position_behind(head):
			continue
		bl.visible = true
		bl.text = c.bubble_text
		bl.add_color_override("font_color", c.bubble_color)
		bl.rect_size = Vector2(150, 0)
		var sp: Vector2 = player.cam.unproject_position(head) - Settings.ui_offset()
		var pk: float = c.get("pat_k") if c.get("pat_k") != null else -1.0
		var mt: Control = hud_meters[i]
		mt.visible = pk >= 0.0
		if mt.visible:
			_set_meter(mt, pk)
			mt.rect_position = (sp - Vector2(mt.rect_size.x / 2.0, mt.rect_size.y)).round()
			sp.y -= mt.rect_size.y + 1
		bl.rect_position = (sp - Vector2(75, bl.rect_size.y)).round()
		i += 1
	for j in range(i, hud_bubbles.size()):
		hud_bubbles[j].visible = false
		hud_meters[j].visible = false


# шкала терпения клиента: деревянная рамка (лист 69), заливка цветом настроения и рожица слева
const PAT_COLORS := [Color(0.2, 0.85, 0.15), Color(1.0, 0.75, 0.05), Color(1.0, 0.45, 0.05), Color(0.95, 0.1, 0.1)]


func _patience_meter(root: Control) -> Control:
	var m := Control.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.rect_size = Vector2(90, 16)
	var has_art := ResourceLoader.exists("res://assets/ui/pat_frame.png")
	var fill := ColorRect.new()
	fill.name = "fill"
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(fill)
	if has_art:
		var fr := TextureRect.new()
		fr.texture = load("res://assets/ui/pat_frame.png")
		fr.rect_position = Vector2(18, 3)
		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.add_child(fr)
		m.move_child(fill, m.get_child_count() - 1)  # заливка поверх тёмного паза рамки
		var face := TextureRect.new()
		face.name = "face"
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.add_child(face)
	else:
		var bg := ColorRect.new()
		bg.color = Color(0, 0, 0, 0.6)
		bg.rect_position = Vector2(24, 6)
		bg.rect_size = Vector2(60, 6)
		m.add_child(bg)
		m.move_child(bg, 0)
	m.visible = false
	root.add_child(m)
	return m


func _set_meter(m: Control, k: float) -> void:
	k = clamp(k, 0.0, 1.0)
	var mood := 0 if k > 0.7 else (1 if k > 0.45 else (2 if k > 0.2 else 3))
	var fill: ColorRect = m.get_node("fill")
	fill.color = PAT_COLORS[mood]
	# пустой паз рамки: x 7..64, y 3..7 в картинке рамки, рамка сдвинута на (18, 3)
	fill.rect_position = Vector2(18 + 7, 3 + 3)
	fill.rect_size = Vector2(round(58.0 * k), 5)
	if m.has_node("face"):
		var face: TextureRect = m.get_node("face")
		var p := "res://assets/ui/pat_face_%d.png" % mood
		if face.texture == null or face.texture.resource_path != p:
			face.texture = load(p)
		face.rect_position = Vector2(16 - face.texture.get_width(), 0)


func _refresh_hud() -> void:
	# 0.32.3: в коопе у гостя свой банк из своей карьеры — показывать его рядом с общей кассой было
	# неверно. В коопе во время смены у всех одна и та же касса смены, в закрытом пункте у гостя — его кошелёк
	var coins: int = Game.bank + money
	if Net.active:
		coins = money if is_open else (Game.bank if Net.is_host else Settings.wallet)
	if not is_open and Game.phase == "closed":
		hud_stats.text = tr("%d    Смена %d    Реп. %d    ПУНКТ ЗАКРЫТ") % [coins if Net.active else Game.bank, Game.day, Game.rep]
	elif Game.mode == "chaos":
		hud_stats.text = tr("%d    ХАОС    Выдано: %d    Клиент %d/%d") % [money, served, spawned, total_customers]
	else:
		hud_stats.text = tr("%d    Смена %d    Реп. %d    Выдано: %d    Клиент %d/%d") % [coins, Game.day, Game.rep, served, spawned, total_customers]
		if clock_mode():
			hud_stats.text = tr("%d    Смена %d    Реп. %d    Выдано: %d    %s") % [coins, Game.day, Game.rep, served, clock_text()]
			if not net_client():
				queue_n = queue.size()
			if queue_n > 0:
				hud_stats.text += "    " + tr("Очередь: %d") % queue_n
		if hardcore_on():
			var marks := ""
			for k in 3:
				marks += "✖" if k < failed else "○"
			hud_stats.text += "    " + tr("ХАРДКОР") + " " + marks
	if hud_tasks:
		_refresh_tasks()
	# номер заказа видно, только когда клиент подошёл и назвал его
	var lines := []
	for c in waiting():
		var who: String = _who(c)
		if c.has_meta("heard"):
			lines.append("%s — %s" % [who, disp(c.order)])
		else:
			lines.append("%s — ?" % who)
	hud_order.text = (tr("Ждут: ") + PoolStringArray(lines).join(", ")) if not lines.empty() else ""


func _flash(t: String, dur: float) -> void:
	_flash_id += 1
	var id := _flash_id
	hud_center.text = Pad.prompt(t)
	yield(get_tree().create_timer(dur, false), "timeout")
	if id == _flash_id:
		hud_center.text = ""


func _begin_shift() -> void:
	# пункт открыт: пошли клиенты и поставки
	Game.phase = "open"
	is_open = true
	_set_hatch(false)
	if player and player.global_transform.origin.z > 0.0:
		# открываемся, а работник в зале: возвращаем за стойку
		player.global_transform.origin = Vector3(7 - HATCH_W / 2.0, 0.05, -1.2)
		_flash(tr("Пункт открыт — работник за стойку!"), 2.0)
	Mods.emit_signal("shift_started", self)
	if Game.mode == "career":
		if Game.district_idx() >= 1:
			Ach.unlock("ACH_DISTRICT_2")
		if Game.district_idx() >= 5:
			Ach.unlock("ACH_DISTRICT_6")
	if not Game.tutorial_done and Game.mode == "career":
		tut_step = 0
	if helper:
		_tip_later("helper", 12.0)
	if Game.day >= 2 and Game.mode == "career":
		_tip_later("rep", 14.0)
		_tip_later("complaints", 40.0)
	_refresh_hud()
	var hint := tr("Номер на коробке = номер заказа.")
	if Game.max_at_once() > 1:
		hint = tr("Теперь до %d клиентов сразу!") % Game.max_at_once()
	if Game.event != "":
		hint = tr(EVENTS[Game.event])
		hud_event.text = {"blackout": tr("Событие: темнота"), "rush": tr("Событие: чёрная пятница"), "inspector": tr("Событие: инспектор")}[Game.event]
		var ep := "res://assets/ui/ev_%s.png" % Game.event
		if ResourceLoader.exists(ep):
			var ei := TextureRect.new()
			ei.texture = load(ep)
			# иконка слева от надписи события, чтобы не налезать на задания
			ei.expand = true
			ei.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ei.rect_size = Vector2(20, 20)
			var tw: float = hud_event.get_font("font").get_string_size(hud_event.text).x
			ei.rect_position = Vector2(632 - tw - 24, 5)
			hud_event.get_parent().add_child(ei)
	if Game.mode == "career" and Game.day > 1 and (Game.day - 1) % 5 == 0:
		hint = tr("Новый район!") + " " + tr(Game.district()["name"])
		_tip_later("district", 6.0)
	if Game.is_boss_day():
		hint = tr("ПОСЛЕДНЯЯ СМЕНА. Сегодня придёт сам Тёмный Почтмейстер...")
	if Game.mode == "chaos":
		_flash(tr("РЕЖИМ ХАОСА!\n24 клиента, посылки буянят. Заработай как можно больше!"), 5.0)
	elif Game.is_tut():
		_flash(tr("ОБУЧЕНИЕ\nТри клиента. Деньги в обучении не идут в кассу."), 5.0)
	else:
		_flash(tr("СМЕНА %d — %s\n%s") % [Game.day, tr(Game.district()["name"]), hint], 5.0)
	if Game.mode == "career" and Game.tutorial_done and not Game.tasks.empty():
		_tip_later("tasks", 7.0)
	if not net_client():
		if clock_mode():
			shift_t = 0.0
			next_spawn = 2.5
			spawn_gap = (SHIFT_SEC * 0.94 - 2.5) / max(1, total_customers - 1)
		else:
			_spawn_customer_later(2.5)
		_portal_wave_later(6.0, int(ceil(incoming.size() / 2.0)))


# ---------------------------------------------------------------- пункт закрыт: между сменами
func _build_closed_props() -> void:
	if Game.mode == "chaos":
		return
	# табличка на окне выдачи, висит с нашей стороны
	sign_spr = prop("sign_closed", Vector3(-1.4, 1.75, -0.3), PI, 0.6)
	# держатель: брус под потолком, латунные крюки и цепи до самой таблички
	var beam_m: Material = mat("env_wood", 0.8, Color(0.45, 0.3, 0.2))
	deco(Vector3(0.9, 0.1, 0.12), Vector3(-1.4, 3.15, -0.3), beam_m)
	var brass := unshaded(Color(0.75, 0.58, 0.25))
	var chain := unshaded(Color(0.22, 0.2, 0.18))
	for cx in [-1.22, -1.59]:
		deco(Vector3(0.06, 0.06, 0.06), Vector3(cx, 3.08, -0.3), brass)
		deco(Vector3(0.035, 0.76, 0.035), Vector3(cx, 2.7, -0.3), chain)
	for bx in [-1.78, -1.02]:
		deco(Vector3(0.05, 0.05, 0.14), Vector3(bx, 3.15, -0.3), brass)
	sign_spr.shaded = false
	_clickable(sign_spr, Vector3(0.36, 0.3, 0.05), tr("[ЛКМ/E] Табличка: перевернуть на «ОТКРЫТО» и начать смену"), "_flip_sign")
	# ноутбук-магазин на столике у левой стены
	var wood: Material = mat("env_wood", 0.8, Color(0.42, 0.3, 0.22))
	solid(Vector3(0.8, 0.8, 0.7), Vector3(-6.45, 0.4, -1.45), wood)
	var lt := prop("laptop", Vector3(-6.4, 0.8, -1.45), PI / 2, 0.6)
	lt.shaded = false
	_clickable(lt, Vector3(0.36, 0.3, 0.3), tr("[ЛКМ/E] Ноутбук: магазин улучшений и декора"), "_open_laptop")
	# раскладушка между стеллажами
	# раскладушку можно переставлять: изголовье — спать, ноги — переставить
	var cr := _movable("cot", Vector3(0.75, 0.0, -5.05))
	cr.set_meta("ext", Vector3(0.95, 0, 0.36))
	cr.set_meta("staff", true)
	var cot: Sprite3D = _adopt(cr, prop("cot", Vector3.ZERO, 0, 1.1))
	cot.double_sided = true  # сзади тоже видно, а не пустота
	_adopt(cr, solid(Vector3(1.85, 0.62, 0.68), Vector3(0, 0.31, 0), null))
	var sb := _clickable(cr, Vector3(0.45, 0.32, 0.4), tr("[ЛКМ/E] Раскладушка: поспать до утра (после смены) или прилечь и сохраниться"), "_sleep")
	sb.translation = Vector3(0.5, 0.32, 0)
	var mb := _clickable(cr, Vector3(0.45, 0.32, 0.4), tr("[ЛКМ/E] Раскладушка: переставить (пока пункт закрыт)"), "_pick_decor")
	mb.translation = Vector3(-0.5, 0.32, 0)
	# доска объявлений над ларём
	var bd := prop("board", Vector3(6.88, 1.45, -3.2), -PI / 2, 0.75)
	_clickable(bd, Vector3(0.5, 0.36, 0.05), tr("[ЛКМ/E] Доска объявлений: задания, отзывы, район"), "_read_board")
	# 0.31.1: доска позора рядом с доской объявлений
	if ResourceLoader.exists("res://assets/props/shame_board.png"):
		shame_board = prop("shame_board", Vector3(6.88, 1.5, -1.95), -PI / 2, 0.8)
		_clickable(shame_board, Vector3(0.4, 0.4, 0.05), tr("[ЛКМ/E] Доска позора: кто отличился в прошлую смену"), "_read_shame")
		_update_shame_board()
	# звонок на стойке: позвать следующего клиента
	var bl := prop("desk_bell", Vector3(1.6, 0.98, -0.25), 0, 0.14, true)
	_clickable(bl, Vector3(0.1, 0.08, 0.1), tr("[ЛКМ/E] Звонок: позвать следующего клиента"), "_ring_desk")


# откидная доска в стойке: true — проход в зал открыт (только пока пункт закрыт)
func _set_hatch(open: bool) -> void:
	if hatch == null:
		return
	hatch.collision_layer = 0 if open else 1
	hatch_wall.collision_layer = 0 if open else 2
	hatch.visible = not open
	hatch_flap.visible = open


func _enter_closed() -> void:
	is_open = false
	_set_hatch(Game.mode != "chaos")
	if Game.mode == "career" and not Net.active:
		if not Game.tutorial_done:
			tut_step = 10
		elif not "tip_closed2" in Game.seen_kinds:
			Game.seen_kinds.append("tip_closed2")
			tut_step = 11
		if tut_step >= 10:
			_tut_arrow_at(sign_spr.translation + Vector3(0, 0.6, -0.15))
	hud_event.text = tr("ПУНКТ ЗАКРЫТ")
	_announce_new()
	if Game.quota_on() and not Net.active or Game.quota_on() and Net.is_host:
		call_deferred("_flash", _quota_line(), 5.0)
	if story:
		story.call_deferred("on_closed")
	if Net.active:
		if Net.is_host:
			_flash(tr("КООП: пункт закрыт — смена %d.\nПереставь декор и стеллажи (напарники видят), разложите поставку.\nПереверни табличку на окне — и открываемся!") % Game.day, 8.0)
		else:
			_flash(tr("КООП: пункт закрыт — смена %d.\nПомоги разложить поставку. Открывает хост (табличка на окне).") % Game.day, 8.0)
	elif tut_step >= 10:
		_flash(tr("ПУНКТ ЗАКРЫТ — смена %d, %s") % [Game.day, tr(Game.district()["name"])], 4.0)
	else:
		_flash(tr("ПУНКТ ЗАКРЫТ — смена %d, %s\nРазложи утреннюю поставку, загляни в ноутбук, переставь декор.\nПереверни табличку на окне — и открываемся!") % [Game.day, tr(Game.district()["name"])], 8.0)
	if Game.mode == "career" and Game.tutorial_done:
		_tip_later("hatch", 9.0)
	_refresh_hud()


func _flip_sign(_b) -> void:
	if is_open or shift_over:
		_flash(tr("Пункт уже открыт!"), 1.2)
		return
	if net_client():
		_flash(tr("Открывает хост."), 1.5)
		return
	if carrying:
		_flash(tr("Сначала поставь то, что несёшь (ПКМ — вернуть на место)."), 1.8)
		return
	if _cards_wanted():
		_show_cards()
		return
	if Net.active:
		rpc("net_open")
	net_open()


# ---------------------------------------------------------------- 0.31: карточка перед сменой
var card_panel: PanelContainer


func _cards_wanted() -> bool:
	if "--nocard" in OS.get_cmdline_args() or Game.mode != "career" or Game.is_tut():
		return false
	return Game.day >= 2 and not Game.is_boss_day() and Game.card == ""


func _show_cards() -> void:
	var ids: Array = Game.CARDS.keys()
	ids.shuffle()
	if card_panel and is_instance_valid(card_panel):
		card_panel.queue_free()
	card_panel = PanelContainer.new()
	card_panel.theme = shop_panel.theme
	card_panel.rect_min_size = Vector2(560, 0)
	card_panel.rect_position = Vector2(40, 40)
	var v := VBoxContainer.new()
	card_panel.add_child(v)
	var t := Label.new()
	t.add_font_override("font", font_big)
	t.align = Label.ALIGN_CENTER
	t.text = tr("Выбери карточку на смену")
	UiTheme.banner(t)
	v.add_child(t)
	var h := HBoxContainer.new()
	h.add_constant_override("separation", 8)
	v.add_child(h)
	for i in 3:
		var id: String = ids[i]
		var col := VBoxContainer.new()
		col.rect_min_size = Vector2(176, 0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(col)
		var ip := "res://assets/ui/card_%s.png" % id
		if ResourceLoader.exists(ip):
			var tr_ := TextureRect.new()
			tr_.texture = load(ip)
			tr_.expand = true
			tr_.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr_.rect_min_size = Vector2(176, 72)
			col.add_child(tr_)
		var n := Label.new()
		n.add_font_override("font", font_big)
		n.align = Label.ALIGN_CENTER
		n.autowrap = true
		n.text = tr(Game.CARDS[id][0])
		col.add_child(n)
		var d := Label.new()
		d.add_font_override("font", font_small)
		d.autowrap = true
		d.rect_min_size = Vector2(176, 60)
		d.text = tr(Game.CARDS[id][1])
		col.add_child(d)
		var b := _button(col, tr("Взять"), "_pick_card", [id])
		b.size_flags_vertical = Control.SIZE_SHRINK_END
	shop_panel.get_parent().add_child(card_panel)
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	yield(get_tree(), "idle_frame")
	if is_instance_valid(card_panel):
		var vs: Vector2 = card_panel.get_parent().get_viewport().get_visible_rect().size
		if card_panel.get_parent() is Control:
			vs = card_panel.get_parent().rect_size
		card_panel.rect_position = ((vs - card_panel.rect_size) / 2.0).floor()


func _pick_card(id: String) -> void:
	if card_panel and is_instance_valid(card_panel):
		card_panel.queue_free()
	card_panel = null
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if Net.active:
		rpc("net_card", id)
	net_card(id)
	if Net.active:
		rpc("net_open")
	net_open()


remote func net_card(id: String) -> void:
	Game.card = id
	if net_client():
		return
	if id == "full" and not clock_mode():
		total_customers = int(round(total_customers * 1.4))
	elif id == "calm" and not clock_mode():
		total_customers = int(max(4, round(total_customers * 0.7)))
	elif id == "silence" and rare:
		rare.event = ""
	elif id == "night":
		_night_later()


func _night_later() -> void:
	yield(get_tree().create_timer(18.0, false), "timeout")
	if is_open and not shift_over and fun:
		fun.overload()


remote func net_open() -> void:
	if is_open or shift_over:
		return
	if carrying:
		_drop_carry(true)
	sign_spr.texture = tex("props/sign_open", false)
	for ch in sign_spr.get_children():
		if ch is StaticBody:
			ch.set_meta("look", tr("Табличка: пункт ОТКРЫТ"))
	var tw := create_tween()
	tw.tween_property(sign_spr, "rotation:y", PI * 3.0, 0.4)
	Sfx.play("doorbell", 0.0, 0.0)
	hud_event.text = ""
	if tut_step >= 10:
		tut_step = -1
	_tut_arrow_at(null)
	_begin_shift()
	if Game.card != "":
		_flash(tr("Карточка смены: %s") % tr(Game.CARDS[Game.card][0]) + "\n" + tr(Game.CARDS[Game.card][1]), 4.0)
		if hud_event.text == "":
			hud_event.text = tr(Game.CARDS[Game.card][0])


func _open_laptop(_b) -> void:
	if Game.is_tut():
		_flash(tr("Магазин откроется после обучения."), 1.8)
		return
	if is_open:
		_flash(tr("Магазин работает, когда пункт закрыт."), 1.5)
		return
	if Net.active:
		_flash(tr("В коопе магазин — после смены, у хоста."), 1.8)
		return
	shop_tab = "up"
	shop_panel.visible = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_refresh_shop()


func _close_laptop() -> void:
	shop_panel.visible = false
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if structural_bought:
		# стены, окна, стеллажи меняются: перестраиваем пункт (остаёмся закрытыми)
		Game.phase = "closed"
		if not Net.active:
			_remember_parcels()
		Game.save_game()
		get_tree().reload_current_scene()


# вечер после смены: можно походить по пункту, раскладушка — следующий день
# конец смены 0: ни денег, ни статистики — сразу в карьеру (или в меню, если это повтор)
func _end_tutorial() -> void:
	money = 0
	Game.tutorial_done = true
	if not Settings.tut_seen:
		Settings.tut_seen = true
		Settings.save_cfg()
	Game.rep = 50
	Game.tokens = 0
	tut_step = -1
	var txt := tr("ОБУЧЕНИЕ ПРОЙДЕНО!\n\nТеперь ты знаешь главное: номер на коробке, стойка, полки и кнопка «ВОН!».\nДальше — настоящие смены: деньги, задания, улучшения.")
	hud_panel_text.text = txt
	hud_panel_side.text = ""
	hud_panel.visible = true
	end_buttons.get_child(1).visible = false
	end_buttons.get_child(2).visible = false
	if Game.tut_replay:
		end_buttons.get_child(0).text = tr("В меню")
	else:
		end_buttons.get_child(0).text = tr("Начать карьеру [N]")


func _stay_evening() -> void:
	evening = true
	hud_panel.visible = false
	end_buttons.visible = false
	_set_hatch(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_flash(tr("Вечер. Ляг на раскладушку — наступит утро (или N)."), 4.0)


func _sleep(_b) -> void:
	if shift_over and not chaos_over and not hc_fired and Game.mode == "career":
		# одна раскладушка на всех: кто бы ни лёг — наступает утро
		if net_client():
			rpc_id(1, "net_sleep")
			_flash(tr("Спокойной ночи..."), 1.5)
		else:
			_open_shop()
		return
	if is_open:
		_flash(tr("Спать на работе нельзя! Только когда пункт закрыт."), 1.5)
		return
	# 0.30: утром раскладушка не выкидывает в меню (выход — через ESC): просто прилёг и встал
	Game.save_game()
	var lay := CanvasLayer.new()
	lay.layer = 15
	add_child(lay)
	var dark := ColorRect.new()
	dark.color = Color(0, 0, 0, 0)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dark.rect_position = Vector2(-4000, -4000)
	dark.rect_size = Vector2(9000, 9000)
	lay.add_child(dark)
	var tw := create_tween()
	tw.tween_property(dark, "color:a", 0.9, 0.5)
	tw.tween_interval(0.6)
	tw.tween_property(dark, "color:a", 0.0, 0.6)
	tw.tween_callback(lay, "queue_free")
	_flash(tr("Прилёг на минутку... Сохранено. Пункт сам себя не откроет: переверни табличку."), 2.5)


var shame_board: Sprite3D
var minigame  # 0.32: почтовая корзина (scripts/minigame.gd)


func _mg_take(_b) -> void:
	if minigame:
		minigame.take()


func _setup_minigame() -> void:
	yield(get_tree(), "physics_frame")
	minigame = load("res://scripts/minigame.gd").new()
	minigame.name = "Minigame"  # одно имя у всех игроков: по нему ходят rpc свёртков
	add_child(minigame)
	minigame.setup(self)


func _update_shame_board() -> void:
	if shame_board == null:
		return
	for ch in shame_board.get_children():
		if ch is Sprite3D:
			ch.queue_free()
	var t: String = Game.shame_last
	var star := t.find(tr("Лучший работник: %s — выдал %d").split("%s")[0]) >= 0
	var oops := t.find(tr("Растяпа смены: %s — косяков: %d").split("%s")[0]) >= 0 \
			or t.find(tr("Отдал посылку мошеннику: %s").split("%s")[0]) >= 0
	for b in [[star, "shame_star", -0.137], [oops, "shame_box", 0.133]]:  # 0.32.2: в пустые рамки новой доски (лист 125)
		if b[0] and ResourceLoader.exists("res://assets/ui/%s.png" % b[1]):
			var sp := Sprite3D.new()
			sp.texture = load("res://assets/ui/%s.png" % b[1])
			sp.pixel_size = 0.17 / sp.texture.get_height()
			sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			sp.translation = Vector3(b[2], -0.102, 0.02)
			shame_board.add_child(sp)


remote func net_shame(t: String) -> void:
	Game.shame_last = t
	_update_shame_board()


func _read_shame(_b) -> void:
	var t: String = Game.shame_last
	if t == "":
		t = tr("ДОСКА ПОЗОРА") + "\n\n" + tr("Пока пусто. После смены здесь появятся лучший работник и главный растяпа.")
	hud_panel_text.visible = false
	hud_panel_side.text = t + "\n\n" + tr("(клик — закрыть)")
	hud_panel.visible = true
	board_open = true
	ui_block = true


func _read_board(_b) -> void:
	var lines := [tr("ДОСКА ОБЪЯВЛЕНИЙ"), "", tr("Смена %d из %d. Район: %s") % [Game.day, Game.CAREER_DAYS, tr(Game.district()["name"])]]
	if Game.mode == "career" and Game.day < Game.CAREER_DAYS:
		var nd := (Game.district_idx() + 1) * 5 + 1
		if nd <= Game.CAREER_DAYS:
			lines.append(tr("До переезда: %d смен.") % (nd - Game.day))
	lines.append(tr("Репутация: %d   Жетоны: %d") % [Game.rep, Game.tokens])
	if _quota_line() != "":
		lines.append(_quota_line())
	if not Game.tasks.empty():
		lines.append("")
		lines.append(tr("ЗАДАНИЯ НА СЕГОДНЯ"))
		for id in Game.tasks:
			if Career.TASKS.has(id):
				lines.append("• " + tr(Career.TASKS[id][0]))
	if not Game.last_reviews.empty():
		lines.append("")
		lines.append(tr("ОТЗЫВЫ ЗА ВЧЕРА"))
		for r in Game.last_reviews:
			lines.append(r)
	lines.append("")
	lines.append(tr("(клик — закрыть)"))
	hud_panel_text.visible = false
	hud_panel_side.text = PoolStringArray(lines).join("\n")
	hud_panel.visible = true
	board_open = true
	ui_block = true


func _ring_desk(b) -> void:
	Sfx.play_at("doorbell", b.global_transform.origin, 0.4, 2.0)
	if Net.active:
		# 0.32.3: звонок слышат все, а звонок гостя зовёт клиента у хоста (раньше был слышен только самому)
		rpc("net_bell", b.global_transform.origin)
	if not net_client():
		_bell_count()
		_ring_call()


# пасхалка: 5 звонков подряд (за 3.5 с), пока пункт закрыт. 0.32.4: и в коопе — звонки всех игроков
# считает хост, Мага приходит ко всем
func _bell_count() -> void:
	if maga_pending:
		return
	var now := OS.get_ticks_msec()
	bell_rings.append(now)
	while bell_rings.size() > 5:
		bell_rings.pop_front()
	if bell_rings.size() == 5 and now - int(bell_rings[0]) < 3500:
		bell_rings.clear()
		if not is_open and Game.mode == "career":
			_maga_summon()
			if Net.active:
				rpc("net_maga_summon")
		else:
			# подсказка, почему не сработало
			Sfx.play("squeak", 0.1, -6.0)
			if Game.mode != "career":
				_flash(tr("Пи?.. Мышка выходит только в карьере."), 3.0)
			else:
				_flash(tr("Пи?.. Мышка прячется, пока пункт открыт. Позвони так, когда закроешь."), 3.0)


remote func net_bell(at: Vector3) -> void:
	Sfx.play_at("doorbell", at, 0.4, 2.0)
	if Net.is_host:
		_bell_count()
		_ring_call()


remote func net_maga_summon() -> void:
	if get_tree().get_rpc_sender_id() == 1:
		_maga_summon()


remote func net_maga_reward() -> void:
	if get_tree().get_rpc_sender_id() == 1:
		_maga_reward()


func _ring_call() -> void:
	if not is_open or shift_over or net_client():
		return
	if spawned >= total_customers:
		_flash(tr("Сегодня больше никого не ждём."), 1.5)
		return
	if not clock_mode() and customers.size() < Game.max_at_once():
		_spawn_customer()
	elif clock_mode():
		# 0.30: по часам звонок зовёт следующего раньше расписания (раньше в режиме часов он молчал)
		if customers.size() >= Game.max_at_once() + 2:
			_flash(tr("Все окна заняты, очередь и так есть."), 1.5)
		elif next_spawn - shift_t > 1.5:
			next_spawn = shift_t + 1.0
			_flash(tr("Динь! Следующий клиент уже идёт."), 1.2)


const ANY_DECOR := ["gumball", "plant1", "plant2", "plant3"]  # и на пол, и на стойку/стол
const SURFACE_DECOR := ["trophy", "mouse_queen", "fishbowl", "piggy", "snowglobe", "candle"]  # ставятся только на стол/стойку, остальное — на пол


func _pick_decor(b) -> void:
	if is_open:
		_flash(tr("Переставлять декор можно, когда пункт закрыт."), 1.5)
		return
	if carrying or player.held:
		return
	var root: Spatial = b.get_parent()
	carrying = root
	carry_shelf = -1
	var key := str(root.get_meta("key"))
	carry_kind = "surface" if key in SURFACE_DECOR else ("any" if key in ANY_DECOR else "floor")
	carry_from = root.global_transform.origin
	carry_from_rot = int(round(root.rotation.y / (PI / 2)))
	ui_block = true
	_set_root_layers(root, true)
	carry_net_t = 0.0
	# коробки в клетке едут вместе с ней
	carry_parcels = []
	if root == cage_root and cage_area:
		for q in cage_area.get_overlapping_bodies():
			if q in parcels and not q.held:
				q.mode = RigidBody.MODE_KINEMATIC
				q.set_meta("cage_off", root.global_transform.basis.xform_inv(q.global_transform.origin - root.global_transform.origin))
				carry_parcels.append(q)
	_flash(tr("Это ставится на стол или стойку. R — повернуть, ПКМ — отмена.") if carry_kind == "surface" else tr("Наведи, куда поставить, и кликни. R — повернуть, ПКМ — отмена."), 2.5)


func _pick_shelf(b) -> void:
	if is_open:
		_flash(tr("Двигать стеллажи можно, когда пункт закрыт."), 1.5)
		return
	if carrying or player.held:
		return
	carry_shelf = int(b.get_meta("shelf"))
	var u: Dictionary = shelf_units[carry_shelf]
	carrying = u
	carry_kind = "shelf"
	carry_from = u["c"]
	carry_from_rot = u["r"]
	ui_block = true
	for nd in u["nodes"]:
		if nd is StaticBody:
			nd.set_meta("layer_was", nd.collision_layer)
			nd.collision_layer = 0
	# коробки на полках едут вместе со стеллажом
	carry_parcels = []
	for q in parcels:
		if is_instance_valid(q) and not q.held and not q.delivered:
			var o: Vector3 = q.global_transform.origin - u["c"]
			if u["r"] == 1:
				o = Vector3(o.z, o.y, o.x)
			if abs(o.x) < 2.3 and abs(o.z) < 0.45 and o.y > 0.05 and o.y < 2.4:
				q.mode = RigidBody.MODE_KINEMATIC
				carry_parcels.append(q)
	_flash(tr("Наведи на пол склада и кликни. Прилипает к стенам и соседям, но с одной стороны нужен проход. R — повернуть, ПКМ — отмена."), 3.5)


# место стеллажа по умолчанию: 5-й и 6-й встают поперёк в купленные ниши
func _shelf_def_pos(si: int) -> Vector3:
	if si < SHELF_POS.size():
		if si >= 2 and Game.lvl("expand") < 2:
			return Vector3(SHELF_POS[si].x, 0, -6.8)  # склад расширен на один шаг: второй ряд ближе (зеркало на стене)
		return SHELF_POS[si]
	var wings := []
	if Game.lvl("wing_l") > 0:
		wings.append(-1)
	if Game.lvl("wing_r") > 0:
		wings.append(1)
	var k := si - SHELF_POS.size()
	var sd: int = wings[k] if k < wings.size() else (1 if k % 2 else -1)
	return Vector3(sd * (7.0 + Game.WING_W / 2.0), 0, (Game.WING_FRONT - 0.05 + _wh_back_z()) / 2.0)


func _shelf_def_rot(si: int) -> int:
	return 1 if si >= SHELF_POS.size() else 0


func shelf_center(si: int) -> Vector3:
	var c: Vector3 = _shelf_def_pos(si)
	var sp = Game.shelf_pos.get(str(si))
	if Game.mode == "career" and sp is Array and sp.size() >= 2:
		c = Vector3(float(sp[0]), 0, float(sp[1]))
	var rr := shelf_rot(si)
	if not _shelf_clear(c, rr):
		# новый стеллаж встал бы на передвинутый: ищем свободное место на складе
		var hh := _shelf_half(rr)
		var zmin: float = Game.wh_back() + 0.1 + hh.y
		var z := -2.6 - hh.y
		while z >= zmin:
			for x in [-4.0, 4.0, 0.0, -2.0, 2.0, -6.4, 6.4, -8.3, 8.3]:
				var bx := _wh_x(z, hh.y)
				if x - hh.x >= bx.x and x + hh.x <= bx.y and _shelf_clear(Vector3(x, 0, z), rr):
					return Vector3(x, 0, z)
			z -= 0.25
	return c


func _shelf_clear(c: Vector3, r := 0) -> bool:
	var mh := _shelf_half(r)
	for u in shelf_units:
		var h := _shelf_half(u.get("want_r", u["r"]))
		# с запасом на проход между стеллажами
		if abs(u["c"].x - c.x) < h.x + mh.x + 0.1 and abs(u["c"].z - c.z) < h.y + mh.y + 1.2:
			return false
	return true


# повёрнут ли стеллаж поперёк (сохраняется третьим числом в shelf_pos)
func shelf_rot(si: int) -> int:
	var sp = Game.shelf_pos.get(str(si))
	if Game.mode == "career" and sp is Array and sp.size() >= 3:
		return int(sp[2]) % 2
	return _shelf_def_rot(si)


# повернуть стеллаж на 90° вокруг его центра (вместе с полками, табличками и коробками в переноске)
func _turn_shelf(si: int) -> void:
	var u: Dictionary = shelf_units[si]
	var c: Vector3 = u["c"]
	var b := Basis(Vector3.UP, PI / 2 if u["r"] == 0 else -PI / 2)
	var t := Transform(b, c - b.xform(c))
	for nd in u["nodes"]:
		if is_instance_valid(nd):
			nd.transform = t * nd.transform
	u["r"] = 1 - u["r"]
	u["want_r"] = u["r"]
	for sh in shelves:
		if sh.get("unit", -1) == si:
			sh["pos"] = t.xform(sh["pos"])
			sh["rot"] = u["r"]
			var sl: Array = sh["slots"]
			for k in sl.size():
				sl[k] = t.xform(sl[k])
	for q in carry_parcels:
		if is_instance_valid(q):
			q.global_transform = t * q.global_transform


func _rotate_carried() -> void:
	if not carrying:
		return
	if carry_kind == "shelf":
		_turn_shelf(carry_shelf)
	else:
		carrying.rotation.y = wrapf(carrying.rotation.y + PI / 2, -PI, PI)
	Sfx.play("thud", 0.1, -10.0)


func _move_shelf(si: int, to: Vector3) -> void:
	var u: Dictionary = shelf_units[si]
	var dl: Vector3 = to - u["c"]
	if dl.length() < 0.001:
		return
	u["c"] = to
	for nd in u["nodes"]:
		if is_instance_valid(nd):
			nd.translation += dl
	for sh in shelves:
		if sh.get("unit", -1) == si:
			sh["pos"] += dl
			var sl: Array = sh["slots"]
			for k in sl.size():
				sl[k] += dl
	for q in carry_parcels:
		if is_instance_valid(q):
			q.global_transform.origin += dl


const SHELF_HX := 2.24  # половина длины стеллажа (со стойками)
const SHELF_HZ := 0.39  # половина глубины


func _shelf_half(rr: int) -> Vector2:
	return Vector2(SHELF_HX, SHELF_HZ) if rr == 0 else Vector2(SHELF_HZ, SHELF_HX)


func _wh_back_z() -> float:
	return Game.wh_back() + 0.1


# границы склада по x для прямоугольника (с нишами — шире, но только в глубине)
func _wh_x(cz: float, hz: float) -> Vector2:
	var l := -6.9
	var r := 6.9
	if cz + hz <= Game.WING_FRONT - 0.05:
		l = Game.wh_left() + 0.1
		r = Game.wh_right() - 0.1
	return Vector2(l, r)


# прилипание: к стенам склада и вплотную к соседним стеллажам (в ряд или спина к спине)
func _shelf_snap(si: int, c: Vector3) -> Vector3:
	var h := _shelf_half(shelf_units[si]["r"])
	var sn := 0.35
	var bx := _wh_x(c.z, h.y)
	if c.x + h.x > bx.y - sn:
		c.x = bx.y - h.x
	if c.x - h.x < bx.x + sn:
		c.x = bx.x + h.x
	if c.z - h.y < _wh_back_z() + sn:
		c.z = _wh_back_z() + h.y
	for k in shelf_units.size():
		if k == si:
			continue
		var u: Dictionary = shelf_units[k]
		var o: Vector3 = u["c"]
		var h2 := _shelf_half(u["r"])
		var dx: float = c.x - o.x
		var dz: float = c.z - o.z
		if abs(dz) < h.y + h2.y - 0.05:
			var gap: float = abs(dx) - (h.x + h2.x)
			if gap < sn:
				c.x = o.x + sign(dx if dx != 0.0 else 1.0) * (h.x + h2.x)
				if abs(dz) < 0.3:
					c.z = o.z  # ровно в ряд
		elif abs(dx) < h.x + h2.x - 0.05:
			var gap2: float = abs(dz) - (h.y + h2.y)
			if gap2 < sn:
				c.z = o.z + sign(dz if dz != 0.0 else 1.0) * (h.y + h2.y)
				if abs(dx) < 0.3:
					c.x = o.x
	return c


func _box_free(center: Vector3, ext: Vector3, si: int) -> bool:
	var q := PhysicsShapeQueryParameters.new()
	var bx := BoxShape.new()
	bx.extents = ext
	q.set_shape(bx)
	q.transform = Transform(Basis(), center)
	q.collision_mask = 1
	for r in get_world().direct_space_state.intersect_shape(q, 16):
		var col = r["collider"]
		if col is StaticBody and not (col.has_meta("shelf") and int(col.get_meta("shelf")) == si):
			if "--shelftest" in OS.get_cmdline_args() or "--cooptest" in OS.get_cmdline_args():
				print("shelf blocked by ", col.name, " at ", col.global_transform.origin)
			return false
	return true


# можно ли поставить стеллаж: только склад (за стойкой), не внутрь стен и мебели;
# к стене или к другому стеллажу — можно, но хотя бы с одной длинной стороны нужен проход
func _shelf_ok(si: int, c: Vector3) -> bool:
	var rr: int = shelf_units[si]["r"]
	var h := _shelf_half(rr)
	var bx := _wh_x(c.z, h.y)
	if c.z + h.y > -2.55 or c.x + h.x > bx.y + 0.02 or c.x - h.x < bx.x - 0.02 or c.z - h.y < _wh_back_z() - 0.02:
		return false
	# само место: чуть меньше габарита, чтобы впритык к стене/соседу проходило
	if not _box_free(c + Vector3(0, 1.2, 0), Vector3(h.x - 0.03, 1.0, h.y - 0.03), si):
		return false
	for k in shelf_units.size():
		if k != si:
			var o: Vector3 = shelf_units[k]["c"]
			var h2 := _shelf_half(shelf_units[k]["r"])
			if abs(c.x - o.x) < h.x + h2.x - 0.03 and abs(c.z - o.z) < h.y + h2.y - 0.03:
				return false
	# проход 0.6 м хотя бы с одной длинной стороны (и он внутри склада)
	var aisle := false
	for sd in [-1.0, 1.0]:
		var off := Vector3(0, 0, sd * (h.y + 0.33)) if rr == 0 else Vector3(sd * (h.x + 0.33), 0, 0)
		var ext := Vector3(h.x - 0.1, 0.8, 0.3) if rr == 0 else Vector3(0.3, 0.8, h.y - 0.1)
		var ac: Vector3 = c + off
		var abx := _wh_x(ac.z, ext.z)
		if ac.x + ext.x > abx.y or ac.x - ext.x < abx.x or ac.z - ext.z < _wh_back_z():
			continue
		var blocked := false
		for k in shelf_units.size():
			if k != si:
				var o2: Vector3 = shelf_units[k]["c"]
				var h3 := _shelf_half(shelf_units[k]["r"])
				if abs(ac.x - o2.x) < ext.x + h3.x and abs(ac.z - o2.z) < ext.z + h3.y:
					blocked = true
		if not blocked and _box_free(ac + Vector3(0, 1.0, 0), ext, si):
			aisle = true
	if not aisle:
		return false
	var pp: Vector3 = player.global_transform.origin - c
	if abs(pp.x) < h.x + 0.3 and abs(pp.z) < h.y + 0.3:
		return false  # не накатывать стеллаж на себя
	if mirror:
		var mp: Vector3 = mirror.global_transform.origin
		if abs(c.x - mp.x) < h.x + 0.6 and abs(c.z - mp.z) < h.y + 0.9:
			return false
	return true


# можно ли поставить декор: цветы — на пол, мелочь — на стол/стойку; не внутрь мебели и не друг в друга
func _decor_ok(hit: Dictionary) -> bool:
	var p: Vector3 = hit["position"]
	var col = hit["collider"]
	if hit["normal"].y < 0.7 or col is RigidBody:
		return false
	var on_floor := p.y < 0.1
	if carry_kind == "floor" and not on_floor:
		return false
	if carry_kind == "surface" or (carry_kind == "any" and not on_floor):
		if p.y < 0.5 or p.y > 2.0 or col.has_meta("shelf"):
			return false
	var big := carry_kind != "surface"
	if carrying.has_meta("staff") and (p.z > -0.6 or p.z < _wh_back_z() + 0.1):
		return false  # сейф, клетка, раскладушка — только по нашу сторону стойки
	var ext = carrying.get_meta("ext") if carrying.has_meta("ext") else null
	var me := Vector2(ext.x, ext.z) if ext is Vector3 else Vector2(0.25, 0.25)
	for m in movables:
		if m == carrying or not is_instance_valid(m):
			continue
		var mp: Vector3 = m.global_transform.origin
		if m.has_meta("ext") or ext is Vector3:
			# габариты: прямоугольники с учётом поворота на 90°
			var a := _foot(carrying, me)
			var oe = m.get_meta("ext") if m.has_meta("ext") else Vector3(0.22, 0, 0.22)
			var b := _foot(m, Vector2(oe.x, oe.z))
			if abs(mp.y - p.y) < 0.5 and abs(mp.x - p.x) < a.x + b.x - 0.02 and abs(mp.z - p.z) < a.y + b.y - 0.02:
				return false
		elif mp.distance_to(p) < (0.55 if on_floor and big else 0.3):
			return false
	var q := PhysicsShapeQueryParameters.new()
	var sp: Shape
	if ext is Vector3:
		var bs := BoxShape.new()
		var f := _foot(carrying, me)
		bs.extents = Vector3(f.x - 0.02, 0.25, f.y - 0.02)
		sp = bs
		q.transform = Transform(Basis(), p + Vector3(0, 0.31, 0))
	else:
		var ss := SphereShape.new()
		ss.radius = 0.25 if on_floor and big else (0.16 if big else 0.1)
		sp = ss
		q.transform = Transform(Basis(), p + Vector3(0, ss.radius + 0.06, 0))
	q.set_shape(sp)
	q.collision_mask = 1
	for r in get_world().direct_space_state.intersect_shape(q, 8):
		if r["collider"] is StaticBody:
			return false
	return true


# верх стойки: коллизия на 0.95, а видимая столешница (и золотая отделка) выше — ставим на видимую
func surface_y(p: Vector3) -> float:
	if abs(p.z) < 0.46 and p.y > 0.9 and p.y < 1.06:
		return 1.017 if Game.decor.has("gold") else 1.0
	return p.y


# габарит на полу с учётом поворота корня (0/90/180/270°)
func _foot(root: Spatial, e: Vector2) -> Vector2:
	var quarter := int(round(root.rotation.y / (PI / 2))) % 2
	return Vector2(e.y, e.x) if quarter != 0 else e


func _set_root_layers(root: Node, off: bool) -> void:
	for ch in root.get_children():
		if ch is CollisionObject:
			if off:
				ch.set_meta("layer_was", ch.collision_layer)
				ch.collision_layer = 0
			elif ch.has_meta("layer_was"):
				ch.collision_layer = ch.get_meta("layer_was")
		_set_root_layers(ch, off)


func _update_carry() -> void:
	if carrying == null or player == null:
		if carry_marker:
			carry_marker.visible = false
		return
	var from: Vector3 = player.cam.global_transform.origin
	var to: Vector3 = from - player.cam.global_transform.basis.z * 5.0
	var hit := get_world().direct_space_state.intersect_ray(from, to, [player], 1)
	if carry_marker == null:
		carry_marker = MeshInstance.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.22
		cyl.bottom_radius = 0.22
		cyl.height = 0.02
		cyl.radial_segments = 16
		carry_marker.mesh = cyl
		var mm := SpatialMaterial.new()
		mm.flags_unshaded = true
		mm.flags_transparent = true
		carry_marker.material_override = mm
		add_child(carry_marker)
	carry_ok = false
	if not hit:
		carry_marker.visible = false
		return
	var p: Vector3 = hit["position"]
	if carry_kind == "shelf":
		var c := _shelf_snap(carry_shelf, Vector3(stepify(p.x, 0.25), 0, stepify(p.z, 0.25)))
		carry_ok = hit["normal"].y > 0.7 and p.y < 0.1 and _shelf_ok(carry_shelf, c)
		if carry_ok:
			_move_shelf(carry_shelf, c)
		var ms := Vector3(10.0, 1, 1.6) if shelf_units[carry_shelf]["r"] == 0 else Vector3(1.6, 1, 10.0)
		carry_marker.scale = ms if carry_ok else Vector3(1, 1, 1)
		carry_marker.global_transform.origin = (c if carry_ok else p) + Vector3(0, 0.02, 0)
	else:
		carry_ok = _decor_ok(hit)
		p.y = surface_y(p)
		if carry_ok:
			carrying.global_transform.origin = p
		_carry_follow()
		carry_marker.scale = Vector3(0.6, 1, 0.6) if carry_kind == "surface" or p.y > 0.1 else Vector3(1, 1, 1)
		carry_marker.global_transform.origin = p + Vector3(0, 0.015, 0)
	carry_marker.visible = true
	carry_marker.material_override.albedo_color = Color(0.3, 1.0, 0.4, 0.45) if carry_ok else Color(1.0, 0.25, 0.2, 0.55)
	if Net.active:
		carry_net_t -= get_process_delta_time()
		if carry_net_t <= 0.0:
			carry_net_t = 0.07
			_send_carry(false)


func _carry_follow() -> void:
	if carry_kind == "shelf" or carrying == null:
		return
	for q in carry_parcels:
		if is_instance_valid(q) and q.has_meta("cage_off"):
			q.global_transform.origin = carrying.global_transform.origin + carrying.global_transform.basis.xform(q.get_meta("cage_off"))


# кооп: напарники видят, как хост несёт декор или стеллаж
func _send_carry(final: bool) -> void:
	if not Net.active or carrying == null:
		return
	var kind := "shelf" if carry_kind == "shelf" else "decor"
	var id = carry_shelf if kind == "shelf" else str(carrying.get_meta("key"))
	var pos: Vector3 = shelf_units[carry_shelf]["c"] if kind == "shelf" else carrying.global_transform.origin
	var rr: int = shelf_units[carry_shelf]["r"] if kind == "shelf" else int(round(carrying.rotation.y / (PI / 2)))
	if not Net.is_host:
		# напарник тоже переставляет: шлёт хосту, хост применяет и раздаёт всем
		if final:
			rpc_id(1, "net_req_carry", kind, id, pos, rr, true)
		else:
			rpc_unreliable_id(1, "net_req_carry", kind, id, pos, rr, false)
	elif final:
		rpc("net_carry", kind, id, pos, rr)
	else:
		rpc_unreliable("net_carry", kind, id, pos, rr)


remote func net_req_carry(kind: String, id, pos: Vector3, rr: int, final: bool) -> void:
	if not Net.is_host or is_open:
		return
	var from := get_tree().get_rpc_sender_id()
	_apply_carry(kind, id, pos, rr, true)
	for pid in Net.peers:
		if int(pid) != from:
			if final:
				rpc_id(int(pid), "net_carry", kind, id, pos, rr)
			else:
				rpc_unreliable_id(int(pid), "net_carry", kind, id, pos, rr)
	if final:
		Game.save_game()


remote func net_carry(kind: String, id, pos: Vector3, rr: int) -> void:
	if get_tree().get_rpc_sender_id() != 1:
		return
	_apply_carry(kind, id, pos, rr, false)


# коробки, стоящие на стеллаже si
func _shelf_parcels(si: int) -> Array:
	var out := []
	var u: Dictionary = shelf_units[si]
	for q in parcels:
		if is_instance_valid(q) and not q.held and not q.delivered:
			var o: Vector3 = q.global_transform.origin - u["c"]
			if u["r"] == 1:
				o = Vector3(o.z, o.y, o.x)
			if abs(o.x) < 2.3 and abs(o.z) < 0.45 and o.y > 0.05 and o.y < 2.4:
				out.append(q)
	return out


func _apply_carry(kind: String, id, pos: Vector3, rr: int, move_parcels: bool) -> void:
	if kind == "shelf":
		var si := int(id)
		if si < 0 or si >= shelf_units.size():
			return
		var keep := carry_parcels
		if move_parcels and carry_shelf != si:
			carry_parcels = _shelf_parcels(si)  # на хосте коробки едут вместе со стеллажом напарника
		if shelf_units[si]["r"] != rr:
			_turn_shelf(si)
		_move_shelf(si, pos)
		if move_parcels and carry_shelf != si:
			for q in carry_parcels:
				if is_instance_valid(q):
					q.sleeping = false
			carry_parcels = keep
		Game.shelf_pos[str(si)] = [pos.x, pos.z, rr]
	else:
		for m in movables:
			if is_instance_valid(m) and str(m.get_meta("key")) == str(id):
				if move_parcels and m == cage_root and cage_area and m != carrying:
					var dl: Vector3 = pos - m.global_transform.origin
					for q in cage_area.get_overlapping_bodies():
						if q in parcels and not q.held:
							q.global_transform.origin += dl
				m.global_transform.origin = pos
				m.rotation.y = rr * PI / 2
				Game.decor_pos[str(id)] = [pos.x, pos.y, pos.z, m.rotation.y]


func _drop_carry(cancel: bool) -> void:
	if carrying == null:
		return
	if carry_kind == "shelf":
		var u: Dictionary = shelf_units[carry_shelf]
		if cancel:
			_move_shelf(carry_shelf, carry_from)
			if u["r"] != carry_from_rot:
				_turn_shelf(carry_shelf)
		for nd in u["nodes"]:
			if nd is StaticBody and nd.has_meta("layer_was"):
				nd.collision_layer = nd.get_meta("layer_was")
		for q in carry_parcels:
			if is_instance_valid(q):
				q.mode = RigidBody.MODE_KINEMATIC if net_client() else RigidBody.MODE_RIGID
				q.linear_velocity = Vector3.ZERO
				q.sleeping = false
		carry_parcels = []
		var c: Vector3 = u["c"]
		if c.distance_to(_shelf_def_pos(carry_shelf)) < 0.01 and u["r"] == _shelf_def_rot(carry_shelf):
			Game.shelf_pos.erase(str(carry_shelf))
		else:
			Game.shelf_pos[str(carry_shelf)] = [c.x, c.z, u["r"]]
		_send_carry(true)
		carry_shelf = -1
	else:
		if cancel:
			carrying.global_transform.origin = carry_from
			carrying.rotation.y = carry_from_rot * PI / 2
		_carry_follow()
		for q in carry_parcels:
			if is_instance_valid(q):
				q.mode = RigidBody.MODE_KINEMATIC if net_client() else RigidBody.MODE_RIGID
				q.linear_velocity = Vector3.ZERO
				q.sleeping = false
		carry_parcels = []
		var p: Vector3 = carrying.global_transform.origin
		Game.decor_pos[carrying.get_meta("key")] = [p.x, p.y, p.z, carrying.rotation.y]
		_set_root_layers(carrying, false)
		_send_carry(true)
	carrying = null
	carry_kind = ""
	ui_block = false
	if carry_marker:
		carry_marker.visible = false
	Sfx.play("thud1", 0.1, -4.0)
	Game.save_game()


func ui_click(_event) -> void:
	if story and story.is_open():
		story.close()
		return
	if board_open:
		board_open = false
		ui_block = carrying != null
		hud_panel.visible = false
		hud_panel_text.visible = true
		return
	if carrying:
		if _event and _event.is_action_pressed("place"):
			_drop_carry(true)  # ПКМ — вернуть на место
		elif carry_ok:
			_drop_carry(false)
		else:
			_flash(tr("Сюда нельзя: красная метка. Найди место, где метка зелёная."), 1.5)


func _deliver_decor(id: String) -> void:
	# купленный декор приезжает коробкой через портал
	var pos := Vector3(-3.9 + deliveries * 0.6, 0, -2.4 + (deliveries % 2) * 0.5)
	deliveries += 1
	Sfx.play_at("portal", PORTAL, 0.0, 4.0)
	portal_open_t = 1.2
	var bx := prop("deliv_box", pos, 0, 0.45, true)
	var b := _clickable(bx, Vector3(0.25, 0.22, 0.25), tr("[ЛКМ/E] Доставка: открыть коробку"), "_open_delivery")
	b.set_meta("decor", id)


func _open_delivery(b) -> void:
	var bx: Sprite3D = b.get_parent()
	var id: String = b.get_meta("decor")
	b.queue_free()
	bx.texture = tex("props/deliv_box_open", false)
	Sfx.play_at("lid", bx.global_transform.origin, 0.1, 2.0)
	var p: Vector3 = bx.global_transform.origin
	p.y = 0
	var key := {"plant": "plant2", "vinyl": "vinyl", "trophy": "trophy"}
	for nid in NEW_DECOR_FLOOR:
		key[nid] = nid
	if key.has(id):
		Game.decor_pos[key[id]] = [p.x + 0.6, 0.0, p.z]
		Game.save_game()
	_decor_item(id)
	if id == "cat_hat":
		_flash(tr("Шляпа появится на коте завтра — он пока стесняется."), 2.0)
	else:
		_flash(tr("Распаковано: %s") % tr(Career.DECOR[id][0]), 2.0)
	var tw := create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(bx, "modulate:a", 0.0, 0.5)
	tw.tween_callback(bx, "queue_free")


# ---------------------------------------------------------------- карьера: задания, подсказки, босс
var tip_text := ""
var tip_t := 0.0
var tip_queue := []
var garland := []
var _garland_t := 0.0


func stat(key: String, n := 1) -> void:
	if Game.is_tut():
		return
	stats[key] = int(stats.get(key, 0)) + n
	if hud_tasks:
		_refresh_tasks()


func _tip(id: String) -> void:
	var key := "tip_" + id
	if key in Game.seen_kinds or not Career.TIPS.has(id) or net_client() and false:
		return
	if tut_step >= 0:
		return  # во время обучения не отвлекаем, покажем в другой раз
	Game.seen_kinds.append(key)
	tip_queue.append(tr(Career.TIPS[id]))


func _tip_later(id: String, sec: float) -> void:
	yield(get_tree().create_timer(sec, false), "timeout")
	_tip(id)


func _update_tips(delta: float) -> void:
	if tip_t > 0.0:
		tip_t -= delta
		if tip_t <= 0.0:
			tip_text = ""
	elif not tip_queue.empty():
		tip_text = tr("ПОДСКАЗКА") + ": " + tip_queue.pop_front()
		tip_t = 7.0
	# подсказки по механикам, когда игрок впервые с ней столкнулся
	if player and player.held:
		var bt: String = player.held.box_type
		if bt in ["mimic", "timer", "chest", "frozen", "living", "cursed", "explosive", "fragile"]:
			_tip(bt)
		if player.held.from_portal and not player.held.sorted:
			_tip("portal" if Game.letters_on() else "portal_nolet")


func _who(c) -> String:
	if c != null and c == boss:
		return tr("Тёмный Почтмейстер")
	if c.has_meta("trait"):
		return tr(KINDS[c.kind][0]) + " (" + tr(TRAITS[c.get_meta("trait")]) + ")"
	return tr(KINDS[c.kind][0])


func disp(code: String) -> String:
	return Game.disp(code)


func _pick_kind() -> String:
	if Game.mode == "career":
		if Game.rep >= 75 and randf() < 0.12:
			return "king"  # слава о пункте дошла до замка
		if Game.rep < 30 and randf() < 0.25:
			return pick(["thief", "werewolf"])  # плохая репутация тянет жуликов
	var fav: Array = Game.district()["kinds"].duplicate()
	var own := []
	if Game.mode == "career" or Game.mode == "chaos":
		for k in DISTRICT_KINDS[Game.district_idx()]:
			if has_art(k):
				own.append(k)
	# 0.31: в первую смену только деревенские и самые простые гости, без гостей из дальних районов
	if Game.mode == "career" and Game.day <= 1 and not own.empty():
		return pick(own) if randf() < 0.75 else pick(["dwarf", "goblin", "witch"])
	# свои клиенты района приходят чаще всего, потом любимцы района, потом все старые
	if not own.empty() and randf() < 0.45:
		return pick(own)
	if not fav.empty() and randf() < 0.45:
		return pick(fav)
	# секретный гость приходит только по пасхалке; новые клиенты (v0.26) — только в своём районе
	var ks: Array = KINDS.keys()
	ks.erase("maga")
	for d in DISTRICT_KINDS:
		for k in d:
			ks.erase(k)
	ks.erase("minion_a")
	ks.erase("minion_b")
	return pick(ks)


func has_art(kind: String) -> bool:
	return ResourceLoader.exists("res://assets/chars/%s_idle.png" % kind)


func minion_kinds() -> Array:
	# свои скелеты-курьеры (лист 103), пока их нет — старые клиенты-нежить
	if has_art("minion_a") and has_art("minion_b"):
		return ["minion_a", "minion_b"]
	return MINION_KINDS


func _play_music() -> void:
	if Game.mode == "chaos":
		Sfx.play_music("music_chaos")
	elif Game.decor.has("vinyl") and Game.record != "":
		Sfx.play_music(Game.record)
	else:
		Sfx.play_music(Game.district()["music"])


# фаза 2: Почтмейстер отходит в сторону и зовёт приспешников — успей обслужить всех
func _boss_phase2(c) -> void:
	boss_phase = 2
	_drop_receipt(c)
	c.state = "aside"
	c.slot = -1
	c.walk_to(Vector3(-4.6, 0, 2.4), "_in_queue")
	c._say(tr("Неплохо... А теперь мои приспешники! Обслужи их всех!"), Color(0.85, 0.6, 1.0), 4.0)
	if Net.active:
		rpc("net_customer_move", c.net_id, -1, Vector3(-4.6, 0, 2.4))
	_flash(tr("ФАЗА 2: приспешники Почтмейстера! Обслужи всех, пока не разозлились"), 3.5)
	Sfx.play("doorbell", 0.0, 0.0)
	var n := 3 + Game.windows()
	minions_left = n
	total_customers += n
	_promote_queue()
	for k in n:
		_minion_later(1.0 + k * 2.2)


func _minion_later(sec: float) -> void:
	yield(get_tree().create_timer(sec, false), "timeout")
	if shift_over:
		return
	minion_mode = true
	var ok := _spawn_customer()
	minion_mode = false
	if ok:
		customers.back().set_meta("minion", true)
	else:
		# нет места в очереди или посылок: пробуем ещё раз, а без посылок — приспешником меньше
		if _boss_avail().empty():
			minions_left -= 1
			total_customers -= 1
			_boss_check_minions()
		else:
			_minion_later(2.0)


func _boss_avail() -> Array:
	var ordered := []
	for w in customers:
		ordered.append(w.order)
	var avail := []
	for p in parcels:
		if is_instance_valid(p) and not p.delivered and not p.stolen and not p.code in ordered:
			avail.append(p)
	return avail


func _on_minion_gone(c) -> void:
	if boss_phase == 2 and c.has_meta("minion"):
		minions_left -= 1
		_boss_check_minions()


# все приспешники ушли: фаза 3 — две посылки на время, склад проклят
func _boss_check_minions() -> void:
	if boss_phase != 2 or minions_left > 0 or boss == null or not is_instance_valid(boss):
		return
	boss_phase = 3
	var c = boss
	var avail := _boss_avail()
	if avail.empty():
		boss_left = 0
		c.leave_with(tr("Хм. Посылок больше нет? Ладно... ты победил."), true)
		return
	var p = pick(avail)
	c.order = p.code
	c.receipt_code = p.code
	c.max_patience *= 0.6
	c.patience = c.max_patience
	c.line = tr("ФИНАЛ. %s — и быстро, пока склад не разлетелся!") % disp(p.code)
	c._say(c.line, Color(0.85, 0.6, 1.0), 4.0)
	_flash(tr("ФАЗА 3: Почтмейстер проклял склад! Последние посылки — на время"), 3.5)
	Sfx.play("boom", 0.0, -8.0)
	# проклятие: часть посылок начинает прыгать
	var cand := []
	for q in parcels:
		if is_instance_valid(q) and not q.delivered and not q.held and q != p and not q.cursed:
			cand.append(q)
	cand.shuffle()
	for k in int(min(4, cand.size())):
		cand[k].cursed = true
		cand[k].can_sleep = false
		cand[k].sleeping = false
	c.state = "queued"
	queue.push_front(c)
	_promote_queue()


func _boss_next(c) -> void:
	# Почтмейстер заказывает следующую посылку
	var ordered := []
	for w in customers:
		ordered.append(w.order)
	var avail := []
	for p in parcels:
		if is_instance_valid(p) and not p.delivered and not p.stolen and not p.code in ordered:
			avail.append(p)
	if avail.empty():
		boss_left = 0
		c.leave_with(tr("Хм. Посылок больше нет? Ладно... ты победил."), true)
		return
	var p = pick(avail)
	_drop_receipt(c)
	c.order = p.code
	c.receipt_code = p.code
	c.patience = c.max_patience
	var lines := [tr("Неплохо. Теперь %s. Живо!"), tr("Ещё одну: %s. Последнюю!")]
	c.line = tr(lines[int(clamp(2 - boss_left, 0, 1))]) % disp(p.code)
	c._say(c.line, Color(0.85, 0.6, 1.0), 4.0)
	_make_receipt(c)
	if Game.lvl("sorter") > 0 and _use_sorter():
		p.set_highlight(true)
	_flash(tr("Почтмейстер: осталось посылок %d") % boss_left, 2.0)


func _chaos_brawl() -> void:
	# посылки дерутся: две коробки прыгают друг на друга
	var cand := []
	for p in parcels:
		if is_instance_valid(p) and not p.held and not p.delivered and not p.in_safe and p.mode == RigidBody.MODE_RIGID:
			cand.append(p)
	if cand.size() < 2:
		return
	cand.shuffle()
	var a = cand[0]
	var b = cand[1]
	for pair in [[a, b], [b, a]]:
		var d: Vector3 = pair[1].global_transform.origin - pair[0].global_transform.origin
		d.y = 0
		var dir: Vector3 = d.normalized() if d.length() > 0.01 else Vector3.RIGHT
		pair[0].sleeping = false
		pair[0].apply_central_impulse((dir * min(1.5, d.length()) + Vector3.UP * 2.2) * pair[0].mass * 0.5)
		Sfx.play_at("boing", pair[0].global_transform.origin, 0.2, -3.0)
	if randf() < 0.3:
		_flash(pick([tr("Посылки дерутся!"), tr("Коробки устроили бунт!"), tr("Хаос на складе!")]), 1.2)


func _refresh_tasks() -> void:
	if Game.mode != "career" or Game.tasks.empty():
		hud_tasks.text = ""
		return
	var lines := [tr("Задания дня:")]
	for id in Game.tasks:
		if Career.TASKS.has(id):
			lines.append(Career.task_text(id, stats, served, Career.task_done(id, stats, served)))
	hud_tasks.text = PoolStringArray(lines).join("\n")
	hud_tasks.rect_size = Vector2.ZERO
	hud_tasks.rect_position.x = 634 - hud_tasks.get_combined_minimum_size().x


# ---------------------------------------------------------------- сейф и клетка
func _build_safe() -> void:
	if not (Game.day >= 4 or Game.mode == "chaos"):
		return
	var sf := _movable("safe", SAFE, -PI / 2)  # дверцей в комнату
	sf.set_meta("ext", Vector3(0.36, 0, 0.32))
	sf.set_meta("staff", true)
	safe_root = sf
	var metal: Material = mat("env_metal", 1.0, Color(0.6, 0.6, 0.65))
	var W := 0.7
	var H := 0.8
	var D := 0.6
	_quad(sf, Vector2(W, H), Vector3(0, H / 2, -D / 2), Vector3(0, PI, 0), metal)
	_quad(sf, Vector2(D, H), Vector3(W / 2, H / 2, 0), Vector3(0, PI / 2, 0), metal)
	_quad(sf, Vector2(D, H), Vector3(-W / 2, H / 2, 0), Vector3(0, -PI / 2, 0), metal)
	_quad(sf, Vector2(W, D), Vector3(0, H, 0), Vector3(-PI / 2, 0, 0), metal)
	_box_body(sf, Vector3(W, H, D), Vector3(0, H / 2, 0))
	# дверца на петле слева
	safe_door = Spatial.new()
	safe_door.translation = Vector3(-W / 2, 0, D / 2 + 0.005)
	sf.add_child(safe_door)
	_quad(safe_door, Vector2(W, H), Vector3(W / 2, H / 2, 0), Vector3.ZERO, _tex_mat("env_safe"))
	safe_digits = []
	for k in 3:
		var dg := Sprite3D.new()
		dg.texture = tex("ui/dig_0", false)
		dg.pixel_size = 0.1 / 48.0
		dg.shaded = false
		dg.translation = Vector3(W / 2 - 0.13 + k * 0.13, H - 0.08, 0.01)
		safe_door.add_child(dg)
		var b := _clickable(dg, Vector3(0.06, 0.06, 0.03), "", "_safe_dial")
		b.set_meta("idx", k)
		safe_digits.append(dg)
	# ручка перестановки чуть БОЛЬШЕ корпуса (иначе луч упирался в корпус и сейф не брался),
	# но спереди тоньше колёсиков: они торчат дальше и кликаются первыми
	var mh_ext := Vector3(W / 2 + 0.02, H / 2 + 0.01, D / 2 + 0.008)
	_move_handle(sf, mh_ext, H / 2)
	_update_safe_looks()


func _update_safe_looks() -> void:
	var code := "%d-%d-%d" % safe_code
	for k in safe_digits.size():
		var dg: Sprite3D = safe_digits[k]
		dg.texture = tex("ui/dig_%d" % safe_code[k], false)
		for ch in dg.get_children():
			if ch is StaticBody:
				ch.set_meta("look", tr("[ЛКМ/E] Сейф: крутить колёсико. Набрано %s. Код — на чеке клиента") % code)


func _safe_dial(b) -> void:
	var k: int = b.get_meta("idx")
	safe_code[k] = (safe_code[k] + 1) % 10
	Sfx.play_at("tick", b.global_transform.origin, 0.1, 0.0)
	_update_safe_looks()
	hud_hint.text = b.get_meta("look")
	var code := "%d%d%d" % safe_code
	for c in waiting():
		if c.safe_pin == "" or c.safe_pin != code:
			continue
		for p in parcels:
			if is_instance_valid(p) and p.in_safe and p.code == c.order:
				_safe_open(p)
				return


func _safe_open(p) -> void:
	Ach.unlock("ACH_SAFE")
	Sfx.play_at("lid", safe_pos(), 0.1, 2.0)
	_flash(tr("Сейф открыт! Ценная посылка %s выпала") % disp(p.code), 2.0)
	p.in_safe = false
	p.visible = true
	p.collision_layer = 8
	var out: Vector3 = safe_root.global_transform.basis.z if safe_root else Vector3(-1, 0, 0)
	p.global_transform.origin = safe_pos() + out * 0.7 + Vector3(0, 0.9, 0)
	p.mode = RigidBody.MODE_RIGID
	p.sleeping = false
	p.apply_central_impulse((out + Vector3(0, 1.0, 0)) * p.mass * 0.4)
	var tw := create_tween()
	tw.tween_property(safe_door, "rotation:y", -1.7, 0.3)
	tw.tween_interval(1.5)
	tw.tween_property(safe_door, "rotation:y", 0.0, 0.4)


func safe_pos() -> Vector3:
	return safe_root.global_transform.origin if safe_root and is_instance_valid(safe_root) else SAFE


func _lock_in_safe(p) -> void:
	p.valuable = true
	p.in_safe = true
	p.visible = false
	p.collision_layer = 0
	p.mode = RigidBody.MODE_STATIC
	p.global_transform.origin = safe_pos() + Vector3(0, 0.4, 0)
	var pin := ""
	for k in 3:
		pin += str(randi() % 10)
	p.set_meta("pin", pin)


func _build_cage() -> void:
	if Game.day < 2 and Game.mode != "chaos":
		return
	var cg := _movable("cage", CAGE)
	cg.set_meta("ext", Vector3(0.4, 0, 0.4))
	cg.set_meta("staff", true)
	cage_root = cg
	var m := SpatialMaterial.new()
	m.albedo_texture = tex("env_cage_a", false)
	m.flags_transparent = false
	m.params_use_alpha_scissor = true
	m.params_alpha_scissor_threshold = 0.5
	var S := 0.74
	var H := 0.42
	for r in 4:
		var ang: float = r * PI / 2
		var off := Vector3(sin(ang), 0, cos(ang)) * S / 2
		_quad(cg, Vector2(S, H), off + Vector3(0, H / 2, 0), Vector3(0, ang, 0), m.duplicate())
		var wb := StaticBody.new()
		wb.collision_layer = 32  # 0.29: коробки и игрок упираются, а взгляд проходит сквозь прутья к коробке внутри
		wb.collision_mask = 0
		var cs := CollisionShape.new()
		var sh := BoxShape.new()
		sh.extents = Vector3(S / 2, H / 2, 0.03)
		cs.shape = sh
		wb.add_child(cs)
		wb.translation = off + Vector3(0, H / 2, 0)
		wb.rotation.y = ang
		cg.add_child(wb)
	cage_area = Area.new()
	cage_area.collision_layer = 0
	cage_area.collision_mask = 8
	var acs := CollisionShape.new()
	var ash := BoxShape.new()
	ash.extents = Vector3(S / 2 - 0.05, 0.5, S / 2 - 0.05)
	acs.shape = ash
	cage_area.add_child(acs)
	cage_area.translation = Vector3(0, 0.5, 0)
	cg.add_child(cage_area)
	# переставить: за верхний край стенок (внутрь клетки кладутся коробки)
	# 0.29: ручка — только узкая рамка по верху стенок. Раньше она закрывала весь верх, и взгляд упирался в неё:
	# коробку было не положить внутрь и не достать
	for r in 4:
		var ang: float = r * PI / 2
		var hb := _clickable(cg, Vector3(S / 2 + 0.02, 0.05, 0.05), tr("Клетка: живые, проклятые посылки и мимики в ней успокаиваются.  [ЛКМ/E] переставить (пока пункт закрыт)"), "_pick_decor")
		hb.translation = Vector3(sin(ang), 0, cos(ang)) * S / 2 + Vector3(0, H + 0.01, 0)
		hb.rotation.y = ang
	# сверху ничего нет: коробки свободно кладутся и достаются


# ---------------------------------------------------------------- декор пункта
func _build_decor() -> void:
	for id in Career.DECOR_ORDER:
		if Game.decor.has(id):
			_decor_item(id)
	if Game.decor.has("mouse_queen") and ResourceLoader.exists("res://assets/props/mouse_plush.png"):
		_decor_item("mouse_queen")


# переставляемый декор: корень, который можно взять в режиме «закрыто»
func _movable(key: String, def: Vector3, def_rot := 0.0) -> Spatial:
	var root := Spatial.new()
	root.name = "decor_" + key
	var sp = Game.decor_pos.get(key)
	var at: Vector3 = Vector3(sp[0], sp[1], sp[2]) if sp is Array and sp.size() >= 3 else def
	at.y = surface_y(at)
	root.translation = at
	root.rotation.y = float(sp[3]) if sp is Array and sp.size() >= 4 else def_rot
	root.set_meta("key", key)
	add_child(root)
	movables.append(root)
	return root


func _adopt(root: Spatial, n: Spatial) -> Spatial:
	# деталь, созданная в мировых координатах, переезжает в корень
	var gp: Vector3 = n.translation
	remove_child(n)
	root.add_child(n)
	n.translation = gp
	return n


func _move_handle(root: Spatial, ext: Vector3, y: float) -> void:
	var b := _clickable(root, ext, tr("[ЛКМ/E] Переставить (пока пункт закрыт)"), "_pick_decor")
	b.translation = Vector3(0, y, 0)


const NEW_DECOR_FLOOR := ["lamp", "armchair", "barrel", "bookcase", "cactus", "gumball"]
const NEW_DECOR_SURFACE := ["fishbowl", "piggy", "snowglobe", "candle"]


func w0(id: String) -> float:
	return {"lamp": 0.22, "armchair": 0.45, "barrel": 0.32, "bookcase": 0.45}.get(id, 0.22)


func _cyl(root: Spatial, r_top: float, r_bot: float, h: float, pos: Vector3, m: Material, seg := 10) -> MeshInstance:
	var mi := MeshInstance.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = seg
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = m
	mi.translation = pos
	root.add_child(mi)
	return mi


func _box(root: Spatial, size: Vector3, pos: Vector3, m: Material) -> MeshInstance:
	var mi := MeshInstance.new()
	var cm := CubeMesh.new()
	cm.size = size
	mi.mesh = cm
	mi.material_override = m
	mi.translation = pos
	root.add_child(mi)
	return mi


# новый декор: стоит там, куда поставили (по умолчанию у портала доставки)
func _new_decor(id: String) -> void:
	var surface: bool = id in NEW_DECOR_SURFACE
	var idx: int = (NEW_DECOR_SURFACE if surface else NEW_DECOR_FLOOR).find(id)
	# по умолчанию (пока не переставили): вдоль стен зала, не на пути клиентов
	var floor_def := {"lamp": Vector3(-6.2, 0, 2.4), "armchair": Vector3(-5.2, 0, 4.0), "bookcase": Vector3(-3.6, 0, 4.35),
		"barrel": Vector3(6.2, 0, 1.6), "cactus": Vector3(-4.4, 0, 2.9), "gumball": Vector3(6.2, 0, 2.9)}
	var def: Vector3 = (Vector3(5.95 - idx * 0.4, 0.98, 0.05) if idx < 3 else Vector3(-4.0, 0.98, 0.05)) if surface else floor_def.get(id, Vector3(-3.6 + idx * 0.9, 0, -2.6))
	var r := _movable(id, def, PI if id in ["bookcase", "armchair"] else 0.0)  # шкаф и кресло лицом к стойке
	if not surface:
		r.set_meta("ext", Vector3(w0(id), 0, w0(id)))
	var wood: Material = mat("env_wood", 0.8, Color(0.5, 0.34, 0.24))
	var dark: Material = mat("env_wood", 0.8, Color(0.3, 0.2, 0.14))
	var h := 0.6
	var w := 0.26
	# 0.29: нарисованный декор (лист 111) вместо коробочек из кода
	var dart := {"lamp": 1.65, "armchair": 0.95, "barrel": 0.85, "bookcase": 1.7}
	if dart.has(id) and ResourceLoader.exists("res://assets/props/decor_%s.png" % id):
		var ds := prop("decor_" + id, Vector3.ZERO, 0, dart[id], true)
		_adopt(r, ds)
		h = dart[id]
		w = {"lamp": 0.22, "armchair": 0.42, "barrel": 0.3, "bookcase": 0.45}[id]
		if id == "lamp":
			var dl := OmniLight.new()
			dl.light_color = Color(1.0, 0.8, 0.5)
			dl.light_energy = 0.9
			dl.omni_range = 3.2
			dl.translation = Vector3(0, 1.4, 0)
			r.add_child(dl)
		id = "_art"
	match id:
		"_art":
			pass
		"lamp":
			_cyl(r, 0.14, 0.16, 0.05, Vector3(0, 0.025, 0), dark)
			_cyl(r, 0.025, 0.025, 1.4, Vector3(0, 0.72, 0), unshaded(Color(0.22, 0.18, 0.15)))
			_cyl(r, 0.12, 0.24, 0.28, Vector3(0, 1.5, 0), unshaded(Color(1.0, 0.86, 0.55)))
			var l := OmniLight.new()
			l.light_color = Color(1.0, 0.8, 0.5)
			l.light_energy = 0.9
			l.omni_range = 3.2
			l.translation = Vector3(0, 1.4, 0)
			r.add_child(l)
			h = 1.65
			w = 0.22
		"armchair":
			var red := unshaded(Color(0.62, 0.16, 0.14))
			var red2 := unshaded(Color(0.5, 0.12, 0.11))
			_box(r, Vector3(0.8, 0.35, 0.7), Vector3(0, 0.25, 0), red)
			_box(r, Vector3(0.8, 0.6, 0.16), Vector3(0, 0.7, -0.29), red2)
			_box(r, Vector3(0.14, 0.32, 0.7), Vector3(-0.4, 0.55, 0), red2)
			_box(r, Vector3(0.14, 0.32, 0.7), Vector3(0.4, 0.55, 0), red2)
			for x in [-0.33, 0.33]:
				for z in [-0.28, 0.28]:
					_box(r, Vector3(0.06, 0.08, 0.06), Vector3(x, 0.04, z), dark)
			h = 1.0
			w = 0.42
		"barrel":
			_cyl(r, 0.3, 0.3, 0.75, Vector3(0, 0.375, 0), wood, 12)
			for y in [0.12, 0.63]:
				_cyl(r, 0.31, 0.31, 0.05, Vector3(0, y, 0), unshaded(Color(0.25, 0.25, 0.28)), 12)
			var apple := unshaded(Color(0.8, 0.12, 0.1))
			for k in 6:
				var a := float(k) / 6.0 * TAU
				var am := MeshInstance.new()
				var sm := SphereMesh.new()
				sm.radius = 0.07
				sm.height = 0.14
				sm.radial_segments = 6
				sm.rings = 3
				am.mesh = sm
				am.material_override = apple if k % 3 else unshaded(Color(0.5, 0.75, 0.2))
				am.translation = Vector3(cos(a) * 0.15, 0.79, sin(a) * 0.15)
				r.add_child(am)
			h = 0.85
			w = 0.3
		"bookcase":
			_box(r, Vector3(0.9, 1.7, 0.35), Vector3(0, 0.85, 0), dark)
			var cols := [Color(0.7, 0.2, 0.2), Color(0.2, 0.4, 0.7), Color(0.85, 0.7, 0.25), Color(0.25, 0.55, 0.3),
				Color(0.5, 0.25, 0.55), Color(0.8, 0.45, 0.2)]
			var k := 0
			for row in 4:
				var y: float = 0.22 + row * 0.4
				_box(r, Vector3(0.84, 0.03, 0.3), Vector3(0, y - 0.13, 0.04), wood)
				var x := -0.38
				while x < 0.36:
					var bw: float = 0.05 + (k % 3) * 0.015
					var bh: float = 0.22 + (k % 4) * 0.025
					_box(r, Vector3(bw, bh, 0.24), Vector3(x + bw / 2.0, y - 0.115 + bh / 2.0, 0.06), unshaded(cols[k % cols.size()]))
					x += bw + 0.008
					k += 1
			h = 1.7
			w = 0.45
		_:
			var art: Array = Career.DECOR_ART.get(id, [])
			if art.empty() or not ResourceLoader.exists("res://assets/props/%s.png" % art[0]):
				return
			var s := prop(art[0], Vector3.ZERO, 0, art[1], true)
			_adopt(r, s)
			h = art[1]
			w = 0.22 if not surface else 0.12
	if not surface:
		# твёрдое: игрок и коробки не проходят насквозь
		var sb := StaticBody.new()
		var cs := CollisionShape.new()
		var bs := BoxShape.new()
		bs.extents = Vector3(w, h / 2.0, w)
		cs.shape = bs
		sb.add_child(cs)
		sb.translation = Vector3(0, h / 2.0, 0)
		r.add_child(sb)
	_move_handle(r, Vector3(w + 0.02, h / 2.0, w + 0.02), h / 2.0)


func _decor_item(id: String) -> void:
	if id in NEW_DECOR_FLOOR or id in NEW_DECOR_SURFACE:
		_new_decor(id)
		return
	match id:
		"plant":
			var big := "plant_big" if ResourceLoader.exists("res://assets/props/plant_big.png") else "plant"
			var trap := "plant_flytrap" if ResourceLoader.exists("res://assets/props/plant_flytrap.png") else "plant"
			var spots := [["plant1", big, Vector3(-6.3, 0, 0.9), 1.1], ["plant2", trap, Vector3(-2.6, 0, -0.75), 0.8],
				["plant3", big, Vector3(-2.0, 0, 4.4), 1.0]]
			for sp in spots:
				var r := _movable(sp[0], sp[2])
				var s := prop(sp[1], Vector3.ZERO, 0, sp[3], true)
				_adopt(r, s)
				_move_handle(r, Vector3(0.25, sp[3] / 2.0, 0.25), sp[3] / 2.0)
		"rug":
			var rm := SpatialMaterial.new()
			rm.albedo_texture = tex("decor/rug", false)
			_quad(self, Vector2(6.0, 1.7), Vector3(0, 0.012, 2.1), Vector3(-PI / 2, 0, 0), rm)
		"garland":
			var cols := [Color(1, 0.3, 0.3), Color(1, 0.9, 0.3), Color(0.3, 1, 0.4), Color(0.4, 0.6, 1)]
			var k := 0
			var x := -6.6
			while x <= 6.6:
				var y: float = 3.08 - abs(sin(x * 1.3)) * 0.12
				var g := deco(Vector3(0.07, 0.07, 0.07), Vector3(x, y, 0.55), unshaded(cols[k % 4]))
				garland.append([g, k])
				k += 1
				x += 0.42
		"vinyl":
			var r := _movable("vinyl", Vector3(-6.5, 0, -0.68))
			var wood: Material = mat("env_wood", 0.8, Color(0.45, 0.3, 0.22))
			_adopt(r, solid(Vector3(0.5, 0.7, 0.5), Vector3(0, 0.35, 0), wood))
			_adopt(r, deco(Vector3(0.44, 0.08, 0.38), Vector3(0, 0.74, 0), unshaded(Color(0.25, 0.14, 0.1))))
			vinyl_disc = Spatial.new()
			vinyl_disc.translation = Vector3(-0.02, 0.79, -0.02)
			r.add_child(vinyl_disc)
			var dm := MeshInstance.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.15
			cm.bottom_radius = 0.15
			cm.height = 0.012
			cm.radial_segments = 16
			dm.mesh = cm
			dm.material_override = unshaded(Color(0.06, 0.06, 0.07))
			dm.name = "disc"
			vinyl_disc.add_child(dm)
			var lab := MeshInstance.new()
			var lm := CylinderMesh.new()
			lm.top_radius = 0.05
			lm.bottom_radius = 0.05
			lm.height = 0.016
			lm.radial_segments = 10
			lab.mesh = lm
			lab.material_override = unshaded(Color(0.85, 0.2, 0.2))
			lab.name = "label"
			vinyl_disc.add_child(lab)
			var mark := deco(Vector3(0.02, 0.018, 0.08), Vector3.ZERO, unshaded(Color(0.9, 0.85, 0.7)))
			remove_child(mark)
			mark.name = "mark"
			vinyl_disc.add_child(mark)
			mark.translation = Vector3(0, 0.0, 0.09)
			# картинка пластинки (своя у каждой купленной) лежит на диске
			var art := Sprite3D.new()
			art.name = "art"
			art.rotation.x = -PI / 2
			art.translation = Vector3(0, 0.0095, 0)
			art.shaded = false
			art.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			vinyl_disc.add_child(art)
			_vinyl_skin()
			_adopt(r, deco(Vector3(0.02, 0.02, 0.24), Vector3(0.16, 0.82, -0.04), unshaded(Color(0.75, 0.75, 0.8))))
			var body := _clickable(vinyl_disc, Vector3(0.22, 0.04, 0.2), "", "_vinyl_click")
			body.translation = Vector3(0, 0.03, 0)
			_vinyl_look(body)
			_move_handle(r, Vector3(0.26, 0.3, 0.26), 0.35)
		"cat_hat":
			if not ResourceLoader.exists("res://assets/props/cat_hat.png"):
				var hat := MeshInstance.new()
				var cm2 := CylinderMesh.new()
				cm2.top_radius = 0.0
				cm2.bottom_radius = 0.09
				cm2.height = 0.24
				cm2.radial_segments = 8
				hat.mesh = cm2
				hat.material_override = unshaded(Color(0.35, 0.2, 0.7))
				hat.translation = Vector3(4.8, 1.5, -0.1)
				hat.rotation.z = 0.2
				add_child(hat)
		"neon":
			var ns := Sprite3D.new()
			ns.texture = tex("decor/neon_en" if Settings.latin() else "decor/neon", false)
			ns.pixel_size = 2.6 / ns.texture.get_width()
			ns.shaded = false
			ns.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			ns.translation = Vector3(0.6, 2.55, 4.86)
			ns.rotation.y = PI
			add_child(ns)
			var nl := OmniLight.new()
			nl.light_color = Color(1, 0.4, 0.8)
			nl.light_energy = 0.7
			nl.omni_range = 3.0
			nl.translation = Vector3(0.6, 2.5, 4.3)
			add_child(nl)
		"gold":
			var gm := SpatialMaterial.new()
			# 0.32.1: было пересвечено до белого пятна — меньше блеска, тусклее свечение, видна фактура дерева
			gm.albedo_texture = tex("env_wood")
			gm.uv1_triplanar = true
			gm.uv1_scale = Vector3.ONE * 0.8
			gm.albedo_color = Color(1.0, 0.8, 0.32)
			gm.metallic = 0.45
			gm.roughness = 0.55
			gm.emission_enabled = true
			gm.emission = Color(0.12, 0.08, 0.015)
			# над откидной доской золото — её часть: поднял доску, и полоса исчезает вместе с ней
			deco(Vector3(14 - HATCH_W, 0.02, 0.92), Vector3(-HATCH_W / 2.0, 1.005, 0), gm)
			deco(Vector3(14 - HATCH_W, 0.08, 0.02), Vector3(-HATCH_W / 2.0, 0.9, 0.41), gm)
			if hatch:
				for gd in [[Vector3(HATCH_W, 0.02, 0.92), Vector3(0, 0.53, 0)], [Vector3(HATCH_W, 0.08, 0.02), Vector3(0, 0.425, 0.41)]]:
					var gmi := MeshInstance.new()
					var gcm := CubeMesh.new()
					gcm.size = gd[0]
					gmi.mesh = gcm
					gmi.material_override = gm
					gmi.translation = gd[1]
					hatch.add_child(gmi)
		"mouse_queen":
			var r := _movable("mouse_queen", Vector3(-4.6, 0.98, 0.05))
			_adopt(r, prop("mouse_plush", Vector3.ZERO, 0, 0.4, true))
			_move_handle(r, Vector3(0.16, 0.2, 0.16), 0.2)
		"trophy":
			var r := _movable("trophy", Vector3(6.4, 0.98, 0.05))
			if ResourceLoader.exists("res://assets/props/trophy.png"):
				_adopt(r, prop("trophy", Vector3.ZERO, 0, 0.42, true))
			else:
				var tm := unshaded(Color(1, 0.8, 0.3))
				_adopt(r, deco(Vector3(0.14, 0.05, 0.14), Vector3(0, 0.05, 0), unshaded(Color(0.2, 0.12, 0.08))))
				_adopt(r, deco(Vector3(0.12, 0.25, 0.12), Vector3(0, 0.2, 0), tm))
			_move_handle(r, Vector3(0.14, 0.21, 0.14), 0.21)


func _records() -> Array:
	var out := [Career.RECORDS[0], Career.RECORDS[1]]
	for r in Career.RECORDS.slice(2, Career.RECORDS.size() - 1):
		if Game.decor.has(r[0]):
			out.append(r)
	return out


# что сейчас стоит на проигрывателе: у купленных пластинок своя картинка, у джаза золотой лейбл,
# обычная музыка — лейбл цвета нашей коробки
func _vinyl_skin() -> void:
	if not vinyl_disc or not is_instance_valid(vinyl_disc):
		return
	var art: Sprite3D = vinyl_disc.get_node("art")
	var ip := "res://assets/decor/icon_%s.png" % Game.record
	var has_art := Game.record != "" and ResourceLoader.exists(ip)
	if has_art:
		var t: Texture = load(ip)
		t.flags = 0
		art.texture = t
		art.pixel_size = 0.31 / float(t.get_width())
	art.visible = has_art
	for n in ["disc", "label", "mark"]:
		vinyl_disc.get_node(n).visible = not has_art
	var lc := Color(0.85, 0.62, 0.32) if Game.record == "" else Color(0.95, 0.75, 0.25)
	vinyl_disc.get_node("label").material_override = unshaded(lc)


func _vinyl_look(body) -> void:
	var cur := ""
	for r in _records():
		if r[0] == Game.record:
			cur = tr(r[1])
	body.set_meta("look", tr("[ЛКМ/E] Проигрыватель: сменить пластинку. Играет: %s") % cur)


func _vinyl_click(b) -> void:
	var recs := _records()
	var idx := 0
	for i in recs.size():
		if recs[i][0] == Game.record:
			idx = i
	Game.record = recs[(idx + 1) % recs.size()][0]
	Game.save_game()
	_play_music()
	_vinyl_skin()
	Sfx.play_at("tick", b.global_transform.origin, 0.1, 0.0)
	_vinyl_look(b)
	hud_hint.text = b.get_meta("look")


func _update_decor(delta: float) -> void:
	if vinyl_disc:
		vinyl_disc.rotation.y += delta * (3.5 if Game.record != "" else 1.5)
	if not garland.empty():
		_garland_t += delta
		if _garland_t > 0.5:
			_garland_t = 0.0
			var cols := [Color(1, 0.3, 0.3), Color(1, 0.9, 0.3), Color(0.3, 1, 0.4), Color(0.4, 0.6, 1)]
			for g in garland:
				g[1] += 1
				g[0].material_override.albedo_color = cols[g[1] % 4]


# ---------------------------------------------------------------- screenshots (dev only)
func _screenshot_mode() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(5.0), "timeout")
	# 1: вид на стойку и клиента
	player.global_transform.origin = Vector3(0.5, 0.05, -1.4)
	player.rotation.y = PI
	player.cam.rotation.x = -0.05
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/g3_shot1_counter.png")
	# 2: склад, игрок держит коробку
	player.global_transform.origin = Vector3(0, 0.05, -2.2)
	player.rotation.y = 0
	player.cam.rotation.x = -0.15
	var p = parcels[1]
	player.grab(p)
	yield(get_tree().create_timer(0.6), "timeout")
	_save(dir + "/g3_shot2_warehouse.png")
	# 3: неправильная посылка, потом правильная
	player.release(false)
	var right = null
	for q in parcels:
		if is_instance_valid(q) and q.code == customers[0].order:
			right = q
	var cx: float = customers[0].global_transform.origin.x
	player.global_transform.origin = Vector3(cx, 0.05, -1.3)
	player.rotation.y = PI
	player.cam.rotation.x = -0.1
	p.global_transform.origin = Vector3(cx - 0.6, 1.4, 0)
	yield(get_tree().create_timer(1.0), "timeout")
	_save(dir + "/g3_shot3_wrong.png")
	right.global_transform.origin = Vector3(cx + 0.3, 1.4, 0)
	right.linear_velocity = Vector3.ZERO
	right.sleeping = false
	yield(get_tree().create_timer(0.8), "timeout")
	_save(dir + "/g3_shot4_right.png")
	print("served=", served, " money=", money)
	get_tree().quit()


func _save(path: String) -> void:
	var img := get_viewport().get_texture().get_data()
	img.flip_y()
	img.save_png(path)
	print("saved ", path)


func _test2() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(5.5), "timeout")
	var cx: float = customers[0].global_transform.origin.x
	player.global_transform.origin = Vector3(cx, 0.05, -1.3)
	player.rotation.y = PI
	player.cam.rotation.x = -0.05
	var wrong = null
	var right = null
	for q in parcels:
		if q.code == customers[0].order:
			right = q
		elif wrong == null and not q.cursed:
			wrong = q
	# 1) неправильная коробка в зале -> должна вернуться на стойку
	wrong.global_transform.origin = Vector3(cx + 1.0, 0.4, 2.5)
	wrong.sleeping = false
	yield(get_tree().create_timer(2.5), "timeout")
	print("wrong box after hall: ", wrong.global_transform.origin)
	_save(dir + "/t2_tossback.png")
	# 2) бросок в лицо
	var head: Vector3 = customers[0].global_transform.origin + Vector3(0, 1.6, 0)
	var start := Vector3(cx, 1.6, -0.9)
	player.grab(right)
	right.global_transform.origin = start
	player.held = right
	player.charge = 0.8
	player.cam.look_at(head, Vector3.UP)
	player.release(true)
	yield(get_tree().create_timer(0.35), "timeout")
	_save(dir + "/t2_hit.png")
	yield(get_tree().create_timer(2.5), "timeout")
	print("patience=", customers[0].patience if not customers.empty() else -1.0, " money=", money, " served=", served, " right_pos=", right.global_transform.origin if is_instance_valid(right) else "delivered")
	_save(dir + "/t2_after.png")
	get_tree().quit()


func _test3() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(3.0), "timeout")
	_spawn_customer()
	yield(get_tree().create_timer(0.5), "timeout")
	_spawn_customer()
	yield(get_tree().create_timer(5.0), "timeout")
	print("customers=", customers.size(), " waiting=", waiting().size(), " hud=", hud_order.text)
	player.global_transform.origin = Vector3(0, 0.05, -2.6)
	player.rotation.y = PI
	player.cam.rotation.x = -0.05
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/t3_three.png")
	# взрывная: роняем с размаху на стойку
	var ex = null
	for q in parcels:
		if q.box_type == "explosive":
			ex = q
	ex.global_transform.origin = Vector3(1.0, 2.5, 0.0)
	ex.sleeping = false
	ex.linear_velocity = Vector3(0, -9, 0)
	yield(get_tree().create_timer(0.25), "timeout")
	_save(dir + "/t3_boom.png")
	yield(get_tree().create_timer(1.0), "timeout")
	print("after boom money=", money)
	# хрупкая: трескаем и отдаём владельцу (подменяем заказ)
	var fr = null
	for q in parcels:
		if q.box_type == "fragile":
			fr = q
	fr.global_transform.origin = Vector3(-2.0, 0.3, -2.0)
	fr.sleeping = false
	fr.linear_velocity = Vector3(0, -6, 0)
	yield(get_tree().create_timer(0.6), "timeout")
	print("cracks=", fr.cracks)
	if fr.cracks == 0:
		fr.cracks = 2
		fr._add_crack()
	player.global_transform.origin = fr.global_transform.origin + Vector3(0, 0, 1.2)
	player.rotation.y = 0
	player.cam.rotation.x = -0.6
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/crack.png")
	var c = waiting()[0]
	c.order = fr.code
	fr.global_transform.origin = Vector3(c.global_transform.origin.x, 1.3, 0)
	fr.linear_velocity = Vector3.ZERO
	yield(get_tree().create_timer(1.0), "timeout")
	print("served=", served, " money=", money, " fr_delivered=", not is_instance_valid(fr) or fr.delivered)
	_save(dir + "/t3_fragile.png")
	get_tree().quit()


func _test4() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(6.0), "timeout")
	player.global_transform.origin = Vector3(0, 0.05, -2.2)
	player.rotation.y = 0
	_save(dir + "/t4_blackout.png")
	player.rotation.y = PI
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/t4_tutorial.png")
	Game.bank = 150
	spawned = total_customers
	_end_shift()
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/t4_end.png")
	is_open = false
	_open_laptop(null)
	_buy("cart")
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/t4_shop.png")
	print("bank=", Game.bank, " cart=", Game.lvl("cart"), " day=", Game.day, " cap=", Game.carry_capacity())
	_set_paused(true)
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/t4_pause.png")
	get_tree().quit()


func _find_type(t: String):
	for q in parcels:
		if is_instance_valid(q) and q.box_type == t and not q.delivered:
			return q
	return null


func _test5() -> void:
	# v0.6: склад, портал, морозилка, вор, мошенник, новые посылки
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(6.8), "timeout")
	player.global_transform.origin = Vector3(-1.5, 0.05, -0.9)
	player.rotation.y = deg2rad(35)
	player.cam.rotation.x = -0.2
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/t5_portal.png")
	print("parcels=", parcels.size(), " incoming=", incoming.size(), " shelves=", shelves.size())
	player.global_transform.origin = Vector3(0, 0.05, -1.0)
	player.rotation.y = 0
	player.cam.rotation.x = -0.05
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/t5_warehouse.png")
	# морозилка
	player.global_transform.origin = Vector3(4.6, 0.05, -0.9)
	player.rotation.y = deg2rad(-35)
	player.cam.rotation.x = -0.6
	yield(get_tree().create_timer(0.8), "timeout")
	_save(dir + "/t5_freezer.png")
	var fz = _find_type("frozen")
	if fz:
		print("frozen in freezer: ", fz.in_freezer, " melt=", fz.melt)
	# сортировка: коробку из портала на свой стеллаж
	for q in parcels:
		if is_instance_valid(q) and q.from_portal and not q.sorted:
			var spot: Vector3 = shelves[shelf_for(q.code)]["pos"] + Vector3(0, 1.0, 0)
			q.global_transform.origin = spot
			q.linear_velocity = Vector3.ZERO
			break
	yield(get_tree().create_timer(1.0), "timeout")
	print("money after sort: ", money)
	# таймер
	var tm = _find_type("timer")
	if tm:
		player.grab(tm)
		print("timer fuse after grab: ", tm.fuse)
		tm.fuse = 0.6
		yield(get_tree().create_timer(1.2), "timeout")
		player.release(false)
		print("timer exploded, money=", money)
	# мимик
	var mm = _find_type("mimic")
	if mm:
		for k in 4:
			mm.calm = 0.0
			player.grab(mm)
			if mm.held:
				player.release(false)
		print("mimic tested, money=", money)
	# вор у стойки
	yield(get_tree().create_timer(1.0), "timeout")
	var c = customers[0] if not customers.empty() else null
	if c and c.kind == "thief":
		while c.state != "at_counter":
			yield(get_tree().create_timer(0.2), "timeout")
		var mine = null
		for q in parcels:
			if is_instance_valid(q) and q.code == c.order:
				mine = q
		if mine.held:
			player.release(false)
		player.global_transform.origin = Vector3(c.global_transform.origin.x, 0.05, -1.3)
		player.rotation.y = PI
		player.cam.rotation.x = 0.0
		mine.mode = RigidBody.MODE_RIGID
		mine.global_transform.origin = Vector3(c.global_transform.origin.x, 1.3, 0.0)
		mine.linear_velocity = Vector3.ZERO
		yield(get_tree().create_timer(1.0), "timeout")
		_save(dir + "/t5_thief.png")
		print("thief state: ", c.state if is_instance_valid(c) else "gone")
		yield(get_tree().create_timer(1.5), "timeout")
		_save(dir + "/t5_golem.png")
		print("after golem: money=", money)
	# магазин
	yield(get_tree().create_timer(1.0), "timeout")
	Game.bank = 500
	_end_shift()
	is_open = false
	_open_laptop(null)
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/t5_shop.png")
	get_tree().quit()


func _creditstest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(2.0), "timeout")
	_credits_later()
	yield(get_tree().create_timer(9.0), "timeout")
	_save(dir + "/cr_1.png")
	yield(get_tree().create_timer(14.0), "timeout")
	_save(dir + "/cr_2.png")
	var cr = null
	for ch in get_children():
		if ch.has_method("_finish_scroll"):
			cr = ch
	if cr:
		cr._finish_scroll()
	yield(get_tree().create_timer(1.0), "timeout")
	_save(dir + "/cr_3.png")
	get_tree().quit()


func _test29() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	if OS.get_environment("WIN") != "":
		var wh: PoolStringArray = OS.get_environment("WIN").split("x")
		OS.window_size = Vector2(int(wh[0]), int(wh[1]))
	yield(get_tree().create_timer(4.0), "timeout")
	player.global_transform.origin = Vector3(0, 0.05, -1.6)
	player.rotation.y = 0
	player.cam.rotation.x = -0.1
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/v29_ware.png")
	if OS.get_environment("TELE") != "":
		var tp = _new_parcel(36)
		add_child(tp)
		parcels.append(tp)
		tp.global_transform.origin = player.global_transform.origin + Vector3(0, 1.0, -0.8)
		yield(get_tree().create_timer(0.5), "timeout")
		for k in 3:
			player.grab(tp)
			yield(get_tree().create_timer(0.35), "timeout")
			if k == 0:
				_save(dir + "/v29_tele.png")
			yield(get_tree().create_timer(1.2), "timeout")
			print("tele try ", k, ": held=", player.held == tp, " left=", tp.tele_left, " pos=", tp.global_transform.origin, " shelf=", _shelf_at(tp.global_transform.origin))
		get_tree().quit()
		return
	if OS.get_environment("ONLY1") != "":
		get_tree().quit()
		return
	if golem:
		golem_rest = 20.0
		_golem_to_sleep()
		yield(get_tree().create_timer(5.0), "timeout")
		player.global_transform.origin = GOLEM_POST + Vector3(-2.0, 0.05, -0.6)
		player.look_at(GOLEM_POST + Vector3(0, 0.05, 0), Vector3.UP)
		player.cam.rotation.x = -0.2
		yield(get_tree().create_timer(0.5), "timeout")
		_save(dir + "/v29_golem.png")
	# зал с декором
	player.global_transform.origin = Vector3(0, 0.05, 1.2)
	player.rotation.y = PI / 2
	player.cam.rotation.x = -0.15
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/v29_hall_l.png")
	player.rotation.y = -PI / 2
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/v29_hall_r.png")
	if helper:
		var before := 0
		for q in parcels:
			if is_instance_valid(q) and _shelf_at(q.global_transform.origin) >= 0:
				before += 1
		_portal_wave(4)
		yield(get_tree().create_timer(4.0), "timeout")
		helper_cd = 0.0
		for k in 10:
			yield(get_tree().create_timer(2.5), "timeout")
			print("  helper t=", k, " pos=", helper.translation, " carry=", helper.carry != null, " busy=", helper.busy, " pose=", helper.pose)
		var after := 0
		for q in parcels:
			if is_instance_valid(q) and _shelf_at(q.global_transform.origin) >= 0:
				after += 1
		print("helper: on shelves before=", before, " after=", after, " busy=", helper.busy)
	get_tree().quit()


func _safetest() -> void:
	# сейф: из закрытой фазы наводимся на бок и на дверцу, смотрим подсказку
	yield(get_tree().create_timer(2.0), "timeout")
	var sp: Vector3 = safe_root.global_transform.origin
	if OS.get_environment("TOP") != "":
		player.global_transform.origin = Vector3(3.6, 0.05, -1.2)
		player.rotation.y = -PI / 2 + 0.35
		player.cam.rotation.x = -0.25
		yield(get_tree().create_timer(0.6), "timeout")
		_save(OS.get_environment("SHOT_DIR") + "/safe_top.png")
		get_tree().quit()
		return
	for off in [Vector3(1.2, 0, 0), Vector3(-1.2, 0, 0), Vector3(0, 0, 1.2), Vector3(0, 0, -1.2)]:
		player.global_transform.origin = sp + off + Vector3(0, 0.05, 0)
		player.look_at(Vector3(sp.x, player.global_transform.origin.y, sp.z), Vector3.UP)
		player.cam.rotation.x = -0.75
		yield(get_tree().create_timer(0.4), "timeout")
		print("safe from ", off, ": ", hud_hint.text)
	get_tree().quit()


func _test6() -> void:
	# мошенник с чеком и кнопка «ВОН»
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(3.0), "timeout")
	var c = customers[0]
	while c.state != "at_counter":
		yield(get_tree().create_timer(0.2), "timeout")
	var x: float = c.global_transform.origin.x
	player.global_transform.origin = Vector3(x + 0.55, 0.05, -0.9)
	player.rotation.y = PI
	player.cam.rotation.x = -0.42
	yield(get_tree().create_timer(0.5), "timeout")
	print("look: ", hud_hint.text, " scammer=", c.scammer, " fake=", c.fake)
	_save(dir + "/t6_receipt.png")
	var m0 := money
	_press_kick(kick_buttons[c.slot].get_child(0))
	yield(get_tree().create_timer(0.8), "timeout")
	print("kick: money ", m0, " -> ", money)
	_save(dir + "/t6_kick.png")
	get_tree().quit()


func _test7() -> void:
	# гоблин-помощник сам несёт посылку
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(5.0), "timeout")
	helper_cd = 0.0
	player.global_transform.origin = Vector3(1.5, 0.05, -0.6)
	player.rotation.y = deg2rad(30)
	player.cam.rotation.x = -0.1
	yield(get_tree().create_timer(3.0), "timeout")
	_save(dir + "/t7_helper.png")
	yield(get_tree().create_timer(9.0), "timeout")
	print("helper busy=", helper.busy if helper else "no helper upgrade", " served=", served, " money=", money)
	get_tree().quit()



# ---------------------------------------------------------------- сеть (кооп)
func net_client() -> bool:
	return Net.active and not Net.is_host


func _parcel_by_code(code: String):
	for p in parcels:
		if is_instance_valid(p) and p.code == code:
			return p
	return null


func _net_tick(delta: float) -> void:
	if not Net.active or player == null:
		return
	_net_t += delta
	if _net_t >= 0.05:
		_net_t = 0.0
		rpc_unreliable("net_player", player.global_transform.origin, player.rotation.y, player.cam.rotation.x)
		if Net.is_host:
			var arr := []
			for p in parcels:
				if is_instance_valid(p) and not p.delivered and (not p.sleeping or p.held or p.mode != RigidBody.MODE_RIGID):
					arr.append([p.code, p.global_transform.origin, p.global_transform.basis.get_rotation_quat()])
			if not arr.empty():
				rpc_unreliable("net_parcels", arr)
	if Net.is_host:
		_net_alive_t += delta
		if _net_alive_t >= 0.5:
			_net_alive_t = 0.0
			var alive := []
			for p in parcels:
				if is_instance_valid(p) and not p.delivered:
					alive.append(p.code)
			rpc("net_state", alive, money, served, spawned, total_customers, shift_t, queue.size())
			# 0.32.3: сверка «что у кого в руках» — иначе коробка могла навсегда застрять у гостя в руке
			for hid in remote_hold:
				if hid in get_tree().get_network_connected_peers():
					var hc := []
					for b in remote_hold[hid]:
						if is_instance_valid(b) and not b.delivered:
							hc.append(b.code)
					rpc_id(hid, "net_hold_sync", hc)
		# коробки в руках у других игроков
		for id in remote_hold:
			var av = avatars.get(id)
			if av == null:
				continue
			var h := 0.0
			if av.doll:
				av.doll.carrying = not remote_hold[id].empty()
			for b in remote_hold[id]:
				if is_instance_valid(b) and not b.delivered:
					b.global_transform.origin = av.hold_point() + Vector3.UP * h
					h += b.size.y + 0.02
	else:
		# у гостя: фигурка «держит», если возле её рук есть коробка
		for id in avatars:
			var av2 = avatars[id]
			if av2 and is_instance_valid(av2) and av2.doll:
				var hp: Vector3 = av2.hold_point()
				var c := false
				for p in parcels:
					if is_instance_valid(p) and not p.delivered and p.global_transform.origin.distance_to(hp) < 0.5:
						c = true
						break
				av2.doll.carrying = c
		# плавно двигаем коробки к позициям от хоста
		for p in parcels:
			if is_instance_valid(p) and p.has_meta("net_to") and not p in player.stack:
				var t: Transform = p.get_meta("net_to")
				p.global_transform = p.global_transform.interpolate_with(t, min(1.0, 15.0 * delta))


remote func net_hold_sync(codes: Array) -> void:
	if get_tree().get_rpc_sender_id() == 1 and player:
		player.hold_sync(codes)


func _avatar(id: int):
	if avatars.has(id):
		return avatars[id]
	var av = load("res://scripts/avatar.gd").new()
	av.setup(id, avatars.size() + 1)
	add_child(av)
	avatars[id] = av
	remote_hold[id] = []
	return av


func press_anim() -> void:
	# своё отражение в зеркале тоже тянет руку
	if mirror and is_instance_valid(mirror) and mirror.doll:
		mirror.doll.press_t = 0.45
	if Net.active:
		rpc("net_press")


remote func net_press() -> void:
	var av = avatars.get(get_tree().get_rpc_sender_id())
	if av:
		if "--cooptest" in OS.get_cmdline_args():
			print("CLIENT press from ", get_tree().get_rpc_sender_id())
		av.press()


remote func net_player(pos: Vector3, rot_y: float, pitch: float) -> void:
	var id := get_tree().get_rpc_sender_id()
	_avatar(id).net_set(pos, rot_y, pitch)


remote func net_parcels(arr: Array) -> void:
	for e in arr:
		var p = _parcel_by_code(e[0])
		if p:
			p.set_meta("net_to", Transform(Basis(e[2]), e[1]))


remote func net_state(alive: Array, m: int, sv: int, sp: int, tot: int, st := 0.0, qn := 0) -> void:
	var hour_changed := int(st / (SHIFT_SEC / 12.0)) != int(shift_t / (SHIFT_SEC / 12.0)) or qn != queue_n
	shift_t = st
	queue_n = qn
	if hour_changed:
		_refresh_hud()
	money = m
	served = sv
	spawned = sp
	total_customers = tot
	for p in parcels.duplicate():
		if is_instance_valid(p) and not p.code in alive:
			parcels.erase(p)
			if p in player.stack:
				player.stack.erase(p)
			p.queue_free()
	_refresh_hud()


remote func net_portal_add(code: String) -> void:
	var known := false
	for p in incoming:
		if p.code == code:
			known = true
	if not known and CODES.find(code) >= 0 and _parcel_by_code(code) == null:
		# 0.32.4: новая поставка посреди смены (коробку уже выдавали) — у гостя её ещё нет
		incoming.append(_new_parcel(CODES.find(code)))
	for p in incoming:
		if p.code == code:
			incoming.erase(p)
			p.translation = PORTAL + Vector3(0.45, 0, 0)
			p.from_portal = true
			add_child(p)
			p.mode = RigidBody.MODE_KINEMATIC
			parcels.append(p)
			portal_open_t = 1.0
			Sfx.play_at("portal", PORTAL, 0.0, 2.0)
			return


remote func net_customer(id: int, kind: String, order: String, line: String, slot: int, pat: float,
		target: Vector3, scam: bool, fake: String, rcode: String) -> void:
	var c = Customer.new()
	c.setup(kind, _char_frames(kind), order, line, pat)
	c.net_id = id
	c.remote = true
	c.scammer = scam
	c.fake = fake
	c.receipt_code = rcode
	c.door = DOOR
	c.slot = slot
	c.translation = DOOR
	add_child(c)
	customers.append(c)
	Sfx.play("doorbell", 0.03, -3.0)
	c.connect("arrived", self, "_net_customer_arrived", [c])
	if slot < 0:
		c.queue_at(target)
	else:
		c.walk_to(target, "arrive")


func _net_customer_arrived(c) -> void:
	_make_receipt(c)
	_refresh_hud()


remote func net_customer_leave(id: int, happy: bool, text: String) -> void:
	for c in customers.duplicate():
		if is_instance_valid(c) and c.net_id == id:
			_drop_receipt(c)
			customers.erase(c)
			if c.state != "leaving":
				c.leave_with(text, happy)
	_refresh_hud()


func _add_wallet(w: int) -> void:
	if w > 0:
		Settings.wallet += w
		Settings.save_cfg()


func _wallet_line(w: int) -> String:
	return "\n" + tr("Личный кошелёк: +%d (всего %d) — на внешность в зеркале") % [w, Settings.wallet] if w > 0 else ""


remote func net_end_shift(txt: String, w := 0) -> void:
	shift_over = true
	Ach.unlock("ACH_COOP")
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_add_wallet(w)
	hud_panel_text.text = txt + _wallet_line(w) + tr("\n\nЖдём, пока хост начнёт новую смену... Или ляг на раскладушку — наступит утро.")
	hud_panel.visible = true
	end_buttons.visible = true
	for b in end_buttons.get_children():
		b.visible = b.text == tr("Остаться на вечер")


remote func net_sleep() -> void:
	if Net.is_host and shift_over and not chaos_over:
		_flash(tr("Напарник лёг спать — наступает утро."), 1.5)
		_open_shop()


# --- запросы от гостей к хосту
remote func net_req_grab(code: String) -> void:
	if not Net.is_host:
		return
	var id := get_tree().get_rpc_sender_id()
	var p = _parcel_by_code(code)
	_avatar(id)
	if p and p.duo:
		fun.duo_request(id, p)
		return
	if p == null or p.held or p.delivered or remote_hold[id].size() >= Game.carry_capacity():
		return
	p.set_meta("holder", id)
	p.on_grabbed()
	p.held = true
	p.mode = RigidBody.MODE_KINEMATIC
	remote_hold[id].append(p)
	rpc_id(id, "net_grab_ok", code)


remote func net_grab_ok(code: String) -> void:
	var p = _parcel_by_code(code)
	if p:
		player.grab_local(p)


remote func net_req_release(code: String, throw: bool, charge: float, dir: Vector3, vel: Vector3, has_spot := false, spot := Vector3.ZERO) -> void:
	if not Net.is_host:
		return
	var id := get_tree().get_rpc_sender_id()
	var p = _parcel_by_code(code)
	if p == null or not remote_hold.has(id) or not p in remote_hold[id]:
		return
	remote_hold[id].erase(p)
	p.held = false
	p.mode = RigidBody.MODE_RIGID
	p.sleeping = false
	p.linear_velocity = Vector3(vel.x, 0, vel.z)
	if has_spot and not throw:
		var av = avatars.get(id)
		var ok: bool = av == null or av.global_transform.origin.distance_to(spot) < 4.0
		if ok:
			p.global_transform = Transform(Basis(Vector3.UP, av.rotation.y if av else 0.0), spot)
			p.linear_velocity = Vector3.ZERO
			p.angular_velocity = Vector3.ZERO
	if throw:
		p.thrown = true
		p.set_meta("thrower", id)
		p.set_meta("power", charge)
		p.apply_central_impulse(dir * lerp(player.THROW_MIN, player.THROW_MAX, charge) * min(p.mass, 2.0))
		Sfx.play_at("whoosh", p.global_transform.origin, 0.1, 0.0)
		rare.on_throw()  # инспектор видит и броски гостей


var kick_by := 0


remote func net_req_kick(slot: int) -> void:
	kick_by = get_tree().get_rpc_sender_id()
	if Net.is_host and kick_buttons.has(slot):
		_press_kick(kick_buttons[slot].get_child(0))
	kick_by = 0


remote func net_req_lever() -> void:
	if Net.is_host:
		_pull_lever(null)


func _test8() -> void:
	# сеть: гость берёт посылку первого клиента и кладёт на стойку
	if not net_client():
		return
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(4.0), "timeout")
	while waiting().empty():
		yield(get_tree().create_timer(0.3), "timeout")
	var c = waiting()[0]
	var p = _parcel_by_code(c.order)
	print("client: customer ", c.kind, " wants ", c.order, " parcel=", p != null, " avatars=", avatars.size())
	rpc_id(1, "net_req_grab", c.order)
	yield(get_tree().create_timer(0.6), "timeout")
	print("client: holding ", player.stack.size())
	var x: float = c.global_transform.origin.x
	player.global_transform.origin = Vector3(x, 0.05, -1.2)
	player.rotation.y = PI
	player.cam.rotation.x = -0.35
	yield(get_tree().create_timer(0.8), "timeout")
	_save(dir + "/t8_client_hold.png")
	player.release(false)
	yield(get_tree().create_timer(2.0), "timeout")
	print("client: served=", served, " money=", money)
	_save(dir + "/t8_client_after.png")
	get_tree().quit()


func _test9() -> void:
	# ставим коробки на полку и на стойку
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(2.0), "timeout")
	var sh: Vector3 = SHELF_POS[0]
	var ok := 0
	for k in 3:
		var p = parcels[k]
		player.grab(p)
		player.global_transform.origin = Vector3(sh.x - 1.65 + k * 1.1, 0.05, sh.z + 1.4)
		player.rotation.y = 0
		player.cam.rotation.x = -0.25
		yield(get_tree().create_timer(0.4), "timeout")
		player.release(false)
		yield(get_tree().create_timer(1.5), "timeout")
		var y: float = p.global_transform.origin.y
		print("shelf place ", k, " y=", y, " z=", p.global_transform.origin.z)
		if y > 0.9 and abs(p.global_transform.origin.z - sh.z) < 0.4:
			ok += 1
	_save(dir + "/t9_shelf.png")
	var p2 = parcels[3]
	player.grab(p2)
	player.global_transform.origin = Vector3(-1.0, 0.05, -1.0)
	player.rotation.y = PI
	player.cam.rotation.x = -0.6
	yield(get_tree().create_timer(0.4), "timeout")
	player.release(false)
	yield(get_tree().create_timer(1.0), "timeout")
	if is_instance_valid(p2):
		print("counter y=", p2.global_transform.origin.y, " shelf ok=", ok)
	else:
		print("counter: delivered to customer, shelf ok=", ok)
	player.global_transform.origin = Vector3(4.6, 0.05, -1.0)
	player.rotation.y = deg2rad(-60)
	player.cam.rotation.x = -0.5
	yield(get_tree().create_timer(0.8), "timeout")
	_save(dir + "/t9_freezer.png")
	get_tree().quit()


func _test10() -> void:
	# декор, сейф, клетка, финальная панель, магазин декора
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(4.0), "timeout")
	player.global_transform.origin = Vector3(2.4, 0.05, -1.6)
	player.rotation.y = -PI / 2
	player.cam.rotation.x = -0.4
	print("safe at ", safe_door.global_transform.origin, " cage ", cage_area.global_transform.origin, " vis ", safe_door.is_visible_in_tree())
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/v8_safe_cage.png")
	player.global_transform.origin = Vector3(-4.6, 0.05, -1.6)
	player.rotation.y = PI / 2 + 0.5
	player.cam.rotation.x = -0.35
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/v8_vinyl.png")
	player.global_transform.origin = Vector3(0, 0.05, -1.0)
	player.rotation.y = PI
	player.cam.rotation.x = 0.05
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/v8_hall.png")
	# сейф: выдать ценную посылку через код
	var vp = null
	for p in parcels:
		if is_instance_valid(p) and p.in_safe:
			vp = p
	print("safe parcels: ", vp != null)
	if vp:
		var pin: String = vp.get_meta("pin")
		var fake_c = Customer.new()
		fake_c.safe_pin = pin
		fake_c.order = vp.code
		fake_c.state = "at_counter"
		for k in 3:
			safe_code[k] = (int(pin[k]) + 9) % 10
		# кликаем по каждому колёсику один раз
		customers.append(fake_c)
		for k in 3:
			var b = safe_digits[k].get_child(0)
			_safe_dial(b)
		customers.erase(fake_c)
		fake_c.free()
		yield(get_tree().create_timer(1.0), "timeout")
		print("safe opened: ", not vp.in_safe, " y=", vp.global_transform.origin.y)
	stats = {"hit": 1, "fast": 3, "gift": 1, "sort": 4, "cursed": 2}
	served = 6
	spawned = 7
	failed = 1
	money = 77
	_end_shift()
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/v8_endshift.png")
	is_open = false
	_open_laptop(null)
	_shop_tab("decor")
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/v8_shop_decor.png")
	get_tree().quit()


func _test11() -> void:
	# босс: три посылки подряд, потом финал
	var dir := OS.get_environment("SHOT_DIR")
	for _i in 40:
		yield(get_tree().create_timer(0.5), "timeout")
		if boss and boss.state == "at_counter":
			break
	print("boss present: ", boss != null)
	player.global_transform.origin = Vector3(boss.global_transform.origin.x, 0.05, -1.3)
	player.rotation.y = PI
	player.cam.rotation.x = 0.1
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/v8_boss.png")
	# все фазы: отдаём посылки тому, кто стоит у окна (босс или приспешники)
	var shots := {}
	Engine.time_scale = 2.0
	for _k in 160:
		if not is_instance_valid(boss) or boss.state == "leaving" or shift_over:
			break
		for c in waiting():
			var right = _parcel_by_code(c.order)
			if right == null or right.held:
				continue
			if right.in_safe:
				_safe_open(right)
			right.mode = RigidBody.MODE_RIGID
			right.global_transform.origin = Vector3(c.global_transform.origin.x, 1.4, 0)
			right.linear_velocity = Vector3.ZERO
			right.sleeping = false
			break
		yield(get_tree().create_timer(1.0), "timeout")
		if not shots.has(boss_phase):
			shots[boss_phase] = true
			player.global_transform.origin = Vector3(0, 0.05, -1.0)
			player.cam.rotation.x = 0.0
			yield(get_tree().create_timer(1.5), "timeout")
			_save(dir + "/boss_phase%d.png" % boss_phase)
		print("phase=", boss_phase, " boss_left=", boss_left, " minions=", minions_left, " queue=", queue.size(), " failed=", failed)
	Engine.time_scale = 1.0
	for c in customers.duplicate():
		if c != boss and is_instance_valid(c):
			c.leave(true)
	yield(get_tree().create_timer(4.0), "timeout")
	total_customers = spawned
	_end_shift()
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/v8_final.png")
	print("career_done: ", Game.career_done)
	get_tree().quit()


# для проверок: --look=px,pz,tx,ty,tz;px,pz,... — снимки look_0.png, look_1.png...
func _look_shots(spec: String) -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(2.0), "timeout")
	_flash("", 0.01)
	var i := 0
	for one in spec.split(";"):
		var v: PoolRealArray = PoolRealArray(Array(one.split(",")))
		_look_at_point(Vector3(v[0], 0.05, v[1]), Vector3(v[2], v[3], v[4]))
		yield(get_tree().create_timer(0.6), "timeout")
		_save(dir + "/look_%d.png" % i)
		i += 1
	get_tree().quit()


func _look_at_point(pos: Vector3, target: Vector3) -> void:
	player.global_transform.origin = pos
	var d: Vector3 = target - (pos + Vector3(0, 1.6, 0))
	player.rotation.y = atan2(-d.x, -d.z)
	player.cam.rotation.x = atan2(d.y, Vector2(d.x, d.z).length())


func _test12() -> void:
	# режим «закрыто»: табличка, ноутбук, доставка, перестановка, открытие
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(3.0), "timeout")
	print("closed: is_open=", is_open, " pile=", pile.size(), " customers=", customers.size())
	_look_at_point(Vector3(-1.8, 0.05, -1.6), Vector3(-1.5, 2.0, 0.36))
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/v9_sign.png")
	print("look sign: ", hud_hint.text)
	_look_at_point(Vector3(-4.2, 0.05, -1.2), Vector3(-6.5, 0.8, -1.6))
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/v9_laptop_pile.png")
	_open_laptop(null)
	_shop_tab("decor")
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/v9_laptop_shop.png")
	Game.bank = max(Game.bank, 999)
	_buy_decor("plant")
	_close_laptop()
	yield(get_tree().create_timer(0.5), "timeout")
	var box = null
	for ch in get_children():
		if ch is Sprite3D and ch.texture and ch.texture.resource_path.find("deliv_box") >= 0:
			box = ch
	print("delivery box: ", box != null)
	_look_at_point(Vector3(-2.5, 0.05, -1.0), box.global_transform.origin)
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/v9_delivery.png")
	_open_delivery(box.get_child(0))
	yield(get_tree().create_timer(0.5), "timeout")
	var tr_root = get_node_or_null("decor_plant2")
	print("plant built: ", tr_root != null)
	# перестановка
	_pick_decor(tr_root.get_child(tr_root.get_child_count() - 1))
	_look_at_point(Vector3(0, 0.05, -2.0), Vector3(1.2, 0.0, -1.2))
	yield(get_tree().create_timer(0.3), "timeout")
	ui_click(null)
	print("plant moved to ", tr_root.global_transform.origin, " saved=", Game.decor_pos.get("plant2"))
	_read_board(null)
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/v9_board.png")
	ui_click(null)
	_flip_sign(null)
	yield(get_tree().create_timer(6.0), "timeout")
	print("opened: is_open=", is_open, " customers=", customers.size())
	_look_at_point(Vector3(-1.8, 0.05, -1.6), Vector3(-1.5, 2.0, 0.36))
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/v9_open.png")
	get_tree().quit()


func _shotfix() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	var views := [
		["cot", Vector3(0, 0.05, -3.2), 0.0, -0.35],
		["laptop", Vector3(-4.9, 0.05, -1.5), PI / 2, -0.35],
		["sign", Vector3(-1.4, 0.05, -1.9), 0.0 + PI, 0.25],
		["start", Vector3(0, 0.05, -3.0), 2.66, 0.15],
		["shelves", Vector3(-4.0, 0.05, -1.6), 0.0, 0.12],
		["mirror", Vector3(-1.0, 0.05, -3.4), 0.25, -0.05],
		["cage", Vector3(3.0, 0.05, -2.8), -2.3, -0.45],
	]
	var D = load("res://scripts/paperdoll.gd").new()
	add_child(D)
	D.translation = Vector3(0.3, 0, -2.4)
	D.rotation.y = PI
	D.set_look({"race": "goblin", "skin": 0, "apron": 2, "hat": "cowboy", "face": "sunglasses"})
	views.push_front(["doll", Vector3(0, 0.05, -0.7), 0.0, -0.2])
	yield(get_tree().create_timer(1.5), "timeout")
	for v in views:
		player.translation = v[1]
		player.rotation.y = v[2]
		player.cam.rotation.x = v[3]
		yield(get_tree().create_timer(0.6), "timeout")
		_save(dir + "/fix_" + v[0] + ".png")
	if lid_pivot:
		_set_lid(true)
		player.translation = Vector3(4.4, 0.05, -2.2)
		player.rotation.y = -PI / 2
		player.cam.rotation.x = -0.3
		yield(get_tree().create_timer(0.8), "timeout")
		_save(dir + "/fix_freezer.png")
	if cage_area:
		var cp = parcels[0]
		cp.global_transform.origin = CAGE + Vector3(0, 0.3, 0)
		cp.linear_velocity = Vector3.ZERO
		yield(get_tree().create_timer(1.0), "timeout")
		player.global_transform.origin = CAGE + Vector3(1.3, 0.05, 0.3)
		player.look_at(CAGE + Vector3(0, 0.05, 0), Vector3.UP)
		player.rotation.x = 0
		player.rotation.z = 0
		player.cam.rotation.x = -0.75
		yield(get_tree().create_timer(0.5), "timeout")
		_save(dir + "/fix_cage_grab.png")
		print("cage: looked parcel=", player.looked_parcel() == cp, " in cage y=", cp.global_transform.origin.y)
		player.grab(cp)
		yield(get_tree().create_timer(0.3), "timeout")
		player.release(false)
		yield(get_tree().create_timer(1.0), "timeout")
		print("cage: put back at ", cp.global_transform.origin, " inside=", cp in cage_area.get_overlapping_bodies())
	if mirror:
		Settings.look = {"nick": "2peaK", "race": "orc", "skin": 1, "apron": 1, "hat": "viking", "face": "glasses"}
		Settings.owned.append("orc")
		mirror.doll.set_look(Settings.look)
		player.translation = Vector3(-1.0, 0.05, -3.4)
		player.rotation.y = 0.25
		player.cam.rotation.x = -0.05
		yield(get_tree().create_timer(0.6), "timeout")
		_save(dir + "/fix_mirror2.png")
		var vimg: Image = mirror.vp.get_texture().get_data()
		vimg.save_png(dir + "/fix_mirror_vp.png")
		print("mirror cam ", mirror.cam.global_transform.origin, " doll=", mirror.doll.global_transform.origin, " vis=", mirror.doll.body.visible, " tex=", mirror.doll.body.texture)
		mirror.open()
		yield(get_tree().create_timer(0.4), "timeout")
		_save(dir + "/fix_editor.png")
		var k := 0
		for lk in [{"race": "human", "hat": "chef", "face": "glasses"}, {"race": "goblin", "hat": "propeller", "face": "sunglasses"},
				{"race": "orc", "hat": "wizard", "face": "sunglasses"}, {"race": "orc", "hat": "viking", "face": "bowtie"},
				{"race": "human", "hat": "mouse_ears", "face": "sunglasses"}, {"race": "goblin", "hat": "viking", "face": "glasses"}]:
			for key in lk:
				mirror.edit[key] = lk[key]
			mirror.view_i = k % 3
			mirror._refresh()
			yield(get_tree().create_timer(0.3), "timeout")
			_save(dir + "/fix_editor%d.png" % k)
			k += 1
		mirror.close()
	_open_laptop(null)
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	_unhandled_input(ev)
	print("esc closes laptop: ", not shop_panel.visible, " paused=", get_tree().paused)
	get_tree().quit()


func _relangtest() -> void:
	yield(get_tree().create_timer(1.0), "timeout")
	if Settings.lang == "ru":
		var sp = load("res://scripts/settings_panel.gd").new()
		sp.build(font_big)
		add_child(sp)
		sp._on_lang(1)
		return
	print("relang: lang=", Settings.lang, " paused=", get_tree().paused, " pause_panel=", pause_panel.visible)
	_save(OS.get_environment("SHOT_DIR") + "/fix_relang.png")
	Settings.lang = "ru"
	Settings.save_cfg()
	get_tree().quit()


# ---- новое на складе (клетка, сейф...): один раз сообщаем и ставим зелёную стрелку над ним
var new_marks := []


func _announce_new() -> void:
	if Game.mode != "career":
		return
	var names := []
	for it in [["new_cage", cage_root, tr("клетка: клади в неё живые, проклятые посылки и мимиков, там они успокаиваются и не бузят")], ["new_safe", safe_root, tr("сейф для ценных посылок")]]:
		var root = it[1]
		if root == null or not is_instance_valid(root) or it[0] in Game.seen_kinds:
			continue
		Game.seen_kinds.append(it[0])
		names.append(it[2])
		var m := Sprite3D.new()
		m.texture = tex("ui/tut_arrow", false)
		m.pixel_size = 0.4 / m.texture.get_height()
		m.billboard = SpatialMaterial.BILLBOARD_FIXED_Y
		m.shaded = false
		m.no_depth_test = true
		m.render_priority = 10
		m.modulate = Color(0.45, 1.0, 0.5)
		add_child(m)
		m.set_meta("root", root)  # стрелка ходит за предметом, пропадает, когда его взяли
		m.set_meta("base", root.global_transform.origin + Vector3(0, 1.3, 0))
		m.translation = m.get_meta("base")
		new_marks.append(m)
	if not names.empty():
		Sfx.play("coin", 0.05, -4.0)
		_flash(tr("НОВОЕ НА СКЛАДЕ: %s! Зелёная стрелка покажет, где.") % PoolStringArray(names).join(", "), 6.0)


func _update_new_marks() -> void:
	for m in new_marks.duplicate():
		if not is_instance_valid(m):
			new_marks.erase(m)
			continue
		var r = m.get_meta("root")
		var gone: bool = r == null or not is_instance_valid(r) or r == carrying
		if not gone:
			m.set_meta("base", r.global_transform.origin + Vector3(0, 1.3, 0))
		var b: Vector3 = m.get_meta("base")
		m.translation = b + Vector3(0, abs(sin(OS.get_ticks_msec() / 250.0)) * 0.12, 0)
		var pp: Vector3 = player.global_transform.origin
		if gone or is_open or Vector2(pp.x - b.x, pp.z - b.z).length() < 1.6:
			m.queue_free()
			new_marks.erase(m)


# ---- жёлтая стрелка обучения: показывает, куда нажимать
func _tut_arrow_at(pos) -> void:
	if pos == null:
		if tut_arrow:
			tut_arrow.queue_free()
			tut_arrow = null
		return
	if tut_arrow == null:
		tut_arrow = Sprite3D.new()
		tut_arrow.texture = tex("ui/tut_arrow", false)
		tut_arrow.pixel_size = 0.45 / tut_arrow.texture.get_height()
		tut_arrow.billboard = SpatialMaterial.BILLBOARD_FIXED_Y
		tut_arrow.shaded = false
		tut_arrow.no_depth_test = true
		tut_arrow.render_priority = 10
		add_child(tut_arrow)
	tut_arrow.translation = pos
	tut_arrow.set_meta("base", pos)


func _update_tut_arrow() -> void:
	if tut_arrow:
		var b: Vector3 = tut_arrow.get_meta("base")
		tut_arrow.translation = b + Vector3(0, abs(sin(OS.get_ticks_msec() / 250.0)) * 0.12, 0)


# ---------------------------------------------------------------- зеркало и внешность игрока
func _aim_at(target: Vector3, from: Vector3) -> void:
	player.global_transform.origin = from
	var dir: Vector3 = target - player.cam.global_transform.origin
	player.rotation.y = atan2(-dir.x, -dir.z)
	player.cam.rotation.x = atan2(dir.y, Vector2(dir.x, dir.z).length())


func _shelftest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	print("units=", shelf_units.size(), " closed=", not is_open, " parcels=", parcels.size())
	for k in 3:
		var sl: Vector3 = shelves[0]["slots"][k]
		parcels[k].global_transform.origin = sl
		parcels[k].linear_velocity = Vector3.ZERO
	yield(get_tree().create_timer(1.0), "timeout")
	var fake := StaticBody.new()
	fake.set_meta("shelf", 0)
	var before := 0
	for q in parcels:
		var o: Vector3 = q.global_transform.origin - shelf_units[0]["c"]
		if abs(o.x) < 2.3 and abs(o.z) < 0.45 and o.y > 0.05:
			before += 1
	_pick_shelf(fake)
	# 1) в стойку — нельзя
	_aim_at(Vector3(-4, 0, -0.5), Vector3(-2, 0.05, -2.0))
	yield(get_tree().create_timer(0.3), "timeout")
	print("aim counter ok=", carry_ok)
	# 2) свободное место на складе — можно
	_aim_at(Vector3(0.0, 0, -3.5), Vector3(0.0, 0.05, -1.5))
	yield(get_tree().create_timer(0.3), "timeout")
	print("aim free ok=", carry_ok, " c=", shelf_units[0]["c"])
	# 2б) к стене и вплотную к соседу — прилипает
	_aim_at(Vector3(-6.4, 0, -5.2), Vector3(-3.0, 0.05, -3.2))
	yield(get_tree().create_timer(0.3), "timeout")
	print("aim wall ok=", carry_ok, " c=", shelf_units[0]["c"])
	if shelf_units.size() > 1:
		var o: Vector3 = shelf_units[1]["c"]
		_aim_at(o + Vector3(-4.6, 0, 0.1), Vector3(o.x - 4.0, 0.05, -2.6))
		yield(get_tree().create_timer(0.3), "timeout")
		print("aim neighbour ok=", carry_ok, " c=", shelf_units[0]["c"], " other=", o)
		_save(dir + "/shelf_snap.png")
	_aim_at(Vector3(0.0, 0, -3.5), Vector3(0.0, 0.05, -1.5))
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/shelf_carry.png")
	ui_click(null)
	yield(get_tree().create_timer(1.0), "timeout")
	var after := 0
	for q in parcels:
		var o: Vector3 = q.global_transform.origin - shelf_units[0]["c"]
		if abs(o.x) < 2.3 and abs(o.z) < 0.45 and o.y > 0.05:
			after += 1
	print("dropped: pos=", Game.shelf_pos, " parcels on shelf before=", before, " after=", after, " slot0=", shelves[0]["slots"][0] if shelves[0]["slots"].size() > 0 else null)
	# 3) декор: цветок на стойку — нельзя, на пол — можно
	for m in movables:
		if str(m.get_meta("key")) == "plant2":
			var fb := StaticBody.new()
			m.add_child(fb)
			_pick_decor(fb)
			_aim_at(Vector3(-1.0, 0.98, 0.0), Vector3(-1.0, 0.05, -1.5))
			yield(get_tree().create_timer(0.3), "timeout")
			print("plant on counter ok=", carry_ok)
			_aim_at(Vector3(0.5, 0.0, -2.2), Vector3(0.5, 0.05, -1.0))
			yield(get_tree().create_timer(0.3), "timeout")
			print("plant on floor ok=", carry_ok)
			_save(dir + "/plant_carry.png")
			ui_click(null)
	# 4) перекраска
	if Game.lvl("paints") > 0:
		var pb := StaticBody.new()
		pb.set_meta("letter", shelves[0]["letters"][0])
		_paint_section(pb)
		_paint_section(pb)
		print("paint: ", Game.letter_colors)
	_aim_at(shelf_units[0]["c"] + Vector3(0, 1.2, 0), shelf_units[0]["c"] + Vector3(0, 0.05, 2.6))
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/shelf_after.png")
	# 5) поворот стеллажа R (места хватает только на большом складе)
	if Game.lvl("expand") > 0:
		var fk := StaticBody.new()
		fk.set_meta("shelf", 0)
		_pick_shelf(fk)
		var ev := InputEventAction.new()
		ev.action = "restart"
		ev.pressed = true
		_unhandled_input(ev)
		_aim_at(Vector3(5.0, 0, -7.0), Vector3(2.0, 0.05, -5.0))
		yield(get_tree().create_timer(0.3), "timeout")
		print("rotated ok=", carry_ok, " r=", shelf_units[0]["r"], " c=", shelf_units[0]["c"])
		ui_click(null)
		yield(get_tree().create_timer(0.8), "timeout")
		var on := 0
		for q in parcels:
			if _shelf_at(q.global_transform.origin) >= 0:
				on += 1
		print("rot dropped: pos=", Game.shelf_pos, " parcels on shelves=", on)
		_look_at_point(Vector3(0.5, 0.05, -3.2), Vector3(5.0, 1.0, -7.0))
		yield(get_tree().create_timer(0.5), "timeout")
		_save(dir + "/shelf_rot.png")
	get_tree().quit()


func _settings_shot() -> void:
	yield(get_tree().create_timer(1.5), "timeout")
	_open_settings()
	yield(get_tree().create_timer(0.5), "timeout")
	_save(OS.get_environment("SHOT_DIR") + "/settings.png")
	get_tree().quit()


func _movetest() -> void:
	# сейф, клетка и раскладушка переставляются; коробка в клетке едет с ней
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	_flash("", 0.01)
	is_open = false  # переставлять можно только в закрытом пункте
	var cp = parcels[0]
	cp.global_transform.origin = cage_root.global_transform.origin + Vector3(0, 0.3, 0)
	yield(get_tree().create_timer(1.0), "timeout")
	for spec in [[cage_root, Vector3(-0.5, 0, -3.0)], [safe_root, Vector3(2.5, 0, -3.0)]]:
		var root: Spatial = spec[0]
		var fb := StaticBody.new()
		root.add_child(fb)
		_pick_decor(fb)
		_aim_at(spec[1], spec[1] + Vector3(0, 0.05, 2.0))
		yield(get_tree().create_timer(0.3), "timeout")
		if root == safe_root:
			_rotate_carried()
			yield(get_tree().create_timer(0.2), "timeout")
		print("move ", root.get_meta("key"), " ok=", carry_ok, " at=", root.global_transform.origin)
		ui_click(null)
		yield(get_tree().create_timer(0.5), "timeout")
		fb.queue_free()
	print("cage parcel at ", cp.global_transform.origin, " inside=", cp in cage_area.get_overlapping_bodies())
	# раскладушка в стену — нельзя, к стене — можно
	var cot_root: Spatial = null
	for m in movables:
		if str(m.get_meta("key")) == "cot":
			cot_root = m
	var fb2 := StaticBody.new()
	cot_root.add_child(fb2)
	_pick_decor(fb2)
	_aim_at(Vector3(6.6, 0, -3.5), Vector3(4.0, 0.05, -3.5))
	yield(get_tree().create_timer(0.3), "timeout")
	print("cot into wall ok=", carry_ok)
	_aim_at(Vector3(-2.5, 0, -3.0), Vector3(-2.5, 0.05, -1.2))
	yield(get_tree().create_timer(0.3), "timeout")
	print("cot free ok=", carry_ok)
	ui_click(null)
	yield(get_tree().create_timer(0.5), "timeout")
	_look_at_point(Vector3(-0.5, 0.05, -1.4), Vector3(-2.5, 0.3, -4.0))
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/move_all.png")
	print("decor_pos=", Game.decor_pos)
	get_tree().quit()


func _decortest() -> void:
	# новый декор у портала: снимок + перенос кресла
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	_flash("", 0.01)
	_look_at_point(Vector3(-1.0, 0.05, 1.8), Vector3(-5.0, 0.7, 3.4))
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/decor_new.png")
	_look_at_point(Vector3(2.0, 0.05, 2.0), Vector3(6.2, 0.8, 2.3))
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/decor_right.png")
	_look_at_point(Vector3(5.3, 0.05, -1.4), Vector3(5.3, 1.1, 0.0))
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/decor_counter.png")
	# Esc закрывает ноутбук (игра на паузе)
	_open_laptop(null)
	yield(get_tree().create_timer(0.3), "timeout")
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	Input.parse_input_event(ev)
	yield(get_tree().create_timer(0.3), "timeout")
	print("esc laptop closed=", not shop_panel.visible, " paused=", get_tree().paused)
	_set_paused(true)
	Input.parse_input_event(ev)
	yield(get_tree().create_timer(0.3), "timeout")
	print("esc pause closed=", not pause_panel.visible, " paused=", get_tree().paused)
	get_tree().quit()


func _presstest() -> void:
	# жест «нажать» у каждой расы в зеркале: спереди и сбоку, со шляпой и очками
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	_flash("", 0.01)
	var mp: Vector3 = mirror.global_transform.origin
	var k := 0
	for race in ["human", "goblin", "orc"]:
		var lk: Dictionary = Settings.look.duplicate()
		lk["race"] = race
		lk["hat"] = "postal"
		lk["face"] = "glasses"
		mirror.doll.set_look(lk)
		for turn in [0.0, 0.62]:
			player.global_transform.origin = Vector3(mp.x, 0.05, mp.z + 1.3)
			player.rotation.y = turn
			player.cam.rotation.x = -0.05
			yield(get_tree().create_timer(0.3), "timeout")
			press_anim()
			yield(get_tree().create_timer(0.15), "timeout")
			_save(dir + "/press_%d.png" % k)
			k += 1
	get_tree().quit()


func _looktest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	if OS.get_environment("WIN") != "":
		var wh: PoolStringArray = OS.get_environment("WIN").split("x")
		OS.window_size = Vector2(int(wh[0]), int(wh[1]))
	if OS.get_environment("NOPET") != "":
		Settings.owned.erase("pet_rat")
	var race := "human"
	for a in OS.get_cmdline_args():
		if a.begins_with("--race="):
			race = a.substr(7)
	var back := OS.get_environment("BACK") if OS.get_environment("BACK") != "" else "bag_hike"
	for it in ["bag_hike", "bag_bunny", "pet_dragon", "crown", back] + ([] if OS.get_environment("NOPET") != "" else ["pet_rat"]):
		if not it in Settings.owned:
			Settings.owned.append(it)
	Settings.look = {"nick": "Test", "race": race.trim_suffix("_f"), "gender": "f" if race.ends_with("_f") else "m", "skin": 0,
		"apron": 1, "apron_pat": OS.get_environment("PAT"), "hat": "crown", "face": "", "back": back, "pet": "pet_rat",
		"apron_fab": OS.get_environment("FAB"), "pat_color": OS.get_environment("PC")}
	for it2 in [OS.get_environment("FAB"), OS.get_environment("PC")]:
		if it2 != "" and not it2 in Settings.owned:
			Settings.owned.append(it2)
	yield(get_tree().create_timer(1.5), "timeout")
	var mp: Vector3 = mirror.global_transform.origin
	player.global_transform.origin = Vector3(mp.x, 0.05, mp.z + 1.4)
	player.rotation.y = 0.0
	player.cam.rotation.x = -0.1
	mirror.doll.set_look(Settings.look)
	yield(get_tree().create_timer(0.5), "timeout")
	_emote(3)
	yield(get_tree().create_timer(0.4), "timeout")
	_save(dir + "/look_mirror.png")
	mirror.open()
	for v in 3:
		yield(get_tree().create_timer(0.4), "timeout")
		_save(dir + "/look_ui_%d.png" % v)
		mirror._rotate()
	get_tree().quit()


func _mirrortest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	var mp: Vector3 = mirror.global_transform.origin
	for dist in [0.6, 1.2, 2.5, 1.7]:
		player.global_transform.origin = Vector3(mp.x + (0.8 if dist == 1.7 else 0.0), 0.05, mp.z + dist)
		player.rotation.y = 0.0
		player.cam.rotation.x = 0.0
		yield(get_tree().create_timer(0.6), "timeout")
		_save(dir + "/mirror_%s.png" % str(dist))
	# с коробкой в руках: в отражении она должна быть в руках, а не висеть рядом
	player.grab(parcels[0])
	parcels[0].visible = false  # своя коробка закрывает зеркало на снимке; в отражении — копия
	for dist in [1.2, 2.0]:
		player.global_transform.origin = Vector3(mp.x, 0.05, mp.z + dist)
		player.rotation.y = 0.0
		player.cam.rotation.x = 0.0
		yield(get_tree().create_timer(0.6), "timeout")
		_save(dir + "/mirror_hold_%s.png" % str(dist))
	player.rotation.y = 0.9
	yield(get_tree().create_timer(0.6), "timeout")
	_save(dir + "/mirror_hold_side.png")
	parcels[0].visible = true
	player.release(false)
	# что за спиной (то, что должно отражаться)
	player.global_transform.origin = Vector3(mp.x, 0.05, mp.z + 1.25)
	player.rotation.y = PI
	player.cam.rotation.x = -0.35
	yield(get_tree().create_timer(0.6), "timeout")
	_save(dir + "/mirror_behind.png")
	get_tree().quit()


# нижняя полка: с какого расстояния и наклона взгляда игрок может туда поставить коробку
func _lowtest() -> void:
	yield(get_tree().create_timer(1.5), "timeout")
	var c: Vector3 = shelf_units[0]["c"]
	var p = parcels[0]
	for k in parcels.size():
		parcels[k].global_transform.origin = Vector3(6, 0.5 + k * 0.5, 2.5)
	yield(get_tree().create_timer(0.5), "timeout")
	for dist in [0.3, 0.6, 0.9, 1.2, 1.5]:
		var line: String = "dist %.1f:" % dist
		for xo in [-1.4, 0.3]:
			player.global_transform.origin = Vector3(c.x + xo, 0.05, c.z + 0.35 + dist)
			player.rotation.y = 0.0
			for pi in range(5, 15):
				player.cam.rotation.x = -pi * 0.1
				yield(get_tree(), "physics_frame")
				var sp = player.place_spot(p)
				var ins: bool = sp != null and abs(sp.z - c.z) < 0.4
				line += " " + ("-" if sp == null else (("B" if sp.y < 0.6 else ("M" if sp.y < 1.4 else "T")) if ins else ("f" if sp.y < 0.6 else "?")))
			line += " |"
		print(line)
	get_tree().quit()


func _hatchtest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.0), "timeout")
	player.global_transform.origin = Vector3(6.35, 0.05, -1.5)
	player.rotation.y = PI
	player.cam.rotation.x = -0.1
	Input.action_press("move_forward")
	yield(get_tree().create_timer(2.5), "timeout")
	Input.action_release("move_forward")
	print("hatch closed-phase walk z=", player.global_transform.origin.z)
	player.rotation.y = 0.0
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/hatch_hall.png")
	player.global_transform.origin = Vector3(0, 0.05, 3.5)
	player.rotation.y = 0.0
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/hatch_from_hall.png")
	_begin_shift()
	yield(get_tree().create_timer(0.5), "timeout")
	print("after open z=", player.global_transform.origin.z)
	player.global_transform.origin = Vector3(6.35, 0.05, -1.5)
	player.rotation.y = PI
	Input.action_press("move_forward")
	yield(get_tree().create_timer(2.0), "timeout")
	Input.action_release("move_forward")
	print("hatch open-phase walk z=", player.global_transform.origin.z)
	get_tree().quit()


# смена по часам и очередь: ускоряем время, никого не обслуживаем
func _queuetest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.0), "timeout")
	print("total=", total_customers, " gap=", spawn_gap, " open=", is_open)
	Engine.time_scale = 6.0
	player.translation = Vector3(0, 0.05, -0.3)
	player.rotation.y = PI
	player.cam.rotation.x = -0.1
	var k := 0
	while not shift_over and k < 80:
		yield(get_tree().create_timer(5.0), "timeout")
		print("t=", int(shift_t), " ", clock_text(), " spawned=", spawned, "/", total_customers, " window=", _at_window(), " queue=", queue.size(), " failed=", failed)
		if k % 3 == 1:
			_save(dir + "/queue_%02d.png" % k)
		k += 1
	print("shift over=", shift_over, " at ", clock_text())
	Engine.time_scale = 1.0
	get_tree().quit()


func _shoptest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	Game.bank = 600
	Game.tokens = 3
	Game.upgrades["letters"] = 1
	Game.decor["plant"] = true
	shop_panel.visible = true
	get_tree().paused = true
	yield(get_tree().create_timer(0.3), "timeout")
	var k := 0
	for t in ["up", "decor"]:
		for m in ["def", "name", "price"]:
			shop_tab = t
			shop_sort = m
			shop_hide_bought = m == "price"
			_refresh_shop()
			yield(get_tree().create_timer(0.2), "timeout")
			_save(dir + "/shop_%d.png" % k)
			k += 1
	print("tokens 3 tasks -> ", Game.add_task_tokens(3), " parts ", Game.token_parts, " price window ", Game.price("window"))
	get_tree().quit()


# все расы × ракурсы × вещи в редакторе зеркала + проверка редактора посадки
func _fittest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	for r in ["human", "goblin", "orc"]:
		Settings.owned.append(r)
	mirror.open()
	var k := 0
	var looks := [["postal", "glasses"], ["wizard", "sunglasses"], ["viking", "hearts"], ["crown", "glasses"], ["cowboy", "bowtie"]]
	if "--new24" in OS.get_cmdline_args():
		# v0.24: новые шапки и очки, все расы и все ракурсы (3 ракурса подряд на каждую пару)
		looks = [["tophat", "hearts"], ["fez", "stars"], ["party", "sunglasses"], ["beret", "glasses3d"], ["straw", "glasses"], ["mushroom", "hearts"]]
	if "--girls" in OS.get_cmdline_args():
		# v0.25: девушки во всех ракурсах со старыми и новыми вещами
		looks = [["", ""], ["postal", "glasses"], ["crown", "sunglasses"], ["cowboy", "bowtie"], ["tophat", "hearts"], ["beanie", "stars"]]
		mirror.edit["gender"] = "f"
	for lk in looks:
		for r in ["human", "goblin", "orc"]:
			for vv in (3 if "--new24" in OS.get_cmdline_args() or "--girls" in OS.get_cmdline_args() else 1):
				mirror.edit["race"] = r
				mirror.edit["hat"] = lk[0]
				mirror.edit["face"] = lk[1]
				mirror.view_i = vv if "--new24" in OS.get_cmdline_args() or "--girls" in OS.get_cmdline_args() else k % 3
				mirror._refresh()
				yield(get_tree().create_timer(0.15), "timeout")
				_save(dir + "/fit_%02d.png" % k)
				k += 1
	if "--new24" in OS.get_cmdline_args() or "--girls" in OS.get_cmdline_args():
		get_tree().quit()
		return
	mirror.edit["race"] = "orc"
	mirror.edit["hat"] = "crown"
	mirror.view_i = 0
	mirror._toggle_fit()
	var before: Array = load("res://scripts/paperdoll.gd").fit_of("orc", "front", "crown")
	mirror._fit_nudge(0, -2, 1)
	var after: Array = load("res://scripts/paperdoll.gd").fit_of("orc", "front", "crown")
	yield(get_tree().create_timer(0.2), "timeout")
	_save(dir + "/fit_editor.png")
	print("fit before ", before, " after ", after, " user=", load("res://scripts/paperdoll.gd").user_fit_json().strip_edges())
	mirror._fit_reset()
	print("fit reset ", load("res://scripts/paperdoll.gd").fit_of("orc", "front", "crown"))
	get_tree().quit()


func _build_mirror() -> void:
	if not ResourceLoader.exists("res://assets/props/mirror.png") or not load("res://scripts/paperdoll.gd").available():
		return
	mirror = load("res://scripts/mirror.gd").new()
	var z: float = Game.wh_back() + 0.18
	mirror.translation = Vector3(-1.35, 0.25, z)  # висит на стене, стекло на уровне глаз
	add_child(mirror)
	mirror.build(self)


func _open_mirror(_b) -> void:
	if carrying or player.held or shift_over:
		return
	mirror.open()


func _send_look() -> void:
	if Net.active:
		rpc("net_look", Settings.look)


remote func net_look(l: Dictionary) -> void:
	var id := get_tree().get_rpc_sender_id()
	var av = _avatar(id)
	if av.has_method("set_look"):
		av.set_look(l)


# ---------------------------------------------------------------- эмоции (v0.28)
var emote_cd := 0.0
var emote_hud: TextureRect


func _emote(i: int) -> void:
	if OS.get_ticks_msec() < emote_cd or not ResourceLoader.exists("res://assets/ui/emote_%d.png" % i):
		return
	emote_cd = OS.get_ticks_msec() + 700
	var t: Texture = tex("ui/emote_%d" % i, false)
	if emote_hud == null or not is_instance_valid(emote_hud):
		emote_hud = TextureRect.new()
		emote_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_hint.get_parent().add_child(emote_hud)
	emote_hud.texture = t
	emote_hud.rect_size = Vector2(34, 34)
	emote_hud.rect_position = Vector2(320 - 17, 222)
	emote_hud.modulate.a = 1.0
	emote_hud.visible = true
	var tw := create_tween()
	tw.tween_property(emote_hud, "rect_position:y", 212.0, 0.25)
	tw.tween_interval(1.6)
	tw.tween_property(emote_hud, "modulate:a", 0.0, 0.4)
	if mirror and is_instance_valid(mirror) and mirror.doll and mirror.doll.has_method("show_emote"):
		mirror.doll.show_emote(t)  # и в зеркале видно
	if Net.active:
		rpc("net_emote", i)


remote func net_emote(i: int) -> void:
	var av = avatars.get(get_tree().get_rpc_sender_id())
	if av and av.has_method("show_emote") and ResourceLoader.exists("res://assets/ui/emote_%d.png" % i):
		av.show_emote(tex("ui/emote_%d" % i, false))


# напарник открыл зеркало ("mirror") или закрыл ("")
remote func net_busy(what: String) -> void:
	var av = avatars.get(get_tree().get_rpc_sender_id())
	if av and av.has_method("set_busy"):
		av.set_busy(what)


func _send_look_later() -> void:
	# всем рассказываем, как выглядим (несколько раз: вдруг кто-то ещё грузится)
	for k in 3:
		yield(get_tree().create_timer(1.0 + k * 2.0, false), "timeout")
		_send_look()


# ---------------------------------------------------------------- пасхалка «Мага-тестировщик»
func _maga_summon() -> void:
	if not ResourceLoader.exists("res://assets/chars/maga_idle.png"):
		return
	maga_pending = true
	Sfx.play("squeak", 0.05, 0.0)
	# розовая вспышка
	var fl := ColorRect.new()
	fl.color = Color(1.0, 0.45, 0.75, 0.45)
	fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_center.get_parent().add_child(fl)
	Settings.cover(fl)
	var tw := create_tween()
	tw.tween_property(fl, "color:a", 0.0, 1.2)
	tw.tween_callback(fl, "queue_free")
	# по залу пробегает мышка в короне
	var ms := Sprite3D.new()
	ms.texture = tex("props/mouse_run0", false)
	ms.pixel_size = 0.3 / ms.texture.get_height()
	ms.billboard = SpatialMaterial.BILLBOARD_FIXED_Y
	ms.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	ms.translation = Vector3(4.5, 0.16, -2.4)
	add_child(ms)
	var tm := create_tween()
	tm.tween_property(ms, "translation:x", -4.5, 2.4)
	tm.tween_callback(ms, "queue_free")
	# посылка Королевы прячется в дальнем углу склада
	var Parcel = load("res://scripts/parcel.gd")
	var p = Parcel.new()
	var bx := "boxes_en/box_maga" if Settings.latin() else "boxes/box_maga"
	p.setup("М-01", false, Vector3(0.38, 0.38, 0.38), tex(bx, false))
	p.box_type = "living"
	var spot := Vector3(6.4, 0.4, Game.wh_back() + 0.5)
	p.translation = spot
	p.home = spot
	p.sorted = true
	add_child(p)
	if net_client():
		p.mode = RigidBody.MODE_KINEMATIC  # у гостя коробки двигает хост
		p.set_meta("net_to", p.global_transform)
	parcels.append(p)
	maga_parcel = p
	_flash(tr("Пи-пи! Кто-то пищит на складе... Открывай пункт!"), 3.0)


func _update_maga(delta: float) -> void:
	if maga_parcel == null or not is_instance_valid(maga_parcel) or maga_parcel.delivered or maga_parcel.held:
		return
	_squeak_t -= delta
	if _squeak_t <= 0.0 and player and player.global_transform.origin.distance_to(maga_parcel.global_transform.origin) < 4.5:
		_squeak_t = 2.5
		Sfx.play_at("squeak", maga_parcel.global_transform.origin, 0.1, 0.0)


func _maga_reward() -> void:
	if Net.active and Net.is_host:
		rpc("net_maga_reward")  # 0.32.4: награду (ачивка, ушки) получает каждый игрок
	Ach.unlock("ACH_MAGA")
	if not "mouse_ears" in Settings.owned:
		Settings.owned.append("mouse_ears")
	Settings.save_cfg()
	if not net_client():
		# сейв карьеры только у хоста (у гостя в памяти раскладка хоста — свой сейв не трогаем)
		Game.tokens += 5
		Game.decor["mouse_queen"] = true
		if not "secret_maga" in Game.seen_kinds:
			Game.seen_kinds.append("secret_maga")
		Game.save_game()
	Sfx.play("squeak", 0.0, 0.0)
	_flash(tr("СЕКРЕТ НАЙДЕН: «Друг студии»!\n+5 жетонов, мышиные ушки в зеркале и Королева Мышей на стойку."), 6.0)
	if ResourceLoader.exists("res://assets/ui/medal_maga.png"):
		var md := TextureRect.new()
		md.texture = load("res://assets/ui/medal_maga.png")
		md.rect_position = Vector2(296, 150)
		md.rect_scale = Vector2(1.2, 1.2)
		md.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var hp: Node = hud_center.get_parent()
		hp.add_child(md)
		hp.move_child(md, 0)  # под меню паузы и окнами, а не поверх
		var tw := create_tween()
		tw.tween_interval(4.0)
		tw.tween_property(md, "modulate:a", 0.0, 1.0)
		tw.tween_callback(md, "queue_free")


func _test13() -> void:
	# пасхалка: 5 звонков пока закрыто -> Мага приходит первым, выдаём М-01 -> награда
	yield(get_tree().create_timer(1.5), "timeout")
	var bell: Spatial = null
	for ch in get_children():
		if ch is Sprite3D and ch.texture and ch.texture.resource_path.find("desk_bell") >= 0:
			bell = ch
	if is_open:
		Game.phase = "closed"
		_enter_closed()
	for k in 5:
		_ring_desk(bell)
	print("maga pending=", maga_pending, " parcel=", maga_parcel != null)
	_flip_sign(null)
	yield(get_tree().create_timer(9.0), "timeout")
	print("first customer=", customers[0].kind if not customers.empty() else "none", " order=", customers[0].order if not customers.empty() else "")
	_save(OS.get_environment("SHOT_DIR") + "/t13_maga.png")
	if maga_c and is_instance_valid(maga_c):
		var cx: float = maga_c.global_transform.origin.x
		maga_parcel.global_transform.origin = Vector3(cx + 0.3, 1.4, 0)
		maga_parcel.linear_velocity = Vector3.ZERO
		maga_parcel.sleeping = false
		yield(get_tree().create_timer(4.0), "timeout")
	print("reward: ears=", "mouse_ears" in Settings.owned, " plush=", Game.decor.has("mouse_queen"), " tokens=", Game.tokens)
	_save(OS.get_environment("SHOT_DIR") + "/t13_reward.png")
	get_tree().quit()


# ---------------------------------------------------------------- кооп: пауза хоста и переподключение
var net_paused := false  # гость: хост поставил паузу
var drop_wait := false  # хост: пауза, потому что напарник отвалился
var pause_note: Label


func _hook_net_peers() -> void:
	var t := get_tree()
	if not t.is_connected("network_peer_disconnected", self, "_on_net_peer_gone"):
		t.connect("network_peer_disconnected", self, "_on_net_peer_gone")
	if Net.is_host and not t.is_connected("network_peer_connected", self, "_on_net_peer_back"):
		t.connect("network_peer_connected", self, "_on_net_peer_back")
	if net_client():
		rpc_id(1, "net_hello_ready")


func _pause_note(t: String) -> void:
	if pause_note == null:
		pause_note = Label.new()
		pause_note.add_font_override("font", font_big)
		pause_note.align = Label.ALIGN_CENTER
		pause_note.autowrap = true
		pause_note.rect_position = Vector2(120, 62)
		pause_note.rect_size = Vector2(400, 40)
		pause_note.add_color_override("font_color", Color(1, 0.85, 0.4))
		pause_panel.get_parent().add_child(pause_note)
	pause_note.text = t
	pause_note.visible = t != ""


func _on_net_peer_gone(id: int) -> void:
	if avatars.has(id):
		var av = avatars[id]
		var at: Vector3 = av.global_transform.origin
		if is_instance_valid(av):
			av.queue_free()
		avatars.erase(id)
		# коробки из рук ушедшего падают на пол
		for b in remote_hold.get(id, []):
			if is_instance_valid(b) and not b.delivered:
				b.held = false
				b.global_transform.origin = at + Vector3(0, 1.0, 0)
				if Net.is_host:
					b.mode = RigidBody.MODE_RIGID
					b.sleeping = false
		remote_hold.erase(id)
	if fun and fun.has_method("peer_gone"):
		fun.peer_gone(id)
	hud_event.text = (tr("ХОСТ") if Net.is_host else tr("КООП")) + tr(": игроков %d") % (Net.peers.size() + 1)
	if Net.is_host and not shift_over:
		_flash(tr("Напарник отключился. Пауза: ждём, пока он зайдёт снова (ESC — играть дальше)."), 4.0)
		if not get_tree().paused:
			_set_paused(true)
			drop_wait = true
		_pause_note(tr("Напарник отключился. Ждём переподключения..."))


func _on_net_peer_back(id: int) -> void:
	if shift_over or not Net.is_host:
		return
	# вернувшийся (или новый) игрок: запускаем у него ту же смену, потом досылаем состояние
	Net.rpc_id(id, "_start", Net.seed_value, Game.day, Game.upgrades, Game.event, Net.layout("open" if is_open else "closed"))
	_pause_note(tr("Напарник заходит..."))


remote func net_hello_ready() -> void:
	if not Net.is_host:
		return
	var id := get_tree().get_rpc_sender_id()
	var arr := []
	for p in parcels:
		if is_instance_valid(p) and not p.delivered:
			arr.append([p.code, p.global_transform.origin, p.global_transform.basis.get_rotation_quat(), p.from_portal])
	var cs := []
	for c in customers:
		if is_instance_valid(c) and c.state != "leaving":
			cs.append([c.net_id, c.kind, c.order, c.line, c.slot, c.patience,
				c.get_meta("target") if c.has_meta("target") else c.global_transform.origin,
				c.scammer, c.fake, c.receipt_code])
	rpc_id(id, "net_catchup", arr, cs, money, served, spawned, total_customers)
	if Game.card != "":
		rpc_id(id, "net_card", Game.card)
	if rare and rare.has_method("catchup"):
		rare.catchup(id)
	if get_tree().paused:
		rpc_id(id, "net_pause", true)
	if drop_wait:
		_set_paused(false)
	_pause_note("")
	_flash(tr("Напарник снова в игре!"), 2.0)
	hud_event.text = tr("ХОСТ") + tr(": игроков %d") % (Net.peers.size() + 1)
	_send_look_later()


remote func net_catchup(arr: Array, cs: Array, m: int, sv: int, sp: int, tot: int) -> void:
	var alive := []
	for e in arr:
		alive.append(e[0])
		if e[3]:
			net_portal_add(e[0])
		var p = _parcel_by_code(e[0])
		if p:
			p.global_transform = Transform(Basis(e[2]), e[1])
			p.set_meta("net_to", p.global_transform)
	for e in cs:
		var known := false
		for c in customers:
			if is_instance_valid(c) and c.net_id == e[0]:
				known = true
		if not known:
			net_customer(e[0], e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8], e[9])
			var c2 = customers.back()
			c2.translation = e[6]
	net_state(alive, m, sv, sp, tot)
	portal_open_t = 0.0


remote func net_pause(on: bool) -> void:
	net_paused = on
	get_tree().paused = on
	pause_panel.visible = on
	_pause_note(tr("Хост поставил паузу") if on else "")
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED)


func _rejoin_test() -> void:
	# кооп: гость вылетает и заходит снова (см. tools/test/rejoin.sh)
	var dir := OS.get_environment("SHOT_DIR")
	var tag := "HOST" if Net.is_host else "CLIENT"
	if Net.is_host and not is_open:
		yield(get_tree().create_timer(1.0), "timeout")
		_flip_sign(null)  # кооп начинается с «закрыто»: сразу открываем
	for k in 8:
		yield(get_tree().create_timer(5.0), "timeout")
		var n := 0
		for p in parcels:
			if is_instance_valid(p) and not p.delivered:
				n += 1
		print("%s t=%d parcels=%d customers=%d money=%d paused=%s peers=%s" % [tag, (k + 1) * 5, n, customers.size(), money, get_tree().paused, Net.peers])
		if k == 1 and not Net.is_host:
			_save(dir + "/rj_client.png")
	if Net.is_host:
		_save(dir + "/rj_host.png")
	get_tree().quit()


func _coop_test() -> void:
	# кооп «закрыто»: хост двигает декор и стеллаж, красит, жмёт, открывает пункт; гость смотрит
	var dir := OS.get_environment("SHOT_DIR")
	var tag := "HOST" if Net.is_host else "CLIENT"
	var key := ""
	for m in movables:
		key = str(m.get_meta("key"))
		break
	print("%s start phase=%s open=%s key=%s units=%d" % [tag, Game.phase, is_open, key, shelf_units.size()])
	if Net.is_host:
		yield(get_tree().create_timer(5.0), "timeout")
		if key != "":
			var fb := StaticBody.new()
			movables[0].add_child(fb)
			_pick_decor(fb)
			_aim_at(Vector3(0.5, 0.0, -2.2), Vector3(0.5, 0.05, -1.0))
			yield(get_tree().create_timer(0.6), "timeout")
			ui_click(null)
			print("HOST decor ", key, " at ", movables[0].global_transform.origin)
		var fk := StaticBody.new()
		fk.set_meta("shelf", 0)
		_pick_shelf(fk)
		_aim_at(Vector3(-4.0, 0, -4.5), Vector3(-4.0, 0.05, -2.0))
		yield(get_tree().create_timer(0.6), "timeout")
		print("HOST shelf ok=", carry_ok, " c=", shelf_units[0]["c"])
		ui_click(null)
		if carrying:
			_drop_carry(true)
		print("HOST shelf0 at ", shelf_units[0]["c"])
		for m in movables:
			if str(m.get_meta("key")) == "cot":
				print("HOST cot at ", m.global_transform.origin, " saved=", Game.decor_pos.get("cot"))
		press_anim()
		yield(get_tree().create_timer(2.0), "timeout")
		_flip_sign(null)
		yield(get_tree().create_timer(2.0), "timeout")
		print("HOST open=", is_open)
		yield(get_tree().create_timer(4.0), "timeout")
		for m in movables:
			if str(m.get_meta("key")) == "cot":
				print("HOST cot at ", m.global_transform.origin, " saved=", Game.decor_pos.get("cot"))
		get_tree().quit()
	else:
		for k in 12:
			yield(get_tree().create_timer(1.0), "timeout")
			if k == 1:
				# гость тоже переставляет: раскладушку
				for m in movables:
					if str(m.get_meta("key")) == "cot":
						var fb := StaticBody.new()
						m.add_child(fb)
						_pick_decor(fb)
						_aim_at(Vector3(-2.5, 0, -3.0), Vector3(-2.5, 0.05, -1.2))
						yield(get_tree().create_timer(0.5), "timeout")
						print("CLIENT cot ok=", carry_ok)
						ui_click(null)
						fb.queue_free()
			var dp = movables[0].global_transform.origin if not movables.empty() else null
			print("CLIENT t=%d open=%s shelf0=%s decor=%s parcels=%d" % [k + 1, is_open, shelf_units[0]["c"], dp, parcels.size()])
			if k == 6:
				_look_at_point(Vector3(1.5, 0.05, -1.2), shelf_units[0]["c"] + Vector3(0, 1.0, 0))
				yield(get_tree().create_timer(0.3), "timeout")
				_save(dir + "/coop_client.png")
		get_tree().quit()


# ---------------------------------------------------------------- хардкор
var hc_fired := false


func hardcore_on() -> bool:
	return Game.hardcore and Game.mode == "career" and not net_client()


func _hardcore_check() -> void:
	if not hardcore_on() or shift_over or Game.is_tut():
		return
	_refresh_hud()
	if failed == 2:
		_flash(tr("ХАРДКОР: ещё один злой клиент — и тебя уволят!"), 3.0)
		Sfx.play("siren", 0.0, -6.0)
	if failed >= 3:
		_hardcore_fired()


func _hardcore_fired(reason := "", hc := true) -> void:
	hc_fired = true
	shift_over = true
	Sfx.play("shift_end", 0.0, -2.0)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var reached := Game.day
	var record := hc and reached > Game.hc_best and Game.records_ok()
	if hc and Game.records_ok():
		Game.hc_best = max(Game.hc_best, reached)
	# карьера сначала, рекорд остаётся
	var best := Game.hc_best
	var ck := 0
	if not hc and Game.restore_checkpoint():
		ck = Game.day  # 0.32: дань не собрана — откат к началу смены перед данью
		Game.phase = "closed"
	else:
		Game.new_game(hc)
		Game.hc_best = best
		Game.tutorial_done = true
		Game.phase = "closed"
		Game.save_game()
	hud_tut.visible = false
	end_buttons.visible = true
	for b in end_buttons.get_children():
		if b is Control:
			b.visible = false
	var txt := (reason if reason != "" else tr("УВОЛЕН!\n\nТри злых клиента за смену. Гильдия забрала ключи.\nТы дошёл до смены %d.")) % reached
	if hc:
		txt += "\n" + (tr("НОВЫЙ РЕКОРД ХАРДКОРА!") if record else tr("Рекорд: смена %d") % Game.hc_best)
	if ck > 0:
		txt += "\n\n" + tr("Можно переиграть со смены %d: деньги, улучшения и долг — как были тогда.") % ck
	else:
		txt += "\n\n" + tr("Карьера начнётся заново с первой смены.")
	hud_panel_text.text = txt
	hud_panel_side.text = ""
	hud_panel.visible = true
	if ck > 0:
		var rb := _button(end_buttons, tr("Переиграть со смены %d") % ck, "_replay_checkpoint")
		rb.visible = true
	_hc_menu_button()
	if Net.active:
		rpc("net_end_shift", txt)


func _replay_checkpoint() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _hc_menu_button() -> void:
	var b := _button(end_buttons, tr("В меню"), "_to_menu")
	b.visible = true


func _hc_test() -> void:
	Game.hardcore = true
	Game.day = 4
	yield(get_tree().create_timer(2.0), "timeout")
	failed = 1
	_refresh_hud()
	_save(OS.get_environment("SHOT_DIR") + "/hc_hud.png")
	failed = 2
	_hardcore_check()
	yield(get_tree().create_timer(1.0), "timeout")
	failed = 3
	_hardcore_check()
	yield(get_tree().create_timer(1.0), "timeout")
	print("fired=", hc_fired, " day now=", Game.day, " best=", Game.hc_best, " hardcore=", Game.hardcore)
	_save(OS.get_environment("SHOT_DIR") + "/hc_fired.png")
	get_tree().quit()


func _pet_cat(_b) -> void:
	cat.pet()
	if net_client():
		rpc_id(1, "net_pet_cat")
	elif Net.active:
		rpc("net_pet_cat_fx")


remote func net_pet_cat() -> void:
	if Net.is_host:
		cat.pet()
		rpc("net_pet_cat_fx")


remote func net_pet_cat_fx() -> void:
	if cat and cat.has_method("pet") and get_tree().get_rpc_sender_id() == 1:
		cat.bounce = 1.0
		cat._heart()


func _rare_test(ev: String) -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.0), "timeout")
	match ev:
		"inspector":
			player.global_transform.origin = Vector3(3.0, 0.05, -0.6)
			player.rotation.y = -PI * 0.7
		"rats":
			player.global_transform.origin = Vector3(4.6, 0.05, -1.0)
			player.rotation.y = -PI / 2
			player.cam.rotation.x = -0.35
		"flood":
			player.global_transform.origin = Vector3(0.5, 0.05, -0.9)
			player.cam.rotation.x = -0.45
	yield(get_tree().create_timer(6.0), "timeout")
	_save(dir + "/rare_%s_1.png" % ev)
	match ev:
		"inspector":
			rare.on_throw()
			print("insp bad=", rare.insp_bad, " money=", money, " watching=", rare.watching())
		"rats":
			yield(get_tree().create_timer(5.0), "timeout")
			_save(dir + "/rare_rats_2.png")
			for r in rare.rats:
				print("rat ", r[2], " carry=", r[1] != null)
		"flood":
			for q in rare.puddles:
				print("puddle ", q[0].global_transform.origin, " tex=", q[0].texture, " vis=", q[0].is_visible_in_tree())
			var pd = rare.puddles[0]
			player.global_transform.origin = pd[1] + Vector3(0, 0.05, 0.5)
			Input.action_press("move_forward")
			yield(get_tree().create_timer(0.5), "timeout")
			Input.action_release("move_forward")
			print("stun=", player.stun_t)
			_save(dir + "/rare_flood_2.png")
		"mimic":
			var n := 0
			for p in parcels:
				if is_instance_valid(p) and p.box_type == "mimic":
					n += 1
			print("mimics=", n)
		"vip":
			for c in customers.duplicate():
				c.leave_with("test", true)
			yield(get_tree().create_timer(14.0), "timeout")
			var v := 0
			for c in customers:
				if is_instance_valid(c) and c.has_meta("vip"):
					v += 1
			print("vip customers=", v, " vip_next=", rare.vip_next)
			_save(dir + "/rare_vip_2.png")
	get_tree().quit()


func _cat_test() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(2.0), "timeout")
	player.global_transform.origin = Vector3(4.8, 0.05, -1.1)
	player.rotation.y = PI
	player.cam.rotation.x = -0.5
	yield(get_tree().create_timer(4.0), "timeout")
	_save(dir + "/cat_sleep.png")
	print("look=", player.looked_thing() != null and player.looked_thing().has_meta("cat"))
	player.press_thing()
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/cat_pet1.png")
	player.press_thing()
	yield(get_tree().create_timer(0.15), "timeout")
	_save(dir + "/cat_pet2.png")
	for k in 4:
		player.press_thing()
		yield(get_tree().create_timer(0.2), "timeout")
	print("cat state=", cat.state, " angry=", cat.angry_t)
	_save(dir + "/cat_angry.png")
	get_tree().quit()


func _mg_test() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	var mg = minigame
	print("MG basket=", mg.basket != null, " mouth=", mg.mouth, " normal=", mg.normal)
	var eye: Vector3 = mg.mouth + mg.normal * 3.5
	player.global_transform.origin = Vector3(eye.x, 0.05, eye.z)
	player.look_at(Vector3(mg.mouth.x, 0.05, mg.mouth.z), Vector3.UP)
	player.cam.rotation.x = 0.05
	yield(get_tree().create_timer(0.6), "timeout")
	_save(dir + "/mg_view.png")
	# бросаем с разной силой и под разным наклоном, ищем попадание
	var best := ""
	for pitch in [0.0, 0.1, 0.2, 0.3]:
		for ch in [0.2, 0.35, 0.5, 0.65]:
			player.cam.rotation.x = pitch
			mg.has_letter = true
			var h0: int = mg.hits
			mg.throw(ch)
			yield(get_tree().create_timer(1.6), "timeout")
			if mg.hits > h0:
				best += "  pitch=%s ch=%s" % [pitch, ch]
	print("MG hits=", mg.hits, " earned=", mg.earned, " money=", money, best)
	mg.take()
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/mg_hand.png")
	get_tree().quit()


func _glow_test() -> void:
	yield(get_tree().create_timer(1.5), "timeout")
	if not is_open:
		net_open()
	yield(get_tree().create_timer(1.0), "timeout")
	var n := 0
	for p in parcels:
		if is_instance_valid(p) and n < 6:
			p.cursed = n == 0
			p.box_type = ["normal", "living", "frozen", "timer", "gift", "mimic"][n]
			n += 1
	var spots := [[Vector3(1, 0.05, -1.8), 1.57], [Vector3(2, 0.05, -2.0), 1.2]]
	if OS.get_environment("LOOK") != "":
		spots = [[Vector3(4, 0.05, -7.5), 0.0], [Vector3(-4, 0.05, -7.5), 0.0], [Vector3(4, 0.05, -7.5), -1.57]]
	for spot in spots:
		player.global_transform.origin = spot[0]
		player.rotation.y = spot[1]
		player.cam.rotation.x = -0.1
		yield(get_tree().create_timer(0.8), "timeout")
		_save(OS.get_environment("SHOT_DIR") + "/glow_%d_%d.png" % [int(spot[0].x), int(spot[1] * 10)])
		var pos := []
		for p in parcels:
			if is_instance_valid(p):
				pos.append([p.box_type, p.global_transform.origin.round()])
		print("GLOW parcels=", pos)
	get_tree().quit()


func _shame_test() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.0), "timeout")
	fun._count(1, "served", 7)
	fun._count(1, "oops", 2)
	Game.shame_last = fun.board_text().strip_edges()
	_update_shame_board()
	player.global_transform.origin = Vector3(4.6, 0.05, -4.0)
	player.rotation.y = -PI / 2 - 0.35
	player.cam.rotation.x = 0.05
	yield(get_tree().create_timer(1.0), "timeout")
	_save(dir + "/shame_wall.png")
	_read_shame(null)
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/shame_panel.png")
	get_tree().quit()


func _trait_test() -> void:
	var kinds := []
	for i in 40:
		kinds.append(_pick_kind())
	print("TRAIT kinds day", Game.day, ": ", kinds)
	yield(get_tree().create_timer(1.0), "timeout")
	if not is_open:
		net_open()
	var seen := {}
	Engine.time_scale = 3.0
	for k in 90:
		yield(get_tree().create_timer(1.0), "timeout")
		for c in customers:
			if is_instance_valid(c) and not seen.has(c):
				seen[c] = true
				print("TRAIT ", _who(c), " scam=", c.scammer, " pat=", int(c.max_patience))
	_save(OS.get_environment("SHOT_DIR") + "/trait.png")
	get_tree().quit()


func _card_test() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	print("CARD before total=", total_customers, " open=", is_open)
	_flip_sign(null)
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/cards.png")
	print("CARD panel=", card_panel != null and is_instance_valid(card_panel), " rect=", card_panel.get_global_rect() if card_panel else "")
	var want := OS.get_environment("CARD")
	_pick_card(want if want != "" else "full")
	yield(get_tree().create_timer(1.0), "timeout")
	print("CARD after card=", Game.card, " total=", total_customers, " open=", is_open, " hud_event=", hud_event.text)
	_save(dir + "/cards_after.png")
	get_tree().quit()


func _ret_test() -> void:
	# возврат: первый клиент — возвратный с испорченной коробкой; выгоняем; второй — кладём в лоток
	var dir := OS.get_environment("SHOT_DIR")
	var c = null
	for k in 40:
		yield(get_tree().create_timer(0.5), "timeout")
		for w in waiting():
			if w.has_meta("ret_box"):
				c = w
		if c:
			break
	if c == null:
		print("RET: no return customer")
		get_tree().quit()
		return
	var p = c.get_meta("ret_box")
	print("RET order=", c.order, " dmg=", p.get_meta("dmg") if p.has_meta("dmg") else "")
	for k in 6:
		yield(get_tree().create_timer(0.5), "timeout")
		print("RET y=", p.global_transform.origin, " sleep=", p.sleeping, " cust=", c.global_transform.origin)
	if OS.get_environment("RET_FLOOR") != "":
		# 0.31: возвратная коробка за стойкой — через взятие в руки и бросок/укладку
		for spot in [Vector3(0.3, 0.6, 0.8), Vector3(-2, 0.6, 1.6), Vector3(3, 0.6, 2.5), Vector3(-5.5, 0.6, 1.0), Vector3(0.3, 1.3, 0.25)]:
			player.global_transform.origin = Vector3(spot.x, 0.05, spot.z - 0.9)
			player.rotation.y = PI
			player.cam.rotation.x = -0.3
			yield(get_tree().create_timer(0.3), "timeout")
			player.grab(p)
			yield(get_tree().create_timer(0.5), "timeout")
			print("RET held=", p.global_transform.origin, " mode=", p.mode, " layer=", p.collision_layer, " mask=", p.collision_mask)
			player.release(false)
			p.global_transform.origin = spot
			p.linear_velocity = Vector3.ZERO
			p.sleeping = false
			for k in 4:
				yield(get_tree().create_timer(0.6), "timeout")
				print("RET floor ", spot, " -> ", p.global_transform.origin, " mode=", p.mode, " mask=", p.collision_mask)
		get_tree().quit()
		return
	player.global_transform.origin = Vector3(c.global_transform.origin.x, 0.05, -1.2)
	player.rotation.y = PI
	player.cam.rotation.x = -0.45
	yield(get_tree().create_timer(1.0), "timeout")
	_save(dir + "/ret_counter.png")
	var q = parcels[0] if parcels[0] != p else parcels[1]
	for x in [-5.6, -5.2, -4.8, -4.4]:
		q.global_transform.origin = Vector3(x, 1.4, -0.15)
		q.linear_velocity = Vector3.ZERO
		q.sleeping = false
		yield(get_tree().create_timer(1.2), "timeout")
		print("RET drop x=", x, " -> ", q.global_transform.origin)
	# кладём коробку в лоток
	p.global_transform.origin = returns.TRAY_POS + Vector3(0, 0.4, 0)
	p.linear_velocity = Vector3.ZERO
	yield(get_tree().create_timer(0.6), "timeout")
	_save(dir + "/ret_stamp.png")
	yield(get_tree().create_timer(1.5), "timeout")
	print("RET money=", money, " box gone=", not is_instance_valid(p))
	get_tree().quit()


func _drink_coffee(_b) -> void:
	extras.drink()


func _up_test() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(2.0), "timeout")
	player.global_transform.origin = Vector3(5.4, 0.05, -1.6)
	player.rotation.y = PI + 0.3
	player.cam.rotation.x = -0.2
	yield(get_tree().create_timer(1.0), "timeout")
	_save(dir + "/up_counter.png")
	_drink_coffee(null)
	print("coffee_t=", player.coffee_t, " belt=", fun.belt_speed())
	Game.bank = 5000
	Game.upgrades = {}
	is_open = false
	_open_laptop(null)
	yield(get_tree().create_timer(1.0), "timeout")
	_save(dir + "/up_shop.png")
	get_tree().quit()


func _read_letter(_b) -> void:
	story.open()


func _story_test() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(2.0), "timeout")
	for d in [2, 19]:
		Game.day = d
		Game.seen_kinds.erase("letter_%d" % d)
		story.on_closed()
		yield(get_tree().create_timer(0.3), "timeout")
		if d == 2:
			player.global_transform.origin = Vector3(0.9, 0.05, -1.0)
			player.rotation.y = PI
			player.cam.rotation.x = -0.5
			yield(get_tree().create_timer(0.5), "timeout")
			_save(dir + "/story_env.png")
		story.open()
		yield(get_tree().create_timer(0.5), "timeout")
		_save(dir + "/story_%d.png" % d)
		story.close()
	get_tree().quit()


# вечер после смены: гуляем, ложимся на раскладушку — утро
func _eveningtest() -> void:
	yield(get_tree().create_timer(1.0), "timeout")
	if Engine.has_meta("evtest"):
		print("after sleep day=", Game.day, " phase=", Game.phase, " open=", is_open)
		get_tree().quit()
		return
	Engine.set_meta("evtest", 1)
	if not is_open:
		_begin_shift()
		yield(get_tree().create_timer(0.5), "timeout")
	var d0: int = Game.day
	_end_shift()
	yield(get_tree().create_timer(0.5), "timeout")
	_stay_evening()
	print("evening=", evening, " hatch_layer=", hatch_wall.collision_layer)
	player.global_transform.origin = Vector3(6.35, 0.05, -1.5)
	player.rotation.y = PI
	Input.action_press("move_forward")
	yield(get_tree().create_timer(2.5), "timeout")
	Input.action_release("move_forward")
	print("evening walk z=", player.global_transform.origin.z, " day0=", d0)
	_sleep(null)


# смена 0: обучение от таблички до мошенника, потом — смена 1
func _tuttest() -> void:
	yield(get_tree().create_timer(1.0), "timeout")
	if Engine.has_meta("tuttest"):
		print("after tut day=", Game.day, " tut_done=", Game.tutorial_done, " bank=", Game.bank, " tasks=", Game.tasks.size(), " clock=", clock_mode())
		get_tree().quit()
		return
	Engine.set_meta("tuttest", 1)
	print("tut start day=", Game.day, " step=", tut_step, " total=", total_customers, " clock=", clock_mode())
	net_open()
	Engine.time_scale = 3.0
	var k := 0
	var steps := []
	while not shift_over and k < 120:
		yield(get_tree().create_timer(1.0), "timeout")
		k += 1
		if not tut_step in steps:
			steps.append(tut_step)
		for c in waiting():
			if c.state != "at_counter":
				continue
			if c.scammer:
				print("scammer at slot ", c.slot, " step=", tut_step)
				var b := Node.new()
				b.set_meta("slot", c.slot)
				_press_kick(b)
				b.free()
			else:
				for p in parcels:
					if is_instance_valid(p) and p.code == c.order and not p.delivered:
						if tut_step == 0:
							tut_step = 1
						if tut_step == 1:
							tut_step = 2
						_deliver(p, c, 0)
						break
	Engine.time_scale = 1.0
	print("steps=", steps, " shift_over=", shift_over, " spawned=", spawned, " money=", money, " stats=", stats)
	print("panel: ", hud_panel_text.text.replace("\n", " | "))
	print("btn0=", end_buttons.get_child(0).text)
	_open_shop()


# ---------------------------------------------------------------- кооп из игры
# хост зовёт друзей прямо из своей игры: пункт закрыт, пауза → «Позвать друзей»
func can_host_coop() -> bool:
	return not Net.active and Game.mode == "career" and not is_open and not shift_over \
		and not Game.is_tut() and not Game.tut_replay


func _open_coop_host() -> void:
	if not can_host_coop():
		_flash(tr("Позвать друзей можно, пока пункт закрыт."), 1.8)
		return
	if coop_host_panel == null:
		_build_coop_host()
	pause_panel.visible = false
	coop_host_panel.visible = true
	coop_host_start.disabled = true
	coop_host_status.text = tr("Создай лобби Steam или игру по IP. Друзья заходят через «Играть с друзьями» в меню или по приглашению Steam.")


func _build_coop_host() -> void:
	coop_host_panel = PanelContainer.new()
	coop_host_panel.theme = UiTheme.make()
	coop_host_panel.rect_position = Vector2(150, 70)
	coop_host_panel.rect_min_size = Vector2(340, 160)
	pause_panel.get_parent().add_child(coop_host_panel)
	var v := VBoxContainer.new()
	coop_host_panel.add_child(v)
	var t := Label.new()
	t.add_font_override("font", font_big)
	t.align = Label.ALIGN_CENTER
	t.text = tr("ПОЗВАТЬ ДРУЗЕЙ (до 4 человек)")
	v.add_child(t)
	var r := HBoxContainer.new()
	r.alignment = BoxContainer.ALIGN_CENTER
	v.add_child(r)
	if Net.has_steam():
		_button(r, tr("Создать лобби"), "_coop_host_steam")
		coop_host_invite = _button(r, tr("Пригласить друга"), "_coop_host_invite")
		coop_host_invite.disabled = true
	_button(r, tr("Хост по IP"), "_coop_host_ip")
	var fs: DynamicFont = font_big.duplicate()
	fs.size = 11
	fs.outline_size = 0
	coop_host_status = Label.new()
	coop_host_status.add_font_override("font", fs)
	coop_host_status.autowrap = true
	coop_host_status.rect_min_size = Vector2(320, 44)
	v.add_child(coop_host_status)
	var b := HBoxContainer.new()
	b.alignment = BoxContainer.ALIGN_CENTER
	v.add_child(b)
	coop_host_start = _button(b, tr("Начать вместе"), "_coop_host_go")
	_button(b, tr("Отмена"), "_coop_host_cancel")
	Net.connect("status", self, "_on_coop_host_status")
	Net.connect("peers_changed", self, "_on_coop_host_peers")
	Net.connect("lobby_ready", self, "_on_coop_host_peers")


func _coop_host_steam() -> void:
	Game.save_game()
	Net.steam_host()


func _coop_host_ip() -> void:
	Game.save_game()
	if Net.active:
		Net.leave()
	if Net.host():
		coop_host_start.disabled = false


func _coop_host_invite() -> void:
	Net.invite()


func _on_coop_host_status(t: String) -> void:
	if coop_host_status and coop_host_panel.visible:
		coop_host_status.text = t + ("\n" + tr("Игроков: %d") % (Net.peers.size() + 1) if Net.active else "")


func _on_coop_host_peers() -> void:
	if coop_host_panel == null or not coop_host_panel.visible:
		return
	if coop_host_invite:
		coop_host_invite.disabled = Net.lobby_id == 0
	coop_host_start.disabled = not (Net.active and Net.is_host)


func _coop_host_go() -> void:
	if not (Net.active and Net.is_host):
		return
	Game.tutorial_done = true
	Game.save_game()
	coop_host_panel.visible = false
	Net.start_shift()  # у всех перезагрузится пункт — закрытый, с нашей раскладкой


func _coop_host_cancel() -> void:
	if Net.active:
		Net.leave()
	coop_host_panel.visible = false
	pause_panel.visible = true


# таблица игроков на Tab (только в коопе)
func _show_players(on: bool) -> void:
	if players_panel == null:
		players_panel = PanelContainer.new()
		players_panel.theme = UiTheme.make()
		players_panel.rect_position = Vector2(190, 60)
		players_panel.rect_min_size = Vector2(260, 60)
		pause_panel.get_parent().add_child(players_panel)
		players_label = Label.new()
		players_label.add_font_override("font", font_big)
		players_panel.add_child(players_label)
	players_panel.visible = on
	if not on:
		return
	var me: String = Settings.look.get("nick", "")
	if me == "":
		me = tr("Игрок")
	var lines := [tr("ИГРОКИ — смена %d") % Game.day, ""]
	lines.append("%s  (%s%s)" % [me, tr("хост") if Net.is_host else tr("гость"), ", " + tr("ты")])
	var n := 1
	for id in avatars:
		n += 1
		var av = avatars[id]
		var nk: String = str(av.get_meta("nick")) if is_instance_valid(av) and av.has_meta("nick") else tr("Игрок %d") % n
		if Settings.streamer:
			nk = tr("Игрок %d") % n
		lines.append("%s  (%s)" % [nk, tr("хост") if id == 1 else tr("гость")])
	players_label.text = PoolStringArray(lines).join("\n")


# хост зовёт друга из своей игры (пауза → кооп), гость заходит из меню по IP
func _coophosttest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.0), "timeout")
	if Engine.has_meta("cht"):
		yield(get_tree().create_timer(4.0), "timeout")
		print("HOST in coop scene: active=", Net.active, " peers=", Net.peers, " avatars=", avatars.size(), " open=", is_open)
		_show_players(true)
		yield(get_tree().create_timer(0.3), "timeout")
		print("TABLE: ", players_label.text.replace("\n", " | "))
		_save(dir + "/coop_tab.png")
		get_tree().quit()
		return
	Engine.set_meta("cht", 1)
	_set_paused(true)
	print("pause coop btn visible=", pause_coop_btn.visible)
	_open_coop_host()
	_coop_host_ip()
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/coop_host_panel.png")
	var k := 0
	while Net.peers.empty() and k < 30:
		yield(get_tree().create_timer(0.5), "timeout")
		k += 1
	print("HOST peers=", Net.peers)
	_coop_host_go()


# склад кусками: где встали стеллажи, видно ли ниши
func _wingtest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.0), "timeout")
	print("WING back=", Game.wh_back(), " l=", Game.wh_left(), " r=", Game.wh_right(), " cap=", Game.shelf_cap(), " shelves=", shelf_units.size())
	for si in shelf_units.size():
		var u: Dictionary = shelf_units[si]
		print("  shelf ", si, " c=", u["c"], " r=", u["r"], " ok=", _shelf_ok(si, u["c"]), " h=", _shelf_half(u["r"]), " bx=", _wh_x(u["c"].z, _shelf_half(u["r"]).y), " back=", _wh_back_z(), " pl=", player.global_transform.origin)
	for v in [["wing_back", Vector3(0, 0.05, -3.0), Vector3(0, 1.2, -9.0)], ["wing_left", Vector3(-3.0, 0.05, -5.5), Vector3(-8.5, 1.0, -6.5)],
			["wing_right", Vector3(3.0, 0.05, -5.5), Vector3(8.5, 1.0, -6.5)]]:
		player.global_transform.origin = v[1]
		_aim_at(v[2], v[1])
		yield(get_tree().create_timer(0.5), "timeout")
		_save(dir + "/" + v[0] + ".png")
	# дойти до ниши
	player.global_transform.origin = Vector3(-5.0, 0.05, -6.0)
	player.rotation.y = PI / 2
	Input.action_press("move_forward")
	yield(get_tree().create_timer(2.0), "timeout")
	Input.action_release("move_forward")
	print("walk into left wing x=", player.global_transform.origin.x)
	get_tree().quit()


func _build_power_meter(root: Control) -> void:
	if not ResourceLoader.exists("res://assets/ui/throw_frame.png"):
		return
	var info := {"slot": [50, 14, 230, 15]}
	var f := File.new()
	if f.open("res://assets/ui/throw_meter.json", File.READ) == OK:
		var d = parse_json(f.get_as_text())
		f.close()
		if typeof(d) == TYPE_DICTIONARY:
			info = d
	var fr: Texture = load("res://assets/ui/throw_frame.png")
	power_meter = Control.new()
	power_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	power_meter.rect_size = fr.get_size() + Vector2(40, 12)
	power_meter.rect_position = Vector2(320 - fr.get_width() / 2.0, 214)
	power_meter.visible = false
	root.add_child(power_meter)
	var sl: Array = info["slot"]
	power_slot = Vector3(sl[0], sl[1] + 10, sl[2])
	var fb := TextureRect.new()
	fb.texture = fr
	fb.rect_position = Vector2(0, 10)
	power_meter.add_child(fb)
	# заливка: картинка во всю прорезь, видна только левая часть (clip)
	var clip := Control.new()
	clip.rect_clip_content = true
	clip.rect_position = Vector2(sl[0], sl[1] + 10)
	clip.rect_size = Vector2(sl[2], sl[3])
	power_meter.add_child(clip)
	var full := TextureRect.new()
	full.texture = load("res://assets/ui/throw_fill.png")
	full.expand = true
	full.stretch_mode = TextureRect.STRETCH_SCALE
	full.rect_size = Vector2(sl[2], sl[3])
	clip.add_child(full)
	power_fill = clip
	power_mark = TextureRect.new()
	power_mark.texture = load("res://assets/ui/throw_marker.png")
	power_mark.rect_position = Vector2(sl[0], 10 + sl[1] - power_mark.texture.get_height() + 4)
	power_mark.rect_size = power_mark.texture.get_size()
	power_meter.add_child(power_mark)
	for n in ["weak", "normal", "strong"]:
		power_icons.append(load("res://assets/ui/throw_%s.png" % n))
	power_icon = TextureRect.new()
	power_icon.rect_position = Vector2(fr.get_width() + 6, 10 + (fr.get_height() - 22) / 2.0)
	power_meter.add_child(power_icon)


func _wait_counter_customer():
	for _k in 240:
		for c in customers:
			if is_instance_valid(c) and c.state == "at_counter" and c.kind != "orc" and c.kind != "ghost" and not c.scammer:
				return c
		if _k % 12 == 11:
			_spawn_customer()
		yield(get_tree().create_timer(0.25), "timeout")
	return null


func _throw_at(c, power: float, dy: float) -> void:
	var b = null
	for q in parcels:
		if is_instance_valid(q) and not q.held and not q.delivered and q.code != c.order:
			b = q
			break
	if b == null:
		print("THROW no parcel")
		return
	var tgt: Vector3 = c.global_transform.origin + Vector3(0, c.base_y * dy, 0)
	var from := tgt + Vector3(0, 0.1, -lerp(0.7, 1.6, power))
	b.mode = RigidBody.MODE_RIGID
	b.global_transform.origin = from
	b.thrown = true
	b.hit_done = false
	b.set_meta("power", power)
	b.linear_velocity = (tgt - from).normalized() * lerp(player.THROW_MIN, player.THROW_MAX, power)


func _throwtest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(5.0), "timeout")
	player.global_transform.origin = Vector3(0, 0.05, -0.6)
	player.rotation.y = PI
	player.cam.rotation.x = -0.05
	var c = yield(_wait_counter_customer(), "completed")
	if c == null:
		print("THROW no customer")
		return
	print("THROW strong at ", c.kind, " base_y=", c.base_y)
	_throw_at(c, 0.9, 1.8)
	yield(get_tree().create_timer(0.25), "timeout")
	_save(dir + "/throw_strong.png")
	yield(get_tree().create_timer(0.4), "timeout")
	print("THROW strong result state=", c.state if is_instance_valid(c) else "freed", " money=", money)
	c = yield(_wait_counter_customer(), "completed")
	if c == null:
		for q in customers:
			if is_instance_valid(q):
				print("  cust ", q.kind, " ", q.state, " scam=", q.scammer)
		print("THROW no 2nd customer open=", is_open, " over=", shift_over)
		return
	c.patience = c.max_patience
	print("THROW weak (chest) at ", c.kind)
	_throw_at(c, 0.2, 1.2)
	yield(get_tree().create_timer(0.6), "timeout")
	print("THROW weak1 hits=", c.hit_count, " state=", c.state)
	_save(dir + "/throw_weak1.png")
	_throw_at(c, 0.2, 1.9)
	yield(get_tree().create_timer(0.6), "timeout")
	print("THROW weak2 hits=", c.hit_count, " state=", c.state)
	fun.bump()
	yield(get_tree().create_timer(0.1), "timeout")
	_save(dir + "/throw_bump.png")
	get_tree().quit()


func _admintest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(3.0), "timeout")
	var b0: int = Game.bank
	admin.toggle()
	yield(get_tree().create_timer(0.3), "timeout")
	_save(dir + "/admin.png")
	admin._money(500)
	admin._tokens()
	print("ADMIN bank ", b0, " -> ", Game.bank, " tokens=", Game.tokens, " records_ok=", Game.records_ok())
	admin._close()
	print("ADMIN paused after close=", get_tree().paused)
	get_tree().quit()


func _powertest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	for v in [0.2, 0.6, 0.95]:
		player.charging = true
		player.charge = v
		yield(get_tree().create_timer(0.3), "timeout")
		_save(dir + "/power_%d.png" % int(v * 100))
	player.charging = false
	get_tree().quit()


# кооп: у хоста и гостя разные моды, меняющие игру, — предупреждаем обоих
remote func net_mods(list: Array) -> void:
	if not Net.is_host:
		return
	var mine: Array = Mods.signature()
	if list != mine:
		var id := get_tree().get_rpc_sender_id()
		rpc_id(id, "net_mods_warn", mine)
		_flash(tr("У напарника другие моды: возможны рассинхроны."), 4.0)


remote func net_mods_warn(host_list: Array) -> void:
	var t := tr("У хоста другие моды: возможны рассинхроны.")
	if not host_list.empty():
		t += "\n" + PoolStringArray(host_list).join(", ")
	_flash(t, 5.0)


func _coffeetest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	_aim_at(Vector3(5.35, 1.1, -0.15), Vector3(3.5, 0.05, -1.6))
	_set_hatch(true)
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/coffee1.png")
	_aim_at(Vector3(-5.2, 1.0, -0.15), Vector3(-3.6, 0.05, -1.6))
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/left1.png")
	_aim_at(Vector3(5.35, 1.1, -0.15), Vector3(4.5, 0.05, 1.5))
	yield(get_tree().create_timer(0.5), "timeout")
	_save(dir + "/coffee2.png")
	get_tree().quit()


func _boomboxtest() -> void:
	var dir := OS.get_environment("SHOT_DIR")
	yield(get_tree().create_timer(1.5), "timeout")
	var bb = Mods.get_node_or_null("mod_boombox")
	print("BB mod=", bb != null, " affects=", Mods.affects_play(), " records_ok=", Game.records_ok(), " active=", Mods.active().size())
	if bb == null:
		get_tree().quit()
		return
	if bb.prop == null:
		bb._on_level(self)  # запуск сразу с main.tscn: мод стартовал позже сигнала
	print("BB tracks=", bb.tracks.size(), " prop=", bb.prop != null)
	var o: Vector3 = bb.prop.global_transform.origin
	print("BB at ", o, " root ", bb.prop.get_parent().global_transform.origin)
	for fr in [Vector3(o.x + 1.0, 0.0, -1.7), Vector3(o.x, 0.0, o.z - 1.2), Vector3(o.x, 0.0, o.z + 1.2), Vector3(o.x + 1.5, 0.0, o.z)]:
		_aim_at(o, fr)
		yield(get_tree(), "physics_frame")
		yield(get_tree(), "physics_frame")
		var th = player.looked_thing()
		var hit = player.ray.get_collider() if player.ray.is_colliding() else null
		print("BB from ", fr, " look=", th.get_meta("look") if th else "-", " hit=", hit, " ", hit.get_parent().name if hit else "", " pt=", player.ray.get_collision_point() if hit else Vector3())
	_aim_at(o, Vector3(o.x + 1.0, 0.0, -1.7))
	yield(get_tree(), "physics_frame")
	yield(get_tree(), "physics_frame")
	print("BB phase=", Game.phase, " ui_block=", ui_block, " mouse=", Input.get_mouse_mode())
	var ev := InputEventKey.new()
	ev.physical_scancode = int(Settings.keys["interact"])
	ev.scancode = ev.physical_scancode
	ev.pressed = true
	get_tree().input_event(ev)
	yield(get_tree(), "idle_frame")
	var ev2 := ev.duplicate()
	ev2.pressed = false
	get_tree().input_event(ev2)
	yield(get_tree().create_timer(0.3), "timeout")
	print("BB after E key: cur=", bb.cur_name)
	if bb.cur_name == "":
		player.press_thing()
	yield(get_tree().create_timer(1.0), "timeout")
	print("BB playing=", bb.player.playing, " pos=", bb.player.get_playback_position(), " bus=", bb.player.bus, " vol=", bb.player.volume_db, " stream=", bb.player.stream, " len=", bb.player.stream.get_length() if bb.player.stream else -1.0, " cur=", bb.cur_name, " music_muted=", AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	_save(dir + "/boombox_on.png")
	bb._press(null)
	yield(get_tree().create_timer(0.3), "timeout")
	print("BB after stop playing=", bb.player.playing)
	get_tree().quit()


func _bbcooptest() -> void:
	yield(get_tree().create_timer(4.0), "timeout")
	var bb = Mods.get_node_or_null("mod_boombox")
	if bb == null:
		print("BBCOOP no mod")
		return
	if Net.is_host:
		print("BBCOOP host press, tracks=", bb.tracks.size())
		bb._press(null)
		yield(get_tree().create_timer(12.0), "timeout")
		get_tree().quit()
	else:
		print("BBCOOP guest tracks=", bb.tracks.size())
		yield(get_tree().create_timer(8.0), "timeout")
		print("BBCOOP guest playing=", bb.player.playing, " cur=", bb.cur_name)
		get_tree().quit()


func _rare_coop_test() -> void:
	# кооп-проверка редких событий: хост открывает пункт, событие из --rare= стартует через 3 с
	var tag := "HOST" if Net.is_host else "CLIENT"
	if Net.is_host:
		yield(get_tree().create_timer(3.0), "timeout")
		if not is_open:
			_flip_sign(null)
	var n := int(OS.get_environment("RN")) if OS.get_environment("RN") != "" else 9
	for k in n:
		yield(get_tree().create_timer(1.5), "timeout")
		var rp := []
		for r in rare.rats:
			if is_instance_valid(r[0]):
				rp.append(r[0].global_transform.origin.snapped(Vector3(0.1, 0.1, 0.1)))
		var pp := []
		for q in rare.puddles:
			pp.append(q[1])
		var mm := 0
		for p in parcels:
			if is_instance_valid(p) and p.box_type == "mimic":
				mm += 1
		print("%s t=%d open=%s ev=%s left=%.1f rats=%s puddles=%s insp=%s mimics=%d icon=%s" % [tag, k, is_open, rare.event, rare.left, rp, pp,
			rare.insp != null and is_instance_valid(rare.insp), mm, rare.icon != null and is_instance_valid(rare.icon)])
	get_tree().quit()


func _cage_test29() -> void:
	yield(get_tree().create_timer(2.0), "timeout")
	var cpos: Vector3 = cage_root.global_transform.origin
	var cp = parcels[0]
	cp.global_transform.origin = cpos + Vector3(0, 0.3, 0)
	cp.linear_velocity = Vector3.ZERO
	yield(get_tree().create_timer(1.2), "timeout")
	print("CAGE inside0=", cp in cage_area.get_overlapping_bodies(), " p=", cp.global_transform.origin)
	player.global_transform.origin = cpos + Vector3(1.2, 0.05, 0.0)
	player.look_at(cpos + Vector3(0, 0.05, 0), Vector3.UP)
	player.rotation.x = 0
	player.rotation.z = 0
	player.cam.rotation.x = -0.88
	yield(get_tree().create_timer(0.5), "timeout")
	var hit = player.ray.get_collider() if player.ray.is_colliding() else null
	print("CAGE looked parcel=", player.looked_parcel() == cp, " hit=", hit, " par=", hit.get_parent().name if hit else "", " at=", hit.global_transform.origin if hit else "", " layer=", hit.collision_layer if hit else 0, " pt=", player.ray.get_collision_point())
	_save(OS.get_environment("SHOT_DIR") + "/cage29.png")
	player.grab(cp)
	yield(get_tree().create_timer(0.3), "timeout")
	print("CAGE held=", cp.held)
	player.release(false)
	yield(get_tree().create_timer(1.5), "timeout")
	print("CAGE put back inside=", cp in cage_area.get_overlapping_bodies(), " p=", cp.global_transform.origin)
	get_tree().quit()


# 0.30: проверка, что все окна влезают в экран (WIN=ШxВ, LANG через --lang=)
func _ui_over(tag: String) -> void:
	var vr: Rect2 = get_viewport().get_visible_rect()
	var bad := 0
	for n in _ui_walk(get_tree().root, []):
		var r: Rect2 = n.get_global_rect()
		var sc: Vector2 = n.get_global_transform().get_scale()
		r.size *= sc
		if r.size.x > 2500 or r.size.y > 2500 or r.size.x < 2 or r.size.y < 2:
			continue
		if n is Label and n.clip_text and n.text != "":
			var fnt: Font = n.get_font("font")
			var w: float = 0.0
			for ln in n.text.split("\n"):
				w = max(w, fnt.get_string_size(ln).x)
			if w > n.rect_size.x + 1:
				bad += 1
				if bad <= 30:
					print("UICLIP ", tag, " w=", int(w), "/", int(n.rect_size.x), " '", n.text.substr(0, 60).replace("\n", " | "), "'")
		if "Fun" in str(n.get_path()):
			continue
		if r.position.x < vr.position.x - 1 or r.position.y < vr.position.y - 1 or r.end.x > vr.end.x + 1 or r.end.y > vr.end.y + 1:
			bad += 1
			if bad <= 30:
				var tx := ""
				if n.get("text") != null:
					tx = str(n.text).substr(0, 40)
				print("UIOVER ", tag, " ", n.get_class(), " ", r, " '", tx, "' ", n.get_path())
	print("UICHECK ", tag, " vp=", vr.size, " over=", bad)


func _ui_walk(n: Node, out: Array) -> Array:
	for c in n.get_children():
		if c is CanvasItem and not c.is_visible_in_tree():
			continue
		if c is Control:
			out.append(c)
			if c.rect_clip_content or c is ScrollContainer:
				continue
		_ui_walk(c, out)
	return out


func _ui_check() -> void:
	if OS.get_environment("FS") != "":
		var wh2: PoolStringArray = OS.get_environment("FS").split("x")
		Settings.fullscreen = true
		Settings.sharp = true
		Settings.res = Vector2(int(wh2[0]), int(wh2[1]))
		Settings.apply()
		yield(get_tree().create_timer(1.0), "timeout")
		OS.window_size = OS.get_screen_size()
		yield(get_tree().create_timer(1.0), "timeout")
		print("FSCHECK screen=", OS.get_screen_size(), " win=", OS.window_size, " vp=", get_viewport().size, " vis=", get_viewport().get_visible_rect().size)
		_open_laptop(null)
		yield(get_tree().create_timer(0.5), "timeout")
		_ui_over("fs_shop")
		_save(OS.get_environment("SHOT_DIR") + "/fs_shop.png")
		Settings.fullscreen = false
		Settings.res = Vector2.ZERO
		Settings.save_cfg()
		get_tree().quit()
		return
	if OS.get_environment("WIN") != "":
		var wh: PoolStringArray = OS.get_environment("WIN").split("x")
		OS.window_size = Vector2(int(wh[0]), int(wh[1]))
	yield(get_tree().create_timer(3.0), "timeout")
	_ui_over("hud")
	if "--crack" in OS.get_cmdline_args():
		var cp = parcels[0]
		cp.mode = RigidBody.MODE_KINEMATIC
		cp.global_transform.origin = player.global_transform.origin + Vector3(0, 1.0, -0.9).rotated(Vector3.UP, player.rotation.y)
		cp.cracks = 2
		cp._add_crack()
		cp._add_crack()
		player.cam.rotation.x = -0.4
		yield(get_tree().create_timer(0.5), "timeout")
		_save(OS.get_environment("SHOT_DIR") + "/crack.png")
		get_tree().quit()
		return
	if OS.get_environment("ENDSHOT") != "":
		Game.day = int(OS.get_environment("ENDSHOT"))
		Game.last_reviews = ["★★★★★ Дракончик: «Даже огнём дышать не пришлось! Пять звёздочек!»", "★☆☆☆☆ Призрак: «Тут что-то взорвалось. Я и так мёртвый, но всё равно испугался.»", "★★★★★ Гоблин: «Всё быстро, ничего не украли. Даже обидно. Пять!»", "★★☆☆☆ Гном: «Коробка меня укусила. Сказали, это мимик. Мне от этого не легче.»"]
		money = 40
		_end_shift()
		yield(get_tree().create_timer(1.0), "timeout")
		_ui_over("endshift")
		_save(OS.get_environment("SHOT_DIR") + "/ui_end.png")
		print("ENDPANEL pos=", hud_panel.rect_global_position, " size=", hud_panel.rect_size, " scale=", hud_panel.rect_scale)
		get_tree().quit()
		return
	Game.last_reviews = ["★★★★★ Дракончик: «Даже огнём дышать не пришлось! Пять звёздочек!»", "★☆☆☆☆ Призрак: «Тут что-то взорвалось. Я и так мёртвый, но всё равно испугался.»", "★★★★★ Гоблин: «Всё быстро, ничего не украли. Даже обидно. Пять!»", "★★☆☆☆ Гном: «Коробка меня укусила. Сказали, это мимик. Мне от этого не легче.»"]
	_read_board(null)
	yield(get_tree().create_timer(0.8), "timeout")
	_ui_over("board")
	_save(OS.get_environment("SHOT_DIR") + "/ui_board.png")
	hud_panel.visible = false
	if not is_open:
		_open_laptop(null)
		yield(get_tree().create_timer(0.5), "timeout")
		_ui_over("shop")
		_save(OS.get_environment("SHOT_DIR") + "/ui_shop.png")
		for t in ["decor"]:
			shop_tab = t
			_refresh_shop()
			yield(get_tree().create_timer(0.3), "timeout")
			_ui_over("shop_" + t)
		shop_panel.visible = false
	_set_paused(true)
	yield(get_tree().create_timer(0.5), "timeout")
	_ui_over("pause")
	_open_settings()
	yield(get_tree().create_timer(0.5), "timeout")
	_ui_over("settings")
	for n in pause_panel.get_parent().get_children():
		if n.has_method("_open_keys"):
			n._open_keys()
			yield(get_tree().create_timer(0.5), "timeout")
			_ui_over("keys")
			_save(OS.get_environment("SHOT_DIR") + "/ui_keys.png")
			n.queue_free()
	_set_paused(false)
	yield(get_tree().create_timer(0.3), "timeout")
	_open_mirror(null)
	yield(get_tree().create_timer(0.8), "timeout")
	_ui_over("mirror")
	get_tree().quit()


func _order_test() -> void:
	yield(get_tree().create_timer(2.0), "timeout")
	if not is_open:
		_flip_sign(null)
	for k in 12:
		yield(get_tree().create_timer(2.0), "timeout")
		var st := []
		for c in customers:
			if is_instance_valid(c):
				st.append(c.state)
		print("ORDER t=", k, " states=", st, " hud='", hud_order.text, "' vis=", hud_order.is_visible_in_tree())
		if hud_order.text != "":
			player.global_transform.origin = Vector3(0, 0.05, -4.0)
			_heard_t = 0.0
			yield(get_tree().create_timer(0.6), "timeout")
			print("ORDER far hud='", hud_order.text, "'")
			player.global_transform.origin = Vector3(0, 0.05, -0.6)
			yield(get_tree().create_timer(0.6), "timeout")
			print("ORDER near hud='", hud_order.text, "'")
			break
	get_tree().quit()


func _counter_test() -> void:
	yield(get_tree().create_timer(1.5), "timeout")
	var p = null
	for q in parcels:
		if is_instance_valid(q) and q.box_type == "normal":
			p = q
			break
	player.grab(p)
	for z in [-3.2, -2.2, -1.6, -1.2, -0.9]:
		_aim_at(Vector3(-1.0, 0.98, 0.0), Vector3(-1.0, 0.05, z))
		yield(get_tree().create_timer(0.3), "timeout")
		print("COUNTER z=", z, " spot=", player.place_spot(p), " far=", player.far_counter)
	_aim_at(Vector3(-1.0, 0.98, 0.0), Vector3(-1.0, 0.05, -2.2))
	yield(get_tree().create_timer(0.4), "timeout")
	_save(OS.get_environment("SHOT_DIR") + "/counter_far.png")
	get_tree().quit()


func _flow_test() -> void:
	# 0.32.4: поток клиентов до 21:00 — сколько пришло по часам и хватает ли посылок
	yield(get_tree().create_timer(1.0), "timeout")
	if not is_open:
		net_open()
	Engine.time_scale = 6.0
	var last_h := -1
	while not shift_over:
		yield(get_tree().create_timer(0.5), "timeout")
		var h := int(9 + 12 * shift_t / SHIFT_SEC)
		if h != last_h:
			last_h = h
			var free_n := 0
			for p in parcels:
				if is_instance_valid(p) and not p.delivered:
					free_n += 1
			print("FLOW ", h, ":00 spawned=", spawned, " here=", customers.size(), " queue=", queue.size(), " parcels=", free_n, " incoming=", incoming.size(), " gap=", stepify(_spawn_gap_now(), 0.1))
		# никто не обслуживает — уходят злыми; чтобы не уволили в хардкоре, не трогаем
	print("FLOW END day=", Game.day, " spawned=", spawned, " total=", total_customers)
	Engine.time_scale = 1.0
	get_tree().quit()


func _shelf_coop_test() -> void:
	# 0.32.3: гость берёт коробку и ставит на полку по E — хост должен поставить её туда же
	if not net_client():
		print("SC host main ready active=", Net.active, " host=", Net.is_host, " path=", get_path())
		yield(get_tree().create_timer(3.0), "timeout")
		if not is_open:
			net_open()
		print("SC host open=", is_open, " parcels=", parcels.size())
		yield(get_tree().create_timer(22.0), "timeout")
		get_tree().quit()
		return
	yield(get_tree().create_timer(7.0), "timeout")
	var p = null
	for q in parcels:
		if is_instance_valid(q) and not q.held and not q.delivered and not q.duo and q.box_type in ["normal", "heavy", "fragile"]:
			p = q
			break
	print("SC client parcels=", parcels.size(), " pick=", p.code if p else "none")
	if p == null:
		get_tree().quit()
		return
	print("SC peer=", get_tree().network_peer != null, " status=", get_tree().network_peer.get_connection_status() if get_tree().network_peer else -1, " path=", get_path())
	rpc_id(1, "net_req_grab", p.code)
	yield(get_tree().create_timer(1.0), "timeout")
	print("SC holding=", player.stack.size())
	var sh: Dictionary = shelves[shelves.size() - 1]
	var tgt: Vector3 = sh["pos"] + Vector3(0.3, 0.9 + 0.1, 0)
	_aim_at(tgt, sh["pos"] + Vector3(0.3, 0.05, 1.3))
	yield(get_tree().create_timer(0.5), "timeout")
	print("SC spot=", player.place_spot(p))
	player.release(false)
	yield(get_tree().create_timer(2.5), "timeout")
	print("SC after: pos=", p.global_transform.origin, " shelf_at=", _shelf_at(p.global_transform.origin), " target shelf=", shelves.size() - 1, " held=", p.held)
	yield(get_tree().create_timer(2.0), "timeout")
	print("SC stack=", player.stack.size())
	get_tree().quit()


func _paint_test() -> void:
	yield(get_tree().create_timer(1.0), "timeout")
	if not Game.has_meta("pt"):
		Game.set_meta("pt", 1)
		for id in Game.UPGRADES:
			Game.upgrades[id] = int(Game.UPGRADES[id][2])
		for id in Career.DECOR:
			Game.decor[id] = true
		get_tree().reload_current_scene()
		return
	_aim_at(Vector3(1.5, 0.98, 0.0), Vector3(-1.0, 0.05, -1.6))
	yield(get_tree().create_timer(0.5), "timeout")
	_save(OS.get_environment("SHOT_DIR") + "/gold.png")
	if golem and helper:
		golem_rest = 0.0
		_aim_at(Vector3(4.0, 1.0, 0.0), Vector3(-2.0, 0.05, -2.5))
		helper.translation = Vector3(-1.0, 0, -1.5)
		_golem_catch_helper()
		for i in 24:
			yield(get_tree().create_timer(0.1), "timeout")
			print("GOLEM ", golem.translation, " y=", golem.sprite.translation.y)
			if abs(golem.translation.z) < 0.15:
				_save(OS.get_environment("SHOT_DIR") + "/golem_hop%d.png" % i)
	print("PT open=", is_open, " letters=", Game.letters_on(), " paints=", Game.lvl("paints"), " shelves=", shelves.size())
	var sh: Dictionary = shelves[0]
	var tgt: Vector3 = sh["pos"] + Vector3(0, 2.62, 0.36)
	for dist in [1.0, 1.6, 2.2]:
		_aim_at(tgt, sh["pos"] + Vector3(0, 0.05, 0.36 + dist))
		yield(get_tree().create_timer(0.3), "timeout")
		var c = player.looked_thing()
		print("PT dist=", dist, " looked=", c.get_meta("look") if c else "none", " collider=", player.ray.get_collider())
		if dist == 1.6:
			_save(OS.get_environment("SHOT_DIR") + "/paint_look.png")
			if c and c.has_meta("press"):
				var was: bool = is_open
				is_open = false
				player.press_thing()
				player.press_thing()
				is_open = was
				print("PT colors=", Game.letter_colors)
				yield(get_tree().create_timer(0.3), "timeout")
				_save(OS.get_environment("SHOT_DIR") + "/paint_after.png")
	get_tree().quit()


func _quota_test() -> void:
	yield(get_tree().create_timer(1.0), "timeout")
	Game.upgrades = {"shelf": 2, "golem": 1}
	if OS.get_environment("NOUP") != "":
		Game.upgrades = {}
		Game.decor = {"plant": true, "vinyl": true}
	Game.slot = 5
	for case in [[3, 100, 80], [3, 100, 30], [6, 0, 50], [9, 0, 10], [12, 600, 300]]:
		if case[0] == 9:
			Game.day = 8
			Game.save_game()
			Game.save_checkpoint()
		Game.day = case[0]
		Game.bank = case[1]
		money = case[2]
		print("QUOTA day=", Game.day, " line='", _quota_line(), "'")
		var t := _settle_quota()
		if t == "FIRED":
			print("QUOTA FIRED day now=", Game.day, " miss=", Game.quota_miss, " debt=", Game.quota_debt, " hardcore=", Game.hardcore, " panel=", hud_panel_text.text.replace("\n", " | "))
			for b in end_buttons.get_children():
				if b is Button and b.visible:
					print("QUOTA button: ", b.text)
			break
		print("QUOTA -> bank=", Game.bank, " money=", money, " debt=", Game.quota_debt, " miss=", Game.quota_miss, " tokens=", Game.tokens, " up=", Game.upgrades, "\n  ", t.replace("\n", " | "))
	for d in [1, 2, 3, 5, 10, 20, 30]:
		Game.day = d
		var arr := []
		for sl in 5:
			Game.slot = sl + 1
			arr.append(Game.customers_total())
		print("CUST day=", d, " ", arr)
	get_tree().quit()
