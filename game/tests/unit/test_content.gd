extends TestCase


func test_bundled_content_is_valid() -> void:
	assert_eq(Content.errors.size(), 0, "\n  " + "\n  ".join(Content.errors))


func test_drafts_are_hidden_from_client() -> void:
	var repository := DefinitionRepository.new("characters", func(d: Dictionary) -> ContentDefinition: return CharacterDefinition.new(d))
	repository.load_entries([{"id": "character_a", "status": "published"}, {"id": "character_b", "status": "draft"}])
	assert_true(repository.has_id("character_a"))
	assert_false(repository.has_id("character_b"), "draft must not be loaded")


func test_drafts_are_visible_when_requested() -> void:
	var repository := DefinitionRepository.new("characters", func(d: Dictionary) -> ContentDefinition: return CharacterDefinition.new(d))
	repository.load_entries([{"id": "character_b", "status": "draft"}], true)
	assert_true(repository.has_id("character_b"))


func test_all_five_heroes_playable() -> void:
	for id in ["character_warrior", "character_mage", "character_healer", "character_archer", "character_hunter"]:
		var character := Content.get_character(id)
		assert_true(character != null, "%s is published" % id)
		if character != null:
			assert_true(Profile.is_character_unlocked(id), "%s is available from the start" % id)
			assert_eq(character.skills.size(), 1)


func test_v2_character_attribute_and_action_contract() -> void:
	var expected := {
		"character_mage": {"target_class": "mage", "primary": ["intelligence", "wisdom"], "secondary": "agility"},
		"character_warrior": {"target_class": "paladin", "primary": ["endurance", "strength"], "secondary": "wisdom"},
		"character_hunter": {"target_class": "hunter", "primary": ["strength", "agility"], "secondary": "speed_attribute"},
		"character_healer": {"target_class": "priest", "primary": ["intelligence", "wisdom"], "secondary": "speed_attribute"},
		"character_archer": {"target_class": "rogue", "primary": ["agility", "speed_attribute"], "secondary": "strength"},
	}
	for id: String in expected:
		var character := Content.get_character(id)
		assert_true(character != null, "%s has v2 data" % id)
		if character == null:
			continue
		var contract: Dictionary = expected[id]
		assert_eq(character.target_class, contract["target_class"])
		assert_eq(character.primary_attributes, contract["primary"])
		assert_eq(character.secondary_attribute, contract["secondary"])
		assert_eq(character.action_kit.size(), 4)
		for attribute: String in Stats.ATTRIBUTES:
			var value := int(character.attributes.get(attribute, -1))
			assert_true(value >= 0 and value <= 3, "%s %s is a valid starting value" % [id, attribute])


func test_decorator_reports_unplaced_entries() -> void:
	var level := LevelDefinition.new({
		"id": "level_decorator_test",
		"status": "published",
		"map": {"width": 120, "height": 120},
		"spawn_points": [{"x": 60, "y": 60}],
	})
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var result := LevelDecorator._free_position(level, rng, [Vector2.ZERO], 500.0)
	assert_eq(result, Vector2.INF, "placement returns INF when no candidate fits")
	var warning := LevelDecorator._placement_warning(level.id, "res://assets/sprites/decor/rock.png", 2, 5)
	assert_true(warning.contains("2/5"), "warning reports placed/requested counts")
	assert_true(warning.contains(level.id), "warning reports level id")


func test_duplicate_ids_are_reported() -> void:
	var repository := DefinitionRepository.new("items", func(d: Dictionary) -> ContentDefinition: return ItemDefinition.new(d))
	var errors := repository.load_entries([{"id": "item_a"}, {"id": "item_a"}])
	assert_eq(errors.size(), 1)
	assert_eq(repository.size(), 1)


func test_mvp_scope_content_present() -> void:
	assert_true(Content.levels.size() >= 1 and Content.levels.size() <= 3, "1-3 levels")
	var regular := 0
	var bosses := 0
	for definition in Content.enemies.get_all():
		if (definition as EnemyDefinition).is_boss:
			bosses += 1
		else:
			regular += 1
	assert_true(regular >= 3 and regular <= 5, "3-5 enemy types, got %d" % regular)
	assert_true(bosses >= 1, "at least one boss")


func test_xp_curve_from_data() -> void:
	var curve := Content.xp_curve
	assert_eq(curve.required_xp(1), 0)
	assert_eq(curve.required_xp(2), 12)
	assert_eq(curve.level_for_xp(11), 1)
	assert_eq(curve.level_for_xp(12), 2)
	assert_true(curve.required_xp(25) > curve.required_xp(20), "curve continues past the last row")


func test_loot_table_roll_respects_entries() -> void:
	var table := LootTableDefinition.new({"id": "t", "rolls": 5, "entries": [{"item_id": "item_gold_coin", "weight": 1, "min": 2, "max": 2}]})
	var rng := RandomNumberGenerator.new()
	var drops := table.roll(rng)
	assert_eq(drops.size(), 5)
	assert_eq(int(drops[0]["quantity"]), 2)


func test_remote_config_overrides_defaults() -> void:
	var config := RemoteConfigService.new({"balance": {"xp_multiplier": 1.0}, "feature_flags": {"x": false}})
	assert_almost(config.get_float("balance.xp_multiplier"), 1.0)
	config._overrides = {"balance": {"xp_multiplier": 2.0}}
	assert_almost(config.get_float("balance.xp_multiplier"), 2.0)
	assert_false(config.is_feature_enabled("x"))
	assert_eq(config.get_value("missing.key", 7), 7)


func test_sprite_sheet_rows_and_legacy() -> void:
	var sheet := SpriteSheet.from_data({"sprite": "x.png", "frame_size": [32, 32], "animations": {
		"idle": {"row": 0, "frames": 4, "fps": 6}, "attack": {"row": 2, "frames": 5, "fps": 12, "hit_frame": 2}}})
	assert_eq(sheet.frame_size, Vector2i(32, 32))
	assert_eq(int(sheet.animations["attack"]["row"]), 2)
	assert_eq(int(sheet.animations["attack"]["hit_frame"]), 2)
	var legacy := SpriteSheet.from_data({"sprite": "y.png", "frames": 2})
	assert_true(legacy.has_animation("walk") and legacy.has_animation("idle"))
	assert_eq(int(legacy.animations["walk"]["frames"]), 2)


func test_all_sprite_sheets_fit_their_textures() -> void:
	for definition in Content.characters.get_all():
		assert_eq((definition as CharacterDefinition).sheet.validate(definition.id), [] as Array[String])
	for definition in Content.enemies.get_all():
		assert_eq((definition as EnemyDefinition).sheet.validate(definition.id), [] as Array[String])


func test_published_content_is_translated_to_russian() -> void:
	var ru := _russian_keys("res://translations/content.csv")
	for repository in [Content.characters, Content.enemies, Content.items, Content.levels, Content.skills, Content.upgrades]:
		for definition: ContentDefinition in repository.get_all():
			assert_true(ru.has(Loc.content_key(definition.id, "NAME")), "no Russian name for %s" % definition.id)
			if not str(definition.raw.get("description", "")).is_empty():
				assert_true(ru.has(Loc.content_key(definition.id, "DESC")), "no Russian description for %s" % definition.id)


func test_ui_keys_have_both_languages() -> void:
	var file := FileAccess.open("res://translations/ui.csv", FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 3 or row[0].is_empty():
			continue
		assert_false(row[1].is_empty() or row[2].is_empty(), "missing translation for %s" % row[0])


func _russian_keys(path: String) -> Dictionary:
	var keys := {}
	var file := FileAccess.open(path, FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() >= 3 and not row[2].is_empty():
			keys[row[0]] = true
	return keys
