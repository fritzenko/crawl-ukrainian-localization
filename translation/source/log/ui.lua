
-- Texts of the panel, menus and tooltips (used by the modified game only).
-- U = whole strings, C = captions of the status panel.
local ui1, mon_ui

local function same_case(s, r)
  return match(s, "^%u") and cap(r) or r
end

local function ui_name(s)
  local x = nm(s, 1)
  if not x then -- "a +0 rapier (weapon)."
    local t = match(s, "^(.+)%.$")
    x = t and nm(t, 1)
    x = x and x .. "."
  end
  return x and same_case(s, x)
end

local KEYWORD = { unwield = "прибрати з рук", drop = "викинути", adjust = "змінити літеру", inscribe = "підписати",
  ["skill target"] = "ціль навички", ["take off"] = "зняти", wear = "вдягти", wield = "узяти в руки", quaff = "випити",
  read = "прочитати", ["put on"] = "надіти", remove = "зняти", evoke = "застосувати", quiver = "напоготів",
  pickup = "підібрати", ["pick up"] = "підібрати", throw = "кинути", transform = "перетворитися", ["go to location"] = "іти туди",
  memorise = "вивчити", cast = "накласти", unequip = "зняти", equip = "спорядити", describe = "опис", travel = "іти туди",
  ["go up"] = "піднятися", ["go down"] = "спуститися", enter = "зайти", exit = "вийти", pray = "помолитися" }

local LOW = {}
for k, v in pairs(UP) do LOW[v] = k end
local function lower_first(s)
  return (gsub(s, "^[\208-\210][\128-\191]", function(c) return LOW[c] end))
end

-- "Human Fighter": species and background
local function who_name(who)
  for i = 1, #who do
    if sub(who, i, i) == " " then
      local a, b = nm(sub(who, 1, i - 1), 1), nm(sub(who, i + 1), 1)
      if a and b then return lower_first(a) .. ", " .. lower_first(b) end
    end
  end
end

-- false if English words are left in the middle of the translation
local function whole(s, r)
  local plain = gsub(gsub(gsub(r, "«.-»", ""), "%b()", ""), "%b{}", "")
  for w in gmatch(plain, "%l%l%l+") do
    if find(s, w, 1, true) then return false end
  end
  return true
end

-- "AC +2, rF+", "Str+3 rPois": short names of properties
local PROP = { AC = "броня", EV = "ухиляння", SH = "щит", HP = "ОЖ", MHP = "найб. ОЖ", MP = "ОМ", XL = "рівень", Apt = "схильність",
  Slay = "вправність", Acc = "влучність", Dam = "шкода", Str = "сила", Int = "інтелект", Dex = "спритність", ER = "скутість",
  Stealth = "непомітність", Speed = "швидкість", Will = "воля", Faith = "віра", Wiz = "чаротворство", Regen = "відновлення",
  RegenMP = "відновлення ОМ", SInv = "бачить невидиме", RMsl = "відхиляє снаряди", Fly = "політ", Clar = "ясність",
  rF = "вогонь", rC = "холод", rN = "нежить", rPois = "отрута", rElec = "струм", rCorr = "корозія", rMut = "мутації" }
local function prop(p) -- "+3% HP", "-1 Apt", "Int/Dex -1", "rF++"
  local n, w = match(p, "^([-+]?%d+%%?) (%a+)$")
  if w and PROP[w] then return n .. " " .. PROP[w] end
  local d1, d2, dn = match(p, "^(%a+)/(%a+) ([-+]%d+)$")
  if d1 and PROP[d1] and PROP[d2] then return PROP[d1] .. " і " .. PROP[d2] .. " " .. dn end
  p = gsub(p, "^AC ([-+]) (%d+)$", "AC %1%2") -- a slip in the original: "(AC + 3, rC+)"
  local w2, v = match(p, "^(%a+) ?([-+]*[%d.]*%%?)$")
  if not (w2 and PROP[w2]) then return nil end
  local r = match(w2, "^r%u") and "опір: " .. PROP[w2] or PROP[w2]
  return v == "" and r or match(v, "^[-+]+$") and r .. v or r .. " " .. v
end

local function props(s)
  local out = {}
  for p in gmatch(s .. ", ", "(.-), ") do
    local r = prop(p)
    if not r then return nil end
    out[#out + 1] = r
  end
  return #out > 0 and table.concat(out, ", ") or nil
end

local title_of
local SPEED = { movement = "Ви рухаєтеся", swimming = "Ви пливете", wading = "Ви бредете водою", flying = "Ви летите" }
-- titles of the character: "title: Elven Blade"
local ADJ = { Human = "людськ", Elven = "ельфійськ", Dwarven = "ґномськ", Draconian = "дракон’ячий", Demonic = "демонічн", Divine = "божественн",
  Equine = "кінськ", Feline = "котячий", Ghostly = "примарн", Ghoulish = "упиряч", Merfolkian = "русалчин", Meteoric = "метеоритн",
  Octopoid = "восьминож", Oni = "онійськ", Trollish = "тролівськ", Vampiric = "вампірськ", Barachian = "барахійськ", Gargoyle = "горгуляч",
  Minotaur = "мінотаврськ", Gnoll = "ґнольськ", Kobold = "кобольдськ", Naga = "наґівськ", Tengu = "тенґівськ", Mummy = "муміїн", Djinni = "джинськ",
  Formicid = "мурашин", Spriggan = "спріґанськ", Armataur = "арматаврськ", Coglin = "коґлінськ", ["Vine Stalker"] = "лозян" }
local OF_KIND = { Blade = { "клинок", 1 }, Porcupine = { "дикобраз", 1 }, Catapult = { "катапульта" }, Arbalest = { "арбалет", 1 },
  Ballista = { "балиста" }, Barricade = { "барикада" } }
local WEIGHT = { Feather = "напівлегка", Light = "легка", Middle = "середня", Heavy = "важка", Welter = "напівсередня", Fly = "найлегша",
  Bantam = "легша", Cruiser = "напівважка", ["Super-heavy"] = "надважка", Straw = "мінімальна" }
local function title(t)
  if U["title: " .. t] or U[t] then return U["title: " .. t] or U[t] end
  local w = match(t, "^(.+)weight Champion$")
  if w then return "чемпіон" .. (WEIGHT[w] and " (" .. WEIGHT[w] .. " вага)" or "") end
  if find(t, "^Marks%l") then return "влучний стрілець" end
  if find(t, "^Merry ") then return "веселий розбійник" end
  if find(t, "^Placeless ") then return "мандрівник без місця" end
  if find(t, "^Shapeless ") then return "істота без подоби" end
  if find(t, "^Plane ?%u?%l+er$") then return "мандрівник планами" end
  if find(t, " of Death$") then return "вісник смерті" end
  -- titles given by gods: "Fallen Elf", "Hopping Midnight", "Draconian Disaster"
  local f, l = match(t, "^(%S+) "), match(t, " (%S+)$")
  local g = f == "Fallen" and "занепала душа" or f == "Demolition" and "майстер підриву" or f == "Wild" and "дика істота"
    or f == "Unlucky" and "невдаха" or f == "Purifying" and "очисник" or f == "Distorting" and "викривлювач" or f == "Dissolving" and "розчинник"
    or f == "Green" and "зелена істота" or f == "Sluggish" and "повільна істота" or l == "Fertiliser" and "ходяче добриво" or l == "Midnight" and "жива північ"
    or l == "Mishap" and "ходяча халепа" or l == "Disaster" and "ходяче лихо" or l == "Catastrophe" and "ходяча катастрофа"
    or l == "Cataclysm" and "ходячий катаклізм" or l == "Aeon" and "жива епоха" or find(t, " of Prey$") and "хижа істота"
    or find(t, "%-At%-Arms$") and "озброєний боєць" or find(t, " of the Path$") and "мандрівник Шляху"
  if g then return g end
  local a, k = match(t, "^(.+) (%a+)$")
  if a and OF_KIND[k] then
    local name, masc = OF_KIND[k][1], OF_KIND[k][2]
    local stem = ADJ[a]
    if not stem then return name end
    stem = gsub(stem, "ий$", "")
    return stem .. (masc and "ий " or "а ") .. name
  end
end

title_of = title

function ui1(s)
  -- "Your movement speed is aided by the wind and quick."
  local how, speed, dbg = match(s, "^Your (%a+) speed is (.-)( ?%(?%d*%)?)%.$")
  if how and SPEED[how] then
    local wind, q = match(speed, "^(.- by the wind) and (.+)$")
    if not wind then wind, q = match(speed, "^(.- by the wind), but still (.+)$") end
    q = U[q or speed]
    if q or (q or speed) == "average" then
      return SPEED[how] .. " " .. (wind and (find(wind, "aided") and "за вітром — " or "проти вітру — ") or "") .. (q or "звичайно") .. dbg .. "."
    end
  end
  -- the title of a menu with marked items: "... (_ for help) 2 items"
  local base, count = match(s, "^(.+%)) (%d+) items?$")
  if base then
    local x = ui1(base)
    if x then return x .. " позначено: " .. count end
  end
  local tt = match(s, "^title: (.+)$")
  if tt then return title(tt) end
  local e = U[s]
  if e then return e end
  -- "9 darts (poison)": an item, not a text with a property
  if find(s, "^%d+ %l[%l%- ]+ %(%l+%)$") then
    local r = nm(s, 1)
    if r then return r end
  end
  -- "Trog [**....]", "Trog [**..": the god and the piety
  local god, piety = match(s, "^(%a[%a' ]-) +(%[[%*%.X]*%]?)$")
  if god then
    local r = nm(god, 1)
    return r and r .. " " .. piety
  end
  -- "(You are frail. (-10% HP))", "[claws 2]": brackets around the whole text
  if match(s, "^%b()$") or match(s, "^%b[]$") then
    local x = sub(s, 2, -2)
    local r = props(x) or ui1(x)
    if r then return sub(s, 1, 1) .. r .. sub(s, -1) end
  end
  -- "Your skin changes colour to match your surroundings (Stealth+)."
  local main, pr = match(s, "^(.-) (%b())%.$")
  if main and U[main] then
    local r = props(sub(pr, 2, -2))
    if r then return U[main] .. " (" .. r .. ")." end
  end
  -- "Memorise|Describe|Hide|Show"
  if find(s, "%a|%u") and not find(s, "[%[%]:]") then
    local ok = true
    local r = gsub(s, "[^|]+", function(w) if not U[w] then ok = false end return U[w] end)
    if ok then return r end
  end
  -- "corroded (expiring)"
  local ex = match(s, "^(.+) %(expiring%)$")
  if ex then
    local r = U[ex] or ui1(ex)
    if r then return r .. " (минає)" end
  end
  -- "claws 2", "claws 1[+1]"
  local mut, lev = match(s, "^(%a[%a '-]+) (%d[%d%[%]+]*)$")
  if mut and U[mut] and U[mut] ~= "" and not find(U[mut], "#", 1, true) and not U[mut .. " #"] then return U[mut] .. " " .. lev end
  if find(s, "[\208-\210][\128-\191]") then -- already translated, only the mouse button is left
    local btn, what = match(s, "^(%[[^%]]+%]) (.+)$")
    return btn and U[btn] and U[btn] .. " " .. what or nil
  end
  local m = mon_ui(s)
  if m then return m end
  -- "3/52 gear slots": the numbers are put back in their order
  if find(s, "%d") then
    local num = {}
    local t = gsub(s, "%d+", function(d) num[#num + 1] = d return "#" end)
    if U[t] then
      local i = 0
      return (gsub(U[t], "#", function() i = i + 1 return num[i] end))
    end
  end
  -- "[L-Click] Pick up (g)"
  local pre, rest = match(s, "^(%[[^%]]+%]) (.+)$")
  if pre then
    local r = ui1(rest)
    local p = U[pre] or ui1(pre)
    if not p and find(pre, "%l%l%l+ %l") then return nil end -- a sentence in brackets without a translation
    if r or p then return (p or pre) .. " " .. (r or rest) end
    return nil
  end
  -- "a - a +0 rapier (weapon)", "a) +0 rapier"
  local key, sep, what = match(s, "^(%S)( ?[-+#)]) (.+)$")
  if key and not find(what, "^[-+]?%d+$") then
    -- the window of known items: "g + potions of magic (rare)"
    local one, of, rest = match(what, "^(%l+)s( of )(.+)$")
    local r = one and not U[what] and ui1((one == "stave" and "staff" or one == "boxe" and "box" or one) .. of .. rest) or U[what] or ui_name(what) or ui1(what)
    if r then return key .. sep .. " " .. (gsub(r, " %(кілька%)", "")) end
  end
  -- "Pick up (g)"
  local body, tail = match(s, "^(.-)( %([^%s()]+%))$")
  if body and #tail < 12 and U[body] then
    local pr2 = props(sub(tail, 3, -2))
    return U[body] .. (pr2 and " (" .. pr2 .. ")" or tail)
  end
  -- "Dungeon:1"
  local place, depth = match(s, "^([%a ']+):(%d+)$")
  if place and ui_name(place) then return ui_name(place) .. ":" .. depth end
  -- "Fire: (nothing)"
  local head, val = match(s, "^([%a%-/ ]+): (.+)$")
  if head and (find(head, "ere$") or find(val, ": ")) then -- "Here: an orc (asleep)"
    local r = one(s)
    if r and whole(s, r) then return r end
  end
  if head and U[head .. ":"] then return U[head .. ":"] .. " " .. (ui1(val) or val) end
  -- "w      : Wield an item", "?: List of commands"
  local k, v = match(s, "^(%S[^:]- *: *)(.+)$")
  if not k then k, v = match(s, "^(: *: *)(.+)$") end
  if k and U[v] and #k < 24 then return k .. U[v] end
  if match(s, "^%a+/[%a/]+$") then -- "Conjuration/Air"
    local ok = true
    local r = gsub(s, "%a+", function(w) local x = U["+sch " .. w] or U[w] or nm(w, 1) if not x then ok = false end return x end)
    if ok then return r end
  end
  body, tail = match(s, "^(.-)([:.]+)$")
  if body and U[body] then return U[body] .. tail end
  -- "Welcome, Test the Gnoll."
  local hello = match(s, "^Welcome, (.+)%.$")
  if hello and not find(hello, ". ", 1, true) then return "Вітаємо, " .. (ui1(hello) or hello) .. "." end
  -- "(u)nwield, (d)rop, or (i)nscribe."
  if find(s, "^%(%S%)%l") then
    local ok = true
    local r = gsub(gsub(s, ",? or %(", ", ("), "%((%S)%)([%l ]+)", function(k, w)
      local full = (find(k, "%l") and k or "") .. w
      if not KEYWORD[full] then ok = false return end
      return "(" .. k .. ") " .. KEYWORD[full]
    end)
    if ok then return r end
  end
  -- "Tab - Human Fighter"
  local esc = match(s, "^Esc %- (.+)$")
  if esc and U[esc] then return "Esc - " .. U[esc] end
  local tab = match(s, "^Tab %- (.+)$")
  if tab then
    local x = who_name(tab) or ui_name(tab) or ui1(tab)
    return x and "Tab - " .. x
  end
  -- "Test, a level 1 Human Fighter of Trog (WIZ)", "Test the Human Fighter"
  local name, lev, who = match(s, "^(%S.-), a level (%d+) (.+)$")
  if not name then name, who = match(s, "^(%S+) the (%u.+)$") end
  if name then
    local wiz, god = match(who, " %(WIZ%)$") or "", nil
    if wiz ~= "" then who = sub(who, 1, -7) end
    local w, g = match(who, "^(.+) of (.+)$")
    if w then who, god = w, g end
    if not lev and not god and nm(who, 1) then return name .. ", " .. lower_first(nm(who, 1)) end
    who = who_name(who)
    if who then
      return name .. ", " .. who .. (lev and ", рівень " .. lev or "") .. (god and ", " .. (nm(god, 1) or god) or "") .. wiz
    end
  end
  local r = #s < 90 and ui_name(s)
  if r and whole(s, r) then return r end
  -- sentences: each one is translated as a whole or left alone
  if find(s, "[.!?] +%S") then
    local out, n, pos = {}, 0, 1
    while pos <= #s do
      local _, e = find(s, "[.!?]+ +", pos)
      local t, gap = match(sub(s, pos, e or #s), "^(.-)( *)$")
      local m = U[t] or mon_ui(t)
      local x = m or ui1(t)
      if x and not m and not find(t, "^Welcome, ") and not find(t, "^%b()$") and not whole(t, x) then x = nil end -- the name stays as it is
      if x then n = n + 1 elseif uk_miss and find(t, "%a%a") then uk_miss(t) end
      out[#out + 1] = (x or t) .. gap
      pos = (e or #s) + 1
    end
    return n > 0 and table.concat(out) or nil
  end
  r = translate0(s)
  if r and whole(s, r) then return r end
  -- "] accept (1 chosen)": the key before it has its own colour
  local after = match(s, "^%] (%l.+)$")
  if after then
    local x = ui1(after)
    if x then return "] " .. x end
  end
  -- "] select  [": punctuation around the words
  local p1, core, p2 = match(s, "^([%p%s]*)(.-)([%p%s]*)$")
  if core ~= "" and core ~= s and U[core] then return p1 .. U[core] .. p2 end
end

-- number of letters (not bytes)
local function width(s)
  return #(gsub(s, "[\128-\191]", ""))
end

-- "Hand Weapons   (go to first with": every column on its own, same positions
local function columns(s)
  if find(s, "^The apparition of ") or find(s, "^An illusion of ") then s = gsub(s, " +", " ") end
  local base, gap, rest = match(s, "^Your (%(?b?a?s?e?%)? ?)skill:(  +)(%d.*)$")
  if base then
    local x = ui1("Your " .. base .. "skill: " .. rest)
    return x and (gsub(x, ": ", ":" .. gap, 1))
  end
  -- "a * Fighting", "a # 3 potions": marks of a menu row that no other rule knows;
  -- "a   Stealth": a skill that cannot be trained any more
  local key, mark, row = match(s, "^(%w? ?)([*#$]) (.+)$")
  if key and (key == "" or #key == 2) and not U[s] then
    local x = ui1((key == "" and "a " or key) .. "+ " .. row)
    x = x and match(x, "^%w %+ (.+)$")
    if x then return key .. mark .. " " .. x end
  end
  mark, row = match(s, "^([-+]) (%u%l+[%a &]*)$") -- the same without a letter
  if mark and not U[s] then
    local x = ui1("a + " .. row)
    x = x and match(x, "^a %+ (.+)$")
    if x then return mark .. " " .. x end
  end
  key, row = match(s, "^(%w   )(%u[%a &]+)$")
  if key then
    local x = ui1("a + " .. row)
    x = x and match(x, "^a %+ (.+)$")
    if x then return key .. x end
  end
  if U[s] or not find(s, "  ", 1, true) or find(s, "^%S+ +: %S") then return ui1(s) end
  local out, n, pos, debt = {}, 0, 1, 0
  while pos <= #s do
    local a, b = find(s, "   *", pos)
    local seg, gap = sub(s, pos, a and a - 1), a and b - a + 1 or 0
    local x
    if pos > 1 and #out > 0 and find(s, "^%s*%a [-+] ") or #out > 0 and find(s, "%d%%") then -- a row of a spell list
      x = U["+sch " .. seg] or U["+Noise " .. seg] or seg == "N/A" and "немає"
    end
    if seg == "Fire" and #out > 0 then x = U["+sch Fire"] end -- the school, not the command
    x = x or seg ~= "" and find(seg, "%a%a") and ui1(seg)
    if x then n = n + 1 else x = seg end
    debt = debt + width(x) - width(seg)
    if a then
      local g = gap - debt
      if g < 1 then g = 1 end
      debt = debt - (gap - g)
      out[#out + 1] = x .. string.rep(" ", g)
      pos = b + 1
    else
      out[#out + 1] = x
      break
    end
  end
  return n > 0 and table.concat(out) or nil
end

local function lines(s, f)
  if U[s] then return U[s] end
  local all, n = {}, 0
  for l in gmatch(s .. "\n", "(.-)\n") do
    local a, core, b = match(l, "^(%s*)(.-)(%s*)$")
    local x = core ~= "" and f(core)
    if x then n = n + 1 end
    if x and #b > 1 then -- padded to a column: keep its width
      b = string.rep(" ", math.max(1, #b + width(core) - width(x)))
    end
    all[#all + 1] = x and a .. x .. b or l
  end
  return n > 0 and table.concat(all, "\n") or nil
end

function uk_ui(s)
  if find(s, "^dump: ") then return U[s] end -- a short name for the tables of the report, or nothing
  if find(s, "^     Stealth +$") then return (gsub(s, "Stealth", "Непомітність")) end -- the skill, not the property
  local r = lines(s, columns)
  return r and smooth(r)
end

function uk_caption(s)
  return C[match(s, "^%s*(.-)%s*$")]
end

-- "use <white>(s)<lightgrey> to set": the phrase is translated without colours,
-- then the coloured words are looked up in the result
local function recolour(s)
  local runs, plain, colour, pos = {}, "", "lightgrey", 1
  while pos <= #s do
    local e = find(s, "<", pos, true)
    if e == pos then
      if sub(s, pos, pos + 1) == "<<" then
        plain = plain .. "<"
        runs[#runs + 1] = { colour, "<" }
        pos = pos + 2
      else
        local c = match(s, "^<(%l+)>", pos)
        if not c then return nil end
        colour, pos = c, pos + #c + 2
      end
    else
      local t = sub(s, pos, (e or #s + 1) - 1)
      plain = plain .. t
      runs[#runs + 1] = { colour, t }
      pos = pos + #t
    end
  end
  if find(plain, "%S   *%S") and not find(plain, "^%s*%S+ +: %S") then return nil end
  if find(plain, "%((%l[%l ]+) with ") then return nil end -- "Magical Staves (select all with |)": piece by piece
  local lead, core = match(plain, "^( *)(.-) *$")
  local r = U[core] or ui1(core)
  if not r then
    if uk_miss and #runs > 1 and find(core, "%a%a") and not find(core, "[\208-\210][\128-\191]") then uk_miss(core) end
    return nil
  end
  local len, base = {}, nil
  for _, x in ipairs(runs) do
    local c = x[1] or ""
    len[c] = (len[c] or 0) + #x[2]
    if not base or len[c] > len[base] then base = c end
  end
  local tag = base ~= "" and "<" .. base .. ">" or ""
  r = gsub(r, "<", "<<")
  local out, from = lead .. tag, 1
  for _, x in ipairs(runs) do
    local w = match(x[2], "^%s*(.-)%s*$")
    if (x[1] or "") ~= base and w ~= "" then
      w = gsub(w, "<", "<<")
      local i, j = find(r, w, from, true)
      if not i then
        local y = U[w] or ui1(w)
        if y then i, j = find(r, y, from, true) end
      end
      if i then
        out = out .. sub(r, from, i - 1) .. "<" .. (x[1] or "lightgrey") .. ">" .. sub(r, i, j) .. tag
        from = j + 1
      elseif not find(core, "^While standing here") then -- there the name of the place is left out
        return nil
      end
    end
  end
  return out .. sub(r, from)
end

-- "Skills enhanced by Heroism and cross-training are in <green>green<lightgrey>."
local CAUSE_OF = {
  ["Heroism"] = "героїзмом", ["Ashenzari's power"] = "силою Ашензарі", ["cross-training"] = "спорідненими навичками",
  ["the Hermit's pendant"] = "підвіскою відлюдника", ["wildshape"] = "дикою подобою", ["the Charlatan's Orb"] = "Сферою шарлатана",
  ["scribal knowledge"] = "знаннями писаря", ["jademantle form"] = "подобою нефритової мантії",
  ["Ashenzari's anger"] = "гнівом Ашензарі", ["the Bane of the Dilettante"] = "напастю дилетанта",
}
local function skill_causes(t)
  local how, by, c = match(t, "^Skills (%a+) by (.+) are in <(%a+)>%a+<lightgrey>%.$")
  how = how == "enhanced" and "посилені" or how == "reduced" and "послаблені"
  if not how then return end
  local ok = true
  local list = gsub(gsub(by, ",? and ", ", "), "[^,]+", function(x)
    local sp, w = match(x, "^( *)(.+)$")
    if not CAUSE_OF[w] then ok = false return end
    return sp .. CAUSE_OF[w]
  end)
  list = gsub(list, "^(.*), ", "%1 та ")
  return ok and "Навички, " .. how .. " " .. list .. ", " .. "<" .. c .. ">" .. (c == "green" and "зелені" or "пурпурові") .. "<lightgrey>."
end

-- one line with colour tags: a whole phrase, or phrases one after another
local listing
function uk_markup(s)
  if find(s, "^[<%l>]*<white>[@A%%}]:<lightgrey> ") then return listing(s) end
  local a, core, b = match(s, "^(%s*)(.-)(%s*)$")
  local lead = match(core, "^(<%l+>)") or ""
  local rest = sub(core, #lead + 1)
  local r = U[core] or U[rest] and lead .. U[rest]
  if r then return a .. r .. b end
  local out, n, pos = {}, 0, 1
  while pos <= #rest do
    local _, e = find(rest, "[.!?] +", pos)
    local w = sub(rest, pos, e or #rest)
    local t, gap = match(w, "^(.-)( *)$")
    local x = U[t] or skill_causes(t)
    if not x then out = nil break end
    out[#out + 1] = x .. gap
    pos = (e or #rest) + 1
  end
  if out and #out > 0 then return a .. lead .. table.concat(out) .. b end
  r = recolour(core)
  return r and a .. r .. b
end

-- "A: claws 2, horns 1, no potions": every piece on its own
function listing(s)
  local head, rest = match(s, "^([<%l>]*<white>[@A%%}]:<lightgrey> )(.+)$")
  local out = {}
  local depth, from = 0, 1
  local n = match(rest, "^(%d+/%d+) runes?: ")
  if n then
    head = head .. n .. " рун: "
    rest = gsub(rest, "^%d+/%d+ runes?: ", "")
  end
  local function piece(t)
    local a, core, b = "", t, ""
    while match(core, "^</?%l+>") do local g = match(core, "^</?%l+>") a = a .. g core = sub(core, #g + 1) end
    while match(core, "</?%l+>$") do local g = match(core, "</?%l+>$") b = g .. b core = sub(core, 1, -#g - 1) end
    local r = n and gsub(nm(core .. " rune of Zot", 1) or core, " руна Зота", "") or U[core] or props(core) or ui1(core)
    if not r and uk_miss and find(core, "%a%a") then uk_miss(core) end
    out[#out + 1] = a .. (r or core) .. b
  end
  for i = 1, #rest do
    local c = sub(rest, i, i)
    if c == "(" or c == "[" then depth = depth + 1 elseif c == ")" or c == "]" then depth = depth - 1 end
    if c == "," and depth == 0 and sub(rest, i + 1, i + 1) == " " then piece(sub(rest, from, i - 1)) from = i + 2 end
  end
  piece(sub(rest, from))
  return head .. table.concat(out, ", ")
end
