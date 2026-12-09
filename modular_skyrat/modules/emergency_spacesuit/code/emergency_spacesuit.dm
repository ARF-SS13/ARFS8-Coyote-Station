#define EMERGENCY_SUIT_MIN_TEMP_PROTECT 237
#define EMERGENCY_SUIT_MAX_TEMP_PROTECT 100
#define EMERGENCY_HELMET_MIN_TEMP_PROTECT 2.0
#define EMERGENCY_HELMET_MAX_TEMP_PROTECT 100

// The suit
/obj/item/clothing/suit/space/emergency
	name = "emergency space suit"
	desc = "A fragile looking emergency spacesuit for limited use in space. \
		Injuries or direct exposure to space will quickly wear out the suit, eventually \
		causing it to rip open and become about as airtight as your mom!"
	icon_state = "syndicate-orange"
	inhand_icon_state = "syndicate-orange"
	heat_protection = NONE
	min_cold_protection_temperature = EMERGENCY_SUIT_MIN_TEMP_PROTECT
	max_heat_protection_temperature = EMERGENCY_SUIT_MAX_TEMP_PROTECT
	armor_type = /datum/armor/space_emergency
	clothing_flags = STOPSPRESSUREDAMAGE | SNUG_FIT
	actions_types = null
	show_hud = FALSE
	max_integrity = 100
	slowdown = 3
	/// Have we been damaged?
	var/suit_health = 100
	var/suit_health_max = 100
	var/torn = FALSE

/datum/armor/space_emergency
	bio = 20

/obj/item/clothing/suit/space/emergency/equipped(mob/user, slot)
	. = ..()
	RegisterSignal(user, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(user_damaged))
	START_PROCESSING(SSprocessing, src)

/obj/item/clothing/suit/space/emergency/dropped(mob/user)
	. = ..()
	UnregisterSignal(user, COMSIG_MOB_APPLY_DAMAGE)
	STOP_PROCESSING(SSprocessing, src)

/obj/item/clothing/suit/space/emergency/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	. = ..()

/obj/item/clothing/suit/space/emergency/attackby(obj/item/I, mob/user, list/modifiers, list/attack_modifiers)
	if(..())
		return TRUE
	if(istype(I, /obj/item/weldingtool))
		return patch_up_suit(user, I)
	if(istype(I, /obj/item/stack/sheet/plastic))
		return patch_up_suit(user, I)
	if(istype(I, /obj/item/stack/sheet/cloth))
		return patch_up_suit(user, I)

/obj/item/clothing/suit/space/emergency/process()
	if(torn)
		return
	if(IS_WITHIN_TOLERANCE(suit_health, suit_health_max, 10))
		return
	if(!ismob(loc))
		return
	var/turf/here = get_turf(src)
	if(!here)
		return
	if(is_space_or_openspace(here))
		var/percent_damaged = suit_health_max > 0 ? (suit_health_max - suit_health) / suit_health_max * 100 : 0
		if(prob(percent_damaged / 3))
			damage_suit(loc, 1, BRUTE, 0)

/obj/item/clothing/suit/space/emergency/proc/user_damaged(datum/source, damage, damagetype, def_zone)
	SIGNAL_HANDLER
	if(damagetype != BRUTE && damagetype != BURN)
		return
	damage_suit(source, damage, damagetype, def_zone)

/obj/item/clothing/suit/space/emergency/proc/damage_suit(datum/source, damage, damagetype, def_zone)
	suit_health = round(max(0, suit_health - damage), 1)
	var/percent_damaged = suit_health_max > 0 ? (suit_health_max - suit_health) / suit_health_max * 100 : 0
	if(suit_health <= 0 || prob(percent_damaged / max(10 - percent_damaged, 1)))
		rip_n_tear(source)
		return
	playsound(src, 'sound/items/duct_tape/duct_tape_rip.ogg', 50, TRUE)

/obj/item/clothing/suit/space/emergency/proc/rip_n_tear(mob/user)
	if(torn)
		return
	if(ismob(user))
		user.audible_message("[src] rips open!")
		to_chat(user, span_userdanger("Quick! Get to safety, or repair your suit immediately!"))
		to_chat(user, span_warning("You can repair your suit with a welder, plastic sheets, or cloth sheets."))
	clothing_flags &= ~STOPSPRESSUREDAMAGE
	torn = TRUE
	suit_health = 0
	playsound(src, 'sound/effects/cloth_rip.ogg', 50, TRUE)
	update_appearance()

/obj/item/clothing/suit/space/emergency/proc/fix_n_full(mob/user)
	if(!torn)
		return
	if(ismob(user))
		to_chat(user, span_good("[src] is repaired and fully functional again!"))
	clothing_flags |= STOPSPRESSUREDAMAGE
	torn = FALSE
	suit_health = suit_health_max
	update_appearance()

// welder: %10 points for 1 units of fuel
// plastic: %50 points for 1 units of plastic
// cloth: %25 points for 1 unit of cloth
/obj/item/clothing/suit/space/emergency/proc/patch_up_suit(mob/user, obj/item/repairer)
	if(suit_health >= suit_health_max)
		return
	var/heal_per_percent = suit_health_max / 100
	var/to_heal = 0
	if(istype(repairer, /obj/item/weldingtool))
		var/obj/item/weldingtool/w = repairer
		if(w.use_tool(src, user, 1, 1))
			to_heal = 10 * heal_per_percent
			to_chat(user, span_good("You melt some of the holes closed!"))
			. = TRUE
	else if(istype(repairer, /obj/item/stack/sheet/plastic))
		var/obj/item/stack/sheet/plastic/p = repairer
		if(p.use(1))
			to_heal = 50 * heal_per_percent
			to_chat(user, span_good("You patch up the suit with some plastic!"))
			. = TRUE
	else if(istype(repairer, /obj/item/stack/sheet/cloth))
		var/obj/item/stack/sheet/cloth/c = repairer
		if(c.use(1))
			to_heal = 25 * heal_per_percent
			to_chat(user, span_good("You patch up the suit with some cloth!"))
			. = TRUE
	if(to_heal > 0)
		suit_health = round(min(suit_health_max, suit_health + to_heal), 1)
	if(suit_health >= suit_health_max)
		fix_n_full(user)
		return TRUE

/obj/item/clothing/suit/space/emergency/update_name(updates)
	. = ..()
	var/tear_percent = suit_health_max > 0 ? (suit_health_max - suit_health) / suit_health_max * 100 : 0
	if(torn)
		name = "[name] (torn and useless)"
	else if(tear_percent > 0)
		name = "[src] ([tear_percent] % damaged)"

/obj/item/clothing/suit/space/emergency/examine(mob/user)
	. = ..()
	if(torn)
		. += span_danger("It looks torn and useless!")
	var/tear_percent = suit_health_max > 0 ? (suit_health_max - suit_health) / suit_health_max * 100 : 0
	if(tear_percent > 0)
		. += span_warning("It is [tear_percent]% damaged!")
	. += span_notice("Repair with a welding tool, plastic sheets, or cloth sheets!")

// The helmet
/obj/item/clothing/head/helmet/space/emergency
	name = "emergency space helmet"
	desc = "A fragile looking emergency spacesuit helmet for limited use in space."
	icon_state = "syndicate-helm-orange"
	inhand_icon_state = "syndicate-helm-orange"
	heat_protection = NONE
	armor_type = /datum/armor/space_emergency
	flash_protect = 0
	clothing_flags = STOPSPRESSUREDAMAGE | SNUG_FIT
	min_cold_protection_temperature = EMERGENCY_HELMET_MIN_TEMP_PROTECT
	max_heat_protection_temperature = EMERGENCY_HELMET_MAX_TEMP_PROTECT

#undef EMERGENCY_HELMET_MIN_TEMP_PROTECT
#undef EMERGENCY_HELMET_MAX_TEMP_PROTECT
#undef EMERGENCY_SUIT_MIN_TEMP_PROTECT
#undef EMERGENCY_SUIT_MAX_TEMP_PROTECT

// Lil box to hold em in

/obj/item/storage/box/emergency_spacesuit
	name = "emergency space suit case"
	desc =  "A small case containing an emergency space suit and helmet."
	icon = 'modular_skyrat/modules/more_briefcases/icons/briefcases.dmi'
	icon_state = "briefcase_suit"
	illustration = null

/obj/item/storage/box/emergency_spacesuit/Initialize(mapload)
	. = ..()
	atom_storage.max_specific_storage = WEIGHT_CLASS_BULKY
	atom_storage.max_slots = 2
	atom_storage.set_holdable(list(
		/obj/item/clothing/head/helmet/space/emergency,
		/obj/item/clothing/suit/space/emergency,
		))

/obj/item/storage/box/emergency_spacesuit/PopulateContents()
	new /obj/item/clothing/head/helmet/space/emergency(src)
	new /obj/item/clothing/suit/space/emergency(src)
