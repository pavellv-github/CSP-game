# Pixel Fantasy Survival — MVP

Мобильная 2D pixel-art survival / action RPG (iOS / Android, горизонтальная ориентация) по ТЗ «Technical Specification — MVP v0.1».

- Движок: **Godot 4.5.2** (зафиксирован; смена версии — отдельная задача миграции), typed GDScript
- Renderer: **Compatibility** (OpenGL ES 3.0), внутреннее разрешение 640×360, nearest-фильтрация, integer scaling
- Контент полностью data-driven (`game/data/*.json`), сохранения версионированы, игра работает без сети
- Пять играбельных героев (воин, маг, хилл, лучник, охотник) со своей атакой и навыком; игра на русском

## Скриншоты

Игра горизонтальная (640×360). Управление: плавающий стик появляется под пальцем в левой нижней области, действия — справа. Актуальные скриншоты, спрайты и элементы дизайна по версиям лежат в Figma: https://www.figma.com/design/oOGt0CIVvhaxkm8a1DHcEw/CSP-game (страница `v0.1.0 · 2026-10-17 · b00f270`). На доске Miro остаются схемы и диаграммы механик.


| Меню | Выбор героя | Бой (навык мага) | Повышение уровня | Босс | Пещера (охотник и волк) |
|---|---|---|---|---|---|
| ![Меню](docs/screenshots/01_menu.png) | ![Выбор героя](docs/screenshots/02_heroes.png) | ![Бой](docs/screenshots/03_battle.png) | ![Повышение уровня](docs/screenshots/04_level_up.png) | ![Босс](docs/screenshots/05_boss.png) | ![Пещера](docs/screenshots/06_cave.png) |

## Структура репозитория

```
game/                      Godot-проект (project.godot)
  assets/                  спрайты, тайлсеты (сейчас — сгенерированные плейсхолдеры)
  data/                    контент: characters, enemies, items, levels, skills, progression, buildings, config
  scenes/                  main, ui/*, game/game, player/player, enemies/enemy
  scripts/
    core/                  автозагрузки: EventBus, Content, SaveManager, GameStateManager, SceneManager, GameManager, AudioManager
    data/                  определения сущностей, репозитории, источники контента
    gameplay/              player + компоненты, combat (DamageCalculator, CombatSystem), enemies + AI, items/loot, levels, vfx
    progression/           Profile (репозиторий данных игрока), UpgradeService
    input/                 InputCommand, InputRouter, виртуальный джойстик, тач-кнопки
    services/              Remote Config, Analytics, Crashlytics, Backend (Supabase) — за интерфейсами
    ui/                    экраны и оверлеи (без игровой логики)
  tests/                   юнит-тесты + smoke-тест полного игрового цикла
  export_presets.cfg       Android (arm64) и iOS (Xcode-проект, iOS 16+)
backend/supabase/          схема БД (контент + данные игрока, RLS) — задел под фазы 5–6
tools/build.sh             тесты и сборки
tools/art/generate_sprites.py     генератор игрового пиксель-арта (персонажи, враги, тайлы, VFX, иконки)
.github/workflows/build.yml       CI: линт и тесты → Android APK / iOS Xcode-проект
```

## Запуск

1. Установить [Godot 4.5.2](https://godotengine.org/download/archive/4.5.2-stable/) (standard, не .NET).
2. Открыть `game/project.godot`, нажать Play. На десктопе: WASD/стрелки — движение, J/Space — атака, K — навык, L/Shift — рывок, I/Tab — сумка, Esc — пауза; мышь эмулирует тач (джойстик и кнопки).

## Линт и тесты

Требования к изменениям: [CONTRIBUTING.md](CONTRIBUTING.md). Линт проверяет отступы GDScript, пробелы в конце строк и ошибки импорта Godot. Python 3 нужен только для линта.

```bash
GODOT=/path/to/Godot tools/build.sh lint
GODOT=/path/to/Godot tools/build.sh test
```

Юнит-тесты (формулы урона, статы, XP-кривая, лут, валидация контента и ссылок между сущностями, сохранения и миграции, инвентарь, апгрейды, таблица переходов состояний) и smoke-тест, который headless проходит весь цикл: меню → выбор героя → выбор уровня → бой → level-up → выбор апгрейда → босс → победа и награды → второй забег → смерть → Game Over, с проверкой аналитических событий.

## Сборка

Нужны шаблоны экспорта Godot 4.5.2 (Editor → Manage Export Templates), для Android — Android SDK и JDK 17 (Editor Settings → Export → Android).

```bash
export GODOT=/path/to/Godot
tools/build.sh android-debug      # build/android/pixel-fantasy-survival-debug.apk (debug keystore создаётся при отсутствии)
tools/build.sh android-release    # нужны GODOT_ANDROID_KEYSTORE_RELEASE_PATH / _USER / _PASSWORD
IOS_TEAM_ID=XXXXXXXXXX tools/build.sh ios   # build/ios/PixelFantasySurvival.xcodeproj → подпись и архив в Xcode
```

CI (`.github/workflows/build.yml`): при push в `main`, тегах `v*` и PR — линт, тесты и debug APK (артефакт `android-apk`); release APK — если заданы секреты `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_ALIAS`, `ANDROID_KEYSTORE_PASSWORD`; iOS Xcode-проект — на тегах `v*` или вручную, при наличии секрета `IOS_TEAM_ID`.

## Язык

Игра на русском; английский заведён второй колонкой для будущего релиза. Переводы — `game/translations/ui.csv` (интерфейс, семантические ключи) и `game/translations/content.csv` (названия и описания по ID контента: `character_warrior` → `CHARACTER_WARRIOR_NAME`). Язык хранится в настройках профиля (`language`, по умолчанию `ru`) и применяется при запуске (`Loc.apply_locale`).

## Графика

- **Стиль v2** (действующий): содержание — фэнтези с ключарта `docs/art/reference/heroes_keyart.png`, отрисовка и интерфейс — по `docs/art/reference/style_target_base.png` (тёплый свет, мягкий коричневый контур, таблички-«пергамент», панель счётчиков). Решения — `docs/decisions/2026-10-06-art-style-v2.md`, ТЗ для художника — `docs/art/ART_BRIEF.md`.
- Игровой арт генерируется кодом: `python3 tools/art/generate_sprites.py` (подробности и упрощения — `docs/art/GENERATED_ART.md`). Декор уровней расставляется по данным (`decor` в `levels.json`), тени рисует код.
- Баннер меню, портреты и эмблемы классов нарезаются из ключарта: `godot --headless --script tools/art/import_keyart.gd` (координаты — `tools/art/keyart_regions.json`).

## Технический долг

Отложенные решения, упрощения и места для оптимизации — `docs/TECH_DEBT.md` (с приоритетами P1–P3 и триггерами «когда браться»). Пополняется по ходу разработки.

## Как устроено (соответствие ТЗ)

| ТЗ | Реализация |
|---|---|
| §6 модульная архитектура, gameplay не зависит от хранилища | `Content` (репозитории определений) и `Profile` (данные игрока) — единственные точки доступа к данным; источник контента — `ContentSource` (сейчас `LocalJsonContentSource`) |
| §7 data-driven, стабильные ID | все сущности в JSON с `id`; валидация дубликатов и ссылок при загрузке и в тестах |
| §8–10 Character / Enemy / Level | `CharacterDefinition`, `EnemyDefinition`, `LevelDefinition`; уровень = данные (волны, босс, награды, размер карты) |
| §9 AI отделён от врага | `ai_type` → `AiFactory`: chase, melee (с замахом), ranged, passive, boss (залп снарядов + призыв) |
| §12 Player из компонентов | Movement, Health, Combat, Experience, Inventory, Stats, Skill + PlayerController |
| §13 боевая система, формулы в DamageCalculator | `max(1, attack − defense)`, криты; `CombatSystem` не зависит от Player/Enemy |
| §14 XP-кривая в данных | `data/progression/xp_curve.json` |
| §15–16 апгрейды, дерево навыков | run-апгрейды при level-up и meta-апгрейды за золото (с prerequisites); узлы дерева заведены в данных как draft |
| §17 инвентарь | стаки, валюта, расходники, экипировка (бонусы к статам) |
| §18 строительство | только задел: данные `buildings.json` (draft), события в EventBus, таблицы в БД |
| §19 сохранения | `user://savegame.dat`, `save_version`, цепочка миграций, атомарная запись + резервная копия |
| §20–23 backend / БД / админка | `BackendClient` (интерфейс, офлайн), схема `backend/supabase/migrations` с draft/published и RLS |
| §24–25 статусы и версии контента | клиент грузит только `published`; `content_version` в манифесте и конфиге |
| §26 Remote Config | `RemoteConfigService`: дефолты из `game_config.json` + кэш удалённых значений; feature flags и множители баланса уже читаются игрой |
| §27–28 аналитика, Crashlytics | события из ТЗ формирует `AnalyticsEventBridge` по EventBus; `CrashLogger` (Logger API 4.5) отправляет ошибки как non-fatal |
| §31 состояния | `GameStateManager`: таблица разрешённых переходов, оверлеи ставят игру на паузу |
| §32 EventBus | враг публикует `enemy_killed` → опыт, лут, аналитика, HUD подписаны независимо |
| §34 pixel art | 640×360, viewport stretch + integer scale, nearest, snap к пикселям |
| §35 ввод | Touch/клавиатура/геймпад → `InputCommand` → `PlayerController` |

## Что не входит в эту сборку / требует решения

Целевая следующая модель персонажей, боя, НПС, уровней, дерева развития и строительства зафиксирована в `docs/decisions/2026-11-01-character-combat-and-world.md`. Текущая рабочая сборка пока использует переходную модель «базовая атака + один навык»; новые четыре действия, мана и статус-эффекты требуют отдельной миграции.

- **Арт и звук** — игровой арт сгенерирован кодом по `docs/art/ART_BRIEF.md` (`python3 tools/art/generate_sprites.py`, подробности и ограничения — `docs/art/GENERATED_ART.md`); это рабочая версия, которую стоит доработать художнику. Спрайт мага (draft) остаётся плейсхолдером. Звуков нет (`AudioManager` молча пропускает отсутствующие файлы).
- **Firebase (Analytics, Crashlytics, Remote Config)** — код-мосты готовы и ждут нативные плагины Godot для Android/iOS (singleton'ы `FirebaseAnalytics`, `FirebaseCrashlytics`). Подключение плагинов, `google-services.json` / `GoogleService-Info.plist` — отдельная задача; без них игра работает, события пишутся в debug-провайдер.
- **Supabase** — не подключён (по ТЗ backend не обязателен для MVP); SQL-схема не прогонялась на реальном инстансе.
- **Идентификатор приложения** `com.csp.pixelfantasysurvival` — временный, заменить в `export_presets.cfg`.
- **Android minSdk** — стандартный шаблон Godot даёт minSdk 24 (Android 7), что покрывает требование Android 9+. Для поднятия minSdk нужен gradle-build.
- Status effects из §13 пока не реализованы (в MVP Scope не обязательны).

## Браузерная сборка

Установите Godot **4.5.2** и его официальные Export Templates, затем:

```bash
tools/build.sh web
python3 -m http.server 8080 --bind 127.0.0.1 --directory build/web
```

Откройте http://127.0.0.1:8080. Для доступа с телефона разместите содержимое
`build/web/` целиком на статическом HTTPS-хостинге (WASM: `application/wasm`,
желательно с Brotli/gzip). Нужны WebAssembly и WebGL 2. Сборка однопоточная,
поэтому заголовки COOP/COEP не обязательны. Сохранения локальные для браузера
и адреса сайта; они не синхронизируются с приложением. Телефон лучше держать
горизонтально. Совместимость на отдельных версиях Safari/WebView может отличаться.

В PR GitHub Actions складывает сборку в артефакт `csp-web`. Публикация на
GitHub Pages не запускается автоматически: после отдельного включения Pages
с источником GitHub Actions нужно вручную запустить **Web build** из `main`
и явно включить `publish`.
