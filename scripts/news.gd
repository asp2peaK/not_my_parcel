extends Reference
# Кнопка «Новости» в меню: последние обновления на русском и английском.
# Новая версия — добавь запись в начало списка (не больше 5 штук показываем).

const NEWS := [
	["0.31.1", "Доска позора на стене",
		"- Доска позора теперь висит на стене рядом с доской объявлений, и в одиночной игре тоже: лучший работник со звездой и растяпа с коробкой в колпаке.\n- Карточки перед сменой получили картинки.\n- Фермер, бабка-травница и пастушка шагают обеими ногами.\n- Не заплатил дань третий раз подряд: конец игры, карьера заново.",
		"Wall of shame on the wall",
		"- The wall of shame now hangs next to the notice board, in solo too: the best worker gets a star, the butterfingers gets a box with a dunce cap.\n- Shift cards got pictures.\n- The farmer, the herbalist granny and the shepherd girl walk with both legs now.\n- Missing the tribute three times in a row ends the game, the career starts over."],
	["0.31", "Дань дракону и карточки смены",
		"- Каждые 3 смены дракон Златочешуй забирает дань. Сумма на доске объявлений. Не хватило: долг с надбавкой, а второй раз подряд дракон забирает уровень улучшения. В хардкоре — увольнение.\n- Перед сменой (со 2-й) выбираешь 1 карточку из 3: Аншлаг, Тихая смена, Без подсказок, День мошенников, Хрупкий день, Ночная поставка, Щедрый дракон, Тишина.\n- Клиентов каждый день больше и их число немного случайное, без потолка.\n- Деньги идут медленнее: за посылку меньше, улучшения и декор дороже.\n- У некоторых клиентов есть характер: торопыга, болтун, скряга, растяпа (растяпа забыл номер, смотри чек).\n- Мошенником может оказаться любой обычный клиент, но оборотни, гоблины и воры чаще. В первую смену приходят только деревенские.\n- Номер заказа в углу видно, только когда клиент назвал его у стойки или ты посмотрел чек. В коопе хватает одного из вас.\n- Крысы вылезают из норы в стене. Упал в луже — как от коробки в коопе.",
		"Dragon tribute and shift cards",
		"- Every 3 shifts the dragon Goldscale takes a tribute. The amount is on the notice board. Short: the debt grows with interest, and the second miss in a row costs an upgrade level. In hardcore you're fired.\n- Before a shift (from shift 2) you pick 1 of 3 cards: Full House, Calm Shift, No Hints, Scammer Day, Fragile Day, Night Delivery, Generous Dragon, Silence.\n- More customers every day, and the count is a bit random, with no cap.\n- Money comes slower: parcels pay less, upgrades and decor cost more.\n- Some customers have a personality: in a hurry, chatterbox, penny-pincher, scatterbrain (the scatterbrain forgot the number, check the receipt).\n- Any ordinary customer can be a scammer, werewolves, goblins and thieves more often. Shift 1 only gets village folk.\n- The order number in the corner shows only after the customer says it at the counter or you look at the receipt. In co-op one of you is enough.\n- Rats come out of a hole in the wall. Slipping in a puddle knocks you down like a box hit in co-op."],
	["0.30", "Окна под любой экран",
		"- Все окна игры сами уменьшаются, если не влезают в экран (доска объявлений, зеркало, окна модов и любые другие).\n- На весь экран выбор разрешения теперь работает: это чёткость картинки (меньше — быстрее).\n- В магазине длинные описания переносятся на новую строку, а не обрезаются. Кнопки «Сохранить и в меню» в магазине больше нет.\n- Раскладушка утром больше не выкидывает в меню: прилёг и сохранился. Выйти можно через ESC.\n- Звонок на стойке снова зовёт следующего клиента раньше расписания.\n- Таблички с буквами больше не красят стеллажи сами: цвет только от «Красок», какой выберешь.\n- Треснувшая хрупкая посылка покрывается трещинами, их видно (и в коопе).\n- Коробки на полки и стойку можно ставить с большего расстояния.\n- Письма владельца приходят и в коопе.\n- Подсказка возвратов: лоток справа на стойке. Новости на немецком и испанском.",
		"Windows fit any screen",
		"- Every window in the game now shrinks itself if it doesn't fit the screen (notice board, mirror, mod windows and any others).\n- In fullscreen the resolution setting works now: it sets how sharp the picture is (lower is faster).\n- Long shop descriptions wrap to a new line instead of being cut off. The «Save and to menu» button is gone from the shop.\n- The cot no longer kicks you to the menu in the morning: you lie down and the game saves. Quit with ESC.\n- The desk bell calls the next customer early again.\n- Letter signs no longer paint the shelves on their own: colors come only from «Paints», the ones you choose.\n- A cracked fragile parcel gets visible cracks (in co-op too).\n- You can put boxes on shelves and the counter from further away.\n- The owner's letters arrive in co-op too.\n- Returns tip: the tray is on the right of the counter. News in German and Spanish."],
	["0.29", "Гоблин-сортировщик, телепорт и титры",
		"- Редкие события смены (инспектор, крысы, потоп, мимик, VIP) теперь бывают и в коопе, у всех одинаково.\n- Гоблин-помощник сам раскладывает посылки с ленты по полкам (по буквам, если куплены таблички). Иногда пакостит: кладёт не на ту букву или тащит коробку. Кликни по нему — бросит, а голем ловит воришку.\n- Уровни: гоблин раз в 20/15/12/10/7/5 с, голем после поимки спит 3:00…1:00 (и правда спит), камера раскрывает 1–3 мошенников за смену, подсветка 3–5 раз за смену.\n- Новая посылка-телепорт: берёшь в руки — сбегает на случайную полку.\n- Блэкаут намного темнее: без фонарика почти ничего не видно.\n- В очереди терпение тает чуть быстрее, у окна часть возвращается (у каждого клиента по-своему).\n- Крутые фартуки (парча, джинса, кожа, камуфляж, галактика, пламя, драконья чешуя, бархат) и цвета узоров за монетки.\n- Новый декор: бочка с яблоками, торшер, кресло, книжный шкаф. Кот в шляпе спит и мурчит в шляпе. Новый значок табличек с буквами.\n- Титры после победы над боссом, потом можно играть дальше.\n- Исправлено: клетка снова принимает и отдаёт посылки, позолота видна при открытой калитке, в зеркале видно обе коробки, винил только на полу, цветок можно ставить на стойку.",
		"Goblin sorter, teleport and credits",
		"- Rare shift events (inspector, rats, flood, mimic, VIP) now happen in co-op too, the same for everyone.\n- The goblin helper sorts parcels from the belt onto shelves (by letter if you bought letter signs). Sometimes he causes mischief: wrong letter or stealing a box. Click him and he drops it, and the golem catches the thief.\n- Levels: goblin every 20/15/12/10/7/5 s, golem sleeps 3:00…1:00 after a catch (and actually sleeps), camera exposes 1-3 scammers per shift, highlight 3-5 times per shift.\n- New teleport parcel: pick it up and it escapes to a random shelf.\n- Blackout is much darker: you can barely see without the flashlight.\n- Patience drains a bit faster in the queue, and some of it comes back at the window (different for each customer).\n- Cool aprons (brocade, denim, leather, camo, galaxy, flames, dragon scales, velvet) and pattern colors for coins.\n- New decor: apple barrel, floor lamp, armchair, bookcase. The cat in the hat sleeps and purrs with its hat on. New letter signs icon.\n- End credits after beating the boss, then you can keep playing.\n- Fixed: the cage takes and gives parcels again, gilding shows with the hatch open, the mirror shows both boxes, vinyl only on the floor, the plant can go on the counter."],
	["0.28.5", "Сейф снова переставляется",
		"- Сейф опять можно взять и переставить, пока пункт закрыт: наведись на корпус (не на колёсики) и жми ЛКМ/E.\n- По умолчанию сейф стоит глубже у правой стены, под доской объявлений, и не перекрывает проход у стойки (если ты его уже переставлял, он останется на твоём месте).",
		"The safe moves again",
		"- You can pick up and move the safe again while closed: aim at the body (not the wheels) and press LMB/E.\n- By default the safe now stands further back by the right wall, under the notice board, and doesn't block the way along the counter (if you already moved it, it stays where you put it)."],
	["0.28.4", "Зеркало влезает в окно",
		"- Окно зеркала само уменьшается, если не влезает в окно игры: кнопки «Купить», «Подгонка» и «Готово» всегда видно.",
		"Mirror fits the window",
		"- The mirror window shrinks itself if it doesn't fit the game window: «Buy», «Fit» and «Done» are always visible."],
	["0.28.3", "Мошенники заметнее",
		"- На чеке теперь видно и номер на чеке, и номер, который назвал клиент. Липовый номер сразу бросается в глаза, если они не совпадают.",
		"Easier to spot scammers",
		"- The receipt now shows both the number on it and the number the customer asked for. A fake number stands out when they don't match."],
	["0.28.2", "Папка на английском",
		"- Папка игры в AppData теперь называется NotMyParcel. Сохранения, настройки, моды и подгонка один раз переносятся из старой папки punkt_vydachi, её потом можно удалить.",
		"English folder name",
		"- The game folder in AppData is now called NotMyParcel. Saves, settings, mods and fit are copied once from the old punkt_vydachi folder, you can delete it afterwards."],
	["0.28.1", "Крылья",
		"- В строке «Спина» появились крылья: летучей мыши, феи, дракона и ангела. Подгоняются кнопкой «Подгонка», как рюкзаки.",
		"Wings",
		"- The «Back» row now has wings: bat, fairy, dragon and angel. Fit them with the «Fit» button like backpacks."],
	["0.28", "Рюкзаки, питомцы и эмоции",
		"- Эмоции на клавишах 1–8: лайк, злость, смех, вопрос, сердце, восклицание, грусть и сон. Всплывают над головой, в коопе их видят напарники.\n- В зеркале новые строки «Спина» и «Питомец»: почтовая сумка (бесплатно), походный рюкзак, рюкзак-зайка, ящик за спиной; почтовая крыса, ворон, дракончик и слизень на плече. Покупаются за монеты, как шапки.\n- Узоры фартука: клетка, полоски, горошек, звёздочки, зигзаг и сердечки.\n- Кнопка «Подгонка» в зеркале теперь двигает и рюкзак, и питомца, не только шапку и очки.",
		"Backpacks, pets and emotes",
		"- Emotes on keys 1-8: thumbs up, angry, laugh, question, heart, exclamation, sad and sleepy. They pop up above your head, partners see them in co-op.\n- New mirror rows «Back» and «Pet»: a mail bag (free), a hiking backpack, a bunny backpack, a crate on your back; a postal rat, a crow, a baby dragon and a slime on your shoulder. Bought with coins like hats.\n- Apron patterns: checks, stripes, dots, stars, zigzag and hearts.\n- The «Fit» button in the mirror now moves the backpack and the pet too, not just the hat and glasses."],
	["0.27", "Наплыв и бумбокс",
		"- Поздние смены плотнее: к 30-й около сорока клиентов, а с 6-й смены бывают наплывы, когда несколько приходят подряд.\n- Бумбокс играет .wav любого вида (24 и 32 бита, float), .mp3 и .ogg Vorbis, а про неподходящий файл пишет, что с ним не так. B — предыдущий трек, + и − рядом с бумбоксом — громкость. Он больше не стоит на лотке возвратов.\n- Музыка бумбокса замолкает, когда выходишь в меню (и когда хост закрыл игру).\n- В коопе напарники видят, что ты примеряешь у зеркала, и сразу видят обновки.\n- Кофемашина больше не висит в воздухе, когда откидная доска поднята.\n- Коробка, которая давно лежит на стойке, клиентов не злит.\n- С коробкой в руках E по лотку возвратов кладёт её в лоток.\n- Подправлены очки у парня-человека.",
		"Rush hour and the boombox",
		"- Late shifts are busier: around forty customers by shift 30, and from shift 6 there are rushes when several come in a row.\n- The boombox plays any .wav (24 and 32 bit, float), .mp3 and .ogg Vorbis, and tells you what's wrong with a file it can't play. B is the previous track, + and - next to the boombox change the volume. It no longer stands on the returns tray.\n- Boombox music stops when you go to the menu (and when the host closes the game).\n- In co-op partners see that you're trying things on at the mirror and see your new look right away.\n- The coffee machine no longer floats in the air when the hatch is up.\n- A box that has been lying on the counter for a while doesn't make customers angry.\n- With a box in your hands, E on the returns tray puts it in the tray.\n- Glasses on the human guy refitted."],
	["0.26.1", "Подгонка вещей",
		"- Шапки и очки сидят по твоей подгонке: парни, девушки-люди, гоблинши и орчихи.\n- Монокль и накладные усы убраны: кто купил, тому деньги вернулись в кошелёк.\n- Праздничный колпак снова полосатый.\n- Бумбокс пишет в лог, что с ним происходит, и показывает ошибку, если файл не играет.",
		"Item fit",
		"- Hats and glasses use the new fit: guys, human girls, goblin girls and orc girls.\n- The monocle and the fake mustache are gone: if you bought them, the money is back in your wallet.\n- The party hat has its stripes back.\n- The boombox writes what it does to the log and shows an error if a file won't play."],
	["0.26", "Клиенты районов",
		"- В каждом районе пять своих клиентов: фермер и бабка-травница в деревне, кикимора и грибник на болоте, мумия и некромант на кладбище, принцесса и шут в замке, йети и снеговик во льдах, бес и тёмный рыцарь в логове и другие. У каждого свои фразы, у некоторых свои особенности.\n- В битве с боссом приходят его приспешники: скелеты-курьеры в красной форме.\n- «Обычная карьера» начинается сразу со смены 1, обучение можно пройти отдельно.\n- Моды теперь лежат только в папке пользователя (кнопка «Открыть папку модов»), галочки сразу показывают выбор.\n- Бумбокс снова виден, стоит на стойке, N переключает трек, переносится как декор.\n- Окно управления в стиле игры, кнопка «Удалить» у сохранений, меню отладки на F3, подсказка у клетки.\n- Второй шаг у оборотня, тролля-малыша и гоблина-помощника, орк чуть пониже.",
		"District customers",
		"- Every district has five customers of its own: a farmer and an herb granny in the village, a kikimora and a mushroom man in the swamp, a mummy and a necromancer in the graveyard, a princess and a jester in the castle, a yeti and a snowman in the ice, an imp and a dark knight in the lair and more. Each has their own lines, some have their own quirks.\n- In the boss fight his minions show up: skeleton couriers in red uniforms.\n- «Normal career» starts right at shift 1, the tutorial can be played on its own.\n- Mods now live only in the user folder (the «Open mods folder» button), checkboxes show your choice right away.\n- The boombox is visible again, stands on the counter, N skips the track, it moves like decor.\n- Controls window in the game style, «Delete» button for saves, debug menu on F3, a hint on the cage.\n- Second walking step for the werewolf, the troll kid and the goblin helper, the orc is a bit shorter."],
	["0.25", "Девушки",
		"- В зеркале новая строчка «Пол»: теперь можно играть девушкой за любую расу. Человек с хвостиком, гоблинша с хвостиками, орчиха с косой.\n- У девушек все те же кадры: ходьба, коробка в руках, нажатие кнопки, падение от удара напарника.\n- Кожа и фартук красятся так же, шапки и очки садятся на ту же голову. В «Подгонке» у девушки можно поправить вещь отдельно от парня.\n- Напарники в коопе видят тебя такой, какой ты себя выбрал.",
		"Girls",
		"- New «Gender» row in the mirror: you can now play as a girl of any race. A human with a ponytail, a goblin girl with pigtails, an orc girl with a braid.\n- Girls have all the same frames: walking, carrying a box, pressing a button, falling from a partner's throw.\n- Skin and apron colors work the same, hats and glasses sit on the same head. In «Fit» you can adjust an item for the girl separately.\n- Co-op partners see you just as you picked."],
	["0.24", "Сила броска и новые вещи",
		"- Сила броска решает: сильно попал в клиента — его откидывает, и он убегает из пункта. Слабо — злится, а со второго раза уходит. Орку по-прежнему нравится.\n- Напарник от сильного броска падает, от слабого его только трясёт и чуть темнеет в глазах.\n- Хитбокс клиента теперь по всему силуэту от плеч до макушки, а не шарик у головы.\n- В зеркале новые шапки: цилиндр, феска, праздничный колпак, берет, соломенная шляпа, шляпка мухомора.\n- И новые вещи на лицо: очки-сердечки, очки-звёзды, монокль, 3D-очки. Монокль на правом глазу, поэтому с левого бока его не видно.\n- Шапки подогнаны заново по значениям игрока.",
		"Throw power and new items",
		"- Throw power matters: hit a customer hard and they get knocked back and run out of the point. A weak hit makes them angry, a second one makes them leave. Orcs still like it.\n- A partner falls from a strong throw, a weak one only shakes their screen and dims it a little.\n- The customer hitbox now covers the whole figure from the shoulders to the top of the head, not just a ball at the head.\n- New hats in the mirror: top hat, fez, party hat, beret, straw hat, toadstool cap.\n- New face items: heart glasses, star glasses, monocle, 3D glasses. The monocle is on the right eye, so you don't see it from the left side.\n- Hats refitted with player values."],
	["0.23", "Моды и бумбокс",
		"- В окне «Моды» каждый мод можно включить или выключить, плюс общая галочка «Моды включены». После изменений — кнопка «Перезапустить игру».\n- У модов появились свои настройки (ползунки) прямо в окне «Моды».\n- Если моды меняют игру, в меню видна надпись, что достижения выключены. Чисто косметические моды достижения не трогают.\n- В коопе проверяется, одинаковые ли моды у хоста и гостя, и если нет — предупреждение.\n- Новый мод «Бумбокс» (выключен по умолчанию): положи свою музыку (.ogg, .mp3, .wav) в папку mods/boombox/music, включи мод, и в пункте появится бумбокс. E — включить или выключить, громкость в настройках мода. Пока он играет, музыка игры молчит. Напарники слышат тот же трек, даже если у них нет файла.",
		"Mods and the boombox",
		"- In the «Mods» window every mod can be turned on or off, plus a global «Mods enabled» box. After changes there is a «Restart game» button.\n- Mods can have their own settings (sliders) right in the «Mods» window.\n- If mods change the game, the menu says achievements are off. Purely cosmetic mods leave achievements alone.\n- In co-op the game checks that the host and guest have the same mods and warns if not.\n- New «Boombox» mod (off by default): drop your music (.ogg, .mp3, .wav) into mods/boombox/music, turn the mod on, and a boombox appears in the pickup point. E turns it on or off, volume is in the mod settings. While it plays, the game music is silent. Partners hear the same track even without the file."],
	["0.22", "Экран и графика",
		"- Картинка заполняет монитор при любом соотношении сторон (4:3, 16:10, 21:9), интерфейс остаётся по центру. Можно вернуть 16:9 с полосами.\n- Размеры окна берутся из твоего монитора, плюс «Авто».\n- Кадры в секунду: как у монитора, 30, 60, 120, 144 или без ограничения.\n- Пресеты графики: низкая (для слабых видеокарт), средняя, высокая. Отдельно — сглаживание.\n- Новая шкала силы броска.\n- Свои значки у кусков расширения склада.",
		"Screen and graphics",
		"- The picture fills the monitor at any aspect ratio (4:3, 16:10, 21:9), the interface stays in the center. 16:9 with bars is still an option.\n- Window sizes come from your monitor, plus «Auto».\n- Frames per second: match the monitor, 30, 60, 120, 144 or unlimited.\n- Graphics presets: low (for weak graphics cards), medium, high. Anti-aliasing on its own too.\n- New throw power meter.\n- Storeroom expansion pieces got their own icons."],
	["0.21", "Склад кусками",
		"- Вместо одного «Снести стену» склад растёт по частям, у каждой своя цена.\n- «Склад: назад» в два шага: стена отодвигается на 2,7 м, потом до конца.\n- «Склад: влево» и «Склад: вправо»: ниши в глубине склада (после первого шага назад).\n- Каждый кусок даёт место ещё под один стеллаж: теперь их до шести. Новые стеллажи сами встают в ниши, их можно двигать как раньше.\n- Старые сейвы: если стена была снесена, склад уже расширен назад до конца.",
		"Storeroom in pieces",
		"- Instead of one «Knock down the wall» the storeroom grows piece by piece, each with its own price.\n- «Storeroom: back» in two steps: the wall moves 2.7 m back, then all the way.\n- «Storeroom: left» and «Storeroom: right»: alcoves at the back of the storeroom (after the first back step).\n- Every piece gives room for one more shelf: up to six now. New shelves go into the alcoves by themselves, and you can move them as before.\n- Old saves: if the wall was knocked down, the storeroom is already fully expanded back."],
	["0.20", "Обучение, слоты и кооп из игры",
		"- Новая карьера начинается со смены 0: короткое обучение на трёх клиентах (последний — мошенник). Без денег, заданий и статистики. Пройти ещё раз — «Новая игра» → «Обучение».\n- Окно «Новая игра»: слот и режим (обычная, хардкор, хаос — после прохождения карьеры).\n- 5 слотов сохранения и кнопка «Загрузить». Старый сейв лежит в слоте 1.\n- Кооп из своей игры: загрузи сейв, в паузе «Позвать друзей» (пока пункт закрыт), Steam-лобби или IP. Tab — таблица игроков. В меню «Играть с друзьями» теперь только для входа к другу.\n- Одна раскладушка на всех: после смены «Остаться на вечер», кто бы ни лёг — наступает утро.\n- Пока пункт закрыт, через откидную доску в стойке можно выйти в зал и расставить декор.",
		"Tutorial, save slots and in-game co-op",
		"- A new career starts with shift 0: a short tutorial with three customers (the last one is a scammer). No money, tasks or stats. Replay it from «New game» → «Tutorial».\n- «New game» window: pick a slot and a mode (normal, hardcore, chaos after finishing the career).\n- 5 save slots and a «Load» button. Your old save is in slot 1.\n- Co-op from your own game: load a save, press «Invite friends» in the pause menu (while closed), Steam lobby or IP. Tab shows the player list. «Play with friends» in the menu is now just for joining.\n- One cot for everyone: after a shift choose «Stay for the evening», and whoever lies down brings the morning.\n- While closed, walk through the flap in the counter into the hall and place decor there."],
	["0.19", "Часы, очередь и злой босс",
		"- Смена идёт по часам: с 9:00 до 21:00. С каждым днём клиенты приходят чаще.\n- Очередь у окна: если окна заняты, клиенты встают друг за другом, у каждого своё терпение.\n- Экономика строже: улучшения и декор дороже, за посылку платят меньше, жетон — за каждые два задания.\n- Магазин: сортировка по алфавиту и по цене, галочка «скрыть купленное».\n- Босс в три фазы: после первой посылки зовёт приспешников, потом проклинает склад и требует посылки на время.\n- Повязку пирата убрали. Если была куплена — деньги в личном кошельке.",
		"Clock, queue and an angry boss",
		"- Shifts run on the clock: 9:00 to 21:00. Customers come more often every day.\n- Queue at the window: when windows are busy, customers line up, each with their own patience.\n- Tougher economy: upgrades and decor cost more, parcels pay less, a token for every two tasks.\n- Shop: sort A–Z or by price, and a «hide bought» box.\n- Three-phase boss: after the first parcel he calls his minions, then curses the storeroom and wants parcels against the clock.\n- Eyepatch removed. If you bought it, the coins are in your personal wallet."],
	["0.18", "Внешность без кривизны",
		"- Шапки и очки заново подогнаны на каждую расу и каждый ракурс: у орка шапки по размеру головы, у гоблина не висят над волосами, очки сбоку на глазу.\n- Наушники и бандана убраны: красиво сесть не смогли. Если были куплены — деньги вернулись в личный кошелёк.\n- Кнопка «Подгонка» в зеркале: подвинь шапку или очки сам, если сидят криво.\n- Цвет кожи меняется чисто: без точек, вместе с ушами и шеей.\n- Коробка в руках теперь в руках и в отражении.\n- Ставить на нижние полки проще: тень места появляется издалека.\n- Посылку, которую клиент закинул обратно, никто не забирает сам: выдай её руками.",
		"Looks without the crookedness",
		"- Hats and glasses refitted for every race and every angle: orc hats match the head, goblin hats don't float above the hair, side glasses sit on the eye.\n- Headphones and bandana removed: they never sat right. If you bought them, the coins went back to your personal wallet.\n- Fit button in the mirror: nudge a hat or glasses yourself if they look off.\n- Skin color changes cleanly: no stray dots, ears and neck included.\n- The box you carry stays in your hands in the mirror too.\n- Easier to put boxes on bottom shelves: the place shadow shows from further away.\n- A parcel a customer tossed back no longer goes to anyone by itself: hand it over yourself."],
	["0.17", "Свой склад и исправления",
		"- Стеллажи прилипают к стенам и друг к другу: хватит прохода с одной стороны.\n- Сейф, клетка и раскладушка переставляются, R поворачивает декор. Коробки в клетке едут вместе с ней.\n- В коопе переставлять могут все, не только хост.\n- Голем стоит в углу у двери и после поимки вора минуту отдыхает. Камера висит в зале и сканирует раз в 20 секунд.\n- Жест «нажать» у игрока: кнопка, звонок, ноутбук. Видно в зеркале и у напарников.\n- На проигрывателе видна сама пластинка. Декор больше не тонет в стойке, письмо лежит на столе.\n- Исправлено: отражение и напарник смотрели в другую сторону, посылки пропадали после покупки стеллажа, смена языка ломала Esc, звуки шли во время паузы, взорвавшаяся коробка-таймер оставалась.",
		"Your storeroom and fixes",
		"- Shelves snap to walls and to each other: one walkway side is enough.\n- Move the safe, cage and cot too, R rotates decor. Boxes in the cage ride along.\n- In co-op everyone can move things, not only the host.\n- The golem stands in the corner by the door and rests a minute after catching a thief. The camera hangs in the hall and scans every 20 seconds.\n- Press gesture for the player: button, bell, laptop. Seen in the mirror and by partners.\n- The turntable shows the actual record. Decor no longer sinks into the counter, the letter lies flat.\n- Fixed: mirror and partners faced the wrong way, parcels vanished after buying a shelf, switching language broke Esc, sounds played during pause, an exploded timer box stayed around."],
	["0.16", "Кооп по-настоящему и вложения",
		"- Кооп начинается с «пункт закрыт»: хост переставляет декор и стеллажи, а напарники видят это вживую.\n- Гости видят пункт хоста целиком: его декор, стеллажи и краски.\n- Личный кошелёк в коопе: 10% заработка смены идёт каждому на внешность в зеркале, касса остаётся общей.\n- Напарник жмёт кнопку — видно, как он тянет руку.\n- Таблички с буквами теперь улучшение: вложись, и за сортировку по буквам пойдёт бонус. Старым сохранениям — бесплатно.\n- Стеллаж можно повернуть поперёк: R, пока несёшь.\n- Новый баланс: улучшения дороже в 1,5 раза, внешность — в 2 раза.\n- Свои картинки у кактуса, автомата с жвачкой, аквариума, копилки, снежного шара и свечи-черепа.",
		"Real co-op and investments",
		"- Co-op starts with the point closed: the host moves decor and shelves, and partners see it live.\n- Guests see the host's point as it is: decor, shelves and paints.\n- Personal wallet in co-op: 10% of the shift's earnings goes to each player for looks at the mirror, the till stays shared.\n- When a partner presses a button, you see them reach out.\n- Letter signs are now an upgrade: invest and sorting by letter pays a bonus. Free for old saves.\n- Turn a shelf sideways: R while carrying it.\n- New balance: upgrades cost 1.5x, looks cost 2x.\n- Real art for the cactus, gumball machine, fishbowl, piggy bank, snow globe and skull candle."],
	["0.15.3", "Новый декор и удобство",
		"- 10 новых предметов декора: торшер, кресло, бочка с яблоками, книжный шкаф и другие. Всё можно переставлять.\n- Esc закрывает любое окно: ноутбук, зеркало, доску, настройки.\n- Оглушение: края экрана темнеют, звук глохнет.\n- В зеркале видно большую голову, ходьбу и поворот.\n- Цены в магазине больше не обрезаются, окна не уезжают за край экрана.\n- Мышь больше не залипает после секрета.",
		"New decor and comfort",
		"- 10 new decor items: floor lamp, armchair, apple barrel, bookcase and more. Move them anywhere.\n- Esc closes any window: laptop, mirror, board, settings.\n- Getting knocked out darkens the screen edges and muffles sound.\n- The mirror shows big heads, walking and turning.\n- Shop prices no longer get cut off, windows stay on screen.\n- The mouse no longer gets stuck after the secret."],
	["0.15.2", "Моды с кодом",
		"- Моды со скриптами: пиши свой код на GDScript (main.gd), подписывайся на события игры и меняй правила.\n- Свои картинки и звуки без Godot: папка replace в моде.\n- Примеры модов и инструкция в папке mods.\n- С модами-скриптами достижения и рекорды не засчитываются.\n- Зеркало снова отражает пол и стойку и больше не дёргается.\n- Лужи при потопе не появляются под мебелью.",
		"Script mods",
		"- Script mods: write your own GDScript (main.gd), hook into game events and change the rules.\n- Your own pictures and sounds without Godot: the replace folder in a mod.\n- Example mods and a guide in the mods folder.\n- Script mods turn off achievements and records.\n- The mirror reflects the floor and counter again and no longer jitters.\n- Flood puddles no longer appear under furniture."],
	["0.15.1", "Моды и полировка",
		"- Поддержка модов: папка mods рядом с игрой, кнопка «Моды» в меню. Можно добавить язык, фразы клиентов или заменить любую картинку и звук.\n- Новая шкала терпения над клиентами с рожицами.\n- Значок улучшения «Краски».\n- Шлем орка и наушники теперь сидят как надо.\n- Аккуратные картинки на коробках возвратов.",
		"Mods and polish",
		"- Mod support: a mods folder next to the game and a Mods button in the menu. Add a language, customer lines, or replace any picture and sound.\n- New patience meter with mood faces above customers.\n- Shelf paints upgrade icon.\n- The orc's helmet and the headphones now fit properly.\n- Neater pictures on returned boxes."],
	["0.15", "Языки и свой склад",
		"- Немецкий и испанский языки. Язык сам берётся из Steam или системы.\n- Стеллажи можно передвигать, пока пункт закрыт (с коробками!).\n- Декор переставляется только туда, где он к месту: цветы на пол, мелочь на стол.\n- Улучшение «Краски для стеллажей»: перекрашивай секции в свои цвета.\n- Зеркало повесили на уровень глаз и починили отражение.\n- Кот теперь лежит прямо в лежанке.\n- Письма дракона написаны от руки.",
		"Languages and your own storeroom",
		"- German and Spanish. The language is picked from Steam or your system.\n- Move shelves while the point is closed (boxes ride along!).\n- Decor only goes where it makes sense: plants on the floor, small things on tables.\n- New upgrade: shelf paints, recolor sections the way you like.\n- The mirror now hangs at eye level and reflects properly.\n- The cat now lies right in its bed.\n- The dragon's letters are handwritten."],
	["0.14", "Большое обновление пункта",
		"- Кота на стойке можно гладить: мурчит, и клиенты становятся терпеливее. Не перегладь!\n- Стол возвратов: клиенты приносят посылки назад. Целую коробку в лоток, испорченную не принимай.\n- Письма от владельца сети, дракона Златочешуя: сюжет на всю карьеру.\n- Редкие события посреди смены: инспектор, крысы, потоп, мимик на полке, VIP-клиент.\n- Новые улучшения: быстрая лента, кофемашина, камера от воров, лежанка для кота.\n- Режим ХАРДКОР: 3 злых клиента за смену, и ты уволен.\n- Геймпад, переназначение всех клавиш (и кнопок мыши), режим стримера.\n- Кооп: можно переподключиться в идущую смену, хост ставит паузу для всех.\n- Лог ошибок пишется в файл (Настройки → Папка с логами).",
		"Big pickup point update",
		"- You can pet the cat on the counter: it purrs and customers get more patient. Don't overdo it!\n- Returns desk: customers bring parcels back. Intact box goes in the tray, damaged ones get refused.\n- Letters from the network owner, the dragon Goldscale: a story across the whole career.\n- Rare mid-shift events: inspector, rats, flood, a mimic on the shelf, a VIP customer.\n- New upgrades: fast belt, coffee machine, security camera, cat bed.\n- HARDCORE mode: 3 angry customers in one shift and you're fired.\n- Gamepad support, rebind every key (and mouse buttons), streamer mode.\n- Co-op: rejoin a running shift, the host's pause pauses everyone.\n- Errors are logged to a file (Settings → Logs folder)."],
	["0.13", "Кооп-хаос",
		"- Огонь по своим: брошенная коробка сбивает напарника с ног.\n- Доска позора в конце кооп-смены: MVP, косорукий, главный обманутый.\n- Грузы на двоих: огромный сундук и коробка с коровой носятся только вместе.\n- Проклятые посылки проклинают носильщика: управление наоборот, большая голова, хрюканье.\n- Событие «Перегрузка портала»: 20 коробок и быстрая лента.\n- Голосование чата Twitch за события.",
		"Co-op chaos",
		"- Friendly fire: a thrown box knocks your teammate down.\n- Wall of shame after a co-op shift: MVP, butterfingers, biggest scam victim.\n- Two-person loads: a huge chest and a cow crate can only be carried together.\n- Cursed parcels curse the carrier: inverted controls, big head, oinking steps.\n- Portal overload event: 20 boxes and a fast belt.\n- Twitch chat votes for events."],
	["0.12", "Демоверсия",
		"- Демо: первые 3 смены и экран со ссылкой на страницу в Steam.\n- Ник по умолчанию берётся из Steam.",
		"Demo",
		"- Demo build: the first 3 shifts and a wishlist screen.\n- Your Steam name is used as the default nickname."],
	["0.11", "Достижения",
		"- 24 достижения: в игре и в Steam.\n- Иконки достижений.\n- Исправлены аксессуары и перекраска персонажа.",
		"Achievements",
		"- 24 achievements, in game and on Steam.\n- Achievement icons.\n- Accessory and recolor fixes."],
	["0.10", "Свой персонаж",
		"- Свой персонаж игрока: внешность, цвета, аксессуары.\n- Зеркало: переодевайся и меняй аксессуары прямо в пункте.\n- Клетка у стены и пара секретов.",
		"Your own character",
		"- Your own player character: looks, colors, accessories.\n- The mirror: change outfits and accessories right in the shop.\n- A cage by the wall and a couple of secrets."],
]


# 0.30: новости на немецком и испанском (версия: [заголовок, текст]); нет записи — показываем английскую
const NEWS_DE := {
	"0.31.1": ["Schandtafel an der Wand",
		"- Die Schandtafel hängt jetzt neben dem Schwarzen Brett, auch im Solo: der beste Arbeiter bekommt einen Stern, der Tollpatsch eine Kiste mit Narrenkappe.\n- Die Schichtkarten haben Bilder.\n- Bauer, Kräuteroma und Hirtin laufen jetzt mit beiden Beinen.\n- Dreimal in Folge keinen Tribut gezahlt: Spiel vorbei, die Karriere beginnt neu."],
	"0.31": ["Drachentribut und Schichtkarten",
		"- Alle 3 Schichten holt sich der Drache Goldschuppe einen Tribut. Der Betrag steht am Schwarzen Brett. Zu wenig: die Schuld wächst mit Aufschlag, beim zweiten Mal in Folge kostet es eine Upgrade-Stufe. Im Hardcore wirst du gefeuert.\n- Vor der Schicht (ab Schicht 2) wählst du 1 von 3 Karten: Volles Haus, Ruhige Schicht, Ohne Hilfen, Betrügertag, Zerbrechlicher Tag, Nachtlieferung, Großzügiger Drache, Stille.\n- Jeden Tag mehr Kunden, die Zahl ist etwas zufällig, ohne Obergrenze.\n- Geld kommt langsamer: Pakete zahlen weniger, Upgrades und Deko kosten mehr.\n- Manche Kunden haben einen Charakter: Eilig, Plaudertasche, Geizhals, Schussel (der Schussel hat die Nummer vergessen, schau auf den Beleg).\n- Jeder normale Kunde kann ein Betrüger sein, Werwölfe, Goblins und Diebe öfter. In Schicht 1 kommen nur Dorfbewohner.\n- Die Bestellnummer in der Ecke erscheint erst, wenn der Kunde sie am Tresen sagt oder du auf den Beleg schaust. Im Koop reicht einer von euch.\n- Ratten kommen aus einem Loch in der Wand. Ausrutschen in einer Pfütze wirft dich um wie ein Kistentreffer im Koop."],
	"0.30": ["Fenster passen auf jeden Bildschirm",
		"- Alle Fenster im Spiel verkleinern sich selbst, wenn sie nicht auf den Bildschirm passen (Schwarzes Brett, Spiegel, Mod-Fenster und alle anderen).\n- Im Vollbild funktioniert die Auflösung jetzt: sie bestimmt, wie scharf das Bild ist (niedriger ist schneller).\n- Lange Beschreibungen im Laden brechen in eine neue Zeile um, statt abgeschnitten zu werden. Der Knopf «Speichern und zum Menü» ist aus dem Laden weg.\n- Das Feldbett wirft dich morgens nicht mehr ins Menü: hinlegen, und das Spiel speichert. Beenden mit ESC.\n- Die Tischglocke ruft wieder den nächsten Kunden früher.\n- Buchstabenschilder färben die Regale nicht mehr selbst: Farben nur aus «Farben», wie du sie wählst.\n- Ein gesprungenes zerbrechliches Paket bekommt sichtbare Risse (auch im Koop).\n- Kisten kann man aus größerer Entfernung auf Regale und Theke stellen.\n- Die Briefe des Besitzers kommen auch im Koop.\n- Rückgabe-Tipp: die Ablage ist rechts an der Theke. News auf Deutsch und Spanisch."],
	"0.29": ["Goblin-Sortierer, Teleport und Abspann",
		"- Seltene Ereignisse (Inspektor, Ratten, Flut, Mimic, VIP) gibt es jetzt auch im Koop, für alle gleich.\n- Der Goblin-Helfer räumt Pakete vom Band in die Regale und macht manchmal Unfug. Klick ihn an, dann lässt er die Kiste fallen, und der Golem fängt den Dieb.\n- Stufen für Goblin, Golem, Kamera und Markierung.\n- Neues Teleport-Paket, viel dunklerer Stromausfall, coole Schürzen und Musterfarben, neue Deko.\n- Abspann nach dem Boss, danach kannst du weiterspielen.\n- Behoben: Käfig, Vergoldung, Spiegel mit zwei Kisten, Plattenspieler, Pflanze auf der Theke."],
	"0.28.5": ["Der Tresor lässt sich wieder verschieben",
		"- Den Tresor kann man wieder aufheben und verschieben, solange geschlossen ist.\n- Standardmäßig steht er weiter hinten an der rechten Wand und blockiert den Weg nicht."],
	"0.28.4": ["Der Spiegel passt ins Fenster",
		"- Das Spiegelfenster verkleinert sich selbst, wenn es nicht ins Spielfenster passt."],
	"0.28.3": ["Betrüger leichter erkennen",
		"- Auf dem Beleg stehen jetzt die Nummer auf dem Beleg und die Nummer, die der Kunde genannt hat."],
}
const NEWS_ES := {
	"0.31.1": ["Muro de la vergüenza en la pared",
		"- El muro de la vergüenza cuelga junto al tablón, también en solitario: el mejor trabajador lleva una estrella y el manazas una caja con orejas de burro.\n- Las cartas de turno tienen dibujos.\n- El granjero, la abuela herbolaria y la pastora caminan con las dos piernas.\n- Tres tributos seguidos sin pagar: fin del juego, la carrera empieza de nuevo."],
	"0.31": ["Tributo al dragón y cartas de turno",
		"- Cada 3 turnos el dragón Escamadorada cobra un tributo. La cantidad está en el tablón. Si falta: la deuda crece con recargo, y la segunda vez seguida cuesta un nivel de mejora. En hardcore te despiden.\n- Antes del turno (desde el 2) eliges 1 de 3 cartas: Lleno total, Turno tranquilo, Sin pistas, Día de estafadores, Día frágil, Entrega nocturna, Dragón generoso, Silencio.\n- Más clientes cada día, el número es algo aleatorio y sin tope.\n- El dinero llega más despacio: los paquetes pagan menos, mejoras y decoración cuestan más.\n- Algunos clientes tienen carácter: con prisa, charlatán, tacaño, despistado (el despistado olvidó el número, mira el recibo).\n- Cualquier cliente normal puede ser estafador, hombres lobo, duendes y ladrones más a menudo. En el turno 1 solo vienen aldeanos.\n- El número de pedido en la esquina aparece solo cuando el cliente lo dice en el mostrador o miras el recibo. En coop basta con uno de vosotros.\n- Las ratas salen de un agujero en la pared. Resbalar en un charco te tumba como un golpe de caja en coop."],
	"0.30": ["Ventanas para cualquier pantalla",
		"- Todas las ventanas del juego se encogen solas si no caben en la pantalla (tablón de anuncios, espejo, ventanas de mods y cualquier otra).\n- En pantalla completa la resolución ya funciona: define la nitidez de la imagen (más baja es más rápida).\n- Las descripciones largas de la tienda pasan a otra línea en vez de cortarse. El botón «Guardar y al menú» ya no está en la tienda.\n- El catre ya no te manda al menú por la mañana: te tumbas y se guarda la partida. Sal con ESC.\n- La campanilla del mostrador vuelve a llamar antes al siguiente cliente.\n- Los letreros con letras ya no pintan las estanterías solos: el color sale solo de «Pinturas», el que elijas.\n- Un paquete frágil agrietado muestra grietas visibles (también en cooperativo).\n- Puedes dejar cajas en estanterías y en el mostrador desde más lejos.\n- Las cartas del dueño llegan también en cooperativo.\n- Consejo de devoluciones: la bandeja está a la derecha del mostrador. Noticias en alemán y español."],
	"0.29": ["Duende clasificador, teletransporte y créditos",
		"- Los eventos raros (inspector, ratas, inundación, mímico, VIP) ahora también ocurren en cooperativo, igual para todos.\n- El duende ayudante coloca paquetes de la cinta en las estanterías y a veces hace travesuras. Haz clic en él y suelta la caja; el gólem atrapa al ladrón.\n- Niveles para duende, gólem, cámara y resaltado.\n- Nuevo paquete teletransportador, apagón mucho más oscuro, delantales chulos y colores de estampado, nueva decoración.\n- Créditos tras el jefe, después puedes seguir jugando.\n- Arreglado: jaula, dorado, espejo con dos cajas, tocadiscos, planta en el mostrador."],
	"0.28.5": ["La caja fuerte se mueve otra vez",
		"- Puedes volver a coger y mover la caja fuerte mientras está cerrado.\n- Por defecto está más al fondo junto a la pared derecha y no bloquea el paso."],
	"0.28.4": ["El espejo cabe en la ventana",
		"- La ventana del espejo se encoge sola si no cabe en la ventana del juego."],
	"0.28.3": ["Estafadores más fáciles de ver",
		"- El recibo ahora muestra el número del recibo y el número que dijo el cliente."],
}


static func build(font: Font, theme: Theme) -> Control:
	var en: bool = Settings.latin()
	var panel := PanelContainer.new()
	panel.theme = theme
	panel.rect_position = Vector2(20, 8)
	panel.rect_min_size = Vector2(600, 344)
	var v := VBoxContainer.new()
	panel.add_child(v)
	var title := Label.new()
	title.text = {"ru": "НОВОСТИ", "de": "NEUIGKEITEN", "es": "NOTICIAS"}.get(Settings.lang, "NEWS")
	title.align = Label.ALIGN_CENTER
	title.add_font_override("font", font)
	load("res://scripts/ui_theme.gd").banner(title)
	v.add_child(title)
	var sc := ScrollContainer.new()
	sc.rect_min_size = Vector2(590, 262)
	sc.scroll_horizontal_enabled = false
	v.add_child(sc)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_constant_override("separation", 10)
	sc.add_child(list)
	var plain: DynamicFont = font.duplicate()
	plain.outline_size = 0
	var small: DynamicFont = plain.duplicate()
	small.size = 11
	for k in min(5, NEWS.size()):
		var e: Array = NEWS[k]
		var h := Label.new()
		var tl: String = e[3] if en else e[1]
		var bd: String = e[4] if en else e[2]
		var loc: Dictionary = NEWS_DE if Settings.lang == "de" else (NEWS_ES if Settings.lang == "es" else {})
		if loc.has(e[0]):
			tl = loc[e[0]][0]
			bd = loc[e[0]][1]
		h.text = "v%s  —  %s" % [e[0], tl]
		h.add_font_override("font", plain)
		h.add_color_override("font_color", Color(0.55, 0.2, 0.08))
		list.add_child(h)
		var b := Label.new()
		b.text = bd
		b.autowrap = true
		b.rect_min_size = Vector2(570, 0)
		b.add_font_override("font", small)
		b.add_color_override("font_color", Color(0.24, 0.14, 0.07))
		list.add_child(b)
	return panel
