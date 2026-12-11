/datum/quirk/peanut_butter_difficulties
	name = "Peanut Butter Difficulties"
	desc = "Your oral anatomy makes it difficult to properly eat peanut butter and it tends to get stuck on the roof of your mouth."
	icon = FA_ICON_JAR
	value = 0
	mob_trait = TRAIT_PEANUT_BUTTER_DIFFICULTIES
	gain_text = span_notice("You have trouble eating peanut butter.")
	lose_text = span_notice("You no longer have trouble eating peanut butter!")
	medical_record_text = "Patient faces difficulty when imbibing peanut butter."
	mail_goodies = list(/obj/item/reagent_containers/condiment/peanut_butter)
