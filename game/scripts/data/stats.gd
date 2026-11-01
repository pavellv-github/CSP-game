class_name Stats
extends RefCounted
## Stat keys shared by data files, StatsComponent and upgrades.

const MAX_HEALTH := "max_health"
const DAMAGE := "damage"
const SPEED := "speed"
const DEFENSE := "defense"
const ATTACK_RANGE := "attack_range"
const ATTACK_SPEED := "attack_speed"
const CRIT_CHANCE := "crit_chance"
const CRIT_MULTIPLIER := "crit_multiplier"
const PICKUP_RADIUS := "pickup_radius"

## Character attributes used by the v0.2 combat/progression contract.
const ENDURANCE := "endurance"
const INTELLIGENCE := "intelligence"
const WISDOM := "wisdom"
const STRENGTH := "strength"
const AGILITY := "agility"
const SPEED_ATTRIBUTE := "speed_attribute"

## Derived values reserved for the v0.2 runtime migration.
const MAX_MANA := "max_mana"
const MAGIC_POWER := "magic_power"
const PHYSICAL_POWER := "physical_power"
const ACCURACY := "accuracy"
const EVASION := "evasion"

const ATTRIBUTES: Array[String] = [ENDURANCE, INTELLIGENCE, WISDOM, STRENGTH, AGILITY, SPEED_ATTRIBUTE]

const ALL: Array[String] = [
	MAX_HEALTH, DAMAGE, SPEED, DEFENSE, ATTACK_RANGE, ATTACK_SPEED, CRIT_CHANCE, CRIT_MULTIPLIER, PICKUP_RADIUS,
	ENDURANCE, INTELLIGENCE, WISDOM, STRENGTH, AGILITY, SPEED_ATTRIBUTE,
	MAX_MANA, MAGIC_POWER, PHYSICAL_POWER, ACCURACY, EVASION,
]

const MODE_ADD := "add"
const MODE_MULTIPLY := "multiply"
