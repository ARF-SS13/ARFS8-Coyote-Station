/// Requires all preferences to implement required methods.
/datum/unit_test/preferences_implement_everything

/datum/unit_test/preferences_implement_everything/Run()
	var/datum/prefs_holder/preferences = new(new /datum/client_interface)
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human/consistent)

	for (var/preference_type in GLOB.preference_entries)
		var/datum/preference/preference = GLOB.preference_entries[preference_type]
		if (preference.savefile_identifier == PREFERENCE_CHARACTER)
			preference.apply_to_human(human, preference.create_informed_default_value(preferences))

		if (istype(preference, /datum/preference/choiced))
			var/datum/preference/choiced/choiced_preference = preference
			choiced_preference.init_possible_values()

		// Smoke-test is_valid
		preference.is_valid(TRUE)
		preference.is_valid("string")
		preference.is_valid(100)
		preference.is_valid(list(1, 2, 3))

/// Tests color palette validation and its bounded insertion order.
/datum/unit_test/character_color_palette

/datum/unit_test/character_color_palette/Run()
	var/datum/preference/character_color_palette/palette = GLOB.preference_entries[/datum/preference/character_color_palette]
	var/list/colors = list("#FF0000")
	for(var/index in 1 to 15)
		colors = palette.append_color(colors, "#000000")
	TEST_ASSERT(palette.is_valid(colors), "A palette of 16 colors should be valid")
	colors = palette.append_color(colors, "#FFFFFF")
	TEST_ASSERT_EQUAL(colors.len, 16, "Adding to a full palette must evict the oldest color")
	TEST_ASSERT_EQUAL(colors[1], "#000000", "The oldest color should be removed")
	TEST_ASSERT_EQUAL(colors[16], "#FFFFFF", "The copied color must be appended")
	TEST_ASSERT(!palette.is_valid(colors + list("#123456")), "A palette larger than 16 colors must be rejected")
	TEST_ASSERT(!palette.is_valid(list("invalid")), "Invalid colors must be rejected")
	TEST_ASSERT(!palette.is_valid(list(1)), "Non-text colors must be rejected")

/datum/unit_test/character_marking_order

/datum/unit_test/character_marking_order/Run()
	var/datum/preference_middleware/limbs_and_markings/middleware = new(null)
	var/list/markings = list("first" = list("#111111", FALSE), "second" = list("#222222", TRUE), "third" = list("#333333", FALSE))
	var/list/reordered = middleware.swap_markings(markings, 1, 2)
	TEST_ASSERT_EQUAL(reordered[1], "second", "Second marking should move up")
	TEST_ASSERT_EQUAL(reordered[2], "first", "First marking should move down")
	TEST_ASSERT_EQUAL(reordered["second"][1], "#222222", "Moving a marking must preserve its color")
	TEST_ASSERT(reordered["second"][2], "Moving a marking must preserve its emissive setting")
	TEST_ASSERT_EQUAL(markings[1], "first", "Reordering must not mutate the source")
	qdel(middleware)

/// Requires all preferences to have a valid, unique savefile_identifier.
/datum/unit_test/preferences_valid_savefile_key

/datum/unit_test/preferences_valid_savefile_key/Run()
	var/list/known_savefile_keys = list()

	for (var/preference_type in GLOB.preference_entries)
		var/datum/preference/preference = GLOB.preference_entries[preference_type]
		if (!istext(preference.savefile_key))
			TEST_FAIL("[preference_type] has an invalid savefile_key.")

		if (preference.savefile_key in known_savefile_keys)
			TEST_FAIL("[preference_type] has a non-unique savefile_key `[preference.savefile_key]`!")

		known_savefile_keys += preference.savefile_key

/// Requires all main features have a main_feature_name
/datum/unit_test/preferences_valid_main_feature_name

/datum/unit_test/preferences_valid_main_feature_name/Run()
	for (var/preference_type in GLOB.preference_entries)
		var/datum/preference/choiced/preference = GLOB.preference_entries[preference_type]
		if (!istype(preference))
			continue

		if (preference.category != PREFERENCE_CATEGORY_FEATURES && preference.category != PREFERENCE_CATEGORY_CLOTHING)
			continue

		TEST_ASSERT(!isnull(preference.main_feature_name), "Preference [preference_type] does not have a main_feature_name set!")

/// Validates that every choiced preference with should_generate_icons implements icon_for,
/// and that every one that doesn't, doesn't.
/datum/unit_test/preferences_should_generate_icons_sanity

/datum/unit_test/preferences_should_generate_icons_sanity/Run()
	for (var/preference_type in GLOB.preference_entries)
		var/datum/preference/choiced/choiced_preference = GLOB.preference_entries[preference_type]
		if (!istype(choiced_preference) || choiced_preference.abstract_type == preference_type)
			continue

		var/list/values = choiced_preference.get_choices()

		if (choiced_preference.should_generate_icons)
			for (var/value in values)
				var/icon = choiced_preference.icon_for(value)
				TEST_ASSERT(istype(icon, /datum/universal_icon) || ispath(icon), "[preference_type] gave [icon] as an icon for [value], which is not a valid value")
		else
			var/errored = FALSE

			try
				choiced_preference.icon_for(values[1])
			catch
				errored = TRUE

			TEST_ASSERT(errored, "[preference_type] implemented icon_for, but does not have should_generate_icons = TRUE")

/// Clothing accessory choices must have names, including those created by generated item macros.
/datum/unit_test/clothing_accessory_names

/datum/unit_test/clothing_accessory_names/Run()
	for(var/accessory_root in list(/datum/sprite_accessory/undershirt, /datum/sprite_accessory/bra))
		for(var/datum/sprite_accessory/accessory_type as anything in subtypesof(accessory_root))
			if(is_abstract(accessory_type))
				continue
			TEST_ASSERT(istext(initial(accessory_type.name)) && length(initial(accessory_type.name)), "[accessory_type] has no accessory name")
