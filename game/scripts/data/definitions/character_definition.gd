class_name CharacterDefinition
extends ContentDefinition

var name: String = ""
var description: String = ""
var sprite: String = ""
var frames: int = 1
## Animation layout of `sprite` (frame_size + animations from data).
var sheet: SpriteSheet
## Menu art: full-height portrait and round class emblem (optional).
var portrait: String = ""
var class_icon: String = ""
var base_health: int = 100
var base_damage: int = 10
var base_speed: float = 80.0
var base_defense: int = 0
var attack_range: float = 32.0
var attack_speed: float = 1.0
var attack_arc_degrees: float = 120.0
## Basic attack: "melee_arc" or "projectile" (with `attack_projectile` params).
var attack_type: String = "melee_arc"
var attack_projectile: Dictionary = {}
var crit_chance: float = 0.0
var crit_multiplier: float = 1.5
var pickup_radius: float = 40.0
var collision_radius: float = 5.0
var skills: Array[String] = []
## v0.2 migration contract. These fields are data-only until the feature flag is enabled.
var target_class: String = ""
var attributes: Dictionary = {}
var primary_attributes: Array[String] = []
var secondary_attribute: String = ""
var action_kit: Array[Dictionary] = []
var unlock_condition: Dictionary = {}


func _parse(d: Dictionary) -> void:
	name = str(d.get("name", id))
	description = str(d.get("description", ""))
	sprite = str(d.get("sprite", ""))
	frames = int(d.get("frames", 1))
	sheet = SpriteSheet.from_data(d)
	portrait = str(d.get("portrait", ""))
	class_icon = str(d.get("class_icon", ""))
	base_health = int(d.get("base_health", base_health))
	base_damage = int(d.get("base_damage", base_damage))
	base_speed = float(d.get("base_speed", base_speed))
	base_defense = int(d.get("base_defense", base_defense))
	attack_range = float(d.get("attack_range", attack_range))
	attack_speed = float(d.get("attack_speed", attack_speed))
	attack_arc_degrees = float(d.get("attack_arc_degrees", attack_arc_degrees))
	var attack: Dictionary = d.get("attack", {})
	attack_type = str(attack.get("type", attack_type))
	attack_projectile = attack.get("projectile", {})
	crit_chance = float(d.get("crit_chance", crit_chance))
	crit_multiplier = float(d.get("crit_multiplier", crit_multiplier))
	pickup_radius = float(d.get("pickup_radius", pickup_radius))
	collision_radius = float(d.get("collision_radius", collision_radius))
	skills = to_string_array(d.get("skills", []))
	target_class = str(d.get("target_class", ""))
	attributes = d.get("attributes", {})
	primary_attributes = to_string_array(d.get("primary_attributes", []))
	secondary_attribute = str(d.get("secondary_attribute", ""))
	action_kit = to_dict_array(d.get("action_kit", []))
	unlock_condition = d.get("unlock_condition", {})


## Stats in the format consumed by StatsComponent.
func base_stats() -> Dictionary:
	var result := {
		Stats.MAX_HEALTH: float(base_health),
		Stats.DAMAGE: float(base_damage),
		Stats.SPEED: base_speed,
		Stats.DEFENSE: float(base_defense),
		Stats.ATTACK_RANGE: attack_range,
		Stats.ATTACK_SPEED: attack_speed,
		Stats.CRIT_CHANCE: crit_chance,
		Stats.CRIT_MULTIPLIER: crit_multiplier,
		Stats.PICKUP_RADIUS: pickup_radius,
	}
	for attribute: String in Stats.ATTRIBUTES:
		result[attribute] = float(attributes.get(attribute, 0))
	return result


func validate() -> Array[String]:
	var errors := super.validate()
	if base_health <= 0:
		errors.append("%s: base_health must be > 0" % id)
	if attack_speed <= 0.0:
		errors.append("%s: attack_speed must be > 0" % id)
	errors.append_array(sheet.validate(id))
	if attack_type not in ["melee_arc", "projectile"]:
		errors.append("%s: unknown attack type '%s'" % [id, attack_type])
	if attack_type == "projectile" and not ResourceLoader.exists(str(attack_projectile.get("sprite", ""))):
		errors.append("%s: missing projectile sprite '%s'" % [id, attack_projectile.get("sprite", "")])
	if not attributes.is_empty():
		for attribute: String in Stats.ATTRIBUTES:
			if not attributes.has(attribute):
				errors.append("%s: missing attribute '%s'" % [id, attribute])
				continue
			var value := int(attributes[attribute])
			if value < 0 or value > 10:
				errors.append("%s: attribute '%s' must be 0..10" % [id, attribute])
			if value > 3:
				errors.append("%s: starting attribute '%s' must be <= 3" % [id, attribute])
		if primary_attributes.size() != 2:
			errors.append("%s: expected exactly two primary attributes" % id)
		for attribute: String in primary_attributes:
			if attribute not in Stats.ATTRIBUTES:
				errors.append("%s: unknown primary attribute '%s'" % [id, attribute])
		if secondary_attribute not in Stats.ATTRIBUTES:
			errors.append("%s: unknown secondary attribute '%s'" % [id, secondary_attribute])
	if not action_kit.is_empty():
		var slots := {}
		for action: Dictionary in action_kit:
			var slot := str(action.get("slot", ""))
			if slot not in ["light", "heavy", "shield", "feint"]:
				errors.append("%s: unknown action slot '%s'" % [id, slot])
			if slots.has(slot):
				errors.append("%s: duplicate action slot '%s'" % [id, slot])
			slots[slot] = true
		if slots.size() != 4:
			errors.append("%s: action_kit must contain light, heavy, shield and feint" % id)
	for path in [portrait, class_icon]:
		if not path.is_empty() and not ResourceLoader.exists(path):
			errors.append("%s: missing asset '%s'" % [id, path])
	return errors
