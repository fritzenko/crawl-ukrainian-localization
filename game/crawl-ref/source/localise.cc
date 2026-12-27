/**
 * @file
 * @brief Translation of text at the point where it is displayed.
**/

#include "AppHdr.h"

#include "localise.h"

#include <cstdio>
#include <cstdlib>
#include <unordered_map>
#include <unordered_set>

#include "clua.h"
#include "files.h"
#include "options.h"
#include "stringutil.h"
#include "syscalls.h"
#include "unicode.h"

// The translator is a Lua script with its data (dat/clua/uk_core.lua). It gets
// a Lua state of its own, so user scripts cannot see it or slow it down.
static lua_State *_lua = nullptr;
static bool _tried = false;

static unordered_map<string, string> _cache;
static const size_t MAX_CACHE = 20000;

static FILE *_missing_log()
{
    static bool opened = false;
    static FILE *f = nullptr;
    if (!opened)
    {
        opened = true;
        if (const char *name = getenv("CRAWL_LOC_LOG"))
            f = fopen_u(name, "ab");
    }
    return f;
}

// Called by the script for a sentence that it could not translate.
static int _lua_miss(lua_State *ls)
{
    if (FILE *log = _missing_log())
        fprintf(log, "sentence\t%s\n", luaL_checkstring(ls, 1));
    return 0;
}

static void _load()
{
    _tried = true;
    const string path = datafile_path("clua/uk_core.lua", false);
    if (path.empty())
        return;
    FILE *f = fopen_u(path.c_str(), "rb");
    if (!f)
        return;
    string code;
    char buf[65536];
    size_t n;
    while ((n = fread(buf, 1, sizeof buf, f)) > 0)
        code.append(buf, n);
    fclose(f);
    if (starts_with(code, "\xEF\xBB\xBF"))
        code.erase(0, 3);

    lua_State *ls = luaL_newstate();
    if (!ls)
        return;
    luaL_openlibs(ls);
    lua_register(ls, "uk_miss", _lua_miss);
    if (luaL_loadbuffer(ls, code.data(), code.size(), "uk_core.lua")
        || lua_pcall(ls, 0, 0, 0))
    {
        fprintf(stderr, "localise: %s\n", lua_tostring(ls, -1));
        if (FILE *log = _missing_log())
            fprintf(log, "ERROR %s\n", lua_tostring(ls, -1));
        lua_close(ls);
        return;
    }
    _lua = ls;
}

bool loc_active()
{
    if (Options.language != lang_t::UK)
        return false;
    if (!_tried)
        _load();
    return _lua;
}

static bool _has_latin_word(const string &s)
{
    int run = 0;
    for (char c : s)
    {
        run = isaalpha(c) ? run + 1 : 0;
        if (run >= 2)
            return true;
    }
    return false;
}

// Call uk_ui() or uk_translate(); an empty result means "no translation".
static string _call(const char *fn, const string &s)
{
    lua_getglobal(_lua, fn);
    lua_pushlstring(_lua, s.data(), s.size());
    string out;
    if (lua_pcall(_lua, 1, 1, 0))
    {
        if (FILE *log = _missing_log())
            fprintf(log, "ERROR %s: %s\n", s.c_str(), lua_tostring(_lua, -1));
    }
    else if (lua_isstring(_lua, -1))
        out = lua_tostring(_lua, -1);
    lua_pop(_lua, 1);
    return out;
}

static string _lookup(const char *fn, const string &s)
{
    if (!_has_latin_word(s))
        return s;

    const string key = fn + s;
    auto it = _cache.find(key);
    if (it != _cache.end())
        return it->second;

    string out = _call(fn, s);
    if (out.empty())
    {
        if (FILE *log = _missing_log())
        {
            fprintf(log, "%s\t%s\n", fn, replace_all(s, "\n", "\\n").c_str());
            fflush(log);
        }
        out = s;
    }
    if (_cache.size() >= MAX_CACHE)
        _cache.clear();
    _cache[key] = out;
    return out;
}

// Keep the spaces around the text and translate what is between them.
static string _keep_spaces(const char *fn, const string &s)
{
    const size_t a = s.find_first_not_of(" \t\r\n");
    if (a == string::npos)
        return s;
    const size_t b = s.find_last_not_of(" \t\r\n");
    return s.substr(0, a) + _lookup(fn, s.substr(a, b - a + 1))
           + s.substr(b + 1);
}

string loc(const string &text)
{
    if (!loc_active() || text.empty())
        return text;
    return _keep_spaces("uk_ui", text);
}

static string _loc_lines(const char *fn, const string &text)
{
    if (!loc_active() || text.empty())
        return text;
    vector<string> lines = split_string("\n", text, false, true);
    for (string &line : lines)
        line = _keep_spaces(fn, line);
    return join_strings(lines.begin(), lines.end(), "\n");
}

string loc_death(const string &text) { return _loc_lines("uk_death", text); }
string loc_dump(const string &text) { return _loc_lines("uk_dump", text); }
string loc_note(const string &text) { return _loc_lines("uk_note", text); }

string loc_tagged(const string &text)
{
    if (!loc_active() || text.empty())
        return text;

    // The opening colour is kept; colours inside the line are dropped, since
    // the order of words differs between the languages.
    string lead;
    size_t pos = 0;
    while (pos < text.size() && text[pos] == '<'
           && pos + 1 < text.size() && text[pos + 1] != '<')
    {
        const size_t end = text.find('>', pos);
        if (end == string::npos)
            break;
        pos = end + 1;
    }
    lead = text.substr(0, pos);
    const string plain = formatted_string::parse_string(text).tostring();
    const string out = _keep_spaces("uk_translate", plain);
    if (out == plain)
        return text;
    return lead + replace_all(out, "<", "<<");
}

static size_t _count_text(const formatted_string &fs)
{
    size_t n = 0;
    for (const auto &op : fs.ops)
        if (op.type == FSOP_TEXT && !op.text.empty())
            ++n;
    return n;
}

// Text whose words have several colours. The translator sees it with the
// colour tags, so that a sentence can be translated as a whole.
// Resizes the gap of `len` spaces at `pos` to pay off the debt.
static void _absorb(string &text, size_t len, size_t pos, int &debt)
{
    if (len == string::npos)
        len = text.size();
    if (len < 2)
        return;
    const int want = max(1, (int)len - debt);
    text.replace(pos, len, string(want, ' '));
    debt -= (int)len - want;
}

static formatted_string _loc_coloured(const formatted_string &fs)
{
    const string markup = fs.to_colour_string();
    const string out = _call("uk_markup", markup);
    if (!out.empty())
        return formatted_string::parse_string(out);
    if (FILE *log = _missing_log())
        if (_has_latin_word(fs.tostring()))
            fprintf(log, "uk_markup\t%s\n", markup.c_str());

    // Run by run. When a translated run gets longer or shorter, the next gap
    // between columns takes the difference, so the columns stay aligned.
    formatted_string res = fs;
    int debt = 0;
    for (auto &op : res.ops)
    {
        if (op.type != FSOP_TEXT)
            continue;
        const string text = op.text;
        op.text = loc(text);
        const int change = strwidth(op.text) - strwidth(text);
        if (debt != 0)
            _absorb(op.text, op.text.find_first_not_of(' '), 0, debt);
        debt += change;
        if (debt != 0)
        {
            const size_t last = op.text.find_last_not_of(' ');
            if (last != string::npos)
                _absorb(op.text, op.text.size() - last - 1, last + 1, debt);
        }
    }
    return res;
}

formatted_string loc(const formatted_string &fs)
{
    if (!loc_active())
        return fs;

    if (_count_text(fs) <= 1)
    {
        formatted_string out = fs;
        for (auto &op : out.ops)
            if (op.type == FSOP_TEXT)
                op.text = loc(op.text);
        return out;
    }

    // Line by line, carrying the colour over to the next line.
    formatted_string out, line;
    int colour = -1;
    auto flush = [&]()
    {
        out += _count_text(line) > 1 ? _loc_coloured(line) : loc(line);
        line.clear();
        if (colour >= 0)
            line.textcolour(colour);
    };
    for (const auto &op : fs.ops)
    {
        if (op.type != FSOP_TEXT)
        {
            line.ops.push_back(op);
            if (op.type == FSOP_COLOUR)
                colour = op.colour;
            continue;
        }
        size_t pos = 0;
        while (true)
        {
            const size_t nl = op.text.find('\n', pos);
            if (nl == string::npos)
                break;
            if (nl > pos)
                line.cprintf(op.text.substr(pos, nl - pos));
            flush();
            out.cprintf(string("\n"));
            pos = nl + 1;
        }
        if (pos < op.text.size())
            line.cprintf(op.text.substr(pos));
    }
    flush();
    return out;
}

string loc_markup(const string &text)
{
    if (!loc_active() || !_has_latin_word(text))
        return text;
    // Descriptions under the mouse pointer are asked for again and again.
    static unordered_map<string, string> cache;
    auto it = cache.find(text);
    if (it != cache.end())
        return it->second;
    if (cache.size() > 2000)
        cache.clear();
    return cache[text] = loc(formatted_string::parse_string(text))
                            .to_colour_string();
}

string loc_caption(const char *text)
{
    const string s = text;
    if (!loc_active())
        return s;
    return chop_string(_lookup("uk_caption", s), strwidth(s));
}
