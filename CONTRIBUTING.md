# Разработка CSP-game

- Используйте Godot 4.5.2 (standard). Проверки запускаются через `tools/build.sh lint` и `tools/build.sh test`. Для линта нужен Python 3; редактор применяет формат GDScript из `.editorconfig`.
- Сохраняйте границы проекта: сцены и `scripts/ui/` отвечают за представление и ввод, `scripts/gameplay/` — за игровой цикл, `scripts/data/` — за загрузку и валидацию контента, `scripts/progression/` — за профиль и развитие. UI-палитра и тема находятся в `UiKit`; баланс, стабильные ID и контент — в `game/data/`.
- Используйте Conventional Commits: `type(scope): краткое описание`. Примеры: `fix(combat): correct hit timing`, `test(ui): cover shared palette`, `chore(ci): validate GDScript`. Историю существующих коммитов не переписываем.
- Новую логику покройте тестом в `game/tests/unit/`; изменение игрового потока проверяйте headless-сценарием. Сборку и подпись приложения выполняйте только в соответствующем пайплайне, не добавляя ключи в Git.
