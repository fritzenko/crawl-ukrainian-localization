# Dungeon Crawl Stone Soup 0.35.0, unofficial Ukrainian version uk1

Неофіційна українська версія. Нижче коротко українською, далі англійською.

Це повний вихідний код гри з архіву `Crawl-UA-0.35.0-uk1-windows.zip`: Crawl 0.35.0
(https://github.com/crawl/crawl, тег `0.35.0`), змінений для українського перекладу
у грудні 2026 року, разом із бібліотеками, текстами перекладу та скриптом збирання.
Ліцензія та сама, що й у Crawl: GNU GPL версії 2 або новішої (`LICENSE`).

This is the complete source of the game in `Crawl-UA-0.35.0-uk1-windows.zip`. It is a
**modified** version of Crawl 0.35.0, changed in December 2026. The Crawl developers
have nothing to do with it: do not report its bugs to them. Licence: GNU GPL version 2
or later, as for Crawl itself (`LICENSE`), without any warranty.

## What was changed

The logic of the game is the same. Text is translated where it is drawn
(`localise.cc`, with the texts in `dat/clua/uk_core.lua`), the language is Ukrainian
unless `language = en` is set, and on Windows the saves are kept in
`%APPDATA%\crawl-ua`, apart from those of the official game.

Changed or new source files, besides the data under `dat/*/uk`, `docs/crawl_manual_uk.txt`
and `settings/init.txt`:

- `crawl-ref/source/MSVC/crawl.vcxproj`
- `crawl-ref/source/MSVC/tilegen.vcxproj`
- `crawl-ref/source/Makefile.obj`
- `crawl-ref/source/chardump.cc`
- `crawl-ref/source/cio.cc`
- `crawl-ref/source/command.cc`
- `crawl-ref/source/describe-god.cc`
- `crawl-ref/source/describe.cc`
- `crawl-ref/source/end.cc`
- `crawl-ref/source/hiscores.cc`
- `crawl-ref/source/initfile.cc`
- `crawl-ref/source/lang-t.h`
- `crawl-ref/source/localise.cc`
- `crawl-ref/source/localise.h`
- `crawl-ref/source/menu.cc`
- `crawl-ref/source/message.cc`
- `crawl-ref/source/newgame.cc`
- `crawl-ref/source/output.cc`
- `crawl-ref/source/precision-menu.cc`
- `crawl-ref/source/rltiles/tool/tile.cc`
- `crawl-ref/source/rltiles/tool/tile_colour.cc`
- `crawl-ref/source/scroller.cc`
- `crawl-ref/source/scroller.h`
- `crawl-ref/source/skill-menu.cc`
- `crawl-ref/source/startup.cc`
- `crawl-ref/source/tilereg-dgn.cc`
- `crawl-ref/source/tilereg-doll.cc`
- `crawl-ref/source/tilereg-grid.cc`
- `crawl-ref/source/tilereg-stat.cc`
- `crawl-ref/source/tilesdl.cc`
- `crawl-ref/source/ui.cc`
- `crawl-ref/source/ui.h`
- `crawl-ref/source/windowmanager-sdl.cc`

Left out because the Windows build does not use them: the contents of
`contrib/luajit` and `contrib/sdl2-mixer`.

## How to build

Needed: Windows, Visual Studio 2022 with C++, Python 3 with PyYAML, Perl (the one of
Git for Windows will do). Then run `build_release.ps1` in PowerShell. The program
appears in `crawl-ref/source`: `crawl.exe`, `SDL2.dll`, `SDL2_image.dll`, `libpng.dll`.
Put next to them the folders `crawl-ref/source/dat`, `crawl-ref/docs` and
`crawl-ref/settings`.

## How to change the translation

The texts are in `translation/source`. After a change, run in `translation`:

    python build_ui.py ../crawl-ref/source/dat
    python build_manual.py ../crawl-ref/docs

The descriptions, the FAQ and the speech of the gods are edited directly in
`crawl-ref/source/dat/descript/uk` and `crawl-ref/source/dat/database/uk`.
