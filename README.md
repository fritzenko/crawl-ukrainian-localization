<p align="center">
  <img src="docs/images/cover.png" alt="Dungeon Crawl Stone Soup українською" width="380">
</p>

# Dungeon Crawl Stone Soup 0.35.0 — українська локалізація

[![Випуск](https://img.shields.io/github/v/release/fritzenko/crawl-ukrainian-localization?label=Випуск&color=d4af55)](https://github.com/fritzenko/crawl-ukrainian-localization/releases/latest)
[![Платформа](https://img.shields.io/badge/Платформа-Windows%2010%20%7C%2011%20(64--bit)-1f6feb)](#встановлення)
[![Ліцензія](https://img.shields.io/badge/Ліцензія-GPL--2.0--or--later-blue)](LICENSE)

Неофіційний український мод для [Dungeon Crawl Stone Soup](https://crawl.develz.org) — безкоштовного рогалика з відкритим кодом: покрокові бої, випадкові підземелля й остаточна смерть. Спустіться в глибини, здобудьте Сферу Зота і винесіть її на поверхню.

Це окрема готова гра (версія з графікою), а не файли поверх англійської. Встановлювати нічого не треба, а звичайний Crawl, якщо він у вас є, мод не чіпає.

*In English: an unofficial Ukrainian build of Dungeon Crawl Stone Soup 0.35.0 for Windows. The Crawl developers have nothing to do with it, so please do not report its bugs to them. See [game/README-UK.md](game/README-UK.md) for the changes to the source.*

---

## Завантаження

| Файл | Розмір | Призначення |
|---|---|---|
| [**Crawl-UA-0.35.0-uk1-windows.zip**](https://github.com/fritzenko/crawl-ukrainian-localization/releases/download/v0.35.0-uk1/Crawl-UA-0.35.0-uk1-windows.zip) | 30 МБ | Готова гра українською |
| [**Crawl-UA-0.35.0-uk1-source.zip**](https://github.com/fritzenko/crawl-ukrainian-localization/releases/download/v0.35.0-uk1/Crawl-UA-0.35.0-uk1-source.zip) | 62 МБ | Повний змінений вихідний код із бібліотеками; для гри не потрібен |
| [**SHA256.txt**](https://github.com/fritzenko/crawl-ukrainian-localization/releases/download/v0.35.0-uk1/SHA256.txt) | 195 Б | Контрольні суми архівів |

---

## Знімки екрана

<p align="center">
  <a href="docs/images/1_bij.png"><img src="docs/images/1_bij.png" alt="Бій" width="49%"></a>
  <a href="docs/images/2_opys_monstra.png"><img src="docs/images/2_opys_monstra.png" alt="Опис монстра" width="49%"></a>
  <a href="docs/images/3_boh.png"><img src="docs/images/3_boh.png" alt="Екран бога" width="49%"></a>
  <a href="docs/images/4_vybir_fakhu.png"><img src="docs/images/4_vybir_fakhu.png" alt="Вибір фаху" width="49%"></a>
  <a href="docs/images/5_personazh.png"><img src="docs/images/5_personazh.png" alt="Огляд персонажа" width="49%"></a>
  <a href="docs/images/6_navychky.png"><img src="docs/images/6_navychky.png" alt="Навички" width="49%"></a>
</p>

---

## Встановлення

1. Завантажте `Crawl-UA-0.35.0-uk1-windows.zip` і розпакуйте весь архів у теку, куди можна записувати файли, наприклад у «Документи».
2. Запустіть `crawl.exe`. Гра одразу українською.

> Якщо з'явиться синє вікно «Система Windows захистила ваш ПК», то це через відсутність платного цифрового підпису. Якщо довіряєте збірці, натисніть «Докладніше» → «Усе одно виконати».

* **Збереження** лежать у `%APPDATA%\crawl-ua`, окремо від звичайного Crawl.
* **Англійська мова:** замініть у файлі `settings\init.txt` рядок `language = uk` на `language = en`.
* **Видалення:** зітріть теку з грою і теку `%APPDATA%\crawl-ua`.

---

## Що перекладено

Меню, журнал повідомлень, описи речей, монстрів, заклять, богів і мутацій, підказки під мишкою, навчання, довідку, посібник, екран смерті та файл-звіт про персонажа.

**Лишилося англійською:**

* репліки монстрів і цитати в описах;
* довідки «швидкий старт», «миша», «макроси», «таблиця схильностей» і довідник налаштувань;
* слова для пошуку Ctrl+F (шукайте англійською: `shop`, `altar`, `potion`);
* скорочення властивостей речей на зразок `rF+` чи `Slay+3`;
* імена випадкових артефактів і крамарів.

**Чесно про якість.** Текст перекладено за допомогою ШІ, і людина перечитала не все. Десь може трапитися невдала фраза або англійський рядок.

### Знайшли помилку?

Створіть [Issue](https://github.com/fritzenko/crawl-ukrainian-localization/issues), найкраще зі знімком екрана або точною фразою, чи надішліть Pull Request. Розробникам Crawl про помилки перекладу не пишіть: вони до мода не причетні.

---

## Як влаштовано репозиторій

Логіка гри та сама: текст перекладається там, де гра його малює. Тут лежить лише те, що мод додає до Crawl 0.35.0; повний код є у випуску.

```text
├── translation/             # Тексти журналу, меню, підказок і посібника + скрипти збирання
│   ├── source/log/          #   журнал повідомлень: шаблони, назви, відмінювання
│   ├── source/ui/           #   меню, панель, підказки
│   └── source/manual/       #   посібник
├── game/                    # Файли, які додаються до коду гри
│   └── crawl-ref/source/
│       ├── localise.cc, .h  #   перекладач усередині гри
│       └── dat/             #   дані: описи, довідка, FAQ, мова богів, uk_core.lua
├── patches/                 # Латка до наявних файлів Crawl 0.35.0
├── tools/                   # Підготовка коду та збирання для Windows
└── docs/                    # Інструкція для гравця, знімки екрана
```

### Де правити тексти

| Що | Де |
|---|---|
| Описи видів, фахів, речей, монстрів, заклять, богів; навчання | `game/crawl-ref/source/dat/descript/uk` |
| Довідка, FAQ, мова богів | `game/crawl-ref/source/dat/database/uk` |
| Журнал повідомлень, меню, підказки | `translation/source/log`, `translation/source/ui` |
| Посібник | `translation/source/manual` |

Перші два рядки таблиці — готові файли гри. Після змін у `translation` перезберіть дані (потрібен Python 3):

```powershell
python translation/build_ui.py game/crawl-ref/source/dat
python translation/build_manual.py game/crawl-ref/docs
```

Щоб побачити зміни, збирати саму програму не треба: скопіюйте оновлені теки `dat` і `docs` поверх тек вашої копії гри.

### Як зібрати програму

Потрібні Windows, Visual Studio 2022 із C++, Python 3 з PyYAML та Perl (підійде той, що йде з Git для Windows).

```powershell
git clone --recursive --branch 0.35.0 https://github.com/crawl/crawl.git
powershell -ExecutionPolicy Bypass -File tools\prepare.ps1 -Crawl crawl
powershell -ExecutionPolicy Bypass -File crawl\build_release.ps1
```

Програма з'явиться в `crawl\crawl-ref\source`: `crawl.exe`, `SDL2.dll`, `SDL2_image.dll`, `libpng.dll`. Покладіть поруч із нею теки `crawl-ref\source\dat`, `crawl-ref\docs` і `crawl-ref\settings`.

---

## Ліцензія

Dungeon Crawl Stone Soup: © 1997–2025 Linley Henzell, команда розробників і дописувачі. Гра поширюється за ліцензією GNU GPL версії 2 або новішої. Мод і переклад поширюються за тією самою ліцензією, без жодних гарантій; текст у файлі [LICENSE](LICENSE), ліцензії бібліотек у теці `docs\license` готової гри.

Оригінальний код: [github.com/crawl/crawl](https://github.com/crawl/crawl), версія 0.35.0. Мод неофіційний і не пов'язаний із командою Crawl.
