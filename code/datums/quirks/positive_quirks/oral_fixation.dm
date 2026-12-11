/datum/quirk/oral_fixation
	name = "Oral fixation"
	desc = "You have a propensity for having things in your mouth. You can fit small items in your mouth slot, though may find some trouble talking if the object is too large."
	icon = FA_ICON_PENCIL
	value = 2
	mob_trait = TRAIT_ORAL_FIXATION
	gain_text = span_notice("You want to stick something in your mouth.")
	lose_text = span_danger("You no longer feel the impulse to stick things in your mouth.")
	medical_record_text = "Patient has an urge to hold or chew on things in their mouth."
	mail_goodies = list(/obj/item/food/lollipop)
