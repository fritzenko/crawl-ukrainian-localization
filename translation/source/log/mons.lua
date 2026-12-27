
-- Monster windows and spell windows (used by the modified game only)
do
  local FULL = {
    ["can fly"] = "Уміє літати", ["can see invisible"] = "Бачить невидиме", ["can open doors"] = "Відчиняє двері",
    ["can crash through doors"] = "Вибиває двері", ["can eat doors"] = "Поїдає двері", ["cannot move"] = "Не може рухатися",
    ["can burrow through diggable terrain"] = "Прориває ходи всюди, де можна копати",
    ["can use ranged and thrown weapons in melee range"] = "Стріляє й кидає зброю навіть упритул",
    ["is cold-blooded and may be slowed by cold attacks"] = "Холоднокровна істота: атаки холодом можуть її сповільнити",
    ["inflicts 1d5 acid damage when struck in melee"] = "Удар зблизька завдає нападникові 1d5 кислотної шкоди",
    ["is insubstantial and immune to ensnarement"] = "Безтілесна: сіті й павутина її не тримають",
    ["is amorphous and immune to ensnarement"] = "Аморфна: сіті й павутина її не тримають",
    ["covers ground more quickly when invisible"] = "Невидимою рухається швидше",
    ["is vulnerable to silver and hated by Zin"] = "Вразлива до срібла, і її ненавидить Зін",
    ["cannot be affected by reciting Zin's laws"] = "Читання законів Зіна на неї не діє",
    ["is too strong to be affected by reciting Zin's laws"] = "Надто сильна, щоб на неї діяло читання законів Зіна",
    ["can be affected by reciting Zin's laws"] = "Читання законів Зіна може на неї подіяти",
    ["can travel through water"] = "Може рухатися у воді", ["can walk on water"] = "Може ходити по воді",
    ["can travel through lava"] = "Може рухатися в лаві", ["is incapable of using stairs"] = "Не користується сходами",
    ["will release varied jellies when damaged or killed, with the number of jellies proportional to the amount of damage"] =
      "Поранений або вбитий, випускає різні холодці: що більша шкода, то їх більше",
    ["will release all of its jellies when polymorphed"] = "Перетворений, випускає всі свої холодці",
    ["is quickly melting away"] = "Швидко тане", ["is quickly crumbling away"] = "Швидко розсипається",
    ["is quickly withering away"] = "Швидко всихає", ["looks just like you...spooky!"] = "Точнісінько ви… моторошно!",
  }
  local RES = { electricity = "електрика", poison = "отрута", fire = "вогонь", steam = "пара", cold = "холод", acid = "кислота й корозія",
    miasma = "міазми", ["negative energy"] = "негативна енергія", damnation = "пекельне прокляття", torment = "муки", blinding = "засліплення",
    drowning = "утоплення", ["clouds of all kinds"] = "будь-які хмари" }
  local VERB = { are = "is", have = "has", possess = "possesses", inflict = "inflicts", cover = "covers" }
  local AFF = { ["silence and antimagic"] = "на них діють тиша й антимагія", silence = "на них діє тиша",
    ["antimagic (but not silence)"] = "на них діє антимагія, але не тиша" }
  local KIND = { natural = "Природні здібності", magical = "Магічні здібності", divine = "Божественні здібності" }
  local TIME = { travel = "хід", attack = "атака", shoot = "постріл", swim = "плавання", magic = "чари", pray = "молитва" }
  local LIMB = { hands = "руки", hand = "рука", claws = "кігті", paws = "лапи", tentacles = "щупальця", fists = "кулаки",
    kick = "копняк", headbutt = "удар головою", peck = "дзьоб", ["tail-slap"] = "хвіст", ["tail slap"] = "хвіст", punch = "кулак", bite = "укус",
    pseudopods = "псевдоподії", touch = "дотик", constrict = "стискання", tentacle = "щупальце" }
  local BRAND = { flaming = "вогонь", freezing = "холод", draining = "виснаження", concussion = "струс", electrocution = "струм",
    elec = "струм", distortion = "викривлення", holy = "святість", ["holy wrath"] = "святий гнів", ["foul flame"] = "мерзенне полумʼя",
    pain = "біль", valour = "доблесть", entangling = "тенета", entangle = "тенета", venom = "отрута", antimagic = "антимагія", ["anti-magic"] = "антимагія",
    chaos = "хаос", silver = "срібло", curare = "кураре", fire = "вогонь", cold = "холод", earth = "земля", poison = "отрута", energy = "енергія",
    heavy = "важка", ["heavy weapon"] = "важка", vampirism = "вампіризм", vamp = "вампіризм", speed = "швидкість", protection = "захист",
    spectral = "примарність", drain = "виснаження", devious = "підступність", acid = "кислота" }

  -- "a, b, and c"
  local function list(s, f)
    local out = {}
    s = gsub(gsub(s, ",? and ", ", "), ",? or ", ", ")
    for w in gmatch(s .. ", ", "(.-), ") do
      local x = f(w)
      if not x then return nil end
      out[#out + 1] = x
    end
    return out
  end
  local function join(t, word)
    if #t < 2 then return t[1] end
    return table.concat(t, ", ", 1, #t - 1) .. " " .. (word or "і") .. " " .. t[#t]
  end
  local function item(s)
    s = gsub(gsub(gsub(s, "^your ", ""), "^the ", ""), "^an? ", "")
    return LIMB[s] or U[s] or nm(s, 1)
  end
  local function thing(s) -- a name that may stay English (an artefact)
    return item(s) or gsub(gsub(s, "^your ", ""), "^the ", "")
  end

  local function resist(rest)
    local out = {}
    rest = gsub(rest, "acid and corrosion", "acid")
    rest = gsub(rest, "; and ", "; ")
    for p in gmatch(rest .. "; ", "(.-); ") do
      local kind, what = match(p, "^(.-) to (.+)$")
      local head = kind == "immune" and "Цілковитий захист" or kind == "very resistant" and "Сильний опір"
        or kind == "resistant" and "Опір" or kind == "susceptible" and "Вразливість"
      local l = head and list(what, function(w) return RES[w] end)
      if not l then return nil end
      out[#out + 1] = head .. ": " .. table.concat(l, ", ") .. "."
    end
    return #out > 0 and table.concat(out, " ") or nil
  end

  local function brands(s) -- "21 (base 14) + 10 (flaming) each"
    local n, each = gsub(s, " each$", "")
    if not match(n, "^%d+") then return nil end
    n = gsub(n, "%(base (%d+)%)", "(база %1)")
    n = gsub(n, "^(%d+) fire", "%1 (вогонь)")
    n = gsub(n, " per 4 attacks", " на 4 атаки")
    n = gsub(n, "%(([%a][%a%- ]*)%)", function(w) return "(" .. (BRAND[w] or w) .. ")" end)
    n = gsub(n, "%+ (%a[%a%- ]*)$", function(w) return "+ " .. (BRAND[w] or w) end)
    if n == s then return nil end
    return (each > 0 and "по " or "") .. n
  end

  local function bonus(s) -- "Acid damage (max 12) + Drain speed (if damage dealt)"
    local out = {}
    for p in gmatch(s .. " + ", "(.-) %+ ") do
      local note = ""
      p = gsub(p, " %((max %d+[%a ]*)%)", function(w)
        local n, k = match(w, "^max (%d+) ?(%a*)$")
        if not n then return end
        note = note .. " (до " .. n .. (k == "each" and " за удар" or k == "damage" and " шкоди" or "") .. ")"
        return ""
      end)
      p = gsub(p, " %((%d+%-%d+) dam%)", function(w) note = note .. " (шкода " .. w .. ")" return "" end)
      p = gsub(p, " %(if damage dealt%)", function() note = note .. " (якщо влучить)" return "" end)
      local x = U["+" .. gsub(p, "^%u", string.lower)]
      if not x then return nil end
      out[#out + 1] = cap(x) .. note
    end
    return #out > 0 and table.concat(out, " + ") or nil
  end

  local function hit(s) -- "about 55% to hit with your +0 rapier (at present)"
    local n, rest = match(s, "^about (%d+%%) to hit with (.+)$")
    if not n then return nil end
    local note, aux = "", ""
    rest = gsub(rest, " %(at present%)$", function() note = " — зараз" return "" end)
    rest = gsub(rest, " %(while incapacitated%)$", function() note = " — поки істота безпорадна" return "" end)
    rest = gsub(rest, " and (%d+%%) to hit with your (.+)$", function(p, w)
      local l = list(w, function(x) return LIMB[x] or x end)
      aux = "; додаткові удари (" .. table.concat(l, ", ") .. "): " .. p
      return ""
    end)
    rest = gsub(rest, " %(while you are blinded and from distance (%d+)%)", function(d) note = note .. " — ви осліплені, відстань " .. d return "" end)
    return "Ваш шанс влучити: близько " .. n .. " (" .. thing(rest) .. ")" .. aux .. note
  end

  local function speed(s)
    local r = gsub(s, "^Speed: ", "Швидкість: ")
    r = gsub(r, "(%a+): (%d+%%)", function(w, n) return TIME[w] and TIME[w] .. ": " .. n end)
    r = gsub(r, "%(but often pauses%)", "(але часто завмирає)")
    r = gsub(r, "%(normally travels slower than you%)", "(звичайно рухається повільніше за вас)")
    return (gsub(r, "%(normally travels faster than you%)", "(звичайно рухається швидше за вас)"))
  end

  local function ghost(s) -- "Bob the Slayer, a veteran Minotaur Fighter of Trog"
    local name, title, rank, who = match(s, "^(.-) +the (.-), an? (%l+) (.+)$")
    if not name then return nil end
    local w, god = match(who, "^(.+) of (.+)$")
    who = who_name(w or who) or w or who
    return name .. ", " .. (title_of(title) or title) .. ", " .. who .. " (" .. (U["+" .. rank] or rank) .. ")"
      .. (god and ", " .. (nm(god, 1) or god) or "")
  end

  local function lord(s) -- the look of a demon lord
    local how, name, a, rest = match(s, "^One of the (.-) lords of Pandemonium, (.-) has (an? .-) body (.+)%.$")
    if not how then return nil end
    local look, wings, head = match(a, "^an? (.+)$"), match(rest, "^(.-) ?and (.+)$")
    -- the first "and" may belong to the wings or to the head
    for i in string.gmatch(rest, "()and ") do
      local h = U["+" .. sub(rest, i + 4)]
      if h then wings, head = match(sub(rest, 1, i - 1), "^(.-) ?$"), h end
    end
    local col = ""
    local x = U["+" .. look]
    if not x then
      local b, c = match(look, "^(.+) (%l+)$")
      if not b then b, c = match(look, "^(.-) (light %l+)$") end
      x, col = b and U["+" .. b], c and U["+c " .. c]
      if not x or not col then return nil end
      col = " " .. col
    end
    local w = wings ~= "" and U["+" .. wings] or ""
    if wings ~= "" and w == "" then return nil end
    return name .. " — один із " .. (how == "many" and "багатьох " or "") .. "володарів Пандемонію. Тіло: " .. x .. (col ~= "" and "," .. col or "")
      .. (w ~= "" and "; " .. w or "") .. "; " .. head .. "."
  end

  -- spells
  local MISS = { ["summons a nameless horror"] = "прикличе безіменний жах", ["anchors you in place"] = "прикує вас до місця",
    ["slows you"] = "сповільнить вас", ["poisons you"] = "отруїть вас", ["corrodes you"] = "роз’їсть ваш обладунок" }
  local DAM = { irresistible = "невідпорної", draining = "виснажливої", fire = "вогняної", cold = "крижаної", electric = "електричної",
    fragmentation = "осколкової" }
  local COUNT = { one = "однієї істоти", two = "двох істот", three = "трьох істот", four = "чотирьох істот", five = "пʼяти істот",
    six = "шести істот", seven = "семи істот", eight = "восьми істот", nine = "девʼяти істот", ten = "десяти істот" }
  local function reason(s)
    s = gsub(gsub(s, "%.$", ""), "^%u", string.lower)
    local r = U["+" .. s] or U["+" .. s .. "."]
    if r then return r end
    local g = match(s, "^(.+) won't allow you to cast this spell$")
    if g then g = cap(g) return (nm(g, 1) or g) .. " не дозволяє вам накладати це закляття" end
    return U[cap(s) .. "."] and lower_first(gsub(U[cap(s) .. "."], "%.$", ""))
  end
  local function skills(s) return list(s, function(w) return nm(w, 1) and "«" .. nm(w, 1) .. "»" or U[w] and "«" .. U[w] .. "»" or w end) end
  local function spell(s)
    if s == "Miscasting this spell causes magic contamination." then return "Невдале закляття спричинить магічне забруднення." end
    local also = match(s, "^Miscasting this spell causes magic contamination and also (.+)%.$")
    if also then
      also = gsub(also, "^either ", "")
      local out = {}
      local n, d = match(also, "deals up to (%d+) ([%a ,]+) damage$")
      if n then
        also = gsub(sub(also, 1, #also - #match(also, "deals up to .*$")), "[ ;,]*o?r? *$", "")
        local l = list(d, function(w) return DAM[w] end)
        if not l then return nil end
        d = "завдасть до " .. n .. " " .. join(l, "або") .. " шкоди"
      end
      also = gsub(also, " or ", "; ")
      for w in gmatch(also .. "; ", "(.-); ") do
        if w ~= "" then
          if not MISS[w] then return nil end
          out[#out + 1] = MISS[w]
        end
      end
      out[#out + 1] = d
      return "Невдале закляття спричинить магічне забруднення, а також " .. join(out, "або") .. "."
    end
    local sk, lev, f = match(s, "^With your current stats and equipment, training (.+) to ([%d.]+) would reduce your failure rate to (%d+%%)%.$")
    if sk then
      local l = skills(sk)
      return "За теперішніх характеристик і спорядження " .. (#l > 1 and "навички " or "навичка ") .. join(l, "і") .. " рівня " .. lev
        .. (#l > 1 and " зменшили б" or " зменшила б") .. " шанс невдачі до " .. f .. "."
    end
    local how, x = match(s, "^This would take (.-) ([%d.]+) XLs%.$")
    if how then return "На це піде " .. (how == "about" and "близько " or "досвіду, як на ") .. x .. " рів. досвіду." end
    f = match(s, "^You cannot reach a failure rate of (%d+%%) for this spell by training only its schools%.$")
    if f then return "Самим лише тренуванням шкіл цього закляття шансу невдачі " .. f .. " не досягти." end
    local bs = match(s, "^Your battlesphere fires when you cast (.+)%.$")
    if bs then
      local l = list(gsub(bs, " or ", ", "), thing)
      return "Ваша бойова сфера стріляє, коли ви накладаєте: " .. table.concat(l, ", ") .. "."
    end
    bs = match(s, "^Your servitor casts (.+)%.$")
    if bs then return "Ваш служитель накладає: " .. thing(bs) .. "." end
    bs = match(s, "^Your paragon wields (.+)%.$")
    if bs then return "Зброя вашого ідеалу: " .. thing(bs) .. "." end
    local n, w = match(s, "^You can sustain at most (%a+) (.+) summoned by this spell%.$")
    if n and COUNT[n] then return "Водночас можна мати прикликаних цим закляттям не більш як " .. COUNT[n] .. "." end
    local who, n2 = match(s, "^(.+) can sustain at most (%a+) creatures? summoned by this spell%.$")
    if who and COUNT[n2] then return cap(item(who) or who) .. ": водночас утримує не більш як " .. COUNT[n2] .. ", прикликаних цим закляттям." end
    who = match(s, "^(.+) supports the use of this spell%.$")
    if who then return (nm(who, 1) or who) .. " схвалює це закляття." end
    local q = match(s, "^No matching %a+%s?%a* for search string '(.*)'%.$") or match(s, "^No %a+%s?%a* with symbol '(.*)'%.$")
    if q then return "За запитом «" .. q .. "» нічого не знайдено." end
    local cant, why = match(s, "^You cannot (%a+) this spell: (.+)$")
    if cant and reason(why) then
      return "Ви не можете " .. (cant == "cast" and "накласти" or "вивчити") .. " це закляття: " .. reason(why) .. "."
    end
    why = match(s, "^This spell would have no effect right now because (.+)$")
    if why and reason(why) then return "Зараз закляття не подіє: " .. reason(why) .. "." end
    f = match(s, "^Chance to defeat your Will: (%d+%%)$")
    if f then return "Шанс подолати вашу волю: " .. f end
    n = match(s, "^You have harvested enough death to cast this spell (%d+) times?%.$")
    if n then return "Зібраної смерті вистачить на стільки заклять: " .. n .. "." end
    n = match(s, "^%(Maximum of (%d+)%.%)$")
    if n then return "(Щонайбільше " .. n .. ".)" end
    who, w = match(s, "^(.+) creates living (.+) spells%.$")
    if who then return cap(item(who) or who) .. " створює живі закляття: " .. thing(w) .. "." end
    if find(s, "^You[r ]") then
      local r = reason(s)
      return r and cap(r) .. "."
    end
  end
  local STAT = { Power = 1, Damage = 1, Range = 1, Noise = 1, Defences = 1, Resists = 1, Cooldown = 1, Accuracy = 1, ["Max HP loss"] = 1,
    ["Charge time"] = 1, ["Bonus AC"] = 1, ["Self drain"] = 1 }
  local WORD = { AC = "броня", EV = "ухиляння", SH = "щит", Will = "воля", Varies = "по-різному", None = "немає", rF = "вогонь", rC = "холод",
    rElec = "струм", rPois = "отрута", rNeg = "негативна енергія", rCorr = "корозія", rSteam = "пара", rDrown = "утоплення", rHoly = "святість",
    ["N/A"] = "немає", death = "смерть" }
  local function stat(s) -- "Damage: 3d3 (max 3d36)"
    local h, sep, v = match(s, "^(%u[%a ]-)( ?: )(.+)$")
    if not h or not STAT[h] or not U[h .. ":"] then return nil end
    local head = gsub(U[h .. ":"], ":$", "") .. sep
    if U["+" .. h .. " " .. v] then return head .. U["+" .. h .. " " .. v] end
    v = gsub(v, "[%a/]+", WORD)
    v = gsub(v, "%(max power: ", "(за найбільшої сили: ")
    v = gsub(v, "%(max (%d)", "(до %1")
    v = gsub(v, " turns", " ходів")
    v = gsub(v, " HP", " ОЖ")
    v = gsub(v, " MP", " ОМ")
    v = gsub(v, "avg ", "у середньому ")
    v = gsub(v, " / collision", " від зіткнення")
    v = gsub(v, "%(primary target%)", "(головна ціль)")
    v = gsub(v, "%(explosion%)", "(вибух)")
    v = gsub(v, "%[Fire/Ice/Earth/Air%]", "[вогонь/крига/земля/повітря]")
    v = gsub(v, "/arc", " за дугу")
    return head .. v
  end

  local function sentence(s) -- one sentence with its full stop
    if find(s, "[.!?] %u") and not find(s, "currently invisible") then return nil end
    local dot = match(s, "([.:])$")
    if not dot then
      if match(s, "^Speed: ") then return speed(s) end
      return nil
    end
    local x = sub(s, 1, -2)
    local h = match(x, "^You have (about .+)$")
    if h then h = hit(h) return h and h .. "." end
    local gl, g = match(x, "^(%a+ %a+) of (.+)$")
    if gl == "The apparition" or gl == "An illusion" then
      g = ghost(g)
      return g and (gl == "The apparition" and "Привид: " or "Ілюзія: ") .. g .. "."
    end
    local p, rest = match(x, "^(%a+) (.+)$")
    if p == "Despite" and find(rest, "can open doors$") then return "Попри свій вигляд, відчиняє двері." end
    if not (p == "It" or p == "He" or p == "She" or p == "They") then
      return lord(s)
    end
    rest = gsub(rest, "^%a+", function(v) return VERB[v] end)
    if FULL[rest] then return FULL[rest] .. "." end
    local n = match(rest, "^has about (%d+%%) to hit you$")
    if n then return "Шанс істоти влучити у вас: близько " .. n .. "." end
    n = match(rest, "^has a (%d+%%) chance to notice you each turn$")
    if n then return "Шанс, що вас помітять, щоходу: " .. n .. "." end
    if find(rest, "^is .- to ") then
      local r = resist(sub(rest, 4))
      if r then return r end
    end
    local kind, aff = match(rest, "^possesses the following (%a+) abilities(.*)$")
    if not kind and find(rest, "^has mastered the following spells") then
      kind, aff = "spells", match(rest, "^has mastered the following spells(.*)$")
    end
    if kind then
      local a = AFF[match(aff, "^, which are affected by (.+)$") or ""]
      local k = kind == "spells" and "Опановані закляття" or KIND[kind]
      return k and k .. (a and " (" .. a .. ")" or "") .. ":"
    end
    if rest == "possesses the following wand spells" then return "Закляття з палички:" end
    local it = match(rest, "^has an unusual item: (.+)$")
    if it then
      local l = list(it, thing)
      return "Незвична річ: " .. table.concat(l, ", ") .. "."
    end
    if rest == "is an unusual item" then return "Це незвична річ." end
    local d, k = match(rest, "^deals (%d+d%d+) (.+)$")
    if d then
      return "Завдає " .. d .. (k == "fire damage" and " шкоди вогнем." or k == "damage when destroyed" and " шкоди, коли зруйнується." or " шкоди.")
    end
    local cu = match(rest, "^will inflict a (.-)necromantic curse on %a+ foe when destroyed$")
    if cu then return "Знищена, накладає на ворога " .. (cu ~= "" and "потужне " or "") .. "некромантичне прокляття." end
    local tg = match(rest, "^is currently targeted by (.+)$")
    if tg then return "На цю істоту націлюється: " .. (nm(gsub(tg, "^your ", ""), 1) or tg) .. "." end
    if rest == "is currently targeted by" then return "На цю істоту націлюються:" end
    tg = match(rest, "^is currently targeting (.+)$")
    if tg then return "Націлюється на: " .. (nm(gsub(tg, "^the ", ""), 1) or tg) .. "." end
    if find(rest, "^is currently invisible to you and you have merely inferred") then
      return "Зараз ви не бачите цієї істоти й лише здогадуєтеся, де вона."
    end
    if find(rest, "^is currently invisible to you and .- true position is unknown") then
      return "Зараз ви не бачите цієї істоти й не знаєте, де вона насправді, але востаннє її помічено тут."
    end
  end

  local MISC = {
    ["^%a+ current health and status is unknown to you and your accuracy and defence against %a+ attacks is reduced%.$"] =
      "Її здоровʼя і стан вам невідомі, а ви гірше влучаєте й гірше захищаєтеся від її атак.",
    ["^If %a+ i?s?a?r?e? ?slain, it may be possible to recover %a+ hide, which can be used as armour%.$"] = "З убитої істоти, можливо, вдасться зняти шкуру, придатну на обладунок.",
    ["^If struck, it will crumble away soon after%.$"] = "Якщо вдарити, невдовзі розсиплеться.",
    ["^If struck, it will die soon after%.$"] = "Якщо вдарити, невдовзі помре.",
    ["^This monster has been temporarily summoned to this location%.$"] = "Цю істоту прикликано сюди на певний час.",
    ["^This monster has been created by magic and is temporary%.$"] = "Цю істоту створено чарами, і вона тимчасова.",
    ["^Killing this monster yields no experience or items%.$"] = "За вбивство цієї істоти не буде ні досвіду, ні речей.",
    ["^Killing %a+ yields no experience or items%.$"] = "За її вбивство не буде ні досвіду, ні речей.",
    ["^Killing %a+ yields no experience or items; %a+ %a+ incapable of using stairs%.$"] = "За її вбивство не буде ні досвіду, ні речей; сходами вона не користується.",
    ["^If angered %a+ will immediately vanish, yielding no experience or items%.$"] = "Розгнівана, вона одразу зникне, не лишивши ні досвіду, ні речей.",
    ["^If angered %a+ will immediately vanish, yielding no experience or items; %a+ %a+ incapable of using stairs%.$"] =
      "Розгнівана, вона одразу зникне, не лишивши ні досвіду, ні речей; сходами вона не користується.",
  }

  function mon_ui(s)
    local own = match(s, "^(%u[^ ,.]*)'s ghost%.?$")
    if own then return "Привид: " .. own .. (find(s, "%.$") and "." or "") end
    local sch, l0 = match(s, "^(Schools?:) (.+)$")
    if sch then
      return U[sch] .. " " .. gsub(l0, "%a+", function(w) return U["+sch " .. w] end)
    end
    local x = brands(s)
    if x then return x end
    if find(s, "^%u") then
      x = bonus(s) or stat(s) or spell(s) or sentence(s)
      if x then return x end
      for p, r in pairs(MISC) do
        if find(s, p) then return r end
      end
      -- "Explosion damage: 3d9"
      local h, v = match(s, "^(%a[%a ]+): (%d+d%d+.*)$")
      if h and U[h .. ":"] then return U[h .. ":"] .. " " .. v end
    end
    -- "2x Bite", "2x Hit: +0 war axe"
    local n, w = match(s, "^(%d+)x (%u.+)$")
    if n then
      x = ui1(w)
      return x and n .. "x " .. x
    end
    -- "Hit: +0 war axe" - an artefact keeps its name
    local a, what = match(s, "^(%u%a+): (.+)$")
    if a and U["+atk " .. a] then return U["+atk " .. a] .. ": " .. thing(what) end
    if U["+atk " .. s] then return U["+atk " .. s] end
    -- "Resist: ", facets of a mutant beast
    if find(s, "^It[ s]") then
      local out = {}
      for f in gmatch(gsub(gsub(sub(s, 3, -2), ", and it", "|"), ", it", "|") .. "|", "(.-)|") do
        if not U["+it" .. f] then return nil end
        out[#out + 1] = U["+it" .. f]
      end
      return cap(table.concat(out, ", ")) .. "."
    end
  end
end

-- Abilities, gods and shops ------------------------------------------------
do
  local COST = { MP = "ОМ", Noise = "шум", Breath = "подих", Delay = "не одразу", Torment = "муки", Injury = "рана", Exhaustion = "утома",
    Instant = "миттєво", Drain = "виснаження", ["Bound item"] = "звʼязана річ", Torchlight = "світло", None = "немає", Piety = "побожність" }
  local SAC = { Purity = "чистота", Words = "слова", Drink = "питво", Essence = "сутність", Health = "здоровʼя", Stealth = "непомітність",
    Artifice = "предмети сили", Love = "любов", Courage = "відвага", Arcana = "таємна магія", Nimbleness = "спритність", Durability = "міцність",
    ["a Hand"] = "рука", Experience = "досвід", Skill = "вміння", ["an Eye"] = "око", Resistance = "опір", Forms = "подоби" }
  local CURSE = { Melee = "ближній бій", Range = "дальній бій", Elem = "стихії", Sorc = "чародійство", Comp = "супутники", Bglg = "чари",
    Self = "самопізнання", Fort = "стійкість", Cun = "хитрість" }
  local SCHOOL = { Tloc = "переміщ.", Fire = "вогонь", Ice = "крига", Air = "повітря", Earth = "земля", Erth = "земля", Conj = "чаротв.", Hex = "прокл.",
    Summ = "приклик.", Necr = "некром.", Alch = "алхімія", Frge = "ковальс." }

  local function one_cost(p)
    if COST[p] then return COST[p] end
    if CURSE[p] then return CURSE[p] end
    local n, w = match(p, "^(%d+) (%u%a+)$")
    if w == "MP" then return n .. " ОМ" elseif w == "HP" then return n .. " ОЖ" elseif w == "Gold" then return n .. " золота" end
    n = match(p, "^Piety(%-+)$")
    if n then return "побожність" .. n end
    n = match(p, "^(%d+/%d+) uses available$")
    if n then return "лишилося " .. n end
    n = match(p, "^Contam %(up to (%d+%%)%)$")
    if n then return "забруднення (до " .. n .. ")" end
    n = match(p, "^A Card %((%d+) in deck%)$")
    if n then return "карта (у колоді " .. n .. ")" end
    n = match(p, "^A Card %(next: (.+)%)$")
    if n then return "карта (" .. (nm(n, 1) or U[n] or n) .. ")" end
    n = match(p, "^%(Boost: (.+)%)$")
    if n then return "(посилює: " .. gsub(n, "%a+", CURSE) .. ")" end
    local s, m = match(p, "^(%u?[%a ]-) %((.+)%)$")
    if not s then s = p end
    if SAC[s] then
      local inner = m and (U[m] or ui1(m) or gsub(m, "%a+", SCHOOL))
      return SAC[s] .. (inner and " (" .. inner .. ")" or "")
    end
  end
  -- "4 MP, Piety--, Exhaustion"
  local function cost(s)
    local out = {}
    for p in gmatch(s .. ", ", "(.-), ") do
      local r = one_cost(p)
      if not r then return nil end
      out[#out + 1] = r
    end
    return #out > 0 and table.concat(out, ", ") or nil
  end

  -- names made of two parts
  local function ability(s)
    local x = match(s, "^Recast (.+)$")
    if x then return nm(x, 1) and "Повторити: " .. nm(x, 1) end
    x = match(s, "^Eisegesis: (.+)$")
    if x then return nm(x, 1) and "Тлумачення: " .. nm(x, 1) end
    x = match(s, "^Accept (.+)$")
    if x and U[x] then return "Прийняти: " .. U[x] end
    x = match(s, "^Recruit (%u.+)$")
    if x then return "Завербувати: " .. x end
    x = match(s, "^Dismiss (%u.+)$")
    if x then return "Відпустити: " .. x end
  end

  local SACV = { incredible = "неймовірна", major = "велика", medium = "середня", modest = "скромна", trivial = "незначна" }
  local function abil_text(s)
    local n = match(s, "^%(about (%d+%%) of your maximum possible piety%)$")
    if n then return "(близько " .. n .. " найбільшої можливої побожності)" end
    n = match(s, "^Using this now could inflict up to (%d+%%) magic contamination%.$")
    if n then return "Зараз це може спричинити до " .. n .. " магічного забруднення." end
    local v, stars = match(s, "^This is an? (%a+) sacrifice%. Piety after sacrifice: (.+)$")
    if v and SACV[v] then return "Це " .. SACV[v] .. " жертва. Побожність після неї: " .. stars end
    local mut = match(s, "^After this sacrifice, you will find that (.+)%.$")
    if mut and (U[mut] or U[cap(mut) .. "."]) then return "Після цієї жертви ви побачите таке: " .. (U[mut] or lower_first(U[cap(mut) .. "."])) .. "." end
    local pips, rest = match(s, "^Piety  : (%-+) ?(.*)$")
    if pips then return "Побожність: " .. pips .. (rest ~= "" and " " .. (ui1(rest) or rest) or "") end
    local k, d = match(s, "^(%u%u?%a*) +: (%w+)$")
    if k == "MP" or k == "HP" or k == "Gold" then
      return (k == "MP" and "ОМ" or k == "HP" and "ОЖ" or "Золото") .. ": " .. (U[d] or d)
    end
    local up = match(s, "^(%d+d%d+)/upheaval$")
    if up then return up .. " за кожен удар" end
  end

  local before = mon_ui
  mon_ui = function(s)
    return before(s) or cost(s) or ability(s) or abil_text(s)
  end
end

local function thing_list(s)
  local t = {}
  s = gsub(s, ",? and ", ", ")
  for w in gmatch(s .. ", ", "(.-), ") do t[#t + 1] = U[w] or nm(w, 1) or ui1(w) or w end
  return table.concat(t, ", ")
end

do -- gods
  local G = { "the Shining One", "The Shining One", "Kikubaaqudgha", "Yredelemnul", "Vehumet", "Okawaru", "Makhleb", "Sif Muna", "Trog", "Nemelex Xobeh",
    "Elyvilon", "Lugonu", "Beogh", "Jiyva", "Fedhas Madash", "Fedhas", "Cheibriados", "Ashenzari", "Dithmenos", "Gozag Ym Sagoz", "Gozag", "Qazlal Stormbringer",
    "Qazlal", "Uskayaw", "Hepliaklqana", "the Wu Jian Council", "The Wu Jian Council", "Ignis", "Zin", "Xom", "Ru" }
  local function god_name(g, c) return nm(gsub(g, "^The ", "the "), c or 1) or g end
  -- what gods like, dislike and forbid
  local DO = {
    ["you bind yourself with curses"] = "ви звʼязуєте себе прокляттями", ["you collect gold"] = "ви збираєте золото",
    ["you make personal sacrifices"] = "ви приносите в жертву щось своє", ["you donate money"] = "ви жертвуєте гроші",
    ["you kill living or demonic beings while their torch is lit"] = "ви вбиваєте живих або демонів, поки горить смолоскип",
    ["you kill holy or unique beings while their torch is lit"] = "ви вбиваєте святих або унікальних істот, поки горить смолоскип",
    ["you kill challenging foes"] = "ви вбиваєте гідних супротивників", ["you kill living beings"] = "ви вбиваєте живих істот",
    ["you destroy the undead"] = "ви нищите нежить", ["you kill demons"] = "ви вбиваєте демонів", ["you kill holy beings"] = "ви вбиваєте святих істот",
    ["you destroy nonliving beings"] = "ви нищите неживих істот", ["you explore the world"] = "ви досліджуєте світ",
    ["you kill unclean or chaotic beings"] = "ви вбиваєте нечистих або хаотичних істот", ["you kill the undead"] = "ви вбиваєте нежить",
    ["you kill evil beings"] = "ви вбиваєте злих істот", ["you encounter other hostile creatures"] = "ви натрапляєте на інших ворожих істот",
    ["you kill wizards and other users of magic"] = "ви вбиваєте чаклунів та інших, хто користується магією",
    ["you banish creatures to the Abyss"] = "ви виганяєте істот у Безодню", ["you kill the priests of other religions"] = "ви вбиваєте жерців інших богів",
    ["you explore the world outside of the Slime Pits"] = "ви досліджуєте світ поза Слизовими ямами",
    ["you kill non-sluggish things"] = "ви вбиваєте тих, хто не повільний",
    ["you hurt your foes; however, effects that cause damage over time do not interest Uskayaw"] = "ви раните ворогів; однак тривалі рани Ускаява не цікавлять",
    ["you attack non-hostile holy beings"] = "ви нападаєте на святих істот, які вам не вороги", ["you kill non-hostile holy beings"] = "ви вбиваєте святих істот, які вам не вороги",
    ["you attack neutral beings"] = "ви нападаєте на нейтральних істот", ["you attack allies"] = "ви нападаєте на союзників",
    ["you attack non-hostile orcs"] = "ви нападаєте на орків, які вам не вороги", ["you attack your followers"] = "ви нападаєте на своїх послідовників",
    ["using evil magic or items"] = "використовувати злу магію або речі", ["using chaotic magic or items"] = "використовувати хаотичну магію або речі",
    ["mutating or transforming yourself or others"] = "спотворювати мутаціями чи перетворювати себе або інших",
    ["using holy magic or items"] = "використовувати святу магію або речі", ["casting or memorising spells"] = "накладати й вивчати закляття",
    ["training magic skills"] = "тренувати магічні навички", ["using magical staves or other wizardly items"] = "користуватися магічними посохами та іншими чаклунськими речами",
    ["hastening yourself or using unnaturally quick items"] = "пришвидшувати себе чи користуватися неприродно швидкими речами" }
  local function deeds(s)
    local out, pos = {}, 1
    while pos <= #s do
      local best
      for k in pairs(DO) do
        if sub(s, pos, pos + #k - 1) == k and (not best or #k > #best) then best = k end
      end
      if not best then return nil end
      out[#out + 1] = DO[best]
      pos = pos + #best
      local _, e = find(s, "^,? ?a?n?o?r?d? ?", pos)
      pos = (e or pos - 1) + 1
    end
    return out
  end
  local function deed_list(s, word)
    local t = deeds(s)
    if not t then return nil end
    for i = 2, #t do t[i] = gsub(t[i], "^ви ", "") end
    if #t == 1 then return t[1] end
    return table.concat(t, ", ", 1, #t - 1) .. " " .. word .. " " .. t[#t]
  end
  local function names(s)
    local t = {}
    s = gsub(gsub(s, ",? and ", ", "), "^%s+", "")
    for g in gmatch(s .. ", ", "(.-), ") do t[#t + 1] = god_name(g) end
    return table.concat(t, ", ")
  end
  local LIKE = { [" likes it when "] = " схвалює, коли ", [" especially likes it when "] = " особливо схвалює, коли ", [" dislikes it when "] = " не любить, коли ",
    [" strongly dislikes it when "] = " дуже не любить, коли ", [" forbids you from "] = " забороняє вам " }

  local function god(s)
    -- powers
    local x = match(s, "^You can (.+)%.$")
    if x then
      if U["+can " .. x] then return "Ви можете " .. U["+can " .. x] .. "." end
      local sp = match(x, "^memorise (.+)$")
      if sp and nm(sp, 1) then return "Ви можете вивчити закляття «" .. nm(sp, 1) .. "»." end
    end
    x = match(s, "^You have been branded with the (.+)%.$")
    if x then return "На вас тавро: " .. (U[x] or x) .. "." end
    x = match(s, "^%((.+) are evil gods%.%)$")
    if x then return "(Злі боги: " .. names(x) .. ".)" end
    local a, b = match(s, "^%((.+) are evil, and (.+) are chaotic%.%)$")
    if a then return "(Злі: " .. names(a) .. "; хаотичні: " .. names(b) .. ".)" end
    a, b = match(s, "^%((%d+) gold; you have (%d+)%)$")
    if a then return "(" .. a .. " золота; у вас " .. b .. ")" end
    x = match(s, "^You are bribing (.+)%.$")
    if x then return "Ви підкупили: " .. thing_list(x) .. "." end
    x = match(s, "^You are studying (.+)%.$")
    if x then return "Ви вивчаєте: " .. thing_list(x) .. "." end
    x = match(s, "^Expiring: (.+)$")
    if x then return "Минає: " .. (U[x] or ui1(x) or x) end
    x = match(s, "^Your lungs are flooded with (.+) and you cannot breathe%.$")
    if x then return "У ваших легенях " .. (nm(x, 1) or x) .. ", і ви не можете дихати." end
    x = match(s, "^You are bolstered by spread misfortune %(%+([%d.]+) AC%)$")
    if x then return "Вас зміцнює розсіяне нещастя (броня +" .. x .. ")" end
    a, b = match(s, "^(You are .+ contaminated with residual magic%.) %(up to (%d+) damage%)$")
    if a and U[a] then return U[a] .. " (до " .. b .. " шкоди)" end
    -- sentences with the name of a god
    for _, g in ipairs(G) do
      local i, j = find(s, g, 1, true)
      if i then
        if i == 1 then
          for en, uk in pairs(LIKE) do
            if sub(s, j + 1, j + #en) == en then
              local t = deed_list(gsub(sub(s, j + #en + 1), "%.$", ""), en == " forbids you from " and "або" or find(en, "dislikes") and "або" or "і")
              return t and god_name(g) .. uk .. t .. "."
            end
          end
        end
        local t = sub(s, 1, i - 1) .. "@" .. sub(s, j + 1)
        local n = match(t, "%d+")
        local r = U[t] or n and U[gsub(t, "%d+", "#", 1)]
        if r then
          r = gsub(r, "@(%d?)", function(c) return god_name(g, c ~= "" and tonumber(c) or 1) end)
          return n and gsub(r, "#", n) or r
        end
        local sk = match(t, "^@'s? powers are based on (.+) instead of Invocations skill%.$")
        if sk then return "Сили " .. god_name(g, 2) .. " залежать від навички «" .. (nm(sk, 1) or sk) .. "», а не від «Закликів»." end
      end
    end
  end
  local before = mon_ui
  mon_ui = function(s) return before(s) or god(s) end
end

local deck_log
do -- decks and apostles
  local function cards(s)
    local t = {}
    for c in gmatch(gsub(gsub(s, "%.$", ""), ",? and ", ", ") .. ", ", "(.-), ") do
      if not U["+card " .. c] then return nil end
      t[#t + 1] = U["+card " .. c]
    end
    return table.concat(t, ", ")
  end
  local function deck(s)
    local x = match(s, "^It may contain the following cards: (.+)$")
    if x then x = cards(x) return x and "У ній можуть бути такі карти: " .. x .. "." end
    x = match(s, "^Remaining cards: (.+)$")
    if x then x = cards(x) return x and "Решта карт: " .. x .. "." end
    x = match(s, "^Drawn so far: (.+)$")
    if x then x = cards(x) return x and "Уже витягнуто: " .. x .. "." end
    x = match(s, "^stacked deck: (.+)$")
    if x then x = cards(x) return x and "складена колода: " .. x .. "." end
    local n, m = match(s, "^It currently has (%d+) cards? and can contain up to (%d+) cards%.$")
    if n then return "Зараз у ній карт: " .. n .. " (щонайбільше " .. m .. ")." end
    m = match(s, "^It is currently empty and can contain up to (%d+) cards%.$")
    if m then return "Зараз вона порожня (щонайбільше карт: " .. m .. ")." end
    if match(s, "^the %u%a+$") and U["+card " .. s] then return U["+card " .. s] end
    x = match(s, "^HP: (%d+)$")
    if x then return "ОЖ: " .. x end
    x = match(s, "^AC: (%d+)$")
    if x then return "Броня: " .. x end
    x = match(s, "^Damage:(%d+) %(w/weapon%)$")
    if x then return "Шкода: " .. x .. " (зі зброєю)" end
  end
  local before = mon_ui
  mon_ui = function(s) return deck(s) or before(s) end
  function deck_log(s)
    local a, c, z = match(gsub(s, "You have dealt ", "You have drawn "), "^(.-)You have drawn ([%a ]+)(%..*)$")
    if a and U["+card " .. c] then
      local function part(t) return t == "" and "" or uk_translate(match(t, "^%s*(.-)%s*$")) or nil end
      local p, r = part(a), part(match(z, "^%.%s*(.*)$"))
      if p and r then return (p ~= "" and p .. " " or "") .. "Ви витягли: " .. U["+card " .. c] .. "." .. (r ~= "" and " " .. r or "") end
    end
    c = match(s, "^Nemelex Xobeh goes to deal, but finds you have enough ([%a ,]+) cards%.$")
    if c then
      c = gsub(gsub(gsub(c, "escape", "втечі"), "destruction", "руйнації"), "summoning", "прикликання")
      return "Немелекс Ксобе збирається роздати карти, але у вас уже досить карт " .. gsub(gsub(c, ",? and ", ", "), ", ([^,]+)$", " і %1") .. "."
    end
  end
end

local shop_log
do -- shops
  local function shop(s)
    local i, rar = match(s, "^(.+) (%([%l ]+%))$")
    if rar and U[rar] and find(rar, "rare%)$") or rar and find(rar, "common%)$") then
      local r = ui1(i)
      return r and r .. " " .. U[rar]
    end
    local x, n = match(s, "^(.+) %(owned: (%d+)%)$")
    if x then
      local r = ui1(x)
      return r and r .. " (у вас: " .. n .. ")"
    end
    x = match(s, "^Welcome to (.+)! What would you like to do%?$")
    if x then
      local r = ui1(x)
      return "Вітаємо! " .. (r or x) .. ". Чого бажаєте?"
    end
    x, n = match(s, "^(.+) with an entry fee of (%d+) gold pieces%.$")
    if x then return (ui1(x) or x) .. ", за вхід " .. n .. " золота." end
  end
  local before = mon_ui
  mon_ui = function(s)
    -- the footer: "a-h mark item for purchase", "sort (type)"
    local k, what = match(s, "^(%a%-?%a?) (%l.+)$")
    if k and (#k == 3 or #k == 1) and U[what] then return k .. " " .. U[what] end
    local b
    b, k = match(s, "^(%]? ?)sort (%b())$")
    if k then return b .. "порядок " .. (U[k] or k) end
    return shop(s) or before(s)
  end

  -- "a +2 leather armour on Dungeon:3", "potion of curing on this level"
  local function thing(s, c)
    local x, p = match(s, "^(.+) on (%u[%a ']*:?%d*)$")
    if not x then x, p = match(s, "^(.+) on (this level)$") end
    if not x then x = s end
    local r = c and nm(x, c) or ui1(x) or x
    return r .. (p and " (" .. (p == "this level" and "на цьому рівні" or ui1(p) or p) .. ")" or "")
  end
  function shop_log(s)
    local x = match(s, "^Shopping list: removing (.-)%.?$")
    if x then return "Список покупок: викреслюю " .. thing(x, 4) .. "." end
    local yn
    x, yn = match(s, "^Shopping list: remove (.+)%? (%(./.%))$")
    if x then return "Список покупок: викреслити " .. thing(x, 4) .. "? " .. yn end
    local cost
    cost, x, yn = match(s, "^Shopping list: replace (%d+)gp (.+) with cheaper one%? (%(./.%))$")
    if x then return "Список покупок: замінити на дешевше — " .. thing(x) .. ", " .. cost .. " золота? " .. yn end
    x = match(s, "^You now have enough gold to (.+)%.$")
    if x then
      local t = {}
      x = gsub(gsub(x, ", or (buy )", "\1%1"), ", (buy )", "\1%1") .. "\1"
      for a in gmatch(x, "(.-)\1") do
        local w = match(a, "^buy (.+)$")
        t[#t + 1] = w and "купити " .. thing(w, 4) or thing(a)
      end
      return "Тепер вам вистачає золота, щоб " .. table.concat(t, " або ") .. "."
    end
    x = match(s, "^Travel to: (.+)$")
    if x then return "Піти до: " .. thing(x, 2) end
    if s == "You cannot afford this item; travel there anyway? (y/N)" then return "Ця річ вам не по кишені; усе одно піти туди? (y/N)" end
    x = match(s, "^(.+) is already on the shopping list%.$")
    if x then return "Це вже є у списку покупок: " .. thing(x) .. "." end
  end
end

-- questions with names inside
local question
function question(s)
  local first, rest = match(s, "^(This altar belongs to [^\n]+)\n(.+)$")
  if first then
    local a, b = question(first), uk_translate(rest)
    return a and a .. "\n" .. (b or rest)
  end
  local at = match(s, "^Annotate which branch%? %(%. %- (.-), %? %- help, ! %- show branch list%)$")
  if at then return "До якої гілки додати нотатку? (. - " .. (uk_ui(at) or nm(at, 1) or at) .. ", ? - довідка, ! - список гілок)" end
  local x = match(s, "^This altar belongs to (.+), but you can't tell which%.$")
  if x then
    local t = {}
    for a, b in gmatch(gsub(x, " or ", "\1") .. "\1", "(%(%a%)) (.-)\1") do t[#t + 1] = a .. " " .. (nm(b, 1) or b) end
    if #t > 0 then return "Чий це вівтар — невідомо. Можливо: " .. table.concat(t, ", ") .. "." end
  end
  x = match(s, "^New annotation for (.+) %(include '!' for warning%):$")
  if x then
    local n, w = match(x, "^level (%d+) of (.+)$")
    return "Нова нотатка: " .. (n and (nm(w, 1) or w) .. ", рівень " .. n or uk_ui(x) or nm(x, 1) or x) .. " (зі знаком «!» — попередження):"
  end
  x = match(s, "^What level of (.-)%?")
  if x then
    local d = match(s, "%(default (.-), %? %- help%)$")
    return (nm(x, 1) or x) .. ": який рівень?" .. (d and " (звично " .. d .. ", ? — довідка)" or "")
  end
  x = match(s, "^(.+) %(%? for menu, Esc to quit%)$")
  if x then return (uk_translate(x) or uk_ui(x) or x) .. " (? — меню, Esc — вийти)" end
end

-- messages: the log's own rules first, then the interface texts
local log_line = uk_translate
-- "You begin with a dagger, a robe; and the following spells memorised: Blink."
local function start_line(s)
  local x = match(s, "^You begin with (.+)%.$")
  if not x then return nil end
  local spells = match(x, "the following spells memorised: (.+)$")
  local gear = gsub(gsub(x, "the following spells memorised: .+$", ""), "; and $", "")
  return "Ви починаєте, маючи: " .. (gear ~= "" and thing_list(gear) or "")
    .. (spells and (gear ~= "" and "; " or "") .. "вивчені закляття — " .. thing_list(spells) or "") .. "."
end
-- "Found nine items.": the game counts when the list is too long for a line or has two equal names.
local found_line
do
  local ones = { "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven",
    "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen" }
  local tens = { twenty = 20, thirty = 30, forty = 40, fifty = 50, sixty = 60, seventy = 70, eighty = 80, ninety = 90 }
  local count = {}
  for i, w in ipairs(ones) do count[w] = i end
  for t, n in pairs(tens) do
    count[t] = n
    for i = 1, 9 do count[t .. "-" .. ones[i]] = n + i end
  end
  -- a noun after 1, 2-4 and 5 or more; words without a singular are followed by the number
  local nouns = { item = { "річ", "речі", "речей" }, shop = { "крамниця", "крамниці", "крамниць" },
    altar = { "вівтар", "вівтарі", "вівтарів" }, portal = { "портал", "портали", "порталів" },
    hatch = { "люк", "люки", "люків" }, transporter = { "транспортер", "транспортери", "транспортерів" },
    stair = "сходи", ["runed door"] = "рунні двері",
    runelight = { "рунний світильник", "рунні світильники", "рунних світильників" },
    ["mutation catalyst"] = { "каталізатор мутацій", "каталізатори мутацій", "каталізаторів мутацій" } }
  -- "two stone staircases leading down", "a robe (under bush)": one element of the list
  local function element(e)
    local under = match(e, " %(under (%l+)%)$")
    if under then e = gsub(e, " %(under %l+%)$", "") end
    local tail = under and (under == "bush" and " (під кущем)" or " (під рослиною)") or ""
    local w, x = match(e, "^(%l[%l%-]+) (.+)$")
    local n = w and count[w]
    if n then
      local at = #x + 1
      for _, q in ipairs({ " leading ", " back to ", " to ", " of ", " in ", " out of", " from ", " back into " }) do
        local i = find(x, q, 1, true)
        if i then at = i break end
      end
      local head, rest = sub(x, 1, at - 1), sub(x, at)
      local r = nm(gsub(head, "s$", "") .. rest, 1) or nm(gsub(head, "es$", "") .. rest, 1)
        or nm(gsub(head, "ies$", "y") .. rest, 1) or nm(x, 1)
      return r and r .. (n > 1 and " ×" .. n or "") .. tail
    end
    local r = nm(e, 1) or ui1(e)
    return r and r .. tail
  end
  function found_line(s)
    local all = match(s, "^Found (.+)%.$")
    if not all then return nil end
    local w, x = match(all, "^([%l%-]+) ([%l ]+)$")
    local n = w and count[w]
    if n and not (nouns[x] or nouns[(gsub(x, "s+$", ""))] or nouns[(gsub(x, "es$", ""))]) then n = nil end
    if not n then
      -- the usual rules know a short list without numbers, but give up on four names or more
      local counted = find(all, " (under ", 1, true) or find(all, ", ", 1, true)
      for q in gmatch(all, "%l[%l%-]+") do if count[q] and q ~= "one" then counted = true end end
      if not counted then return nil end
      local t, known = {}, 0
      for e in gmatch(gsub(gsub(all, ", and ", ", "), " and ", ", ") .. ", ", "(.-), ") do
        local r = element(e)
        if r then known = known + 1 end
        t[#t + 1] = r or (gsub(e, "^an? ", "")) -- one unknown name must not leave the whole line in English
      end
      if known == 0 then return nil end
      return "Знайдено: " .. (#t > 1 and table.concat(t, ", ", 1, #t - 1) .. " і " or "") .. t[#t] .. "."
    end
    local f = nouns[x] or nouns[(gsub(x, "s+$", ""))] or nouns[(gsub(x, "es$", ""))]
    if not f then return nil end
    if type(f) == "string" then return "Знайдено: " .. f .. (n > 1 and " ×" .. n or "") .. "." end
    local d, h = n % 10, n % 100
    local k = (h > 10 and h < 15 or d == 0 or d > 4) and 3 or d == 1 and 1 or 2
    return "Знайдено: " .. n .. " " .. f[k] .. "."
  end
end
function uk_translate(s)
  local r = U[s] or start_line(s) or found_line(s) or question(s) or shop_log(s) or deck_log(s) or log_line(s)
  if r and find(r, "'s ghost", 1, true) then r = gsub(r, "(%u[^%s:]*)'s ghost", "привид (%1)") end
  if r and find(r, "(dormant)", 1, true) then r = gsub(r, "%(dormant%)", "(дрімає)") end
  return r
end
