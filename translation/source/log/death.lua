-- Endings of games: the death screen, the score list and the character dump.
-- The score files themselves stay English; only what is shown comes here.
do
  local MON = { Jan = "січня", Feb = "лютого", Mar = "березня", Apr = "квітня", May = "травня", June = "червня", July = "липня",
    Aug = "серпня", Sept = "вересня", Oct = "жовтня", Nov = "листопада", Dec = "грудня" }
  local function dates(s)
    return (gsub(s, "^(%a+) (%d+), (%d%d%d%d)$", function(m, d, y) return MON[m] and d .. " " .. MON[m] .. " " .. y .. " р." end))
  end
  -- causes that are no names of things or monsters: nominative, genitive
  local AUX = {}
  for l in gmatch([[
a magical explosion|магічний вибух|магічного вибуху
accursed screaming|проклятий вереск|проклятого вереску
arc of chain lightning|дуга ланцюгової блискавки|дуги ланцюгової блискавки
arcjolt|дуговий розряд|дугового розряду
blast of fiery breath|вогняний подих|вогняного подиху
blast of icy breath|крижаний подих|крижаного подиху
blast of magical radiation|магічне випромінювання|магічного випромінювання
blast of searing breath|пекучий подих|пекучого подиху
blast of sparks and slag|іскри та шлак|іскор і шлаку
Lee's Rapid Deconstruction|закляття Лі «Швидка деконструкція»|закляття Лі «Швидка деконструкція»
Olgreb's Toxic Radiance|«Отруйне сяйво Олґреба»|«Отруйного сяйва Олґреба»
Shatter|закляття «Розтрощення»|закляття «Розтрощення»
Freeze|закляття «Заморожування»|закляття «Заморожування»
a beckoning gale|вітер-закликач|вітру-закликача
a malign offering|лиха офіра|лихої офіри
a resonance strike|резонансний удар|резонансного удару
angry trees|сердиті дерева|сердитих дерев
burning poison|палаюча отрута|палаючої отрути
dispel undead|вигнання нежиті|вигнання нежиті
divine providence|боже провидіння|божого провидіння
frigid sleet|крижана мряка|крижаної мряки
nerve-wracking pain|нестерпний біль|нестерпного болю
psychic fangs|психічні ікла|психічних ікл
static electricity|статична електрика|статичної електрики
the air|саме повітря|самого повітря
the raging water|розбурхана вода|розбурханої води
vampiric draining|вампірське висмоктування|вампірського висмоктування
chain of chaos|ланцюг хаосу|ланцюга хаосу
cleansing flame|очисне полумʼя|очисного полумʼя
the Shining One's cleansing flame|очисне полумʼя Сяйного|очисного полумʼя Сяйного
combustion breath|вибуховий подих|вибухового подиху
concentrated venom|згущена отрута|згущеної отрути
creeping frost|повзучий мороз|повзучого морозу
creeping shadow|повзуча тінь|повзучої тіні
curare-induced apnoea|ядуха від кураре|ядухи від кураре
damnation|прокляття Пекла|прокляття Пекла
great icy blast|потужний крижаний вибух|потужного крижаного вибуху
infestation|нашестя скарабеїв|нашестя скарабеїв
lightning rod|громовідвід|громовідводу
lightning bolt|блискавка|блискавки
mindburst bolt|вибух розуму|вибуху розуму
scorch|обпалення|обпалення
static discharge|статичний розряд|статичного розряду
the storm|буря|бурі
toxic bog|отруйне болото|отруйного болота
toxic radiance|отруйне сяйво|отруйного сяйва
vortex|вихор|вихору
warp body|викривлення тіла|викривлення тіла
wretched star|мерзенна зоря|мерзенної зорі
entering Gulch|вхід до Ущелини|входу до Ущелини
ignited by their inner flame|займання від внутрішнього полумʼя|займання від внутрішнього полумʼя
ignited by their pet|займання від улюбленця|займання від улюбленця
ignited by themself|займання власними руками|займання власними руками
set off by their pet|вибух через улюбленця|вибуху через улюбленця
set off by themself|вибух власними руками|вибуху власними руками
poison|отрута|отрути
pain|біль|болю
wild magic|дика магія|дикої магії
miscast|невдале закляття|невдалого закляття
wall|стіна|стіни
Xom's destruction|руйнація Ксома|руйнації Ксома
Xom's lightning strike|блискавка Ксома|блискавки Ксома
the player character|ви самі|вас самих
player character|ви самі|вас самих
unknown source|невідоме джерело|невідомого джерела
]], "[^\n]+") do
    local k, a, b = match(l, "^(.-)|(.-)|(.*)$")
    AUX[k] = { a, b }
  end
  local WRATH = {}
  for w in gmatch("wrath fury anger rage enmity ire touch retribution displeasure vengeance malice annoyance spite hatred temper will rage touch doom darkness greed adversity disappointment progress memory rancor meddling capriciousness bugginess", "%a+") do WRATH[w] = true end
  -- a name in the given case; an unknown one stays as it is
  local function name(s, c)
    if s == "you" or s == "themself" then return ({ "ви самі", "себе", "собі", "себе", "собою" })[c or 1] end
    local bare_ = gsub(gsub(s, "^[Tt]he ", ""), "^an? ", "")
    local x = AUX[s] or AUX[bare_]
    if x then return x[c == 2 and 2 or 1] end
    local what, god = match(bare_, "^([%l ]+) of (%u.*)$")
    if what and WRATH[match(what, "(%l+)$")] and nm(god, 2) then return (c == 2 and "гніву " or "гнів ") .. nm(god, 2) end
    local k, m = match(s, "^(%l+ing) the (.+) mutation$")
    if k == "gaining" or k == "losing" then return (k == "gaining" and "поява" or "втрата") .. " мутації (" .. m .. ")" end
    m = match(s, "^gaining the (.+) transformation$") or match(s, "^losing the (.+) form$")
    if m then return "зміна подоби (" .. (nm(m, 1) or m) .. ")" end
    local own = match(s, "^(.+)'s? ghost$")
    if own then return (c == 2 and "привида" or "привид") .. " (" .. own .. ")" end
    return nm(s, c or 1) or nm(bare_, c or 1) or U[bare_] or ui1(s) or bare_
  end
  local function by(s) return gsub(gsub(s, "^[Bb]y ", ""), "^an? ", "") end

  -- { English pattern, the words, case of capture 1, case of capture 2 }
  local CAUSE = {
    { "^Slain by (.-)'s?'?s? death curse$", "Смерть від передсмертного прокляття (%1)", 1 },
    { "^Slain by (.+)'s's death curse$", "Смерть від передсмертного прокляття (%1)", 1 },
    { "^Slain by (.+)'s death curse$", "Смерть від передсмертного прокляття (%1)", 1 },
    { "^Slain by (.+)$", "Смерть від %1", 2 },
    { "^Mangled by (.+)$", "Жорстока смерть від %1", 2 },
    { "^Demolished by (.+)$", "Нищівна смерть від %1", 2 },
    { "^Annihilated by (.+)$", "Миттєва смерть від %1", 2 },
    { "^Headbutted by (.+)$", "Смерть від удару головою (%1)", 1 },
    { "^Rolled over by (.+)$", "Розчавлення (%1)", 1 },
    { "^Squashed by (.+)$", "Розчавлення (%1)", 1 },
    { "^Impaled on (.+)'s? spines$", "Смерть на шпичаках (%1)", 1 },
    { "^Succumbed to poison %((.+)%)$", "Смерть від отрути (%1)", 1 },
    { "^Succumbed to their own poison$", "Смерть від власної отрути" },
    { "^Succumbed to their own (.+)$", "Смерть від власної отрути (%1)", 1 },
    { "^Succumbed to barbed spike wounds$", "Смерть від ран зазубреного шипа" },
    { "^Succumbed to poison$", "Смерть від отрути" },
    { "^Succumbed to (.+)'s? poison$", "Смерть від отрути (%1)", 1 },
    { "^Succumbed to (.-)'s? ([%l%- ]+)$", "Смерть від отрути (%1: %2)", 1, 1 },
    { "^Succumbed to (.+)$", "Смерть від %1", 2 },
    { "^Engulfed by a cloud of (.+)$", "Смерть від хмари: %1", 1 },
    { "^Engulfed by a (.+)$", "Смерть від %1", 2 },
    { "^Engulfed by their own cloud of (.+)$", "Смерть від власної хмари: %1", 1 },
    { "^Engulfed by their own (.+)$", "Смерть від власної хмари: %1", 1 },
    { "^Engulfed by (.-)'s? (.+)$", "Смерть від хмари: %2 (%1)", 1, 1 },
    { "^Shot with (.+) by (.-)$", "Смерть від %1 (стрілець: %2)", 2, 1 },
    { "^Hit by (.+) thrown by (.-)$", "Смерть від %1 (метальник: %2)", 2, 1 },
    { "^Shot by (.+)$", "Смерть від пострілу %1", 2 },
    { "^Hit from afar by (.+)$", "Смерть здалеку від %1", 2 },
    { "^Blasted by (.+)$", "Смерть від чарів %1", 2 },
    { "^Killed from afar by themself$", "Смерть від власної руки" },
    { "^Killed from afar by (.+)$", "Смерть здалеку від %1", 2 },
    { "^Killed by their own (.+)$", "Смерть від власних чарів (%1)", 1 },
    { "^Killed by triggering (.+)$", "Смерть у пастці (%1)", 1 },
    { "^Killed by wild magic$", "Смерть від дикої магії" },
    { "^Killed by mirror damage$", "Смерть від віддзеркаленої шкоди" },
    { "^Killed by divine wrath$", "Смерть від божого гніву" },
    { "^Killed by a reflected bolt$", "Смерть від відбитого пострілу" },
    { "^Killed by a reflected (.+)$", "Смерть від відбитого пострілу (%1)", 1 },
    { "^Killed by an exploding monster$", "Смерть від вибуху монстра" },
    { "^Killed by an exploding (.+)$", "Смерть від вибуху (%1)", 1 },
    { "^Killed for Xom's enjoyment$", "Смерть на втіху Ксомові" },
    { "^Killed themself with bad targeting$", "Смерть від власного хибного прицілу" },
    { "^Killed themself with a badly aimed (.+)$", "Смерть від власного хибного прицілу (%1)", 1 },
    { "^Killed themself with a bounced beam$", "Смерть від власного рикошету" },
    { "^Killed themself with a bounced (.+)$", "Смерть від власного рикошету (%1)", 1 },
    { "^Shot themself with a beam$", "Постріл у себе" },
    { "^Shot themself with (.+)$", "Постріл у себе (%1)", 1 },
    { "^Killed by (.+)$", "Смерть від %1", 2 },
    { "^Turned to ash by lava$", "Смерть у лаві: лишився самий попіл" },
    { "^Took a swim in molten lava$", "Купання в розплавленій лаві" },
    { "^Soaked and fell apart$", "Смерть у воді: розмокли бинти" },
    { "^Sank and fell apart$", "Смерть на дні: тіло розпалося" },
    { "^Drowned by (.+)$", "Смерть під водою (%1)", 1 },
    { "^Drowned$", "Смерть під водою" },
    { "^Forgot to exist$", "Забуто, як існувати" },
    { "^Forgot to breathe$", "Забуто, як дихати" },
    { "^Collapsed under their own weight$", "Смерть під власною вагою" },
    { "^Slipped on a banana peel$", "Падіння на банановій шкірці" },
    { "^Got out of the dungeon alive$", "Вихід із підземелля живцем" },
    { "^Got out of the dungeon$", "Вихід із підземелля" },
    { "^Safely got out of the dungeon$", "Безпечний вихід із підземелля" },
    { "^Escaped with the Orb$", "Втеча зі Сферою" },
    { "^Quit the game$", "Гру покинуто" },
    { "^Entered wizard mode$", "Перехід у режим чаклуна" },
    { "^Entered explore mode$", "Перехід у режим дослідження" },
    { "^Drained of all life by (.+)$", "Втрата всіх життєвих сил (%1)", 1 },
    { "^Drained of all life$", "Втрата всіх життєвих сил" },
    { "^Starved to death$", "Смерть від голоду" },
    { "^Frozen to death by (.+)$", "Смерть від холоду (%1)", 1 },
    { "^Frozen to death$", "Смерть від холоду" },
    { "^Incinerated by (.+)$", "Смерть у вогні (%1)", 1 },
    { "^Burnt to a crisp$", "Смерть у вогні" },
    { "^Disjoined by (.+)$", "Смерть від розриву простору (%1)", 1 },
    { "^Rotted away (%(.+%))$", "Смерть від гниття %1", 0 },
    { "^Rotted away$", "Смерть від гниття" },
    { "^Smitten by (.+)$", "Кара від руки %1", 2 },
    { "^Turned to stone$", "Перетворення на камінь" },
    { "^Died$", "Смерть" },
    { "^Fell down a flight of stairs$", "Падіння зі сходів" },
    { "^Fell down through a gate$", "Падіння крізь браму" },
    { "^Splashed by (.+)'s? acid$", "Смерть від кислоти (%1)", 1 },
    { "^Splashed with acid$", "Смерть від кислоти" },
    { "^Asphyxiated$", "Смерть від задухи" },
    { "^Blew themself up$", "Смерть від власного вибуху" },
    { "^Blown up by (.+)$", "Смерть від вибуху (%1)", 1 },
    { "^Became unviable by (.+)$", "Втрата життєздатності (%1)", 1 },
    { "^Thrown by (.+)$", "Смерть від кидка (%1)", 1 },
    { "^Collided with (.+)$", "Смерть від зіткнення (%1)", 1 },
    { "^Tarried too long and was consumed by Zot$", "Зволікання: здобич Зота" },
    { "^Constricted to death by (.+)$", "Смерть в обіймах %1", 2 },
    { "^Nibbled to death by software bugs$", "Смерть від програмних помилок" },
  }
  local function cause(s)
    s = gsub(s, "^%l", upper)
    for _, c in ipairs(CAUSE) do
      local a, b = match(s, c[1])
      if a then
        local x = c[3] == 0 and a or c[3] and name(c[2] == "Смерть від %1" and by(a) or a, c[3]) or ""
        local y = c[4] and name(b, c[4]) or ""
        return (gsub(c[2], "%%(%d)", function(n) return n == "1" and x or y end))
      end
    end
  end

  -- "on level 3 of the Dungeon", "in Pandemonium"
  local function place(s)
    local n, b = match(s, "^on level (%d+) of (.+)$")
    if n then return name(b) .. ", рівень " .. n end
    b = match(s, "^in (.+)$")
    return b and name(b)
  end
  uk_place, uk_death_cause, uk_who = place, cause, who_name

  local LINE = {
    { "^wielding (.+)$", "зброя: %1", 1 }, { "^wielded by (.+)$", "у руках %1", 2 }, { "^caused by (.+)$", "причина: %1", 1 },
    { "^reflected by (.+)$", "відбиття: %1", 1 }, { "^after being knocked back by (.+)$", "після поштовху від %1", 2 },
    { "^awakened by (.+)$", "пробудження — справа рук %1", 2 }, { "^generated by (.+)$", "справа рук %1", 2 },
    { "^invoked by (.+)$", "справа рук %1", 2 }, { "^summoned by (.+)$", "прикликання: %1", 1 }, { "^led by (.+)$", "ватаг: %1", 1 },
    { "^woven by (.+)$", "ткання: %1", 1 }, { "^animated by (.+)$", "оживлення: %1", 1 },
    { "^called from beyond by (.+)$", "поклик із потойбіччя: %1", 1 }, { "^called by (.+)$", "поклик: %1", 1 },
    { "^attached to (.+)$", "частина тіла: %1", 1 }, { "^created by (.+)$", "творіння %1", 2 },
    { "^with an? (.+)$", "засіб: %1", 1 }, { "^with (damnation)$", "засіб: %1", 1 }, { "^by (creeping frost)$", "засіб: %1", 1 },
  }
  local STATE = { paralysed = "паралічу", petrified = "скамʼяніння", ["put to sleep"] = "сну", vexed = "роздратування" }
  local RANK = { ["the Champion"] = "обранець", ["a High Priest"] = "верховний жрець", ["an Elder"] = "старійшина", ["a Priest"] = "жрець",
    ["a Believer"] = "вірянин", ["a Follower"] = "послідовник", ["an Initiate"] = "новонавернений" }

  local function runes(s) -- "with 3 runes", "and 1 gem (intact) on Dec 24, 2026"
    local w, n, k, rest = match(s, "^(%l+) (%d+) (%l+)(.*)$")
    if w ~= "with" and w ~= "and" then return end
    k = match(k, "^rune") and "рун" or match(k, "^gem") and "самоцвітів"
    if not k then return end
    local out = k .. ": " .. n
    rest = gsub(rest, "^ %((.-)intact%)", function(x)
      out = out .. (find(x, "%d") and " (цілих: " .. match(x, "%d+") .. ")" or n == "1" and " (цілий)" or " (усі цілі)")
      return ""
    end)
    local d = match(rest, "^ on (.+)$")
    if d then out = out .. ", " .. dates(d) end
    return out
  end

  local function mode(s) return (gsub(gsub(s, "%*WIZ%*", "*ЧАКЛУН*"), "%*EXPLORE%*", "*ДОСЛІДЖЕННЯ*")) end

  function uk_death(s)
    -- "Quit the game on level 1 of the Dungeon.": the place has no line of its own
    for _, sep in ipairs({ " on level ", " in " }) do
      local i = find(s, sep, 1, true)
      local c = i and (find(s, "^Quit the game") or find(s, "^Entered ") or find(s, "^Explor")) and cause(sub(s, 1, i - 1))
      if c then
        local r = uk_death("... " .. sub(s, i + 1))
        if r then return c .. gsub(r, "^%.%.%. місце", ". Місце") end
      end
    end
    -- the score list: "1234 Name       HuFi-03 slain by a rat (D:1)"
    local a, what = match(s, "^(%d+ .- %u%a+%-%d%d[WE]? +)(%l.*)$")
    if a then
      local c, at = match(what, "^(.-)[.!]? (%([%w :]+%))$")
      local r = cause(c or gsub(what, "[.!]$", ""))
      if not r and c then r = cause((gsub(c, " %b()$", ""))) end
      return r and a .. gsub(r, "^[\208-\210][\128-\191]", lower_first) .. (at and " " .. at or "")
    end
    -- "1234 Name the Title (level 3, -2/25 HPs)"
    local pts, who, lev, rest = match(s, "^(%d+ )(.+) %(level (%d+)(.*)$")
    if pts then
      local n, t = match(who, "^(.-) the (.+)$")
      if not n then n, t = match(who, "^(.-),? (%u.*)$") end
      local w = t and (title_of(t) or who_name(t))
      rest = gsub(rest, "^, (%S+)(.-) HPs%)", ", ОЖ %1%2)")
      return pts .. (w and n .. ", " .. w or who) .. " (рівень " .. lev .. mode(rest)
    end
    local x, d = match(s, "^Began as an? (.+) on (.-)%.$")
    if x then return "Початок: " .. (who_name(x) or name(x)) .. ", " .. dates(d) end
    if s == "Was a Plaything of Xom." then return "Віра: іграшка Ксома." end
    if s == "Was a Favourite Plaything of Xom." then return "Віра: улюблена іграшка Ксома." end
    local rank, god, pen = match(s, "^Was (.-) of (.-)( ?%(?p?e?n?i?t?e?n?t?%)?)%.$")
    if RANK[rank] then return "Віра: " .. RANK[rank] .. " " .. name(god, 2) .. (find(pen, "%S") and " (на покуті)" or "") .. "." end
    local t, n = match(s, "^The game lasted (.+) %((%d+) turns%)%.$")
    if t then
      t = gsub(t, "^(%d+) days? ", function(q) return q .. " дн. " end)
      return "Гра тривала " .. t .. " (ходів: " .. n .. ")."
    end
    if find(s, "^Best Crawlers %-$") then return "Найкращі гравці" end
    x = match(s, "^Best Crawlers %- (.+)$")
    if x then return "Найкращі гравці — " .. (U[x] or ui1(x) or x) end
    x = match(s, "^Goodbye, (.+)%.$")
    if x then return "Прощавайте, " .. x .. "." end
    x = match(s, "^You can find your morgue file in the '(.+)' directory%.$")
    if x then return "Звіт про цю гру лежить у теці «" .. x .. "»." end
    x = match(s, "^%.%.%. (.+)$")
    if x then
      local p, m, on = match(x, "^([io]n .-)( %b()) on (%u.-)%.$")
      if not p then p, m = match(x, "^([io]n .-)( %b())%.$") end
      if not p then p, on = match(x, "^([io]n .-) on (%u%l+ %d+, %d+)%.$") end
      if not p then p = match(x, "^([io]n .-)%.$") end
      local w = p and place(p)
      if w then return "... місце: " .. w .. (m or "") .. (on and ", " .. dates(on) or ".") end
      local st, whom = match(x, "^while (%l+[%l ]-) by (.+)$")
      st = st or match(x, "^while (.+)$")
      if STATE[st] then return "... під час " .. STATE[st] .. (whom and " (" .. name(whom) .. ")" or "") end
      local core, e = match(x, "^(.-)([!.]?)$")
      local r = runes(core)
      if r then return "... " .. r .. e end
      core, e = match(x, "^(.-)( %(%d+ damage%))$")
      core = core or x
      e = e and gsub(e, "(%d+) damage", "шкода: %1") or ""
      for _, c in ipairs(LINE) do
        local y = match(core, c[1])
        if y then return "... " .. gsub(c[2], "%%1", function() return name(y, c[3]) end) .. e end
      end
      return
    end
    x, d = match(s, "^(.-) ?%((%d+) damage%)$")
    if x == "" then return "(шкода: " .. d .. ")" end
    local e
    if not x then x, e = match(s, "^(.-)([!.]?)$") end
    local r = cause(x)
    return r and r .. (d and " (шкода: " .. d .. ")" or "") .. (e or "")
  end
end
-- The character dump and the notes in it.
do
  local place = uk_place
  local function thing(s) return nm(s, 1) or ui1(s) or nm(gsub(s, "^an? ", ""), 1) or s end
  local function god(s, c) return nm(gsub(s, "^The ", "the "), c or 2) or s end
  local function why(s) return s == "" and "" or gsub(s, "^ %[(.-)%]$", function(x) return " [" .. (U[x] or ui1(x) or uk_death_cause(x) or x) .. "]" end) end
  local KILL = { killed = "Вбито", slain = "Вбито", ["blown up"] = "Підірвано", destroyed = "Знищено", banished = "Вигнано", enslaved = "Поневолено",
    pacified = "Утихомирено", charmed = "Зачаровано", hexed = "Зачаклунковано", ["turned to stone"] = "Обернено на камінь", polymorphed = "Перетворено" }
  local NOTE = {
    { "^HP: (%-?%d+/%d+) %[(.*)%]$", function(a, b)
      local who, d = match(b, "^(.-) %((%d+)%)$")
      who = who or b
      local m, w = match(who, "^(.-)/(.+)$")
      return "ОЖ: " .. a .. " [" .. thing(m or who) .. (w and " / " .. thing(w) or "") .. (d and ", шкода " .. d or "") .. "]" end },
    { "^Xom revived you$", "Ксом повернув вас до життя" },
    { "^Magic: (%d+/%d+)$", "Магія: %1" },
    { "^Reached (%d+) max health$", "Найбільше життя досягло %1" },
    { "^Reached (%d+) max magic points$", "Найбільший запас магії досяг %1" },
    { "^Reached XP level (%d+)%. HP: (%S+) MP: (%S+)$", "Досягнуто рівня %1. ОЖ: %2 ОМ: %3" },
    { "^Reached XP level (%d+)%. (.*)$", "Досягнуто рівня %1. %2" },
    { "^Entered (.+)$", function(a)
      if a == "wizard mode." then return "Увімкнено режим чаклуна." elseif a == "explore mode." then return "Увімкнено режим дослідження." end
      local n, b = match(a, "^[Ll]evel (%d+) of (.+)$")
      return "Нове місце: " .. (n and thing(b) .. ", рівень " .. n or thing(a)) end },
    { "^Learned a level (%d+) spell: (.+)$", function(a, b) return "Вивчено закляття " .. a .. "-го рівня: " .. thing(b) end },
    { "^Became a worshipper of (.+)$", function(a) return "Прийнято віру " .. god(gsub(a, " the %u.*$", "")) end },
    { "^Fell from the grace of (.+)$", function(a) return "Втрачено ласку " .. god(a) end },
    { "^Was placed under penance by (.+)$", function(a) return "Покута від " .. god(a) end },
    { "^Was forgiven by (.+)$", function(a) return "Прощення від " .. god(a) end },
    { "^Received a gift from (.-) %((.+)%)$", function(a, b) return "Дар від " .. god(a) .. " (" .. thing(b) .. ")" end },
    { "^Received a gift from (.+)$", function(a) return "Дар від " .. god(a) end },
    { "^Identified (.-) %((.+)%)$", function(a, b) return "Розпізнано: " .. thing(a) .. " (" .. (U[b] or ui1(b) or uk_translate(b) or b) .. ")" end },
    { "^Identified (.+)$", function(a) return "Розпізнано: " .. thing(a) end },
    { "^Got (.+) with (%d+) turns? to spare$", function(a, b) return "Здобуто: " .. thing(a) .. " (лишалося ходів: " .. b .. ")" end },
    { "^Got (.+)$", function(a) return "Здобуто: " .. thing(a) end },
    { "^Acquired (.+)$", function(a) return "Отримано: " .. thing(a) end },
    { "^Bought (.+) for (%d+) gold pieces?$", function(a, b) return "Куплено: " .. thing(a) .. " (золота: " .. b .. ")" end },
    { "^Donated (%d+) gold pieces? to Zin$", "Пожертвувано Зінові золота: %1" },
    { "^Started with skill level (%d+) in (.+)$", function(a, b) return "Початкова навичка: " .. thing(b) .. ", рівень " .. a end },
    { "^Reached skill level (%d+) in (.+)$", function(a, b) return "Навичка зросла: " .. thing(b) .. ", рівень " .. a end },
    { "^Reduced skill (.+) to level (%d+)$", function(a, b) return "Навичка впала: " .. thing(a) .. ", рівень " .. b end },
    { "^Encountered (.+)$", function(a) return "Зустріч: " .. thing(a) end },
    { "^(.+) %(ally%) was (.+)$", function(a, b) return (KILL[b] or b) .. " союзника: " .. thing(a) end },
    { "^(.+) changed into (.+)$", function(a, b) return "Перетворення: " .. thing(a) .. " → " .. thing(b) end },
    { "^Reached (%*+) piety under (.+)$", function(a, b) return "Побожність " .. a .. " у " .. god(b) end },
    { "^Gained mutation: (.-)( ?%[?[^%[%]]*%]?)$", function(a, b) return "Нова мутація: " .. (U[a] or uk_ui(a) or a) .. why(b) end },
    { "^Lost mutation: (.-)( ?%[?[^%[%]]*%]?)$", function(a, b) return "Втрачено мутацію: " .. (U[a] or uk_ui(a) or a) .. why(b) end },
    { "^Mutation became permanent: (.-)( ?%[?[^%[%]]*%]?)$", function(a, b) return "Мутація стала сталою: " .. (U[a] or uk_ui(a) or a) .. why(b) end },
    { "^Gained bane: (.-)( ?%[?[^%[%]]*%]?)$", function(a, b) return "Нове лихо: " .. (U[a] or thing(a)) .. why(b) end },
    { "^Lost bane: (.+)$", function(a) return "Лихо минуло: " .. (U[a] or thing(a)) end },
    { "^Found (.+)$", function(a) return "Знайдено: " .. thing(a) end },
    { "^(.+) was a mimic%.$", function(a) return thing(a) .. ": це був мімік." end },
    { "^Paralysed by (.+) for (%S+) turns$", function(a, b) return "Параліч (" .. thing(a) .. "), ходів: " .. b end },
    { "^Vexed by (.+) for (%S+) turns$", function(a, b) return "Роздратування (" .. thing(a) .. "), ходів: " .. b end },
    { "^Anointed (.+) the (.+) as your apostle$", function(a, b) return "Новий апостол: " .. a .. ", " .. thing(b) end },
    { "^Your ally (.+) died$", function(a) return "Загинув союзник: " .. thing(a) end },
    { "^Offered knowledge of (.+) by Vehumet%.$", function(a) return "Вегумет запропонував знання: " .. thing(a) .. "." end },
    { "^Remembered your ancestor (.+) as (.+)$", function(a, b) return "Згадано предка: " .. a .. ", " .. thing(b) end },
    { "^(.+) the (.+) began the quest for the Orb%.$", function(a, b) return a .. " (" .. (uk_who(b) or b) .. ") вирушає по Сферу." end },
    { "^(.+) set off with (.+)$", function(a, b) return a .. " вирушає в дорогу. Речі: " .. thing(b) end },
    { "^Voluntarily entered the Abyss%.$", "Свідомий крок у Безодню." },
    { "^Took an exit into the Abyss%.$", "Вихід завів у Безодню." },
    { "^Glimpsed the power of Zot%.$", "Ви відчули силу Зота." },
    { "^Upgraded the game from (.+) to (.+)$", "Гру оновлено з %1 до %2" },
    { "^XOM: (.+)$", "КСОМ: %1" },
    { "^You cheat death using unusual wizardly powers%.$", "Смерть обдурено надзвичайною силою чаклуна." },
  }
  local function rules(t, s)
    for _, p in ipairs(t) do
      local a, b, c = match(s, p[1])
      if a then
        if type(p[2]) == "function" then return p[2](a, b, c) end
        return (gsub(p[2], "%%(%d)", function(n) return n == "1" and a or n == "2" and b or c end))
      end
    end
  end
  function uk_note(s)
    local r = rules(NOTE, s)
    if r then return r end
    -- "Killed Sigmund", "Slain an orc"
    for k, v in pairs(KILL) do
      local w = sub(s, 1, #k + 1)
      if lower(w) == k .. " " then return v .. ": " .. thing(sub(s, #k + 2)) end
    end
    return uk_death(s) or uk_translate(s) or uk_ui(s)
  end

  local TIMES = { once = "", twice = " (двічі)", thrice = " (тричі)" }
  local STATE = { wandering = "блукає", asleep = "спить", fleeing = "тікає", dormant = "дрімає", unaware = "не помічає вас", paralysed = "паралізовано" }
  local function seen(a) -- "a gnoll (g), 2 orcs (o)"
    a = gsub(gsub(a, ", and ", ", "), "%) and ", "), ")
    local t = {}
    for w in gmatch(a .. ", ", "(.-), ") do
      local n, g = match(w, "^(.-)( %([^%(%)]+%))$")
      local state -- "an adder (wandering) (S)"
      if n and match(n, " %([%l ]+%)$") then n, state = match(n, "^(.-) %(([%l ]+)%)$") end
      t[#t + 1] = thing(n or w) .. (state and " (" .. (STATE[state] or U[state] or ui1(state) or state) .. ")" or "") .. (g or "")
    end
    return table.concat(t, ", ")
  end
  local function abilities(a) -- "Renounce Religion (0%), Berserk (9%)", also a part of the list
    local n = 0
    local r = gsub(a, "(%u[%a' %-]-) (%(%d+%%%))", function(w, p)
      local x = U[w] or ui1(w)
      if x then n = n + 1 end
      return (x or w) .. " " .. p
    end)
    return n > 0 and r or nil
  end
  local DUMP = {
    { "^You c%l+ see (.+)%.$", function(a)
      local x, y = match(a, "^(.+) and %l+ aware of (.+)$")
      return "Видно: " .. seen(x or a) .. (y and "; відчутно: " .. seen(y) or "") .. "." end },
    { "^(%u[%a' ]-) (%(%d+/%d+%).*)$", function(a, b)
      return (gsub(a .. " " .. b, "(%u[%a' ]-) (%(%d+/%d+%))", function(x, y) return (ui1(x) or nm(x, 1) or x) .. " " .. y end)) end }, -- "Dungeon (1/15)*  Lair (0/5)"
    { "^You %l+ aware of (.+)%.$", function(a) return "Відчутно: " .. seen(a) .. "." end },
    { "^a: (.+)$", function(a) return "a: " .. (abilities(a) or U[a] or ui1(a) or a) end },
    { "^%u[%a' %-]- %(%d+%%%)[,%a' %-%(%)%d%%]*$", function(a) return abilities(a) or a end },
    { "^Dungeon Crawl Stone Soup version (.+) character file%.$", function(a)
      return "Dungeon Crawl Stone Soup, версія " .. gsub(gsub(a, "%(tiles%)", "(графічна)"), "%(console%)", "(текстова)") .. ". Звіт про персонажа." end },
    { "^Game seed: (%d+)(.*)$", function(a, b) return "Зерно гри: " .. a .. gsub(gsub(b, "custom seed", "власне зерно"), "classic levelgen", "класичні рівні") end },
    { "^You w?[ae]re ([io]n .-)%.$", function(a) return "Місце: " .. (place(a) or a) .. "." end },
    { "^You escaped%.$", "Ви вибралися з підземелля." },
    { "^You h?a?v?e? ?visited (%d+) branch[es]* of the dungeon, and %l+ (%d+) of its levels%.$", "Гілок підземелля відвідано: %1, рівнів побачено: %2." },
    { "^You h?a?v?e? ?visited Pandemonium (%d+) times?, and %l+ (%d+) of its levels%.$", "Відвідин Пандемоніуму: %1, рівнів побачено: %2." },
    { "^You h?a?v?e? ?visited the Abyss (%d+) times?%.$", "Відвідин Безодні: %1." },
    { "^You h?a?v?e? ?visited (%d+) bazaars?%.$", "Базарів відвідано: %1." },
    { "^You h?a?v?e? ?visited the chambers of the Necropolis (%d+) times?%.$", "Відвідин покоїв Некрополя: %1." },
    { "^You h?a?v?e? ?(%l+) (%d+) ziggurats?(.*)%.$", function(a, n, rest)
      local done, seen, deep = match(rest, "completing (%d+)"), match(rest, "%l+ (%d+) of %l+ levels"), match(rest, "deepest: (%d+)")
      return "Зикуратів " .. (a == "completed" and "пройдено" or "відвідано") .. ": " .. n .. (done and " (пройдено: " .. done .. ")" or "")
        .. (seen and ", рівнів побачено: " .. seen or "") .. (deep and " (найглибший: " .. deep .. ")" or "") .. "." end },
    { "^You h?a?v?e? ?also visited: (.+)%.$", function(a)
      return "Також відвідано: " .. gsub(gsub(a, ",? and ", ", "), "[^,]+", function(x)
        local sp, w = match(x, "^( *)(.+)$")
        local nme, t = match(w, "^(.-) %((%d+) times%)$")
        return sp .. thing(nme or w) .. (t and " (разів: " .. t .. ")" or "") end) .. "." end },
    { "^You h?a?v?e? ?collected (%d+) gold pieces%.$", "Золота зібрано: %1." },
    { "^You h?a?v?e? ?spent (%d+) gold pieces at shops%.$", "Витрачено в крамницях: %1." },
    { "^You h?a?v?e? ?donated (%d+) gold pieces to Zin%.$", "Пожертвувано Зінові: %1." },
    { "^You h?a?v?e? ?paid (%d+) gold pieces to Gozag%.$", "Сплачено Ґозаґові: %1." },
    { "^You h?a?v?e? ?used (%d+) gold pieces for miscellaneous purposes%.$", "Витрачено на інші потреби: %1." },
    { "^You worshipp?e?d? (.+)%.$", function(a) return "Віра: " .. god(a, 1) .. "." end },
    { "^(.+) %l+ demanding penance%.$", function(a) return god(a, 1) .. " вимагає покути." end },
    { "^You aren't carrying anything%.$", "Ви нічого не несете." },
    { "^Inventory:$", "Речі:" }, { "^Skills:$", "Навички:" },
    { "^You ha%l+ one spell level left%.$", "Лишився один рівень заклять." },
    { "^You ha%l+ (%d+) spell levels left%.$", "Лишилося рівнів заклять: %1." },
    { "^You c%l+'?t? memorise any spells%.$", "Вивчити більше заклять не можна." },
    { "^You d%l+'t know any spells%.$", "Заклять ви не знаєте." },
    { "^You kn%l+ the following spells:$", "Вивчені закляття:" },
    { "^Your spell library %l+ empty%.$", "Бібліотека заклять порожня." },
    { "^Your spell library contain%l+ the following spells:$", "Закляття в бібліотеці:" },
    { "^Your Spells +Type +Power +Damage +Failure +Level$", "Ваші закляття            Школа          Сила       Шкода     Невдача     Рівень" },
    { "^Spells +Type +Power +Damage +Failure +Level$", "Закляття                 Школа          Сила       Шкода     Невдача     Рівень" },
    { "^Message History$", "Останні повідомлення" }, { "^Notes$", "Нотатки" }, { "^Illustrated notes$", "Нотатки з мапами" },
    { "^Turn   | Place    | Note$", "Хід    | Місце    | Нотатка" },
    { "^Turn (%d+) on (.-):$", "Хід %1, %2:" }, { "^Dungeon Overview and Level Annotations$", "Огляд підземелля та позначки рівнів" },
    { "^Altars:$", "Вівтарі:" }, { "^Shops:$", "Крамниці:" }, { "^Portals:$", "Портали:" }, { "^Annotations:?$", "Позначки:" },
    { "^Levels and vault maps discovered:$", "Побачені рівні та їхні мапи:" },
    { "^There %l+ no monsters in sight!$", "Монстрів не видно!" },
    { "^Percentage of experience gained in each form %(%* = 100%%%):$", "Частка досвіду, здобута в кожній подобі (* = 100%%):" },
    { "^Apostles:$", "Апостоли:" }, { "^Innate Abilities, Weirdness & Mutations$", "Вроджені здібності, дивацтва й мутації" },
    { "^Vanquished Creatures$", "Подолані істоти" }, { "^Vanquished Creatures %(collateral kills%)$", "Подолані істоти (принагідно)" },
    { "^Vanquished Creatures %(others%)$", "Подолані істоти (іншими)" },
    { "^(%d+) creatures? vanquished%.$", "Подолано істот: %1." }, { "^Grand Total: (%d+) creatures vanquished$", "Усього подолано істот: %1" },
    { "^Table legend:(.*)$", "Що в таблиці:%1" },
  }
  function uk_dump(s)
    if U[s] then return U[s] end
    local r = rules(DUMP, s)
    if r then return r end
    -- "+ Level 2.0(3.1) Dodging"
    local a, lev, n = match(s, "^([%+%-%*OXox ]*)Level ([%d%.,%(%)]+) (%u.+)$")
    if lev and nm(n, 1) then return a .. "Рівень " .. lev .. " " .. nm(n, 1) end
    -- "3 orcs (D:2)", "A rat (D:1)", "Sigmund (D:3)"
    local w, at = match(s, "^(%u?%w[%w' %-]-)( %([%w:;,/ %.]+%))$")
    if w then
      r = nm(w, 1) or nm(gsub(w, "^%u", lower), 1)
      if r then
        at = gsub(at, "%((%d+) places%)", "(місць: %1)")
        return r .. at
      end
    end
    return uk_death(s) or uk_ui(s) or uk_note(s)
  end
end
