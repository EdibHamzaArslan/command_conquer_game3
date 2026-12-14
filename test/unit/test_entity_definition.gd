extends GutTest

const TEST_PATH := "user://test_tower.tres"


func after_each() -> void:
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(TEST_PATH)


func test_defaults() -> void:
	var def := EntityDefinition.new()
	assert_eq(def.damage_type, EntityDefinition.DamageType.NONE)
	assert_eq(def.footprint, Vector2i.ZERO)
	assert_eq(def.prerequisites.size(), 0)


func test_round_trip_through_tres() -> void:
	var barracks := EntityDefinition.new()
	barracks.display_name = "Barracks"
	barracks.cost = 300
	barracks.max_hp = 800
	barracks.armor_type = EntityDefinition.ArmorType.STRUCTURE
	barracks.build_time = 20.0
	barracks.footprint = Vector2i(3, 3)

	var tower := EntityDefinition.new()
	tower.display_name = "Guard Tower"
	tower.cost = 250
	tower.max_hp = 600
	tower.armor_type = EntityDefinition.ArmorType.STRUCTURE
	tower.move_speed = 0.0
	tower.attack_range = 12.0
	tower.damage = 15
	tower.damage_type = EntityDefinition.DamageType.GUN
	tower.attack_cooldown = 1.0
	tower.build_time = 15.0
	tower.footprint = Vector2i(2, 2)
	tower.prerequisites = [barracks]

	assert_eq(ResourceSaver.save(tower, TEST_PATH), OK)
	var loaded: EntityDefinition = ResourceLoader.load(TEST_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)

	assert_not_null(loaded)
	assert_eq(loaded.display_name, "Guard Tower")
	assert_eq(loaded.cost, 250)
	assert_eq(loaded.max_hp, 600)
	assert_eq(loaded.armor_type, EntityDefinition.ArmorType.STRUCTURE)
	assert_eq(loaded.move_speed, 0.0)
	assert_eq(loaded.attack_range, 12.0)
	assert_eq(loaded.damage, 15)
	assert_eq(loaded.damage_type, EntityDefinition.DamageType.GUN)
	assert_eq(loaded.attack_cooldown, 1.0)
	assert_eq(loaded.build_time, 15.0)
	assert_eq(loaded.footprint, Vector2i(2, 2))
	assert_eq(loaded.prerequisites.size(), 1)
	assert_eq(loaded.prerequisites[0].display_name, "Barracks")
