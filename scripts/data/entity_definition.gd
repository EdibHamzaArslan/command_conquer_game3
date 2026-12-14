class_name EntityDefinition
extends Resource
## Data-driven stats for one unit or building type.
## Fields that don't apply to a kind stay at zero (buildings: move_speed; units: footprint).

enum DamageType { NONE, GUN, ROCKET, CANNON }
enum ArmorType { INFANTRY, VEHICLE, STRUCTURE }

@export var display_name: String = ""
@export var cost: int = 0
@export var max_hp: int = 0
@export var armor_type: ArmorType = ArmorType.INFANTRY
@export var move_speed: float = 0.0
@export var attack_range: float = 0.0
@export var damage: int = 0
@export var damage_type: DamageType = DamageType.NONE
@export var attack_cooldown: float = 0.0
@export var build_time: float = 0.0
@export var footprint: Vector2i = Vector2i.ZERO
@export var prerequisites: Array[EntityDefinition] = []
