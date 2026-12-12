/datum/preference/numeric/body_size
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "body_size"
	minimum = BODY_SIZE_MIN
	maximum = BODY_SIZE_MAX
	step = 0.01

/datum/preference/numeric/body_size/is_accessible(datum/prefs_holder/preferences)
	var/passed_initial_check = ..(preferences)
	return passed_initial_check

/datum/preference/numeric/body_size/apply_to_human(mob/living/carbon/human/target, value)
	target.dna.features["body_size"] = value

/datum/preference/numeric/body_size/create_default_value()
	return BODY_SIZE_NORMAL

/datum/preference/numeric/body_width
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "body_width"
	minimum = BODY_SIZE_MIN
	maximum = BODY_SIZE_MAX
	step = 0.01

/datum/preference/numeric/body_width/is_accessible(datum/prefs_holder/preferences)
	var/passed_initial_check = ..(preferences)
	return passed_initial_check

/datum/preference/numeric/body_width/apply_to_human(mob/living/carbon/human/target, value)
	target.dna.features["body_width"] = value

/datum/preference/numeric/body_width/create_default_value()
	return BODY_SIZE_NORMAL

// /datum/preference/toggle/body_scale_link
// 	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
// 	savefile_identifier = PREFERENCE_CHARACTER
// 	savefile_key = "body_scale_link"
// 	default_value = FALSE
// 	can_randomize = FALSE

// /datum/preference/toggle/body_scale_link/apply_to_human(mob/living/carbon/human/target, value, datum/prefs_holder/preferences)
// 	return FALSE

// /datum/preference/numeric/body_scale_ratio
// 	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
// 	savefile_identifier = PREFERENCE_CHARACTER
// 	savefile_key = "body_scale_ratio"
// 	minimum = BODY_SIZE_MIN / BODY_SIZE_MAX
// 	maximum = BODY_SIZE_MAX / BODY_SIZE_MIN
// 	step = 0.01
// 	can_randomize = FALSE

// /datum/preference/numeric/body_scale_ratio/create_default_value()
// 	return 1

// /datum/preference/numeric/body_scale_ratio/apply_to_human(mob/living/carbon/human/target, value, datum/prefs_holder/preferences)
// 	return FALSE

// /datum/preference_middleware/body_scale

// /datum/preference_middleware/body_scale/post_set_preference(mob/user, preference, value)
// 	if(preference != "body_size" && preference != "body_width")
// 		return FALSE
// 	if(!preferences.read_preference(/datum/preference/toggle/body_scale_link))
// 		return FALSE

// 	var/ratio = preferences.read_preference(/datum/preference/numeric/body_scale_ratio)
// 	var/datum/preference/numeric/other_preference
// 	var/other_value
// 	if(preference == "body_size")
// 		other_preference = GLOB.preference_entries[/datum/preference/numeric/body_width]
// 		other_value = preferences.read_preference(/datum/preference/numeric/body_size) * ratio
// 	else
// 		other_preference = GLOB.preference_entries[/datum/preference/numeric/body_size]
// 		other_value = preferences.read_preference(/datum/preference/numeric/body_width) / ratio

// 	if(!preferences.update_preference(other_preference, clamp(other_value, other_preference.minimum, other_preference.maximum)))
// 		stack_trace("Failed to update linked body scale preference [other_preference.type]")
// 		to_chat(user, span_warning("Could not update the linked body scale preference."))
// 	return FALSE
