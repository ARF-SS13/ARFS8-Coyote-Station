/mob/living/basic/snail
	name = "snail"
	desc = "A small arthropod sliding around on the floor. You could scrub things with it if you didn't have any soap and were insane."
	icon_state = "snail"
	icon_living = "snail"
	icon_dead = "snail_dead"
	base_icon_state = "snail"
	held_state = "snail"
	head_icon = 'icons/mob/clothing/head/pets_head.dmi'
	icon = 'icons/mob/simple/pets.dmi'
	butcher_results = list(/obj/item/food/meat/slab/bugmeat = 1)
	mob_biotypes = MOB_ORGANIC
	density = FALSE
	mob_size = MOB_SIZE_TINY
	held_w_class = WEIGHT_CLASS_TINY
	pass_flags = PASSTABLE | PASSMOB
	health = 30
	maxHealth = 30
	speed = 6
	verb_say = "gurgles"
	verb_ask = "gurgles curiously"
	can_be_held = TRUE
	verb_exclaim = "gurgles loudly"
	verb_yell = "gurgles loudly"
	worn_slot_flags = ITEM_SLOT_HEAD
	gold_core_spawnable = FRIENDLY_SPAWN
	faction = list(FACTION_NEUTRAL, FACTION_MAINT_CREATURES)
	ai_controller = /datum/ai_controller/basic_controller/snail
	/// What do we turn into if effected by a regal rat?
	var/minion_path = /mob/living/basic/snail/angry
	var/cleanspeed = 3.5 SECONDS
	var/uses = 10 // only a tenth of a piece of soap. it's good for like, a couple vomit patches or a small room

/mob/living/basic/snail/Initialize(mapload)
	. = ..()
	var/static/list/loc_connections = list(COMSIG_ATOM_ENTERED = PROC_REF(on_entered))
	AddElement(/datum/element/connect_loc, loc_connections)
	AddComponent(/datum/component/slippery, 20)
	AddComponent(/datum/component/cleaner, cleanspeed, 0.1, pre_clean_callback=CALLBACK(src, PROC_REF(should_clean)), on_cleaned_callback=CALLBACK(src, PROC_REF(decreaseUses)))
	var/static/list/eatable_food = list(
		/obj/item/food/grown,
		/obj/item/food/appleslice,
	)

	var/static/list/innate_actions = list(
		/datum/action/cooldown/mob_cooldown/shell_retreat = BB_SNAIL_RETREAT_ABILITY,
	)

	grant_actions_by_list(innate_actions)
	AddElement(/datum/element/ai_retaliate)
	ai_controller.set_blackboard_key(BB_BASIC_FOODS, typecacheof(eatable_food))
	AddElement(/datum/element/basic_eating, food_types = eatable_food)
	create_reagents(100, REAGENT_HOLDER_ALIVE)
	RegisterSignal(reagents, COMSIG_REAGENTS_HOLDER_UPDATED, PROC_REF(on_reagents_update))
	AddElement(/datum/element/swabable, CELL_LINE_TABLE_SNAIL, CELL_VIRUS_TABLE_GENERIC_MOB, 1, 5)

	if (minion_path)
		AddElement(/datum/element/regal_rat_minion, converted_path = minion_path, success_balloon = "gurgle", pet_commands = GLOB.regal_rat_minion_commands)

/mob/living/basic/snail/proc/on_entered(datum/source, obj/effect/decal/cleanable/food/salt/potential_salt)
	SIGNAL_HANDLER
	if(istype(potential_salt))
		on_salt_exposure() //immediately perish

/mob/living/basic/snail/proc/on_reagents_update(datum/source)
	SIGNAL_HANDLER
	if(reagents.has_reagent(/datum/reagent/consumable/salt))
		on_salt_exposure()

/mob/living/basic/snail/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	if(!isturf(loc))
		return
	if(locate(/obj/effect/decal/cleanable/food/salt) in loc.contents)
		on_salt_exposure()

/mob/living/basic/snail/proc/on_salt_exposure()
	if(stat == DEAD)
		return
	visible_message(
		span_danger("[src] shows a strong reaction after tasting some salt!"),
		span_userdanger("You show a strong reaction after tasting some salt."),
	)
	apply_damage(500) //ouch

/mob/living/basic/snail/mob_pickup(mob/living/user)
	var/obj/item/mob_holder/snail/holder = new(get_turf(src), src, held_state, head_icon, held_lh, held_rh, worn_slot_flags)
	SEND_SIGNAL(src, COMSIG_LIVING_SCOOPED_UP, user, holder)
	var/display_message = "[user] [HAS_TRAIT(src, TRAIT_MOVE_FLOATING) ? "scoops up [src]" : "peels [src] off the ground"]!"
	user.visible_message(span_warning(display_message))
	user.put_in_hands(holder)

/mob/living/basic/snail/update_icon_state()
	if(stat != DEAD)
		icon_state = HAS_TRAIT(src, TRAIT_SHELL_RETREATED) ? "snail_shell" : "[base_icon_state]"
	return ..()


/// This snail is going to try and beat you up
/mob/living/basic/snail/angry
	name = "sewer snail"
	gold_core_spawnable = HOSTILE_SPAWN
	icon_state = "snail_maints"
	icon_living = "snail_maints"
	icon_dead = "snail_maints_dead"
	base_icon_state = "snail_maints"
	health = 40
	maxHealth = 40
	melee_damage_lower = 5
	melee_damage_upper = 8
	obj_damage = 8
	can_be_held = FALSE
	minion_path = null
	ai_controller = /datum/ai_controller/basic_controller/snail/trash


///snail's custom holder object
/obj/item/mob_holder/snail
	var/cleanspeed = 3.5 SECONDS

/obj/item/mob_holder/snail/Initialize(mapload, mob/living/held_mob, worn_state, head_icon, lh_icon, rh_icon, worn_slot_flags = NONE)
	. = ..()
	AddComponent(/datum/component/cleaner, cleanspeed, 0.1, pre_clean_callback=CALLBACK(src, PROC_REF(should_clean)), on_cleaned_callback=CALLBACK(src, PROC_REF(decreaseUses)))


/obj/item/mob_holder/snail/examine(mob/user)
	. = ..()
	var/mob/living/basic/snail/mysnail = held_mob
	var/max_uses = initial(mysnail.uses)
	var/msg = "It looks well moisturized."
	if(mysnail.uses != max_uses)
		var/percentage_left = mysnail.uses / max_uses
		switch(percentage_left)
			if(0 to 0.15)
				msg = "It's completely dry."
			if(0.15 to 0.30)
				msg = "It looks very dehydrated."
			if(0.30 to 0.50)
				msg = "It looks rather dry."
			if(0.50 to 0.75)
				msg = "It looks a tad parched."
			else
				msg = "It looks fairly moist."
	. += span_notice("[msg]")

/obj/item/mob_holder/snail/proc/should_clean(datum/cleaning_source, atom/atom_to_clean, mob/living/cleaner)
	. = CLEAN_ALLOWED
	var/mob/living/basic/snail/mysnail = held_mob
	if(mysnail.uses <= 0)
		return CLEAN_BLOCKED
	if(!check_allowed_items(atom_to_clean))
		. |= CLEAN_NO_XP|CLEAN_NO_WASH

/obj/item/mob_holder/snail/proc/decreaseUses(datum/source, atom/target, mob/living/user, clean_succeeded)
	var/mob/living/basic/snail/mysnail = held_mob
	if(!clean_succeeded)
		return
	var/skillcheck = 1
	if(user?.mind)
		skillcheck = user.mind.get_skill_modifier(/datum/skill/cleaning, SKILL_SPEED_MODIFIER)
	if(prob(skillcheck*100)) //higher level = more uses assuming RNG is nice
		mysnail.uses--
	if(mysnail.uses <= 0)
		noUses(user)
		icon_state = mysnail.icon_state
		update_appearance()

/obj/item/mob_holder/snail/proc/noUses(mob/user)
	var/mob/living/basic/snail/mysnail = held_mob
	to_chat(user, span_warning("[mysnail.name] perishes from dehydration!"))
	mysnail.death()

/obj/item/mob_holder/snail/interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	if(!istype(interacting_with, /obj/machinery/hydroponics))
		return NONE

	. = ITEM_INTERACT_BLOCKING
	if(held_mob.stat == DEAD)
		user.balloon_alert(user, "it's dead!")
		return

	if(locate(type) in interacting_with)
		user.balloon_alert(user, "already has snail!")
		return

	if(!do_after(user, 2 SECONDS, interacting_with))
		return

	forceMove(interacting_with)
	return ITEM_INTERACT_SUCCESS

/mob/living/basic/snail/examine(mob/user)
	. = ..()
	var/max_uses = initial(uses)
	var/msg = "It looks well moisturized."
	if(uses != max_uses)
		var/percentage_left = uses / max_uses
		switch(percentage_left)
			if(0 to 0.15)
				msg = "It's completely dry."
			if(0.15 to 0.30)
				msg = "It looks very dehydrated."
			if(0.30 to 0.50)
				msg = "It looks rather dry."
			if(0.50 to 0.75)
				msg = "It looks a tad parched."
			else
				msg = "It looks fairly moist."
	. += span_notice("[msg]")

/mob/living/basic/snail/proc/check_allowed_items(atom/target, not_inside = FALSE, target_self = FALSE)
	if(!target_self && (src in target))
		return FALSE
	if(not_inside && !isturf(target.loc) && !isturf(target))
		return FALSE
	return TRUE

/mob/living/basic/snail/proc/should_clean(datum/cleaning_source, atom/atom_to_clean, mob/living/cleaner)
	. = CLEAN_ALLOWED
	if(uses <= 0)
		return CLEAN_BLOCKED
	if(!check_allowed_items(atom_to_clean))
		. |= CLEAN_NO_XP|CLEAN_NO_WASH

/mob/living/basic/snail/proc/decreaseUses(datum/source, atom/target, mob/living/user, clean_succeeded)
	if(!clean_succeeded)
		return
	var/skillcheck = 1
	if(user?.mind)
		skillcheck = user.mind.get_skill_modifier(/datum/skill/cleaning, SKILL_SPEED_MODIFIER)
	if(prob(skillcheck*100)) //higher level = more uses assuming RNG is nice
		uses--
	if(uses <= 0)
		noUses(user)

/mob/living/basic/snail/proc/noUses(mob/user)
	to_chat(user, span_warning("[src] perishes from dehydration!"))
	death(src)

/mob/living/basic/snail/death()
	.=..()
	uses = 0
