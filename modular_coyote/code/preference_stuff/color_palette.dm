#define CHARACTER_PALETTE_MAX_EXTRAS 16

/datum/preference/character_color_palette
	category = PREFERENCE_CATEGORY_MANUALLY_RENDERED
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "character_color_palette"
	can_randomize = FALSE

/datum/preference/character_color_palette/create_default_value()
	return list()

/datum/preference/character_color_palette/deserialize(input, datum/prefs_holder/preferences)
	if(!islist(input))
		return null
	return input

/datum/preference/character_color_palette/is_valid(value, datum/prefs_holder/preferences)
	if(!islist(value))
		return FALSE
	var/list/colors = value
	if(colors.len > CHARACTER_PALETTE_MAX_EXTRAS)
		return FALSE
	for(var/color in colors)
		if(!istext(color) || !findtext(color, GLOB.is_color))
			return FALSE
	return TRUE

/datum/preference/character_color_palette/apply_to_human(mob/living/carbon/human/target, value)
	return

/datum/preference/character_color_palette/proc/append_color(list/colors, color)
	var/list/updated = colors.Copy()
	if(updated.len >= CHARACTER_PALETTE_MAX_EXTRAS)
		updated.Cut(1, 2)
	updated += color
	return updated

/datum/prefs_holder/proc/add_character_palette_color(color)
	if(!istext(color) || !findtext(color, GLOB.is_color))
		return FALSE
	var/datum/preference/character_color_palette/preference = GLOB.preference_entries[/datum/preference/character_color_palette]
	var/list/colors = read_preference(preference.type)
	return update_preference(preference, preference.append_color(colors, color))

/datum/prefs_holder/proc/get_character_picker_palette()
	var/list/colors = read_preference(/datum/preference/tri_color/mutant_colors)
	var/list/extras = read_preference(/datum/preference/character_color_palette)
	return colors.Copy() + extras

#undef CHARACTER_PALETTE_MAX_EXTRAS
