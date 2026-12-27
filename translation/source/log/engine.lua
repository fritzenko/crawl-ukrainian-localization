-- Ukrainian message log for Dungeon Crawl Stone Soup 0.35.
-- Made by build_log.py from source\log; do not edit by hand.
-- The data tables N, A, V, E, P, B, O (names, adjectives, verbs, exact lines,
-- patterns, word index, "of" words) are placed above this line by the build.

local sub, find, match, gsub, lower, upper, gmatch =
  string.sub, string.find, string.match, string.gsub, string.lower, string.upper, string.gmatch

local CASE = { [""] = 1, r = 2, d = 3, a = 4, i = 5 }
local nm

local PRON = {
  you = { "ви", "вас", "вам", "вас", "вами" },
  yourself = { "ви", "себе", "собі", "себе", "собою" },
  it = { "воно", "його", "йому", "його", "ним" },
  he = { "він", "його", "йому", "його", "ним" },
  him = { "він", "його", "йому", "його", "ним" },
  she = { "вона", "її", "їй", "її", "нею" },
  her = { "вона", "її", "їй", "її", "нею" },
  they = { "вони", "їх", "їм", "їх", "ними" },
  them = { "вони", "їх", "їм", "їх", "ними" },
  itself = { "себе", "себе", "собі", "себе", "собою" },
  himself = { "себе", "себе", "собі", "себе", "собою" },
  herself = { "себе", "себе", "собі", "себе", "собою" },
  themself = { "себе", "себе", "собі", "себе", "собою" },
  themselves = { "себе", "себе", "собі", "себе", "собою" },
  something = { "щось", "чогось", "чомусь", "щось", "чимось" },
  someone = { "хтось", "когось", "комусь", "когось", "кимось" },
  nothing = { "ніщо", "нічого", "нічому", "ніщо", "нічим" },
  everything = { "усе", "усього", "усьому", "усе", "усім" },
  its = { "його", "його", "його", "його", "його" },
  his = { "його", "його", "його", "його", "його" },
  their = { "їхній", "їхнього", "їхньому", "їх", "їхнім" },
  your = { "ви", "вас", "вам", "вас", "вами" },
}

local HEADS = { "одно", "дво", "три", "чотири", "п’яти", "шести", "семи", "восьми", "дев’яти",
  "десяти", "одинадцяти", "дванадцяти", "тринадцяти", "чотирнадцяти", "п’ятнадцяти",
  "шістнадцяти", "сімнадцяти", "вісімнадцяти", "дев’ятнадцяти", "двадцяти" }
local NUMS = { one = 1, two = 2, three = 3, four = 4, five = 5, six = 6, seven = 7, eight = 8,
  nine = 9, ten = 10, eleven = 11, twelve = 12, thirteen = 13, fourteen = 14, fifteen = 15,
  sixteen = 16, seventeen = 17, eighteen = 18, nineteen = 19, twenty = 20 }
local HYDRA = { "голова гідра", "голової гідри", "головій гідрі", "голову гідру", "головою гідрою" }

local PAREN = { ["weapon"] = "у руці", ["worn"] = "вдягнено", ["quivered"] = "напоготові",
  ["left hand"] = "ліва рука", ["right hand"] = "права рука", ["around neck"] = "на шиї",
  ["offhand"] = "друга рука", ["melded"] = "злилося", ["in hand"] = "у руці", ["unknown"] = "невідомо",
  ["weapon in hand"] = "у руці", ["fallen"] = "полягло", ["empty"] = "порожньо", ["haunted"] = "у руці",
  ["left claw"] = "ліва клешня", ["right claw"] = "права клешня", ["on right hand"] = "права рука",
  ["poison"] = "отрута", ["curare"] = "кураре", ["silver"] = "срібло", ["chaos"] = "хаос", ["atropa"] = "беладона",
  ["datura"] = "дурман", ["disjunction"] = "розсіювання", ["dispersal"] = "розсіювання", ["no damage"] = "без шкоди", ["recharging"] = "заряджається",
  ["on left hand"] = "ліва рука", ["activated"] = "увімкнено", ["being worn"] = "вдягається" }

local function rec(e, c)
  -- entry "g|n|r|d|a|i" or "x|n"
  local g, rest = sub(e, 1, 1), sub(e, 3)
  if g == "x" then return rest, "m" end
  if g == "X" then return rest, "M" end
  local i = 0
  for w in gmatch(rest, "[^|]+") do
    i = i + 1
    if i == c then return w, g end
  end
  return rest, g
end

local function adj(e, g, c)
  -- 25 forms: five genders (m i f n p) by five cases; animate accusative = genitive
  local k = ({ m = 0, i = 5, f = 10, n = 15, p = 20 })[lower(g)] or 0
  if g == "I" then k = 5 end
  local i = 0
  for w in gmatch(e, "[^|]+") do
    i = i + 1
    if i == k + c then return w end
  end
end

local IRREG = { mice = "mouse", men = "man", wolves = "wolf", knives = "knife", staves = "staff",
  djinn = "djinni", efreeti = "efreet", cyclopes = "cyclops", oni = "oni" }

local function get(s) return N[s] or N[lower(s)] end

local function single(s)
  -- head of "potions of curing"
  local h, r = match(s, "^(.-)( of .+)$")
  if not h then h, r = match(s, "^(.-)( labell?ed .+)$") end
  if not h then h, r = s, "" end
  local pre, w = match(h, "^(.- ?)([%a'-]+)$")
  if not w then return nil end
  if IRREG[w] then return pre .. IRREG[w] .. r end
  if sub(w, -1) ~= "s" then return nil end
  local function ok(x) return get(pre .. x) or get(x) end
  if sub(w, -3) == "ies" and ok(sub(w, 1, -4) .. "y") then return pre .. sub(w, 1, -4) .. "y" .. r end
  if ok(sub(w, 1, -2)) then return pre .. sub(w, 1, -2) .. r end
  if sub(w, -2) == "es" and ok(sub(w, 1, -3)) then return pre .. sub(w, 1, -3) .. r end
  return nil
end

local KINDS = { potion = "potion", scroll = "scroll", wand = "wand", ring = "ring", staff = "staff" }

local SUFFIX = { Shop = true, Shoppe = true, Boutique = true, Emporium = true, Store = true, Distillery = true }
local SHOPS = { ["Weapon"] = "зброї", ["Antique Weapon"] = "старовинної зброї", ["Armour"] = "обладунків",
  ["Antique Armour"] = "старовинних обладунків", ["Antiques"] = "старожитностей",
  ["Assorted Antiques"] = "старожитностей", ["Jewellery"] = "прикрас", ["Gadget"] = "приладів",
  ["Book"] = "книг", ["Magic Scroll"] = "магічних сувоїв", ["Scroll"] = "магічних сувоїв",
  ["Distillery"] = "зіль", [""] = "зіль", ["General"] = "з усякою всячиною", ["General Store"] = "з усякою всячиною" }

local depth = 0
local function nm0(s, c)
  if s == "" then return nil end
  local e = N[s]
  if e then return rec(e, c) end
  local p = PRON[lower(s)]
  if p then return p[c], "m" end
  e = N[lower(s)]
  if e then return rec(e, c) end
  -- "a rat and a bat", "a rat, a bat, and a newt"
  local a, b = match(s, "^(.-), and (.+)$")
  if not a then a, b = match(s, "^(.-) and (.+)$") end
  if a then
    local y = nm(b, c)
    if y then
      local parts = {}
      for w in gmatch(a .. ", ", "(.-), ") do
        local x = nm(w, c)
        if not x then parts = nil break end
        parts[#parts + 1] = x
      end
      if parts then return table.concat(parts, ", ") .. " і " .. y, "p" end
    end
  end
  -- status in brackets and inscriptions
  a, b = match(s, "^(.-) (%b{})$")
  if a then
    local x, g = nm(a, c)
    if x then return x .. " " .. b, g end
  end
  a, b = match(s, "^[Pp]archment of (.+)$")
  if s and find(s, "^[Pp]archment of ") then
    a = match(s, "^[Pp]archment of (.+)$")
    return (c == 2 and "пергаменту" or c == 5 and "пергаментом" or "пергамент") .. " «" .. (nm(a, 1) or a) .. "»", "i"
  end
  a = match(s, "^[Pp]air of (%a+) boots$")
  if a and A[a] then return nm("pair of boots", c) .. " (" .. adj(A[a], "p", 1) .. ")", "f" end
  a = match(s, "^[Pp]air of (%a+) gloves$")
  if a and A[a] then return nm("pair of gloves", c) .. " (" .. adj(A[a], "p", 1) .. ")", "f" end
  a, b = match(s, "^(.-) %(([^()]*)%)$")
  if a then
    local x, g = nm(a, c)
    if x then return x .. " (" .. (PAREN[b] or b) .. ")", g end
    return nil
  end
  -- articles
  a = match(s, "^[Tt]he (.+)$") or match(s, "^[Aa]n? (.+)$") or match(s, "^[Ss]ome (.+)$")
  if a then return nm(a, c) end
  a = match(s, "^[Ii]ts (.+)$") or match(s, "^[Hh]is (.+)$") or match(s, "^[Tt]heir (.+)$")
  if a then return nm(a, c) end
  -- counts
  a, b = match(s, "^(%d+) (.+)$")
  if a then
    if match(b, "^gold pieces?$") then
      return (c == 5 and "золотом" or c == 2 and "золота" or "золото") .. " (" .. a .. ")", "n"
    end
    local x, g = nm(single(b) or b, c)
    if x then return x .. " ×" .. a, g end
    return nil
  end
  -- enchantment
  a, b = match(s, "^([+-]%d+) (.+)$")
  if a then
    local x, g = nm(b, c)
    if x then return a .. " " .. x, g end
    return nil
  end
  -- hydras
  a = match(s, "^(%a+)%-headed hydra$")
  if a and NUMS[lower(a)] then return HEADS[NUMS[lower(a)]] .. HYDRA[c], "f" end
  -- other many-headed creatures: "five-headed slymdra", "27-headed Lernaean hydra"
  a, b = match(s, "^([%w-]+)%-headed (.+)$")
  if a and (NUMS[lower(a)] or tonumber(a)) then
    local x, g = nm(b, c)
    if x then return x .. " (голів: " .. (NUMS[lower(a)] or a) .. ")", g end
  end
  -- the undead
  a, b = match(s, "^(.+) (%a+)$")
  if b == "zombie" or b == "skeleton" or b == "simulacrum" or b == "corpse" or b == "spectre" or b == "draugr" then
    local y = nm(a, 2)
    if y then
      local x, g = rec(b == "spectre" and "f|примара|примари|примарі|примару|примарою" or N[b], c)
      return x .. " " .. y, g
    end
  end
  a = match(s, "^[Ss]pectral (.+)$")
  if a then
    local y = nm(a, 2)
    if y then return (rec("f|примара|примари|примарі|примару|примарою", c)) .. " " .. y, "f" end
  end
  a = match(s, "^[Gg]host of (.+)$")
  if a then return (rec(N.ghost, c)) .. " (" .. a .. ")", "m" end
  -- shops
  local owner, kind, suf = match(s, "^(.-)'s? ?(.*) (%a+)$")
  if owner and kind == "Assorted" and suf == "Antiques" then
    return (c == 1 and "крамниця" or "крамницю") .. " старожитностей (" .. owner .. ")", "f"
  end
  if owner and suf == "Distillery" and kind == "" then
    return (c == 1 and "крамниця" or "крамницю") .. " зіль (" .. owner .. ")", "f"
  end
  if owner and SUFFIX[suf] then
    local k = SHOPS[kind]
    if k then return (c == 1 and "крамниця " or "крамницю ") .. k .. " (" .. owner .. ")", "f" end
  end
  -- possessives
  a, b = match(s, "^(.-)'s? (.+)$")
  if a then
    local y = nm(a, 2)
    local x, g = nm(b, c)
    if x and y then return x .. " " .. y, g end
  end
  a = match(s, "^(.-)'s?$")
  if a then return nm(a, c) end
  -- names in quotes
  a, b = match(s, '^(.-) "(.+)"$')
  if a then
    local x, g = nm(a, c)
    if x then return x .. " «" .. b .. "»", g end
  end
  a = match(s, "^[Bb]ook of (.+)$") or match(s, "^[Bb]ooks? of (.+)$")
  if a and not O["book|" .. lower(a)] and not N[lower(s)] then return nil end
  a, b = match(s, "^(%a+) labell?ed (.+)$")
  if a then
    local x, g = nm(a, c)
    if x then return x .. " із написом " .. b, g end
  end
  -- "X of Y"
  a, b = match(s, "^([Pp]airs? of %a+) of (.+)$")
  if not a then a, b = match(s, "^(.-) of (.+)$") end
  if a then
    local x, g = nm(a, c)
    if x then
      local h = match(lower(a), "(%a+)$")
      local o = O[(KINDS[h] or (h == "book" and "book") or "ego") .. "|" .. lower(b)] or O["ego|" .. lower(b)]
      if o then return x .. " " .. o, g end
      local y = (h ~= "book") and nm(b, 2)
      if y then return x .. " " .. y, g end
      return x .. " «" .. gsub(b, "^the ", "") .. "»", g
    end
  end
  -- "Urug the orc priest"
  a, b = match(s, "^(%u[%a'-]+) the (.+)$")
  if a then
    local x = nm(b, c)
    local e = N[a]
    if x then return (e and (rec(e, c)) or a) .. " (" .. (nm(b, 1)) .. ")", "M" end
  end
  -- adjectives
  a, b = match(s, "^([%a'-]+) (.+)$")
  if a then
    local d = A[lower(a)]
    if d then
      local x, g = nm(b, c)
      if x then return adj(d, g, c) .. " " .. x, g end
    end
  end
  -- plurals without a number
  a = single(s)
  if a then
    local x, g = nm(a, c)
    if x then return x .. " (кілька)", g end
  end
  return nil
end

function nm(s, c)
  if depth > 12 then return nil end
  depth = depth + 1
  local a, b = nm0(s, c)
  depth = depth - 1
  return a, b
end

local function bare(s)
  s = gsub(s, "^[Tt]he ", "")
  s = gsub(s, "^[Aa]n? ", "")
  return s
end

local PREP = { "at", "towards", "toward" }

-- value of a captured piece: text, resolved?, fatal?
local function val(s, t, k)
  if t == "j" and match(s, "^[-+]?%d+%.%d+$") then return (gsub(s, "%.", ",")), true end
  if t == "!" or t == "n" or t == "j" or t == "k" or t == "x" then
    if t == "x" and k ~= "" then
      local y = nm(s, CASE[k])
      if y then return y, true end
      return bare(s), false
    end
    if t == "x" then
      local y = nm(s, 1)
      return y or s, y ~= nil
    end
    return s, true
  end
  if t == "v" or t == "u" then
    local y = V[lower(s)]
    if not y then return nil end
    if t == "u" and not find(s, "s$") then
      -- plural subject: the third person form is kept under the -s key
      y = V[lower(s) .. "s"] or V[lower(s) .. "es"] or y
      y = gsub(y, "^(%S-)ить", "%1ять")
      y = gsub(y, "^(%S-)є", function(a) return a .. (find(a, "[аеиіоуяюєї]$") and "ють" or "ють") end)
    end
    local a, b = match(y, "^(%S+)(.*)$")
    return k == "i" and b or a, true
  end
  if t == "z" then return s, true end
  if t == "q" then return N['"' .. s], true end
  if t == "f" then
    local e = N["~" .. s]
    return e, true
  end
  if t == "o" then
    local w
    for i = 1, 3 do
      w = match(s, "^" .. PREP[i] .. " (.+)$")
      if w then break end
    end
    if w then
      local lw = lower(w)
      if lw == "you" then return k == "b" and "у ваш бік" or "на вас", true end
      local y = nm(w, k == "b" and 2 or 4)
      return (k == "b" and "у бік " or "на ") .. (y or bare(w)), y ~= nil
    end
    local q
    q, w = match(s, "^(next to) (.+)$")
    if not w then q, w = match(s, "^(near) (.+)$") end
    if not w then q, w = match(s, "^(beside) (.+)$") end
    if w then
      local y = nm(w, 5)
      return "поруч: " .. (nm(w, 1) or bare(w)), y ~= nil
    end
    w = match(s, "^past (.+)$")
    if w then
      local y = nm(w, 4)
      return "повз " .. (y or bare(w)), y ~= nil
    end
    return nil
  end
  if t == "c" then
    s = gsub(s, "^a cloud of ", "")
    s = gsub(s, "^clouds? of ", "")
  end
  if k == "e" then
    local y = nm(s, 4)
    local first = y and sub(y, 1, 2)
    if first == "в" or first == "ф" then return "у " .. y, true end
    if y and lower(s) == "you" then return "у вас", true end
    return "в " .. (y or bare(s)), y ~= nil
  end
  if t == "b" then
    local y, g = nm(s, CASE[k] or 1)
    if y and not find(g, "%u") then return y, true end
    return nil
  end
  if find(s, "^[%p%s]+$") then return s, true end
  local y = nm(s, CASE[k] or 1)
  if y then return y, true end
  if find(s, " at ") or find(s, " from ") or find(s, " with ") or find(s, " by ") or find(s, "^by ") or find(s, "^at ")
     or find(s, " and ") or find(s, " is ") or find(s, " are ") or find(s, "%a the ") then return nil end
  if t == "y" then
    -- "Minotaur Berserker"
    local p = 1
    while true do
      local q = find(s, " ", p, true)
      if not q then break end
      local u, w = nm(sub(s, 1, q - 1), 1), nm(sub(s, q + 1), 1)
      if u and w then return u .. ", " .. w, true end
      p = q + 1
    end
  end
  return bare(s), false
end

local function fill(rec_, caps)
  local types, out, good, bad = rec_[2], rec_[3], true, false
  for i = 1, #types do
    local t, s = sub(types, i, i), caps[i]
    if t == "m" or t == "t" or t == "s" or t == "l" or t == "i" then
      if #s > 90 or find(s, "[.!?:] ") then return nil end
    end
  end
  local r = gsub(out, "%%([%d%%])([a-z]?)", function(d, k)
    if d == "%" then return "%" .. k end
    local i = tonumber(d)
    local s = caps[i]
    if not s then bad = true return "" end
    if s == "" then return "" end
    local v, ok = val(s, sub(types, i, i), k)
    if not v then bad = true return "" end
    if not ok then good = false end
    return v
  end)
  if bad then return nil end
  return r, good
end

local function try(ids, s, best, verb)
  for id in gmatch(ids, "%d+") do
    id = tonumber(id)
    if P[id] and (not best[1] or id < best[1] or not best[3]) then
      local p = P[id]
      if type(p) == "string" then
        local a, b, c = match(p, "^(.-)\1(.-)\1(.*)$")
        p = { a, b, c }
        P[id] = p
      end
      local caps = { match(s, verb and gsub(p[1], "\3", verb) or p[1]) }
      if caps[1] then
        local r, good = fill(p, caps)
        if r and (not best[1] or (good and not best[3]) or (good == best[3] and id < best[1])) then
          best[1], best[2], best[3] = id, r, good
        end
      end
    end
  end
end

local function cap(s)
  local a, b = match(s, "^([\208-\210][\128-\191])(.*)$")
  if a then return (UP[a] or a) .. b end
  return upper(sub(s, 1, 1)) .. sub(s, 2)
end

local GEAR = { wielding = "зброя", wearing = "обладунок", quivering = "снаряди", carrying = "речі" }
local function gear(s)
  local pron, rest = match(s, "^(%a+) is (%a+ing .+)%.$")
  if pron ~= "It" and pron ~= "He" and pron ~= "She" then rest = match(s, "^%a+ are (%a+ing .+)%.$") end
  local who = ""
  if not rest then -- "The kobold is wielding a club and quivering stones."
    who, rest = match(s, "^(.-) is (%a+ing .+)%.$")
    if not who or find(rest, "^wielding [^,]+$") and not find(rest, "ing ", 10, true) then return nil end
  end
  if not GEAR[match(rest, "^%a+")] then return nil end
  if who ~= "" then
    who = nm(who, 1)
    if not who then return nil end
    who = cap(who) .. ". "
  end
  local r = {}
  rest = gsub(gsub(gsub(rest, ",? and wearing ", ", wearing "), ",? and quivering ", ", quivering "), ",? and carrying ", ", carrying ")
  for w in gmatch(rest .. ", ", "(.-), ") do
    local v, i = match(w, "^(%a+) (.+)$")
    local x = i and nm(i, 1)
    if not (x and GEAR[v]) then return nil end
    r[#r + 1] = GEAR[v] .. ": " .. x
  end
  return who .. cap(table.concat(r, "; ")) .. "."
end

local function one(s)
  s = cap(s)
  local w = gear(s)
  if w then return w, true end
  local e = E[s]
  if e then return e, true end
  local best = {}
  local seen = {}
  for w in gmatch(s, "[%a']+") do
    w = lower(w)
    if not seen[w] then
      seen[w] = true
      if B[w] then try(B[w], s, best) end
    end
  end
  for w in gmatch(s, "[%a'-]+") do
    if V[lower(w)] then
      w = gsub(w, "%-", "%%%%-")
      for id in gmatch(VI, "%d+") do try(id, s, best, w) end
    end
  end
  try(B[""], s, best)
  if best[2] then return cap(best[2]), best[3] end
  return nil
end

-- "в вільхового" -> "у вільхового"
local VOWEL = {}
for w in gmatch("а е и і о у я ю є ї А Е И І О У Я Ю Є Ї", "%S+") do VOWEL[w] = true end
local function smooth(r)
  -- "бік й виспівує" -> "бік і виспівує"
  r = gsub(r, "([\208-\210][\128-\191]) й ", function(l) if not VOWEL[l] then return l .. " і " end end)
  r = gsub(r, " в \208\178", " у \208\178")
  return (gsub(r, " в \209\132", " у \209\132"))
end

-- look and aim mode: "Here: an orc, wielding a +0 dagger (asleep, 97% to hit)"
local ACT = { Here = "Тут", Aim = "Ціль", Look = "Огляд", ["Item here"] = "Предмет", ["Items here"] = "Предмети" }
local USE = { Casting = "Закляття", Aiming = "Закляття", Cast = "Закляття", Hit = "Удар", Fire = "Постріл", Throw = "Кидок",
  Shoot = "Постріл", Toss = "Кидок", Zap = "Паличка", Evoke = "Пристрій", Quaff = "Випити", Drink = "Випити", Read = "Прочитати",
  Abil = "Здібність", Ability = "Здібність", Continue = "Далі", Attack = "Удар", Touch = "Дотик", Confused = "Навмання" }

local function word_list(s)
  local r = {}
  for w in gmatch(s .. ", ", "(.-), ") do
    local n, t = match(w, "^(%d+%%) (.+)$")
    local by = match(w, "^constricted by (.+)$") or match(w, "^held by (.+)$")
    if t == "to hit" then w = "влучність " .. n
    elseif t == "chance to be affected" or t == "to affect" or t == "chance to affect" then w = "імовірність " .. n
    elseif by then w = "тримає " .. (nm(by, 1) or by)
    else w = LK[w] or LK[lower(w)] or w end
    r[#r + 1] = w
  end
  return table.concat(r, ", ")
end

local function look(s)
  if find(s, "; ", 1, true) and not find(s, "(", 1, true) then
    local list = {}
    for w in gmatch(s .. "; ", "(.-); ") do
      local e = match(w, "%.$")
      local x = nm((gsub(w, "%.$", "")), 1)
      if not x then return nil end
      list[#list + 1] = x .. (e or "")
    end
    return table.concat(list, "; ")
  end
  local dot = match(s, "(%.)$") or ""
  if dot ~= "" then s = sub(s, 1, -2) end
  local st
  local a, b = match(s, "^(.-) (%b())$")
  if a then s, st = a, word_list(sub(b, 2, -2)) end
  local who, rest = match(s, "^(.-), (.+)$")
  local x = nm(s, 1)
  if not x and who then
    x = nm(who, 1)
    if not x then return nil end
    rest = gsub(", " .. rest, " and wearing ", ", wearing ")
    rest = gsub(gsub(gsub(rest, " and wielding ", ", wielding "), " and quivering ", ", quivering "), " and carrying ", ", carrying ")
    for w in gmatch(sub(rest, 3) .. ", ", "(.-), ") do
      local v, i = match(w, "^(%a+) (.+)$")
      local h = v and ({ wielding = "зброя", wearing = "обладунок", quivering = "снаряди", carrying = "речі" })[v]
      if not h and match(w, "^armed with ") then h, i = "зброя", match(w, "^armed with (.+)$") end
      if h then x = x .. "; " .. h .. ": " .. (nm(i, 1) or i)
      else x = x .. ", " .. (LK[w] or nm(w, 1) or w) end
    end
  end
  if not x then return nil end
  return x .. (st and " (" .. st .. ")" or "") .. dot
end

local function modes(s)
  local head, rest = match(s, "^(%a[%a ]*): (.+)$")
  if not head then return nil end
  if head == "Press" then
    local r = {}
    for w in gmatch(rest .. ", ", "(.-), ") do
      local key, what = match(w, "^(.+) %- (.+)$")
      r[#r + 1] = KY[w] or key and (key .. " - " .. (nm(what, 1) or what)) or w
    end
    return "Клавіші: " .. table.concat(r, ", ")
  elseif ACT[head] then
    local x = look(rest)
    return x and ACT[head] .. ": " .. x
  elseif USE[head] then
    local slot, what = match(rest, "^(%a%) )(.+)$")
    what = what or rest
    local name, inn = match(what, "^(.-) (%b())$")
    if inn then
      inn = gsub(gsub(inn, "(%d+%%) risk of failure", "ризик невдачі %1"), "%(safe", "(безпечно")
      inn = gsub(gsub(gsub(inn, "%(mildly dangerous", "(трохи небезпечно"), "%(quite dangerous", "(доволі небезпечно"), "%(extremely dangerous", "(украй небезпечно")
      inn = gsub(gsub(inn, "%(dangerous", "(небезпечно"), "%(slightly dangerous", "(трохи небезпечно")
      inn = gsub(inn, "%(no damage%)", "(без шкоди)")
      inn = gsub(inn, "%((%d+%%) risk to fail%)", "(ризик невдачі: %1)")
    end
    local x = nm(what, 1)
    if name and (not x or find(inn, "ризик")) then x = nm(name, 1); x = x and x .. " " .. inn end
    return x and USE[head] .. ": " .. (slot or "") .. x
  end
end

local function translate0(s)
  local m = modes(s)
  if m then return m end
  local slot, what = match(s, "^(%a) %- (.+)$")
  if slot then
    local n
    what, n = gsub(what, " %(gained (%d+)%)", "")
    local extra
    what, extra = gsub(what, " %(gained (%d+) charges?%)", "")
    local got = n > 0 and match(s, "%(gained (%d+)%)")
    local x = nm(gsub(what, "%.$", ""), 1)
    if not x then
      x = one(s) or one(what)
      return x and (match(x, "^%a %- ") and x or slot .. " - " .. x)
    end
    if extra > 0 then x = x .. " (додано зарядів: " .. match(s, "gained (%d+) charge") .. ")" end
    return slot .. " - " .. x .. (got and " (отримано: " .. got .. ")" or "")
  end
  -- speech: the frame is translated, the words themselves stay as they are
  local who, verb, said = match(s, '^(.-) (%l+),? "(.*)"$')
  if who and not N['"' .. verb] then
    local w2
    who, w2 = match(who, "^(.-) (%l+)$")
    verb = w2 and (w2 .. " " .. verb)
  end
  if who and verb and N['"' .. verb] and not E[cap(s)] then
    local r, good = one(s)
    if r and good then return r end
    local x = nm(who, 1)
    if x then return cap(x) .. " " .. N['"' .. verb] .. ": «" .. said .. "»" end
  end
  local r = one(s)
  if r then return r end
  -- a bare name: look mode
  r = look(s)
  if r then return cap(r) end
  -- "a dagger; a goblin corpse"
  if find(s, "; ", 1, true) then
    local list = {}
    for w in gmatch(s .. "; ", "(.-); ") do
      local x = nm(w, 1)
      if not x then list = nil break end
      list[#list + 1] = x
    end
    if list then return cap(table.concat(list, "; ")) end
  end
  -- the same line with another number of exclamation marks
  local body, dots = match(s, "^(.-)([.!]+)$")
  if body and dots ~= "..." then
    r = one(body .. (sub(dots, 1, 1) == "." and "!" or ".")) or (#dots > 1 and one(body .. "!"))
    if r then return (gsub(r, "[.!]+$", "")) .. dots end
  end
  -- several sentences in one line
  local parts, n, done, p = {}, 0, 0, 1
  while true do
    local a, b = find(s, "[.!?]+ +", p)
    local w = a and sub(s, p, b) or sub(s, p)
    local core, tail = match(w, "^(.-)( *)$")
    if core ~= "" then
      n = n + 1
      local x = one(core)
      if x then done = done + 1 end
      parts[#parts + 1] = (x or core) .. tail
    end
    if not a then break end
    p = b + 1
  end
  if n > 1 and done * 2 >= n then return table.concat(parts) end
  return nil
end
local function translate(s)
  if find(s, "\n", 1, true) then
    local all, n = {}, 0
    for l in gmatch(s .. "\n", "(.-)\n") do
      local x = translate0(l)
      if x then n = n + 1 end
      all[#all + 1] = x or l
    end
    return n > 0 and smooth(table.concat(all, "\n")) or nil
  end
  local r = translate0(s)
  return r and smooth(r)
end
uk_translate = translate
