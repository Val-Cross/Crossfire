--[[
    Crossfire - Russian localization (Русская локализация)

    Translates everything the mission script shows to players: on-screen messages,
    F10 radio menus and F10 map labels. Russian is the default for everyone.

    HOW IT WORKS
    The text functions of the DCS scripting API (trigger.action.outText*, mark*,
    textToAll, missionCommands.add*) are wrapped. Each line is translated just
    before DCS displays it. Game logic, zone names, saves and config keys are not
    touched. Text without a translation is shown in English.

    USE
    - Built from source: this file is part of tools/insertion_order.py.
    - Ready-made .miz: add a "DO SCRIPT FILE" action with this file in a mission
      start trigger that runs BEFORE the Crossfire script is loaded.

    LANGUAGE
    Config.language = "ru" (default, also used when the setting is missing)
    Config.language = "en" shows the original English text.
    The setting applies to the whole server.

    Original mission and script: @rgb12 (Radient), https://github.com/rgb12/Crossfire
]]
(function()
    if CrossfireLocalization and CrossfireLocalization.installed then return end

    local L = { installed = false }
    CrossfireLocalization = L

    function L.getLanguage()
        local lang = nil
        if type(Config) == "table" then lang = Config.language end
        if type(lang) == "string" and string.lower(lang) == "en" then return "en" end
        return "ru"
    end

    ----------------------------------------------------------------------------
    -- Names that appear both on their own (menu items) and inside sentences
    ----------------------------------------------------------------------------
    local TERMS = {
        -- Operation types
        ["CAP"] = "БВП (CAP)",
        ["Strike"] = "Удар",
        ["SEAD"] = "Подавление ПВО (SEAD)",
        ["DEAD"] = "Уничтожение ПВО (DEAD)",
        ["CAS"] = "Поддержка войск (CAS)",
        ["Runway Bombing"] = "Удар по ВПП",
        ["Recon"] = "Разведка",
        ["Airdrop"] = "Сброс груза",
        ["Reinforcement"] = "Усиление",
        ["Airlift"] = "Воздушная перевозка",
        ["Intercept"] = "Перехват",
        ["CSAR"] = "Поиск и спасение (CSAR)",
        ["Deep Recon"] = "Дальняя разведка",
        ["Deep strike"] = "Дальний удар",

        -- CTLD cargo, vehicles, air defence, troops
        ["HAWK Launcher"] = "ПУ HAWK",
        ["HAWK Track Radar"] = "РЛС сопровождения HAWK",
        ["HAWK Search Radar"] = "РЛС обнаружения HAWK",
        ["HAWK PCP"] = "Командный пункт HAWK (PCP)",
        ["HAWK CWAR"] = "РЛС HAWK CWAR",
        ["NASAMS Launcher 120C"] = "ПУ NASAMS 120C",
        ["NASAMS Search/Track Radar"] = "РЛС NASAMS",
        ["NASAMS Command Post"] = "Командный пункт NASAMS",
        ["Patriot Launcher"] = "ПУ Patriot",
        ["Patriot Radar"] = "РЛС Patriot",
        ["Patriot ECS"] = "Пункт управления Patriot (ECS)",
        ["Patriot AMG (optional)"] = "Patriot AMG (по желанию)",
        ["Hawk Battery"] = "батарея HAWK",
        ["NASAMS System"] = "комплекс NASAMS",
        ["Patriot Battery"] = "батарея Patriot",
        ["S-300 Launcher"] = "ПУ С-300",
        ["S-300 Track Radar"] = "РЛС наведения С-300",
        ["S-300 Search Radar"] = "РЛС обнаружения С-300",
        ["S-300 Command Post"] = "Командный пункт С-300",
        ["S-300 Low Altitude Radar (optional)"] = "Маловысотный обнаружитель С-300 (по желанию)",
        ["Buk Launcher"] = "СОУ «Бук»",
        ["Buk Search Radar"] = "РЛС обнаружения «Бук»",
        ["Buk Command Post"] = "Командный пункт «Бук»",
        ["Kub Launcher"] = "ПУ «Куб»",
        ["Kub Radar"] = "РЛС «Куб»",
        ["SA-2 Launcher"] = "ПУ С-75",
        ["SA-2 Track Radar"] = "РЛС наведения С-75",
        ["SA-2 Search Radar (P-19)"] = "РЛС П-19 для С-75",
        ["SA-3 Launcher"] = "ПУ С-125",
        ["SA-3 Track Radar"] = "РЛС наведения С-125",
        ["SA-3 Search Radar (P-19)"] = "РЛС П-19 для С-125",
        ["S-300 Battery"] = "батарея С-300",
        ["Buk Battery"] = "батарея «Бук»",
        ["Kub Battery"] = "батарея «Куб»",
        ["SA-2 Battery"] = "батарея С-75",
        ["SA-3 Battery"] = "батарея С-125",
        ["SA-13 Strela-10"] = "ЗРК «Стрела-10»",
        ["SA-8 Osa"] = "ЗРК «Оса»",
        ["SA-19 Tunguska"] = "ЗРПК «Тунгуска»",
        ["SA-15 Tor"] = "ЗРК «Тор»",
        ["Igla"] = "Стрелок ПЗРК «Игла»",
        ["EWR 55G6"] = "РЛС дальнего обнаружения 55Ж6",
        ["EWR 1L13"] = "РЛС дальнего обнаружения 1Л13",
        ["Stinger"] = "Стрелок ПЗРК Stinger",
        ["Soldier"] = "Стрелок",
        ["Soldier M249"] = "Пулемётчик M249",
        ["Paratrooper RPG-16"] = "Десантник с РПГ-16",
        ["M1097 Avenger"] = "ЗРК M1097 Avenger",
        ["Roland ADS"] = "ЗРК Roland",
        ["Gepard AAA"] = "ЗСУ Gepard",
        ["LPWS C-RAM"] = "ЗАК C-RAM",
        ["Humvee - MG"] = "Humvee с пулемётом",
        ["Humvee - TOW"] = "Humvee с ПТРК TOW",
        ["Light Tank - MRAP"] = "Лёгкая бронемашина MRAP",
        ["Med Tank - LAV-25"] = "БМП LAV-25",
        ["Heavy Tank - Abrams"] = "Танк Abrams",
        ["Hummer - JTAC"] = "Hummer авианаводчика (JTAC)",
        ["M-818 Ammo Truck"] = "Грузовик боеприпасов M-818",
        ["M978 HEMTT Tanker"] = "Топливозаправщик M978 HEMTT",
        ["EWR Radar"] = "РЛС дальнего обнаружения",
        ["SpGH DANA"] = "САУ DANA",
        ["MLRS"] = "РСЗО MLRS",
        ["MOAB"] = "MOAB",
        ["Supply Crate"] = "Ящик снабжения",
        ["Cargo Container"] = "Грузовой контейнер",
        ["Large Container"] = "Большой контейнер",
        ["Small Container"] = "Малый контейнер",
        ["Clean Container"] = "Пустой контейнер",
        ["CDS Barrels"] = "Бочки CDS",
        ["CDS Crate"] = "Ящик CDS",
        ["Mortar Team"] = "Миномётный расчёт",
        ["Engineers"] = "Инженеры",
        ["Sabotage Squad"] = "Диверсионная группа",

        -- Warehouse stock packages
        ["AA Aircraft"] = "Истребители",
        ["AG Aircraft"] = "Ударные самолёты",
        ["VSTOL Aircraft"] = "Самолёты вертикального взлёта (VSTOL)",
        ["STOL Aircraft"] = "Самолёты короткого взлёта (STOL)",
        ["Multirole Aircraft"] = "Многоцелевые самолёты",
        ["Recon Aircraft"] = "Самолёты-разведчики",
        ["Cargo Aircraft"] = "Транспортные самолёты",
        ["Logistics Helicopter"] = "Транспортные вертолёты",
        ["Logistics Helicopters"] = "Транспортные вертолёты",
        ["Attack Helicopters"] = "Ударные вертолёты",
        ["Long Range AA"] = "Ракеты в-в большой дальности",
        ["Short Range AA"] = "Ракеты в-в малой дальности",
        ["A/A Long Range Missiles"] = "Ракеты в-в большой дальности",
        ["A/A Short Range Missiles"] = "Ракеты в-в малой дальности",
        ["AG Bombs"] = "Свободнопадающие бомбы",
        ["A/G Unguided Bombs"] = "Свободнопадающие бомбы",
        ["AG Guided Bombs"] = "Управляемые бомбы",
        ["A/G Guided Bombs"] = "Управляемые бомбы",
        ["AG Rockets"] = "Неуправляемые ракеты (НАР)",
        ["A/G Rockets"] = "Неуправляемые ракеты (НАР)",
        ["AG Missiles"] = "Ракеты воздух-земля",
        ["A/G Missiles"] = "Ракеты воздух-земля",
        ["Fuel Tanks"] = "Топливные баки",
        ["ECM"] = "Средства РЭБ",
        ["ECM Equipment"] = "Средства РЭБ",
        ["TGP"] = "Прицельные контейнеры",
        ["TGP, Misc"] = "Прицельные контейнеры и прочее",
        ["TGP/Misc"] = "Прицельные контейнеры и прочее",
        ["Misc Equipment"] = "Прочее оборудование",
        ["Helicopter Missiles"] = "Ракеты для вертолётов",
        ["Helicopter Rockets"] = "НАР для вертолётов",
        ["Helicopter Guns"] = "Пушки и пулемёты для вертолётов",
        ["Helicopter Equipment"] = "Оборудование вертолётов",
        ["Helicopter Guided Bombs"] = "Управляемые бомбы для вертолётов",
        ["Helicopter Bombs"] = "Бомбы для вертолётов",
        ["Initial Stock"] = "Начальный комплект",
        ["Initial Stock Package"] = "Начальный комплект склада",
        ["Misc equipment or aircraft"] = "прочее оборудование или самолёты",
        ["AA Aircraft, AA Long Range and AA Short Range missiles"] = "истребители и ракеты в-в большой и малой дальности",
        ["AG and Cargo Aircraft"] = "ударные и транспортные самолёты",
        ["AG Missiles and Rockets"] = "ракеты воздух-земля и НАР",
        ["AG Unguided and Guided Bombs"] = "свободнопадающие и управляемые бомбы",
        ["ECM, TGPs and Misc Equipment"] = "средства РЭБ, прицельные контейнеры и прочее оборудование",
        ["Logistics and Attack Helicopter Equipment"] = "оборудование транспортных и ударных вертолётов",

        -- JTAC target categories ("SAM" is also the CTLD air defence menu)
        ["SAM"] = "ЗРК",
        ["Infantry"] = "Пехота",
        ["Armor"] = "Бронетехника",
        ["Support"] = "Обеспечение",
        ["Structures"] = "Сооружения",
        ["Structure"] = "Сооружение",

        -- Ranks
        ["R-1 Airman Basic"] = "R-1 Рядовой",
        ["R-2 Airman"] = "R-2 Ефрейтор",
        ["R-3 Airman First Class"] = "R-3 Младший сержант",
        ["R-4 Senior Airman"] = "R-4 Сержант",
        ["R-5 Staff Sergeant"] = "R-5 Старший сержант",
        ["R-6 Technical Sergeant"] = "R-6 Старшина",
        ["R-7 Master Sergeant"] = "R-7 Прапорщик",
        ["R-8 Senior Master Sergeant"] = "R-8 Старший прапорщик",
        ["R-9 Chief Master Sergeant"] = "R-9 Главный старшина",
        ["R-10 Second Lieutenant"] = "R-10 Лейтенант",
        ["R-11 First Lieutenant"] = "R-11 Старший лейтенант",
        ["R-12 Captain"] = "R-12 Капитан",
        ["R-13 Major"] = "R-13 Майор",
        ["R-14 Lieutenant Colonel"] = "R-14 Подполковник",
        ["R-15 Colonel"] = "R-15 Полковник",
        ["R-16 Brigadier General"] = "R-16 Бригадный генерал",
        ["R-17 Major General"] = "R-17 Генерал-майор",
        ["R-18 Lieutenant General"] = "R-18 Генерал-лейтенант",
        ["R-19 General"] = "R-19 Генерал",
        ["R-20 Commander"] = "R-20 Командующий",
        ["Unranked"] = "Без звания",
        ["No Next Rank"] = "Высшее звание",
        ["Unknown"] = "неизвестно",

        -- Misc values placed inside sentences
        ["Undiscovered Location"] = "Неразведанный район",
        ["Emergency Rescue"] = "Экстренное спасение",
        ["unknown error"] = "Неизвестная ошибка.",
        ["CSAR Location"] = "поиск и спасение",
    }

    -- AI task labels used inside tasking messages
    local TASKS = {
        ["JTAC"] = "авианаводчик (JTAC)",
        ["CAS"] = "поддержка войск (CAS)",
        ["CAP"] = "БВП (CAP)",
        ["INTERCEPT"] = "перехват",
        ["AWACS"] = "ДРЛО (AWACS)",
        ["TANKER"] = "танкер",
        ["TANKER package"] = "танкер",
        ["SEAD"] = "подавление ПВО (SEAD)",
        ["STRIKE"] = "удар",
        ["ATTACK CONVOY"] = "ударная колонна",
        ["CAPTURE CONVOY"] = "колонна захвата",
        ["REINFORCEMENT CONVOY"] = "колонна усиления",
        ["CAPTURE HELI"] = "вертолёт захвата",
        ["REINFORCEMENT HELI"] = "вертолёт усиления",
        ["RESUPPLY CARGO"] = "транспортное снабжение",
        ["RECON"] = "разведка",
        ["Helicopter capture"] = "захват вертолётом",
        ["Reinforcement helicopter"] = "вертолёт усиления",
    }

    local ASPECTS = {
        Hot = "на вас",
        Flanking = "под углом",
        Beaming = "траверз",
        Cold = "уходит",
    }

    ----------------------------------------------------------------------------
    -- Whole lines (leading/trailing spaces, "- " and "1. " prefixes are ignored)
    ----------------------------------------------------------------------------
    local EXACT = {
        -- Radio menus
        ["SITMAP"] = "Обстановка",
        ["Comms / Frequencies"] = "Связь и частоты",
        ["XP/Rank"] = "Опыт (XP) и звание",
        ["Operations"] = "Операции",
        ["Available Operations"] = "Доступные операции",
        ["Active Operation"] = "Текущая операция",
        ["Request Marker"] = "Поставить метку на карте",
        ["Cancel Active Operation"] = "Отменить операцию",
        ["Confirm (Cancel Active Operation)"] = "Подтвердить отмену операции",
        ["Initiate Operation"] = "Начать операцию (код)",
        ["Joint Operations"] = "Совместные операции",
        ["Join Joint Operation"] = "Присоединиться (код)",
        ["Leave Joint Operation"] = "Покинуть совместную операцию",
        ["Joint Operation Status"] = "Статус совместной операции",
        ["Logistics"] = "Логистика",
        ["List Supplies"] = "Запасы припасов",
        ["Capture Area"] = "Захватить район",
        ["Request Resupply"] = "Заказать пополнение склада",
        ["No Airbases Available"] = "Нет доступных авиабаз",
        ["FARP Resupply"] = "Снабжение FARP",
        ["No FARPs Available"] = "Нет доступных FARP",
        ["Request Tasking"] = "Запрос поддержки",
        ["(~) Select Area"] = "(~) Выбор района",
        ["Next Page >>"] = "Далее >>",
        ["Intel Report"] = "Доклад разведки",
        ["Request JTAC"] = "Вызвать JTAC",
        ["Request Naval Strike"] = "Удар с моря",
        ["Request Capture"] = "Захват вертолётом",
        ["Request Reinforcement"] = "Усиление района",
        ["Request CAP"] = "Вызвать БВП",
        ["Request CAS"] = "Вызвать CAS",
        ["Request AWACS"] = "Вызвать ДРЛО",
        ["Request Tanker"] = "Вызвать танкер",
        ["Request Strike"] = "Вызвать удар",
        ["Request SEAD"] = "Вызвать SEAD",
        ["Load"] = "Погрузка",
        ["Troops"] = "Пехота",
        ["Crates"] = "Ящики",
        ["Vehicles"] = "Техника",
        ["Unload"] = "Выгрузка",
        ["Unpack"] = "Распаковать",
        ["Unit Attack"] = "Приказ: атаковать",
        ["Construct FARP"] = "Построить FARP",
        ["List Loaded Cargo"] = "Груз на борту",
        ["Next Target"] = "Следующая цель",
        ["Request 9-Line"] = "Данные цели (9-line)",
        ["Intelligence Report"] = "Разведсводка",
        ["Mark Target (Red)"] = "Обозначить цель (красный дым)",
        ["RTB"] = "Возврат на базу (RTB)",
        ["Set Priority"] = "Задать приоритет",
        ["Clear Priority"] = "Сбросить приоритет",
        ["Enable EWRS reports"] = "Включить сводки EWRS",
        ["Set Radius"] = "Радиус обнаружения",
        ["Hide EWRS reports"] = "Отключить сводки EWRS",

        -- Comms and situation
        ["COMMS & FREQUENCIES"] = "СВЯЗЬ И ЧАСТОТЫ",
        ["AWACS: None active"] = "ДРЛО (AWACS): нет в воздухе",
        ["Tankers: None active"] = "Танкеры: нет в воздухе",
        ["Naval Assets:"] = "Корабли:",
        ["Allied FARPs:"] = "Союзные FARP:",

        -- Capture, logistics, tasking requests
        ["Capture already in progress. Hold position."] = "Захват уже идёт. Оставайтесь на месте.",
        ["Unable while airborne."] = "Невозможно в воздухе.",
        ["Unavailable while airborne."] = "Недоступно в воздухе.",
        ["Full stop on the ground required to capture."] = "Для захвата нужна полная остановка на земле.",
        ["Unable, no neutral area to capture here."] = "Невозможно: здесь нет нейтрального района для захвата.",
        ["Unavailable until the next resupply aircraft arrives."] = "Недоступно до прибытия очередного транспортного самолёта.",
        ["Action cannot be executed from your position."] = "С вашей позиции это действие невозможно.",
        ["Unavailable, no operational Ammunition Depot in your current supply zone."] = "Недоступно: в вашем районе снабжения нет действующего склада боеприпасов.",
        ["CMD-HQ - Negative, action cannot be executed from your position."] = "Штаб: отказ. С вашей позиции это действие невозможно.",
        ["Request rejected, action cannot be executed from your position."] = "Запрос отклонён: с вашей позиции это действие невозможно.",
        ["Request rejected, no operational Ammunition Depot in your current supply zone."] = "Запрос отклонён: в вашем районе снабжения нет действующего склада боеприпасов.",
        ["Request rejected, insufficient rank for this tasking request."] = "Запрос отклонён: для этого запроса недостаточно высокое звание.",
        ["Request rejected, no coalition airbase has enough supplies to fulfill this request."] = "Запрос отклонён: ни на одной авиабазе коалиции не хватает припасов.",
        ["Request rejected, Naval strike unavailable."] = "Запрос отклонён: удар с моря недоступен.",
        ["Request rejected, Naval capable asset unavailable."] = "Запрос отклонён: нет корабля, способного выполнить удар.",
        ["Request rejected, no coalition logistics zone or airbase with available helicopters to dispatch from."] = "Запрос отклонён: нет базы снабжения или авиабазы коалиции со свободными вертолётами.",
        ["Request rejected, no logistics zones within 150 km have available helicopters and supplies."] = "Запрос отклонён: в радиусе 150 км нет баз снабжения со свободными вертолётами и припасами.",
        ["Could not fetch user data"] = "Не удалось получить данные игрока",
        ["Select target area with the F10 Radio Menu"] = "Выберите район цели в радиоменю F10",
        ["No confirmed hostile sectors. Recon required."] = "Подтверждённых районов противника нет. Нужна разведка.",
        ["No launch asset available."] = "Нет доступных носителей.",
        ["No neutral zones are currently identified."] = "Нейтральные районы пока не выявлены.",
        ["No eligible sectors are currently identified."] = "Подходящие районы пока не выявлены.",
        ["No sectors available for patrol at this time."] = "Сейчас нет районов для патрулирования.",
        ["No confirmed hostile zones available. Continue recon."] = "Нет подтверждённых районов противника. Продолжайте разведку.",
        ["No validated enemy infrastructure targets are available."] = "Нет подтверждённых объектов инфраструктуры противника.",
        ["No active enemy SAM sectors are currently identified."] = "Действующие позиции ЗРК противника пока не выявлены.",
        ["Recon report"] = "Доклад разведки",
        ["Can only perform recon while airborne."] = "Разведка возможна только в воздухе.",
        ["Next report available shortly."] = "Следующий доклад будет доступен чуть позже.",
        ["Nothing in the vicinity. Next report available shortly."] = "Поблизости ничего нет. Следующий доклад будет доступен чуть позже.",
        ["Newly detected ground targets displayed on your F10 map."] = "Новые наземные цели нанесены на вашу карту F10.",

        -- Operations
        ["No active operation."] = "Нет текущей операции.",
        ["No fixed target to mark for this operation."] = "У этой операции нет неподвижной цели для метки.",
        ["Target location not available for this operation."] = "Координаты цели этой операции недоступны.",
        ["Marker placed on the F10 map."] = "Метка поставлена на карте F10.",
        ["Pilot position not found."] = "Позиция лётчика не найдена.",
        ["Mission: Rescue downed pilot"] = "Задание: спасти сбитого лётчика",
        ["Downed pilot location:"] = "Местонахождение сбитого лётчика:",
        ["Objectives:"] = "Задачи:",
        ["Target zone not found for this operation."] = "Район цели этой операции не найден.",
        ["Coordinates:"] = "Координаты:",
        ["You are now the operation leader!"] = "Теперь вы командир операции!",
        ["A joint operation member has been lost."] = "Один из участников совместной операции потерян.",
        ["A joint operation member has left the operation."] = "Один из участников вышел из совместной операции.",
        ["No operations available at this time."] = "Сейчас доступных операций нет.",
        ["You have no active operation to cancel."] = "У вас нет операции, которую можно отменить.",
        ["An operation is already active."] = "Операция уже выполняется.",
        ["Invalid joint operation join code."] = "Неверный код совместной операции.",
        ["Operation is no longer active."] = "Операция уже не выполняется.",
        ["Operation leader is no longer available."] = "Командир операции больше недоступен.",
        ["Joint operation is at maximum operating capacity."] = "В совместной операции нет свободных мест.",
        ["You are not in a joint operation."] = "Вы не участвуете в совместной операции.",
        ["You are the operation leader. Use 'Cancel Operation' to abort."] = "Вы командир операции. Чтобы прервать её, выберите «Отменить операцию».",
        ["You have left the joint operation."] = "Вы вышли из совместной операции.",
        ["Invalid operation code."] = "Неверный код операции.",
        ["CAS: no known target near the front right now. Recon can find new ones."] =
            "Поддержка войск (CAS): у фронта сейчас нет разведанных целей. Новые найдёт разведка.",
        ["Operation Aborted: no enemy troops left at the target."] = "Операция прервана: у цели не осталось войск противника.",
        ["Operation Aborted: target is already discovered."] = "Операция прервана: цель уже разведана.",
        ["Strategic Airlift unavailable: CTLD is not initialized."] = "Стратегическая перевозка недоступна: CTLD не запущен.",
        ["Strategic Airlift requires a CTLD-supported transport aircraft."] = "Для стратегической перевозки нужен транспортный самолёт или вертолёт с поддержкой CTLD.",
        ["Reinforcement unavailable: CTLD is not initialized."] = "Усиление недоступно: CTLD не запущен.",
        ["Reinforcement requires a helicopter."] = "Для усиления нужен вертолёт.",
        ["Reinforcement requires a CTLD-supported helicopter."] = "Для усиления нужен вертолёт с поддержкой CTLD.",
        ["Error: Pilot position not found."] = "Ошибка: позиция лётчика не найдена.",
        ["Strategic Airlift aborted: area unavailable."] = "Стратегическая перевозка прервана: район недоступен.",
        ["Approximate pilot location:"] = "Примерное местонахождение лётчика:",
        ["Smoke has been deployed near the pilot's location."] = "Рядом с лётчиком выставлен дым.",
        ["Downed pilot: I hear your helicopter! Blue smoke is out."] = "Сбитый лётчик: слышу ваш вертолёт! Выставил синий дым.",
        ["Blue smoke is still burning at the pilot's location."] = "Синий дым у лётчика ещё горит.",
        ["Fresh blue smoke deployed at the pilot's location."] = "У лётчика выставлен новый синий дым.",
        ["This aircraft cannot take rescue operations. A rescue helicopter is required."] =
            "На этом борту спасательные операции недоступны. Нужен спасательный вертолёт.",
        ["Load Coordinates:"] = "Координаты погрузки:",
        ["Unload coordinates:"] = "Координаты выгрузки:",
        ["Manifest:"] = "Список груза:",
        ["None"] = "нет",
        ["Exact coordinates:"] = "Точные координаты:",
        ["Approximate location coordinates:"] = "Примерные координаты:",
        ["Strategic Airlift failed: mission timer expired."] = "Стратегическая перевозка провалена: время вышло.",
        ["Return to base to claim your rewards."] = "Вернитесь на базу, чтобы получить награду.",
        ["Manifest loaded. Proceed to target area for unloading."] = "Груз по списку загружен. Следуйте в район выгрузки.",
        ["Strategic Airlift: Hold position. Ground crews are extracting the cargo..."] = "Стратегическая перевозка: оставайтесь на месте. Наземная команда выгружает груз...",
        ["Recon aerial imagery lost, remain near given coordinates"] = "Аэрофотосъёмка прервана: оставайтесь у заданных координат",
        ["Recon aerial imagery lost, maintain line of sight to target area"] = "Аэрофотосъёмка прервана: сохраняйте прямую видимость района цели",
        ["Locate and rescue the downed pilot"] = "Найти и спасти сбитого лётчика",
        ["Intercept and destroy 2 enemy aircraft or helicopters"] = "Перехватить и уничтожить 2 самолёта или вертолёта противника",
        ["Hold position on the ground, at the unloading area."] = "Оставайтесь на земле в районе выгрузки.",
        ["Conduct aerial reconnaissance deep inside enemy territory near given coordinates"] = "Провести воздушную разведку в глубоком тылу противника у заданных координат",
        ["Conduct aerial reconnaissance near given coordinates"] = "Провести воздушную разведку у заданных координат",

        -- CTLD
        ["Cannot load while airborne."] = "Погрузка в воздухе невозможна.",
        ["Cannot load: Not in a valid load zone."] = "Погрузка невозможна: вы не в зоне погрузки.",
        ["Aircraft type not supported."] = "Этот тип летательного аппарата не поддерживается.",
        ["Airlift manifest is unavailable."] = "Список груза для перевозки недоступен.",
        ["Cannot load: ammunition depot is required to access supplies in this zone."] = "Погрузка невозможна: для выдачи припасов в этом районе нужен склад боеприпасов.",
        ["Negative, unable to determine airbase for MOAB deployment."] = "Отказ: не удалось определить авиабазу для выдачи MOAB.",
        ["Negative, no MOABs available in warehouse for deployment."] = "Отказ: на складе нет бомб MOAB.",
        ["Squad deployed."] = "Отделение высажено.",
        ["Troop deployed."] = "Боец высажен.",
        ["Cannot unpack during Strategic Airlift operations."] = "Во время стратегической перевозки распаковка невозможна.",
        ["Cannot unpack while airborne."] = "Распаковка в воздухе невозможна.",
        ["Cannot unpack in this area."] = "Здесь распаковка невозможна.",
        ["Nothing to unpack."] = "Распаковывать нечего.",
        ["Negative, cannot unpack supply crate in this area."] = "Отказ: здесь нельзя распаковать ящик снабжения.",
        ["Negative, cannot unpack supply crate."] = "Отказ: ящик снабжения распаковать нельзя.",
        ["Cannot unload while airborne."] = "Выгрузка в воздухе невозможна.",
        ["Cannot unload during Strategic Airlift operations."] = "Во время стратегической перевозки выгрузка невозможна.",
        ["Cannot unload in this area."] = "Здесь выгрузка невозможна.",
        ["No cargo to unload."] = "Нет груза для выгрузки.",
        ["No CTLD assets to unload."] = "Нет грузов CTLD для выгрузки.",
        ["No enemy assets nearby."] = "Поблизости нет противника.",
        ["Logistics SITREP:"] = "СВОДКА ПО СНАБЖЕНИЮ:",
        ["Logistics SITREP"] = "СВОДКА ПО СНАБЖЕНИЮ",
        ["No coalition zones currently have supplies or production."] = "Сейчас ни в одном районе коалиции нет припасов и производства.",
        ["Cannot list cargo using CTLD. Use dynamic cargo system to see onboard cargo."] = "CTLD не показывает этот груз. Смотрите груз на борту в системе динамических грузов DCS.",
        ["Saving the campaign. Server restarting now."] = "Кампания сохраняется. Сервер перезапускается.",
        ["Server restarting now."] = "Сервер перезапускается.",
        ["No cargo onboard."] = "Груза на борту нет.",
        ["Loaded Cargo:"] = "Груз на борту:",
        ["Negative, this FARP zone is already operational."] = "Отказ: этот FARP уже работает.",
        ["Cannot construct FARP. No FARP designations available."] = "Построить FARP нельзя: свободных позывных FARP не осталось.",
        ["Failed to construct FARP."] = "Не удалось построить FARP.",
        ["FARP constructed and active."] = "FARP построен и работает.",
        ["Engineers must be deployed inside a coalition logistics zone."] = "Инженеров нужно высаживать внутри района логистики своей коалиции.",
        ["No era-eligible units to form this squad."] = "Для этой эпохи нет бойцов, чтобы сформировать отделение.",
        ["Failed to spawn squad."] = "Не удалось создать отделение.",
        ["Squad already active."] = "Отделение уже действует.",
        ["Squad group not found."] = "Группа отделения не найдена.",
        ["Unknown squad type."] = "Неизвестный тип отделения.",
        ["Squad position unavailable."] = "Позиция отделения неизвестна.",
        ["no enemy zone to engage."] = "Нет района противника для обстрела.",
        ["the nearest enemy zone has no targets left."] = "В ближайшем районе противника не осталось целей.",

        -- JTAC
        ["Area appears clear. No enemy contacts."] = "Район выглядит чистым. Противника не наблюдаю.",
        ["Visual confirmation of hostiles in AO:"] = "Визуально подтверждён противник в районе:",

        -- EWRS
        ["EWRS reports hidden."] = "Сводки EWRS отключены.",
        ["EWRS Report"] = "Сводка EWRS",
        ["PICTURE CLEAR"] = "В ВОЗДУХЕ ЧИСТО",

        -- XP and slots
        ["This slot is not allowed! Consult F10 map and warehouse stocks."] = "Этот слот недоступен! Проверьте карту F10 и остатки на складах.",
        ["< XP and Rank >"] = "< Опыт (XP) и звание >",
        ["Fatricide, hold fire!"] = "Огонь по своим! Прекратить огонь!",

        -- Map labels
        ["AIRBASE"] = "АВИАБАЗА",
        ["STRONGPOINT"] = "ОПОРНЫЙ ПУНКТ",
        ["LOGISTICS"] = "ЛОГИСТИКА",
        ["SAM SITE"] = "ПОЗИЦИЯ ЗРК",
        ["EW SITE"] = "РЛС ДАЛЬНЕГО ОБНАРУЖЕНИЯ",
        ["COMMS"] = "УЗЕЛ СВЯЗИ",
        ["FARP"] = "FARP",

        -- Theatre, AI, persistence
        ["REDFOR achieved total domination !"] = "КРАСНЫЕ добились полного превосходства!",
        ["BLUFOR achieved total domination !"] = "СИНИЕ добились полного превосходства!",
        ["Check F10 map"] = "Смотрите карту F10",
        ["Capture request failed, no capture helicopter template available (check late activation group / era)."] = "Захват не выполнен: нет шаблона вертолёта захвата (проверьте группу с поздней активацией и эпоху).",
        ["AWACS mission tasked, enroute to station."] = "ДРЛО (AWACS) получил задачу и следует на позицию.",
        ["No coalition COMMS towers active, AI tasking suspended."] = "Нет действующих вышек связи коалиции, задачи для ИИ приостановлены.",
        ["No coalition airbases active, AI tasking suspended."] = "Нет действующих авиабаз коалиции, задачи для ИИ приостановлены.",
        ["Large enemy offensive inbound!"] = "Противник начинает крупное наступление!",
        ["Arriving supplies distributed to airbases."] = "Прибывшие припасы распределены по авиабазам.",
        ["CRITICAL MISSION ERROR: this terrain is not supported."] = "КРИТИЧЕСКАЯ ОШИБКА МИССИИ: эта карта не поддерживается.",
        ["Failed to restore state. Establishing new theatre. Check logs"] = "Не удалось восстановить сохранение. Создаётся новый театр. Проверьте логи",
        ["ERROR: Mission theatre setup failed. Check logs (dcs.log) and config."] = "ОШИБКА: не удалось настроить театр миссии. Проверьте логи (dcs.log) и конфигурацию.",
        ["Persistence enabled."] = "Сохранение прогресса включено.",
        ["Persistence disabled, could not access io or lfs."] = "Сохранение прогресса отключено: нет доступа к io или lfs.",
        ["Persistence disabled in config."] = "Сохранение прогресса отключено в конфигурации.",
        ["Crossfire: your config.json could not be read and was ignored. Mission defaults are in use."] = "Crossfire: ваш config.json не читается и пропущен. Действуют настройки миссии по умолчанию.",
        ["Crossfire: your config.json is incomplete and was ignored. Mission defaults are in use."] = "Crossfire: ваш config.json неполный и пропущен. Действуют настройки миссии по умолчанию.",
        ["Mission info: config settings set to default."] = "Информация: действуют настройки по умолчанию.",
        ["(A config.json from an older version of this mission was found and skipped.)"] = "(Найден config.json от старой версии миссии, он пропущен.)",
        ["Crossfire MOTD, this message will repeat itself."] = "Crossfire: сообщение дня, оно будет повторяться.",

        -- Admin (Jupiter)
        ["Jupiter: Boom!"] = "Jupiter: Бум!",
        ["Jupiter: MOAB inbound!"] = "Jupiter: MOAB на подходе!",
        ["Jupiter: Smoke marker deployed."] = "Jupiter: дым выставлен.",
        ["Jupiter: Flare deployed."] = "Jupiter: сигнальная ракета выпущена.",
        ["Jupiter: No zone found within 10km to level up."] = "Jupiter: в радиусе 10 км нет района для повышения уровня.",
        ["Jupiter: Mission save file deleted. Restarting mission..."] = "Jupiter: файл сохранения удалён. Перезапуск миссии...",
        ["Jupiter: No zone found within 10km to set level."] = "Jupiter: в радиусе 10 км нет района для установки уровня.",
        ["Jupiter: Cleared all CTLD cached placed assets."] = "Jupiter: все сохранённые объекты CTLD удалены.",
        ["Jupiter: Mission saved."] = "Jupiter: миссия сохранена.",
        ["Jupiter: BLUFOR major offensive launched."] = "Jupiter: началось крупное наступление СИНИХ.",
        ["Jupiter: REDFOR major offensive launched."] = "Jupiter: началось крупное наступление КРАСНЫХ.",
        ["Jupiter: BLUFOR and REDFOR major offensives launched."] = "Jupiter: начались крупные наступления СИНИХ и КРАСНЫХ.",
        ["Jupiter: warehouse inventory logged"] = "Jupiter: содержимое склада записано в лог",
        ["Jupiter: Operations regenerated."] = "Jupiter: операции созданы заново.",
        ["Jupiter: Resupply completed"] = "Jupiter: снабжение выполнено",
        ["Jupiter: No airbase found within 10km for giving stock."] = "Jupiter: в радиусе 10 км нет авиабазы для выдачи запасов.",
        ["Jupiter: No zone found within 10km for capture."] = "Jupiter: в радиусе 10 км нет района для захвата.",
        ["Jupiter: Invalid multiplier. Usage: -setxpmult:<number>:<time>"] = "Jupiter: неверный множитель. Формат: -setxpmult:<number>:<time>",
        ["XP multiplier ended!"] = "Действие множителя XP закончилось!",
        ["Jupiter: unknown command"] = "Jupiter: неизвестная команда",
        ["no active group named"] = "нет активной группы с таким именем",
        ["player slots can't be respawned"] = "слоты игроков нельзя пересоздать",
        ["group has no surviving units"] = "в группе не осталось уцелевших",
    }

    ----------------------------------------------------------------------------
    -- Lines with variable parts. {n} is replaced by capture n.
    -- Third element: how to translate a capture.
    --   "term"   name from TERMS, kept as is when unknown
    --   "TERM"   name from TERMS or EXACT; the pattern is skipped when unknown
    --   "TASK"   AI task label; the pattern is skipped when unknown
    --   "OPTYPE" operation type; the pattern is skipped when unknown
    --   "line"   a complete sentence with its own translation
    --   "list"   comma separated names
    --   a table  fixed lookup, kept as is when unknown
    -- The first matching pattern wins, so specific patterns come first.
    ----------------------------------------------------------------------------
    local OPTYPES = {}
    for _, name in ipairs({ "CAP", "Strike", "SEAD", "DEAD", "CAS", "Runway Bombing", "Recon",
        "Airdrop", "Reinforcement", "Airlift", "Intercept", "CSAR", "Deep Recon", "Deep strike" }) do
        OPTYPES[name] = TERMS[name]
    end

    local TARGETS = {
        ["Communications tower"] = "вышку связи",
        ["Ammunition depot"] = "склад боеприпасов",
        ["FARP assets"] = "объекты FARP",
        ["Target"] = "цель",
    }

    local ON_OFF = { ON = "ВКЛ", OFF = "ВЫКЛ" }
    local STATUS = { ["On Station"] = "на позиции", ["Enroute"] = "в пути" }
    local NEAREST = { ["a zone"] = "ближайший район" }
    local CONVOY = { attack = "ударной колонной", capture = "колонной захвата", reinforcement = "колонной усиления" }

    local PATTERNS = {
        ------------------------------------------------------------------ server messages
        { "^Server restart in (%d+) minutes?%. Land to claim your XP%.$",
          "Перезапуск сервера через {1} мин. Совершите посадку, чтобы получить XP." },
        { "^SRS radio: ([%d%.]+) MHz (%u%u)$", "Связь SRS: {1} МГц {2}" },
        ------------------------------------------------------------------ menus
        { "^(.-) %((%d+)%) %+(%-?%d+)/min for (%d+)min$", "{1} ({2}) +{3}/мин на {4} мин", { [1] = "TERM" } },
        { "^(.+) %((%d+)%)$", "{1} ({2})", { [1] = "TERM" } },
        { "^([%d%.]+) NM$", "{1} морских миль" },
        { "^(.-) %- (%d+) supplies$", "{1} (припасы: {2})" },

        ------------------------------------------------------------------ comms
        { "^AWACS %((.-)%): ([%d%.]+) MHz AM$", "ДРЛО (AWACS), {1}: {2} МГц AM", { [1] = STATUS } },
        { "^Tanker Sector #(%d+): Drogue ([%d%.]+) MHz AM | TCN (%d+)X$",
          "Сектор танкера №{1}: конус {2} МГц AM | TACAN {3}X" },
        { "^Tanker Sector #(%d+): Drogue ([%d%.]+) MHz AM %((%d+)X%) | Boom ([%d%.]+) MHz AM %((%d+)X%)$",
          "Сектор танкера №{1}: конус {2} МГц AM ({3}X) | штанга {4} МГц AM ({5}X)" },
        { "^(.- %(.-%)): ([%d%.]+) MHz AM$", "{1}: {2} МГц AM" },
        { "^(.-): Active$", "{1}: в строю" },

        ------------------------------------------------------------------ sitmap
        { "^REDFOR controls (%d+) areas%.$", "Районов под контролем красных: {1}" },
        { "^BLUFOR controls (%d+) areas%.$", "Районов под контролем синих: {1}" },
        { "^Neutral areas: (%d+)$", "Нейтральных районов: {1}" },
        { "^Your forces control (%d+/%d+) areas%.$", "Районов под контролем ваших сил: {1}" },

        ------------------------------------------------------------------ capture and logistics
        { "^Allied forces deploying at (.-)%. Hold position for (%d+)s%.$", "Союзные войска высаживаются: {1}. Оставайтесь на месте {2} с." },
        { "^Allied forces deployed at (.-)%. Hold position%.$", "Союзные войска высажены: {1}. Оставайтесь на месте." },
        { "^Capture of (.-) failed, position not held%.$", "Захват района {1} сорван: позиция не удержана." },
        { "^Captured, %+(%d+)XP$", "Район захвачен, +{1} XP" },
        { "^Unavailable, (.-) area lost%. Stand by for next resupply or capture additional zones%.$",
          "Недоступно: район {1} потерян. Ждите следующего пополнения или захватывайте новые районы." },
        { "^Not enough local supplies%s+%((.-)%)$", "Недостаточно припасов на месте ({1})" },
        { "^Request accepted%. Aircraft dispatched for (.-) %- (.+)$", "Запрос принят. Транспортный самолёт направлен: {1}. Груз: {2}", { [2] = "term" } },
        { "^CMD%-HQ %- Negative resupply response for (.-), not enough supplies%s+%((.-)%)$",
          "Штаб: в снабжении {1} отказано, недостаточно припасов ({2})" },
        { "^FARP (.-) has been resupplied%.$", "FARP {1}: запасы пополнены." },
        { "^(.-) has been resupplied%.$", "{1}: запасы пополнены." },

        ------------------------------------------------------------------ tasking requests
        { "^Request rejected, not enough supplies%s+%((.-)%)$", "Запрос отклонён: недостаточно припасов ({1})" },
        { "^Required rank: (.-), (%d+) XP$", "Требуемое звание: {1}, {2} XP", { [1] = "term" } },
        { "^CMD%-HQ %- Negative, (.-) tasking requires (%d+/%d+) active COMMS towers%.$",
          "Штаб: отказ. Задаче «{1}» нужны действующие вышки связи: {2}.", { [1] = "TASK" } },
        { "^Request rejected, (.-) tasking requires (%d+/%d+) active COMMS towers%.$",
          "Запрос отклонён: задаче «{1}» нужны действующие вышки связи: {2}.", { [1] = "TASK" } },
        { "^Request accepted, (.-) dispatched to (.-), (%d+) supplies used%.$",
          "Запрос принят. Задача «{1}», район: {2}. Израсходовано припасов: {3}.", { [1] = "TASK" } },
        { "^Request accepted, (.-) dispatched from (.-), (%d+) supplies used%.$",
          "Запрос принят. Задача «{1}», вылет из: {2}. Израсходовано припасов: {3}.", { [1] = "TASK" } },
        { "^Request rejected, (.-) request failed %([Nn]o assets available%)%.$",
          "Запрос отклонён: задачу «{1}» выполнить нечем, нет свободных сил.", { [1] = "TASK" } },
        { "^(.-) request failed %([Nn]o assets available%)%.$",
          "Задачу «{1}» выполнить нечем: нет свободных сил.", { [1] = "TASK" } },
        { "^Request rejected, (.-) request failed%.$", "Запрос отклонён: задачу «{1}» выполнить не удалось.", { [1] = "TASK" } },
        { "^Not authorized, required rank: (.+)$", "Нет допуска. Требуемое звание: {1}", { [1] = "term" } },
        { "^Request rejected, no logistics zones within 150 km of (.-)%.$",
          "Запрос отклонён: в радиусе 150 км от района {1} нет баз снабжения." },
        { "^Request rejected, helicopter already departing from (.-)%.$", "Запрос отклонён: вертолёт уже вылетает из {1}." },
        { "^Request rejected, helicopter inbound to (.-) is not yet clear%.$",
          "Запрос отклонён: вертолёт, идущий в {1}, ещё не освободил площадку." },
        { "^Intel report, %+(%d+)XP$", "Разведданные приняты, +{1} XP" },

        ------------------------------------------------------------------ AI tasking
        { "^(.-) not available in this era$", "Задача «{1}» недоступна в выбранную эпоху", { [1] = "TASK" } },
        { "^(.-) unavailable from (.-), runway is in[op][a-z]+%.$",
          "Задача «{1}» из {2} невозможна: ВПП выведена из строя.", { [1] = "TASK" } },
        { "^(.-) unavailable from (.-), check aircraft availability, warehouse stock and tasking limits%.$",
          "Задача «{1}» из {2} невозможна: проверьте наличие самолётов, запасы склада и лимиты задач.", { [1] = "TASK" } },
        { "^(.-) unavailable for (.-), check aircraft availability, warehouse stock and tasking limits%.$",
          "Задача «{1}» для {2} невозможна: проверьте наличие самолётов, запасы склада и лимиты задач.", { [1] = "TASK" } },
        { "^(.-) unavailable from (.-), airbase cannot handle more tasks at the moment%.$",
          "Задача «{1}» из {2} невозможна: авиабаза сейчас не может принять новые задачи.", { [1] = "TASK" } },
        { "^(.-) unavailable from (.-), max tanker sectors from this airbase reached%.$",
          "Задача «{1}» из {2} невозможна: с этой авиабазы уже занят максимум секторов дозаправки.", { [1] = "TASK" } },
        { "^(.-) unavailable for (.-), no valid structures in zone%.$",
          "Задача «{1}» для {2} невозможна: в районе нет подходящих объектов.", { [1] = "TASK" } },
        { "^TANKER unavailable, maximum active tanker sectors reached%.$",
          "Танкер недоступен: занят максимум секторов дозаправки." },
        { "^TANKER unavailable, no enemy zone found for sector placement%.$",
          "Танкер недоступен: не найден район противника для размещения сектора." },
        { "^TANKER unavailable, nearest enemy area is too close to (.-) %(minimum (%d+)km%)$",
          "Танкер недоступен: район противника слишком близко к {1} (минимум {2} км)" },
        { "^TANKER unavailable, invalid sector geometry%.$", "Танкер недоступен: неверная геометрия сектора." },
        { "^TANKER unavailable, tanker template names are missing from GroupData%.COMMON_ASSETS%.$",
          "Танкер недоступен: в GroupData.COMMON_ASSETS нет имён шаблонов танкеров." },
        { "^TANKER spawn failed, verify tanker template groups%.$", "Не удалось создать танкер, проверьте группы-шаблоны." },
        { "^TANKER package on station from (.-)%.$", "Танкер из {1} вышел на позицию." },
        { "^TANKER package preparing, active in (%d+)%-(%d+) seconds%.$", "Танкер готовится, на позиции через {1}-{2} с." },
        { "^(.-) already tasked for (.+)$", "Задача «{1}» по району {2} уже назначена.", { [1] = "TASK" } },
        { "^(.-) required payload/armement not in warehouse%.$", "Задача «{1}»: на складе нет нужного вооружения.", { [1] = "TASK" } },
        { "^(.-) failed to spawn %(possibly airbase (.-) parking too small%)%.$",
          "Задача «{1}»: не удалось создать группу (возможно, на авиабазе {2} мало стоянок).", { [1] = "TASK" } },
        { "^Unable to task (.-) ,already tasked for this area$", "Задача «{1}» по этому району уже назначена.", { [1] = "TASK" } },
        { "^Capture convoy already enroute to (.+)$", "Колонна захвата уже в пути: {1}" },
        { "^Reinforcement convoy already enroute to (.+)$", "Колонна усиления уже в пути: {1}" },
        { "^Capture Helicopter already enroute to (.+)$", "Вертолёт захвата уже в пути: {1}" },
        { "^Reinforcement helicopter already enroute to (.+)$", "Вертолёт усиления уже в пути: {1}" },
        { "^(.-) captured %(ground forces moved in%)%.$", "Район {1} захвачен (вошли наземные войска)." },
        { "^Capture request failed, helicopter could not be spawned from (.-) %(template '(.-)' missing or invalid%)%.$",
          "Захват не выполнен: не удалось создать вертолёт в {1} (шаблон '{2}' отсутствует или неверен)." },
        { "^Reinforcement convoy cannot reach (.-) %(too far%)%.$", "Колонна усиления не может добраться до {1} (слишком далеко)." },
        { "^Naval strike initiated, designated area: (.-)%.$", "Удар с моря начат, район: {1}." },
        { "^CAP mission tasked for: (.+)$", "Назначено БВП (CAP): {1}" },
        { "^AWACS on station, frequency (.-) AM%.$", "ДРЛО (AWACS) на позиции, частота {1} AM." },
        { "^CAS mission tasked, engaging: (.+)$", "Назначена поддержка войск (CAS), цель: {1}" },
        { "^SEAD tasked%. Engaging from standoff range: (.+)$", "Назначено подавление ПВО (SEAD), удар с большой дистанции: {1}" },
        { "^STRIKE mission tasked, engaging: (.+)$", "Назначен удар, цель: {1}" },
        { "^Hunter CAP launched from (.+)$", "Истребители-перехватчики подняты: {1}" },

        ------------------------------------------------------------------ operations
        { "^You left an operation recently%. You can start or join another in (%d+:%d+)%.$",
          "Вы недавно покинули операцию. Начать новую или присоединиться можно через {1}." },
        { "^Elevation: (%-?%d+)m | (%-?%d+)ft$", "Высота: {1} м | {2} фт" },
        { "^(.-) %- downed pilot$", "{1}: сбитый лётчик" },
        { "^ACTIVE OPERATION: (.+)$", "ТЕКУЩАЯ ОПЕРАЦИЯ: {1}" },
        { "^Type: (.+)$", "Тип: {1}", { [1] = "term" } },
        { "^Distance to pilot: (%d+)m$", "Расстояние до лётчика: {1} м" },
        { "^Required proximity: (%d+)m$", "Требуемое расстояние: {1} м" },
        { "^Target: (.+)$", "Цель: {1}" },
        { "^(.-) is now the operation leader%.$", "Новый командир операции: {1}" },
        { "^Operation (.-) failed: all operatives lost%.$", "Операция {1} провалена: все участники потеряны." },
        { "^SITREP: (.-) operation failed!%.$", "СВОДКА: операция {1} провалена!" },
        { "^Sector ALERT: RUNWAY at (.-) is inoperative !$", "ТРЕВОГА: ВПП в районе {1} выведена из строя!" },
        { "^SITREP: RUNWAY strike successful at (.+)$", "СВОДКА: удар по ВПП успешен: {1}" },
        { "^(.-) Operation (.-) failed: all operatives left%.$", "Операция {2} провалена: все участники вышли. Тип: {1}", { [1] = "OPTYPE" } },
        { "^(Runway Bombing) (.-) operation failed, operative left%.$", "Операция {2} провалена: участник вышел. Тип: {1}", { [1] = "OPTYPE" } },
        { "^(Deep Recon) (.-) operation failed, operative left%.$", "Операция {2} провалена: участник вышел. Тип: {1}", { [1] = "OPTYPE" } },
        { "^(Deep strike) (.-) operation failed, operative left%.$", "Операция {2} провалена: участник вышел. Тип: {1}", { [1] = "OPTYPE" } },
        { "^(%a+) (.-) operation failed, operative left%.$", "Операция {2} провалена: участник вышел. Тип: {1}", { [1] = "OPTYPE" } },
        { "^Reward: (%d+) XP$", "Награда: {1} XP" },
        { "^Reward: (%d+) XP, distance: (%d+) km$", "Награда: {1} XP, расстояние: {2} км" },
        { "^Operation code: (%d+)$", "Код операции: {1}" },
        { "^Operation code: (%d+) %(joint%)$", "Код операции: {1} (совместная)" },
        { "^Operation (.-) has been cancelled by the leader%.$", "Командир отменил операцию {1}." },
        { "^Operation (.-) cancelled%.$", "Операция {1} отменена." },
        { "^Operation (.-) completed !$", "Операция {1} выполнена!" },
        { "^(.-) has joined Operation (.+)$", "{1} присоединяется к операции {2}" },
        { "^(.-) has left Operation (.+)$", "{1} выходит из операции {2}" },
        { "^(.-) Operation (.-) Initiated$", "Операция {2} начата. Тип: {1}", { [1] = "OPTYPE" } },
        { "^(.-) Operation (.-) has been initiated%.$", "Начата операция {2}. Тип: {1}", { [1] = "OPTYPE" } },
        { "^Joint Operation bonus: %+(%d+)%% XP$", "Бонус за совместную операцию: +{1}% XP" },
        { "^%[%+(%d+)%% Joint Operation Bonus with (%d+) players%]$", "[+{1}% XP за совместную операцию, игроков: {2}]" },
        { "^Joint Operation (.+)$", "Совместная операция {1}" },
        { "^Join Code: (%d+)$", "Код совместной операции: {1}" },
        { "^Leader: (.+)$", "Командир: {1}" },
        { "^Participant (%d+): (.+)$", "Участник {1}: {2}" },
        { "^You are already in an operation: (.+)$", "Вы уже участвуете в операции: {1}" },
        { "^Operation Aborted: Target zone (.-) is already being engaged by another unit%.$",
          "Операция прервана: районом {1} уже занимается другой экипаж.", { [1] = "term" } },
        { "^Land within (%d+)m of the pilot to complete the rescue%.$", "Сядьте не дальше {1} м от лётчика, чтобы завершить спасение." },
        { "^The pilot will signal with smoke again when you are within (%d+) m%.$",
          "Лётчик снова подаст дымовой сигнал, когда вы будете ближе {1} м." },
        { "^Load Area: (.+)$", "Район погрузки: {1}" },
        { "^Unload Area: (.+)$", "Район выгрузки: {1}" },
        { "^Time limit: (%d+) minutes$", "Лимит времени: {1} мин" },
        { "^Expected reward: (%d+) XP$", "Ожидаемая награда: {1} XP" },
        { "^Area: (.+)$", "Район: {1}" },
        { "^Joint operation code: (%d+)$", "Код совместной операции: {1}" },
        { "^Airlift delivered (%d+) supplies to (.+)$", "Воздушная перевозка: в район {2} доставлено припасов: {1}" },
        { "^SPLASH ONE%. Bandit down%. (%d+) of (%d+) kills confirmed, (%d+) remaining%.$",
          "SPLASH ONE. Противник сбит. Подтверждено {1} из {2}, осталось {3}." },
        { "^SPLASH ONE%. All (%d+) bandits destroyed, objectives met%.$",
          "SPLASH ONE. Все цели уничтожены ({1}), задача выполнена." },
        { "^SITREP: Successful chute deployment over (.-)%. Airdrop supplies have been processed, upgrading the sector to operational tier (%d+) / 4$",
          "СВОДКА: груз успешно сброшен на парашютах: {1}. Припасы приняты, уровень района повышен до {2} из 4" },
        { "^AIRDROP: (.-) is already at tier 4/4%.$", "СБРОС ГРУЗА: район {1} уже на уровне 4/4." },
        { "^SITREP: (.-) has reached operational tier (%d+) ?/ ?4$", "СВОДКА: район {1} достиг уровня {2}/4" },
        { "^REINFORCEMENT: (.-) is already at tier 4/4%.$", "УСИЛЕНИЕ: район {1} уже на уровне 4/4." },
        { "^CAP timer reset, stay near: (.+)$", "Таймер БВП сброшен, оставайтесь в районе: {1}" },
        { "^CAP in progress: (%-?%d+)%%$", "БВП выполняется: {1}%" },
        { "^Recon aerial imagery in progress: (%-?%d+)%%$", "Аэрофотосъёмка: {1}%" },
        { "^Recon aerial imagery concluded, found targets near (.+)$", "Аэрофотосъёмка завершена, цели обнаружены в районе: {1}" },

        ------------------------------------------------------------------ operation objectives
        { "^Clear Strongpoint (.-) of all units%.$", "Уничтожить все силы в опорном пункте {1}." },
        { "^Clear all SAM SR, SAM TR, IR Guided SAM and/or EWR components of SAM site situated near (.+)$",
          "Уничтожить РЛС обнаружения и сопровождения, ЗРК с ИК-наведением и (или) РЛС дальнего обнаружения на позиции ЗРК у: {1}" },
        { "^Clear (.-) of all SAM and support units%.$", "Уничтожить все ЗРК и подразделения обеспечения в районе {1}." },
        { "^Successfully deliver supply crates %(x(%d+)%) to (.-) via air drop%.$",
          "Доставить ящики снабжения (x{1}) в район {2} сбросом с воздуха." },
        { "^Unload x(%d+) supply crates at (.+)$", "Выгрузить ящики снабжения (x{1}) в районе {2}" },
        { "^Load manifest via CTLD at (.+)$", "Загрузить груз по списку через CTLD: {1}" },
        { "^Hold position on the ground at (.-) until the cargo is extracted%.$",
          "Оставайтесь на земле в районе {1}, пока груз не выгрузят." },
        { "^Destroy the (.-) at (.+)$", "Уничтожить {1}: {2}", { [1] = TARGETS } },
        { "^Execute a low%-level high%-speed attack to drop bombs directly above the runway at (.-) to render it inoperable$",
          "Атаковать на малой высоте и большой скорости: сбросить бомбы прямо над ВПП в районе {1} и вывести её из строя" },
        { "^Patrol the airspace above (.-) for 5 minutes%.$", "Патрулировать воздушное пространство над районом {1} в течение 5 минут." },

        ------------------------------------------------------------------ CTLD
        { "^Cannot load: Wait (%d+) seconds before loading again%.$", "Погрузка невозможна: подождите ещё {1} с." },
        { "^Airlift load must be performed at (.+)$", "Груз для этой перевозки загружается в районе: {1}" },
        { "^Cannot load: (.-) is not available to your side%.$", "Погрузка невозможна: «{1}» недоступно вашей стороне.", { [1] = "term" } },
        { "^Airlift does not request (.-)%.$", "Для этой перевозки груз «{1}» не нужен.", { [1] = "term" } },
        { "^Airlift already has enough (.-) loaded%.$", "Груза «{1}» уже загружено достаточно.", { [1] = "term" } },
        { "^Cannot load: Not enough supplies for (.-)%. Requires (%d+) supplies%.$",
          "Погрузка невозможна: не хватает припасов для «{1}». Требуется: {2}.", { [1] = "term" } },
        { "^Negative, cannot load part: (.-)%. Max parts limit reached%.$",
          "Отказ: нельзя погрузить «{1}». Достигнут лимит количества грузов.", { [1] = "term" } },
        { "^Negative, cannot load troop: (.-)%. Max troops limit reached %((%d+)%)%.$",
          "Отказ: нельзя погрузить «{1}». Достигнут лимит бойцов ({2}).", { [1] = "term" } },
        { "^Negative, cannot load: (.-), weight limit exceeded %((%d+) kg%)$",
          "Отказ: нельзя погрузить «{1}», превышен лимит массы ({2} кг)", { [1] = "term" } },
        { "^Cannot load: Maximum placed assets limit reached %((%d+)%)%.$",
          "Погрузка невозможна: достигнут лимит установленных объектов ({1})." },
        { "^Deployed (.-) %(Unpack to activate%)%.$", "Выгружено: {1}. Для активации выберите «Распаковать».", { [1] = "term" } },
        { "^(.-) deployed %(Unpack to activate%)%.$", "Высажено: {1}. Для активации выберите «Распаковать».", { [1] = "term" } },
        { "^A (.-) crate weighing (%d+) kg has been brought out and is at your 12 or 6 o'clock$",
          "Ящик «{1}» массой {2} кг выставлен: ищите его на 12 или 6 часов от вас", { [1] = "term" } },
        { "^Loaded: (.+)$", "Загружено: {1}", { [1] = "term" } },
        { "^Cannot activate squad: (.+)$", "Отделение не активировано. {1}", { [1] = "line" } },
        { "^(%d+) crate%(s%) still in the cargo bay: unload them before unpacking%.$",
          "Ящиков ещё в грузовом отсеке: {1}. Выгрузите их перед распаковкой." },
        { "^Negative, cannot unpack supply crate: (.-) can not hold more supplies%.$",
          "Отказ: ящик не распакован, район {1} не вместит больше припасов." },
        { "^Unpacked (.-) and restored (%d+) supplies to (.-)%.$",
          "Распаковано: {1}. В район {3} добавлено припасов: {2}.", { [1] = "term" } },
        { "^Negative, (.-) requires (%d+) crates, only (%d+) available%.$",
          "Отказ: для «{1}» нужно ящиков: {2}, доступно только {3}.", { [1] = "term" } },
        { "^Unpacked (.-), used (%d+) crate%(s%)$", "Распаковано: {1}, использовано ящиков: {2}", { [1] = "term" } },
        { "^Unpacked (.-) with (%d+) unit%(s%) total$", "Развёрнуто: {1}, всего единиц: {2}", { [1] = "term" } },
        { "^Unloaded (%d+) crate%(s%): (.+)$", "Выгружено ящиков: {1} ({2})", { [2] = "list" } },
        { "^(%d+) crate%(s%) could not be unloaded and remain aboard%.$",
          "Не удалось выгрузить ящиков: {1}, они остались на борту." },
        { "^Cannot unload squad: (.+)$", "Отделение не выгружено. {1}", { [1] = "line" } },
        { "^Cannot unload (.-): (.+)$", "Выгрузка невозможна («{1}»). {2}", { [1] = "term", [2] = "line" } },
        { "^Unloaded (.+)$", "Выгружено: {1}", { [1] = "term" } },
        { "^Assigned (.-) to attack (.+)$", "{1}: приказ атаковать район {2}", { [1] = "term" } },
        { "^(%-?%d+ / %d+) local available supplies%.$", "Припасы в этом районе: {1}" },
        { "^(%-?%d+) supplies across (%d+) zone%(s%)%.$", "Всего припасов: {1}, районов: {2}." },
        { "^(.-%d+/%d+%s+%+%-?%d+) / minute$", "{1} в минуту" },
        { "^(.-) x(%d+) %(stores: (%d+) supplies%)$", "{1} x{2} (припасов: {3})", { [1] = "term" } },
        { "^(.-) x(%d+) %(required: (%d+)%)$", "{1} x{2} (нужно ящиков: {3})", { [1] = "term" } },
        { "^(.-) x(%d+)$", "{1} x{2}", { [1] = "TERM" } },
        { "^Total Weight: (%d+) / (%d+) kg$", "Общая масса: {1} / {2} кг" },
        { "^Cannot construct FARP%. The area (%d+) m ahead of you is water%.$",
          "Построить FARP нельзя: в {1} м перед вами вода." },
        { "^Cannot construct FARP%. Too close to (.-) %((%d+) m%)%. Must be at least (%d+) m from any zone%.$",
          "Построить FARP нельзя: слишком близко ({1}, {2} м). Нужно не менее {3} м от любого района.", { [1] = NEAREST } },
        { "^Cannot construct FARP%. Requires (%d+) supply crates nearby, found (%d+)%.$",
          "Построить FARP нельзя: рядом нужно ящиков снабжения: {1}, найдено: {2}." },
        { "^FARP constructed at (.-) and active%.$", "FARP построен и работает: {1}." },
        { "^Sector ALERT: (.-) FARP has been destroyed%.$", "ТРЕВОГА: FARP уничтожен ({1})" },
        { "^Engineers deployed at (.-), supply production increased%.$",
          "Инженеры работают в районе {1}: производство припасов увеличено." },
        { "^Sabotage team active near (.-): enemy production disrupted%.$",
          "Диверсанты действуют у района {1}: производство противника нарушено." },
        { "^Sabotage team destroyed the COMMS tower at (.-)%.$", "Диверсанты уничтожили вышку связи: {1}." },
        { "^Sabotage team near (.-) has withdrawn; production restored%.$",
          "Диверсанты у района {1} отошли, производство восстановлено." },
        { "^Engineers at (.-) have completed their task%.$", "Инженеры в районе {1} завершили работу." },
        { "^Sabotage team must be deployed within (%d+) m of an enemy supply zone %(Airbase, FARP or Logistics%)%.$",
          "Диверсантов нужно высаживать не дальше {1} м от района снабжения противника (авиабаза, FARP или логистика)." },
        { "^nearest target is ([%d%.]+) km away, mortar range is ([%d%.]+) km%.$",
          "До ближайшей цели {1} км, дальность миномёта {2} км." },
        { "^(.-) active%.$", "{1}: задача начата.", { [1] = "TERM" } },

        ------------------------------------------------------------------ JTAC
        { "^(.-) JTAC on station at (.-)%.$", "JTAC {1} на позиции: {2}." },
        { "^(.-) JTAC targeting (.+)$", "JTAC {1}: цель {2}" },
        { "^Laser Code: (%d+)$", "Код лазера: {1}" },
        { "^(.-) JTAC: No targets found for priority '(.-)'%. Engaging targets of opportunity%.$",
          "JTAC {1}: целей с приоритетом «{2}» нет. Работаю по любым обнаруженным целям.", { [2] = "term" } },
        { "^(.-) JTAC: No targets found at (.-), standing by%.$", "JTAC {1}: целей в районе {2} нет, жду." },
        { "^(.-) JTAC: RTB$", "JTAC {1}: возвращаюсь на базу (RTB)" },
        { "^Supplies returned to (.-)%.$", "Припасы возвращены: {1}." },
        { "^SITREP: Lost contact with JTAC (.+)$", "СВОДКА: потеряна связь с JTAC {1}" },
        { "^(.-) JTAC: No targets available$", "JTAC {1}: целей нет" },
        { "^(.-) JTAC scanning%.%.%. No targets locked%.$", "JTAC {1}: веду поиск... Цель не захвачена." },
        { "^Priority: (.+)$", "Приоритет: {1}", { [1] = "term" } },
        { "^Alt: (%-?%d+)m | (%-?%d+)ft$", "Высота: {1} м | {2} фт" },
        { "^(.-) JTAC Intelligence Report$", "JTAC {1}: разведсводка" },
        { "^Zone: (.+)$", "Район: {1}" },
        { "^(%d+)x Structure$", "Сооружения: {1}" },
        { "^(.-) JTAC: No active target for smoke%.$", "JTAC {1}: нет цели для дыма." },
        { "^(.-) JTAC: Out of smoke canisters%.$", "JTAC {1}: дымовые шашки кончились." },
        { "^(.-) JTAC: Smoke marker in effect, (%d+) left in stock$", "JTAC {1}: дым выставлен, осталось шашек: {2}" },
        { "^(.-) JTAC: Too far to deploy smoke accurately%.$", "JTAC {1}: слишком далеко для точной постановки дыма." },
        { "^(.-) JTAC priority updated: (.+)$", "JTAC {1}: новый приоритет: {2}", { [2] = "term" } },
        { "^(.-) JTAC priority cleared%.$", "JTAC {1}: приоритет сброшен." },
        { "^(%a+ %d+%-%d+) JTAC$", "JTAC {1}" },
        { "^(%a+ %d+%-%d+) JTAC (.+)$", "JTAC {1}: {2}" },

        ------------------------------------------------------------------ EWRS
        { "^EWRS enabled, detection radius set to ([%d%.]+) NM$", "EWRS включён, радиус обнаружения: {1} морских миль" },

        ------------------------------------------------------------------ XP, ranks, slots
        { "^Rank: (.+)$", "Звание: {1}", { [1] = "term" } },
        { "^Missions Completed: (%d+)$", "Выполнено заданий: {1}" },
        { "^Next Rank: (.+)$", "Следующее звание: {1}", { [1] = "term" } },
        { "^MOAB: (%d+) enemy kills, %+(%d+) XP pending %- land to claim$",
          "MOAB: уничтожено целей: {1}. +{2} XP будут начислены после посадки" },
        { "^Post%-Flight Debrief: %+(%d+) XP$", "Разбор полёта: +{1} XP" },
        { "^Aircraft destroyed, %+(%d+)XP$", "Самолёт уничтожен, +{1} XP" },
        { "^Helicopter destroyed, %+(%d+)XP$", "Вертолёт уничтожен, +{1} XP" },
        { "^Infantry kill, %+(%d+)XP$", "Пехотинец уничтожен, +{1} XP" },
        { "^SAM unit kill, %+(%d+)XP$", "Элемент ЗРК уничтожен, +{1} XP" },
        { "^Ship destroyed, %+(%d+)XP$", "Корабль потоплен, +{1} XP" },
        { "^Vehicle destroyed, %+(%d+)XP$", "Техника уничтожена, +{1} XP" },
        { "^(.-) ejected! %+(%d+) XP %((%d+)%% of XP%)$", "{1}: катапультирование! +{2} XP ({3}% от XP)" },
        { "^Rank Up! New Rank: (.+)$", "Повышение! Новое звание: {1}", { [1] = "term" } },

        ------------------------------------------------------------------ zones and theatre
        { "^SITREP: Resupply Aircraft inbound for (.-) aborted!$", "СВОДКА: транспортный рейс в {1} сорван!" },
        { "^Frontline forces looted (%d+) supplies from (.+)$", "Передовые части захватили припасы ({1}) в районе {2}" },
        { "^SITREP: Allied forces lost control of (.-)%.$", "СВОДКА: союзные войска потеряли контроль над районом {1}." },
        { "^SITREP: Allied forces have occupied (.-)%.$", "СВОДКА: союзные войска заняли район {1}." },
        { "^SITREP: (.-) is now neutral territory%.$", "СВОДКА: район {1} теперь нейтральный." },
        { "^Sector ALERT: (.-) has lost its communications tower%.$", "ТРЕВОГА: район {1} потерял вышку связи." },
        { "^SITREP: COMMS (.-) has rebuilt its communications tower%.$", "СВОДКА: вышка связи в районе {1} восстановлена." },
        { "^Sector ALERT: Secondary explosions confirmed at (.-)%. Field reports indicate (%d+) supplies were lost in the blast and subsequent fires%.$",
          "ТРЕВОГА: вторичные взрывы в районе {1}. По докладам, от взрыва и пожаров потеряно припасов: {2}." },
        { "^SITREP: (.-) supply storage and production depot has been rebuilt%.$",
          "СВОДКА: склад и производство припасов в районе {1} восстановлены." },
        { "^SITREP: (.-) is operational%.$", "СВОДКА: {1} снова в строю." },
        { "^SITREP: (.-) has been reinforced%.$", "СВОДКА: район {1} получил подкрепление." },
        { "^SITREP: Lost contact with (%a+) convoy sent to (.+)$",
          "СВОДКА: потеряна связь с {1}, направленной в район {2}", { [1] = CONVOY } },
        { "^SITREP: Attack convoy sent to (.-) has completed its task%.$", "СВОДКА: ударная колонна в районе {1} выполнила задачу." },
        { "^Recon task has discovered (.+)$", "Разведка обнаружила: {1}" },
        { "^RESUPPLY Cargo aircraft inbound for (.+)$", "СНАБЖЕНИЕ: транспортный самолёт направляется в {1}" },
        { "^RESUPPLY Airdrop aircraft inbound for (.+)$", "СНАБЖЕНИЕ: самолёт с десантируемым грузом направляется в {1}" },
        { "^RESUPPLY Airlift aircraft inbound for (.+)$", "СНАБЖЕНИЕ: самолёт воздушной перевозки направляется в {1}" },
        { "^RESUPPLY Airdrop packaged secured at (.+)$", "СНАБЖЕНИЕ: сброшенный груз принят: {1}" },
        { "^Assets received: (.+)$", "Получено: {1}", { [1] = "list" } },
        { "^CRITICAL MISSION ERROR: No eligible scenarios found for theatre: (.+)$",
          "КРИТИЧЕСКАЯ ОШИБКА МИССИИ: нет подходящих сценариев для театра: {1}" },
        { "^CRITICAL MISSION ERROR: No available zones defined for theatre: (.+)$",
          "КРИТИЧЕСКАЯ ОШИБКА МИССИИ: не заданы районы для театра: {1}" },
        { "^CRITICAL MISSION ERROR: blue_airbase and/or red_airbase not defined in config for theater: (.+)$",
          "КРИТИЧЕСКАЯ ОШИБКА МИССИИ: в конфигурации не заданы blue_airbase и (или) red_airbase для театра: {1}" },

        ------------------------------------------------------------------ map labels
        { "^T:(%d+)/4(.*)$", "Ур. {1}/4{2}" },
        { "^Convoys: (%d+)$", "Колонн: {1}" },
        { "^Helicopters: (%d+)$", "Вертолётов: {1}" },
        { "^Rebuild in T%-(%d+) min$", "Восстановление через {1} мин" },
        { "^Runway INOP T%-(%d+) min$", "ВПП не работает ещё {1} мин" },
        { "^Tanker Sector #(%d+)$", "Сектор танкера №{1}" },
        { "^DROGUE: (.-) AM / (.-)X$", "КОНУС: {1} AM / {2}X" },
        { "^BOOM: (.-) AM / (.-)X$", "ШТАНГА: {1} AM / {2}X" },
        { "^AWACS ([%d%.%-]+) AM$", "ДРЛО (AWACS) {1} AM" },
        { "^(.-) Operational$", "{1}: работает" },

        ------------------------------------------------------------------ admin (Jupiter)
        { "^Jupiter: Leveled up zone: (.+)$", "Jupiter: уровень района повышен: {1}" },
        { "^Jupiter: Set zone (.-) to level: (%d+)$", "Jupiter: району {1} задан уровень: {2}" },
        { "^Jupiter: No zone found within 10km for (.-) tasking%.$",
          "Jupiter: в радиусе 10 км нет района для задачи «{1}».",
          { [1] = { ["Attack Convoy"] = "ударная колонна", CAS = "CAS", JTAC = "JTAC", Strike = "удар",
                    SEAD = "SEAD", CAP = "CAP", AWACS = "AWACS", Recon = "разведка" } } },
        { "^Jupiter: %+(%d+) unclaimed XP %(now (%d+)%)%.$", "Jupiter: +{1} неполученных XP (теперь {2})." },
        { "^Jupiter: Added (%d+) unclaimed XP to (%d+) players within 500m%.$",
          "Jupiter: добавлено {1} неполученных XP, игроков в радиусе 500 м: {2}." },
        { "^Jupiter: selected eras are(.*)$", "Jupiter: выбранные эпохи:{1}" },
        { "^Jupiter: No airbase found for airbase (.+)$", "Jupiter: авиабаза не найдена: {1}" },
        { "^Jupiter: %.%.(.-) warehouse inventory$", "Jupiter: склад района {1}" },
        { "^Jupiter: Destroyed (%d+) airborne objects in (%d+)m radius%.$",
          "Jupiter: уничтожено воздушных объектов: {1}, радиус {2} м." },
        { "^Jupiter: Destroyed (%d+) objects in (%d+)m radius%.$", "Jupiter: уничтожено объектов: {1}, радиус {2} м." },
        { "^Jupiter: You have been awarded (%d+) XP!$", "Jupiter: вам начислено {1} XP!" },
        { "^Jupiter: Added (%d+) XP to (%d+) players within 500m%. %(Found (%d+) units total%)$",
          "Jupiter: добавлено {1} XP, игроков в радиусе 500 м: {2} (всего найдено единиц: {3})" },
        { "^Jupiter: Added (.-) of (.-) to (.-) warehouse%.$", "Jupiter: на склад {3} добавлено {1} шт.: {2}" },
        { "^Jupiter: Added (%-?%d+) to (.+)$", "Jupiter: добавлено припасов: {1}, район {2}" },
        { "^Active groups: (%d+)$", "Активных групп: {1}" },
        { "^Active units: (%d+)$", "Активных единиц: {1}" },
        { "^Jupiter: cannot replace group: (.+)$", "Jupiter: нельзя заменить группу: {1}", { [1] = "line" } },
        { "^no active group named '(.-)'$", "нет активной группы с именем '{1}'" },
        { "^(.-) would end up out of open water$", "{1} окажется вне открытой воды" },
        { "^(.-) would end up in water$", "{1} окажется в воде" },
        { "^(%d+) player%(s%) parked on deck would be destroyed, add :force to proceed$",
          "будут уничтожены игроки на палубе: {1}. Добавьте :force, чтобы продолжить" },
        { "^Jupiter: (.-) replaced at marker%.$", "Jupiter: группа {1} перемещена к метке." },
        { "^XP multiplier %(x([%d%.]+)%) active for ([%d%.]+) minutes!$", "Множитель XP (x{1}) действует {2} мин!" },

        ------------------------------------------------------------------ general "A - B" lines
        { "^(.-) %- (.+)$", "{1}: {2}", { [1] = "OPTYPE", [2] = "term" } },
        { "^(.-) %- (.+)$", "{1}: {2}", { [1] = "term", [2] = "OPTYPE" } },
    }

    ----------------------------------------------------------------------------
    -- Engine
    ----------------------------------------------------------------------------
    local translateLine -- forward declaration

    local function translateList(text)
        if TERMS[text] then return TERMS[text] end
        local parts = {}
        for item in string.gmatch(text .. ", ", "(.-), ") do
            parts[#parts + 1] = TERMS[item] or item
        end
        return table.concat(parts, ", ")
    end

    --- Returns the translated capture, or nil when a required lookup fails.
    local function mapCapture(value, mapper)
        if mapper == nil then return value end
        if type(mapper) == "table" then return mapper[value] or value end
        if mapper == "term" then return TERMS[value] or value end
        if mapper == "TERM" then return TERMS[value] or EXACT[value] end
        if mapper == "TASK" then return TASKS[value] end
        if mapper == "OPTYPE" then return OPTYPES[value] end
        if mapper == "line" then return translateLine(value) end
        if mapper == "list" then return translateList(value) end
        return value
    end

    local function applyPattern(entry, ...)
        local captures = { ... }
        local mappers = entry[3]
        if mappers then
            for index, mapper in pairs(mappers) do
                local mapped = mapCapture(captures[index], mapper)
                if mapped == nil then return nil end
                captures[index] = mapped
            end
        end
        return (string.gsub(entry[2], "{(%d)}", function(n) return captures[tonumber(n)] end))
    end

    --- EWRS contact lines are column formatted and need their own handling.
    local function translateEwrs(text)
        local name, bearing, range, alt, aspect = string.match(text,
            "^(.-)%s+BRAA (%d+)° /%s*(%d+)nm%s+ALT (%-?%d+)%s+ASPECT (%a+)$")
        if name then
            return string.format("%-16s BRAA %s° / %s миль  ВЫС %s фт  РАКУРС %s",
                name, bearing, range, alt, ASPECTS[aspect] or aspect)
        end
        local merged = string.match(text, "^(.-)%s+MERGED$")
        if merged then
            return string.format("%-16s  MERGED (вплотную)", merged)
        end
        return nil
    end

    --- Carrier navaid lines, e.g. "CVN-74: ATC 127.500 MHz | TCN 74X | ACLS ON"
    local function translateNavaids(text)
        local head, state = string.match(text, "^(.-: .*)ACLS (O[NF]F?)$")
        if not head or not ON_OFF[state] then return nil end
        head = string.gsub(head, " MHz", " МГц")
        head = string.gsub(head, "ICLS Ch ", "ICLS канал ")
        return head .. "ACLS " .. ON_OFF[state]
    end

    local function translateCore(text)
        local result = EXACT[text] or TERMS[text]
        if result then return result end

        result = translateEwrs(text) or translateNavaids(text)
        if result then return result end

        for i = 1, #PATTERNS do
            local entry = PATTERNS[i]
            if string.find(text, entry[1]) then
                result = applyPattern(entry, string.match(text, entry[1]))
                if result then return result end
            end
        end
        return nil
    end

    translateLine = function(line)
        local lead, body, trail = string.match(line, "^([ \t]*)(.-)([ \t]*)$")
        if not body or body == "" then return line end

        -- List prefixes ("- " or "1. ") are kept and the rest is translated.
        local mark, rest = string.match(body, "^(%- )(.+)$")
        if not mark then mark, rest = string.match(body, "^(%d+%. )(.+)$") end
        if mark then
            local result = translateCore(rest)
            if result then return lead .. mark .. result .. trail end
        end

        local result = translateCore(body)
        if result then return lead .. result .. trail end
        return line
    end

    --- Translate a message of any number of lines. Never raises an error.
    ---@param text any
    ---@return any
    function L.translate(text)
        if type(text) ~= "string" or L.getLanguage() ~= "ru" then return text end
        local ok, result = pcall(string.gsub, text, "[^\n]+", translateLine)
        if ok then return result end
        if env and env.info then env.info("[Crossfire localization] " .. tostring(result)) end
        return text
    end

    ----------------------------------------------------------------------------
    -- Hooks into the DCS text functions
    ----------------------------------------------------------------------------
    local unpackArgs = unpack or table.unpack

    local function wrap(api, name, ...)
        local original = api and api[name]
        if type(original) ~= "function" then return end
        local positions = { ... }
        api[name] = function(...)
            local count = select("#", ...)
            local args = { ... }
            for _, position in ipairs(positions) do
                if position <= count then args[position] = L.translate(args[position]) end
            end
            return original(unpackArgs(args, 1, count))
        end
    end

    local action = trigger and trigger.action
    wrap(action, "outText", 1)
    wrap(action, "outTextForCoalition", 2)
    wrap(action, "outTextForCountry", 2)
    wrap(action, "outTextForGroup", 2)
    wrap(action, "outTextForUnit", 2)
    wrap(action, "markToAll", 2, 5)
    wrap(action, "markToCoalition", 2, 6)
    wrap(action, "markToGroup", 2, 6)
    wrap(action, "textToAll", 8)
    wrap(action, "setMarkupText", 2)

    wrap(missionCommands, "addSubMenu", 1)
    wrap(missionCommands, "addCommand", 1)
    wrap(missionCommands, "addSubMenuForCoalition", 2)
    wrap(missionCommands, "addCommandForCoalition", 2)
    wrap(missionCommands, "addSubMenuForGroup", 2)
    wrap(missionCommands, "addCommandForGroup", 2)

    L.installed = true
    if env and env.info then env.info("[Crossfire localization] installed, default language: ru") end
end)()
