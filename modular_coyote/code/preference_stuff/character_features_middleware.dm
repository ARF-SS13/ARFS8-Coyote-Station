/datum/preference_middleware/feature_creeper

/datum/preference_middleware/feature_creeper/New(datum/prefs_holder)
	. = ..()
	action_delegations += list(
		"operate_feature_creeper" = PROC_REF(operate_feature_creeper),
	)


/datum/preference_middleware/feature_creeper/proc/operate_feature_creeper(list/params, mob/user)
	var/d_slot = preferences.default_slot

	return TRUE

/datum/preference_middleware/feature_creeper/get_ui_data(mob/user)
	var/d_slot = preferences.default_slot
	return SSrumormill.get_feature_creeper_for_tgui(user, d_slot)
