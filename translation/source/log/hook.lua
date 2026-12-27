
-- The hook: puts the translated line into the message window and drops the
-- English one with the next message (or when the game waits for a key).
if crawl and crawl.mpr then
  local shown, busy = {}, false
  local KEEP = 9
  local SEP = "<w></w>"
  local function mark(t)
    t = gsub(t, "([\194-\223][\128-\191])", "%1" .. SEP)
    return (gsub(t, "([\224-\239][\128-\191][\128-\191])", "%1" .. SEP))
  end
  local TEMP = { prompt = true, examine = true, examine_filter = true }
  local cache, cached = {}, 0

  local function convert(text)
    if find(text, "[\208-\210][\128-\191]") then return text, false end
    local old = cache[text]
    if old then return old, true end
    local tag = match(text, "^(<[a-z]+>)") or ""
    local plain = gsub(text, "</?[a-z]+>", "")
    plain = gsub(plain, "<<", "<")
    local lead, core, tail = match(plain, "^(%s*)(.-)(%s*)$")
    if core == "" then return nil end
    local ok, r = pcall(translate, core)
    if not ok or not r then return nil end
    r = gsub(r, "<", "<<")
    local out = tag .. lead .. mark(r) .. tail
    if cached > 300 then cache, cached = {}, 0 end
    cache[text] = out
    cached = cached + 1
    return out, true
  end

  function c_message(text, channel)
    if busy then return end
    busy = true
    local out, new = convert(text)
    if TEMP[channel] then
      if new and out then crawl.mpr(out, channel) end
    else
      crawl.clear_messages(true)
      for _, t in ipairs(shown) do crawl.mpr(t, "equipment") end
      if new and out then
        crawl.mpr(out)
      else
        out = text -- the game itself prints this line right after the hook
      end
      shown[#shown + 1] = out
      while #shown > KEEP do table.remove(shown, 1) end
    end
    busy = false
  end

  local old_ready = ready
  function ready()
    busy = true
    crawl.clear_messages(true)
    for _, t in ipairs(shown) do crawl.mpr(t, "equipment") end
    busy = false
    if old_ready then old_ready() end
  end
end
