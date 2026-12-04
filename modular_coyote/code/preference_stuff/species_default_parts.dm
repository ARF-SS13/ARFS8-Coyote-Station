/// Species selector action: enable and/or disable body parts to match the species' defaults.
/// Only touches the part toggles, plus the style of a part being enabled that has none yet.
/// Modes: "add" (enable missing default parts), "remove" (disable non-default parts), "both"
/datum/preference_middleware/species/proc/apply_species_default_parts(list/params, mob/user)
	var/mode = params["mode"]
	if(mode != "add" && mode != "remove" && mode != "both")
		return FALSE
	var/add_missing = (mode != "remove")
	var/remove_extra = (mode != "add")

	var/species_type = preferences.read_preference(/datum/preference/choiced/species)
	var/datum/species/species = GLOB.species_prototypes[species_type]
	if(!species)
		return FALSE
	var/list/default_parts = GLOB.default_mutant_bodyparts[species.name]

	// toggle type -> the style preference controlled by that toggle
	var/list/style_prefs = list()
	for(var/preference_type in GLOB.preference_entries)
		var/datum/preference/choiced/mutant_choice/candidate = GLOB.preference_entries[preference_type]
		if(!istype(candidate) || !candidate.type_to_check)
			continue
		style_prefs[candidate.type_to_check] = candidate

	for(var/toggle_type in typesof(/datum/preference/toggle/mutant_toggle))
		var/datum/preference/toggle/mutant_toggle/toggle = GLOB.preference_entries[toggle_type]
		var/datum/preference/choiced/mutant_choice/style_pref = style_prefs[toggle_type]
		if(!toggle || !style_pref || !toggle.relevant_mutant_bodypart)
			continue
		var/part = toggle.relevant_mutant_bodypart
		var/list/default_entry = default_parts?[part]
		var/default_style = default_entry?[MUTANTPART_NAME]
		var/should_be_enabled = !isnull(default_entry) && is_factual_sprite_accessory(part, default_style)
		var/is_enabled = preferences.read_preference(toggle_type)

		if(should_be_enabled && !is_enabled && add_missing)
			if(!preferences.update_preference(toggle, TRUE))
				continue
			// keep any style the player already picked, only fill in a missing one
			if(!is_factual_sprite_accessory(part, preferences.read_preference(style_pref.type)))
				preferences.update_preference(style_pref, default_style)
		else if(!should_be_enabled && is_enabled && remove_extra)
			preferences.update_preference(toggle, FALSE)

	preferences.character_preview_view?.update_body()
	return TRUE
