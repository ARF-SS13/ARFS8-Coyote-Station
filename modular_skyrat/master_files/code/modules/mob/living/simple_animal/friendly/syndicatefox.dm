/mob/living/basic/pet/syndifox
	name = "Syndi-Fox"
	real_name = "Syndi-Fox" // Intended to hold the name without altering it.
	gender = NEUTER
	mob_biotypes = MOB_ROBOTIC
	blood_volume = 0
	unique_pet = TRUE
	ai_controller = /datum/ai_controller/basic_controller/dog
	desc = "It's a Cybersun MiniVix robotic model wearing a microsized syndicate MODsuit and a cute little cap. Quite pretty."
	icon = 'modular_skyrat/master_files/icons/mob/pets.dmi'
	icon_state = "syndifox"
	icon_living = "syndifox"
	icon_dead = "syndifox_dead"
	speak_emote = list("geckers", "barks")
	can_be_held = FALSE
	butcher_results = list(/obj/item/food/meat/slab = 3)
	attack_verb_continuous = "bites"
	attack_verb_simple = "bite"
	attack_sound = 'sound/items/weapons/bite.ogg'
	attack_vis_effect = ATTACK_EFFECT_BITE
	melee_damage_lower = 20 //same damage as a carp would make - reference to Paradise Station's Syndifox
	melee_damage_upper = 20
	maxHealth = 100
	health = 100
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently pushes aside"
	response_disarm_simple = "gently push aside"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	faction = list(ROLE_SYNDICATE)
	death_message = "beeps, its mechanical parts hissing before the chassis collapses in a loud thud."
	gold_core_spawnable = FRIENDLY_SPAWN
	var/healing_until = 0
	var/heal_duration = 3 SECONDS
	var/datum/looping_sound/medbot_healing/soundloop //100% stolen from microwaves

/mob/living/basic/pet/syndifox/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_SPACEWALK, INNATE_TRAIT)

/mob/living/basic/pet/syndifox/Destroy()
	QDEL_NULL(soundloop)
	. = ..()

/mob/living/basic/pet/syndifox/proc/should_heal()
	if(stat < CONSCIOUS)
		return FALSE
	if(health <= 0)
		return FALSE
	if(health >= maxHealth)
		return FALSE
	if(healing_until > world.time)
		return FALSE
	return TRUE

/mob/living/basic/pet/syndifox/proc/self_repair()
	if(!should_heal())
		return
	INVOKE_ASYNC(src, PROC_REF(self_repair_for_real))
	return TRUE

/mob/living/basic/pet/syndifox/proc/self_repair_for_real()
	healing_until = world.time + heal_duration
	if(!soundloop)
		soundloop = new /datum/looping_sound/medbot_healing(src)
	audible_message("[src] starts molding her plates back into place...")
	soundloop.play()
	var/good = do_after(src, heal_duration, src, IGNORE_USER_LOC_CHANGE|IGNORE_TARGET_LOC_CHANGE|IGNORE_INCAPACITATED)
	healing_until = 0
	soundloop.stop()
	if(good)
		adjust_brute_loss(-1 * (maxHealth / 10))
		audible_message("[src] patches herself up!")
	else
		audible_message("[src] was interrupted!")

/mob/living/basic/pet/syndifox/cyberfox
	name = "Zoey the Cyberfox"
	real_name = "Zoey the Cyberfox"
	gender = FEMALE
	ai_controller = /datum/ai_controller/basic_controller/zoey
	desc = "It's Zoey! She's the adorable robot fox that lives in the pipes and helps with the endless \
		waves of vermin that seem to infest the station."
	butcher_results = list(
		/obj/item/bodypart/arm/left/robot = 1,
		/obj/item/bodypart/arm/right/robot = 1,
		/obj/item/bodypart/leg/left/robot = 1,
		/obj/item/bodypart/leg/right/robot = 1,
		/obj/item/bodypart/head/robot = 1)
	speak_emote = list("geckers", "barks")
	can_be_held = TRUE
	melee_damage_lower = 20
	melee_damage_upper = 20
	maxHealth = 200
	health = 200
	faction = list(FACTION_NEUTRAL)
	gold_core_spawnable = FRIENDLY_SPAWN
	basic_access_flags = BAF_ALL_ACCESS // nothing stops this gal!

/mob/living/basic/pet/syndifox/cyberfox/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/ai_retaliate)
	AddComponent(\
		/datum/component/ranged_attacks,\
		casing_type = /obj/item/ammo_casing/c9mm,\
		projectile_sound = 'modular_zubbers/sound/weapons/gun/wt551/shot.ogg',\
		cooldown_time = 3 SECONDS,\
		burst_intervals = 0.1 SECONDS,\
		burst_shots = 3\
	)

/datum/ai_controller/basic_controller/zoey
	max_target_distance = 250
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic/verminhunter,
		BB_RANGED_SKIRMISH_MIN_DISTANCE = 2,
		BB_RANGED_SKIRMISH_MAX_DISTANCE = 5,
		BB_TARGET_MINIMUM_STAT = HARD_CRIT,
		BB_BASIC_MOB_PATROL_AREA_TARGET_TURF = null,
		BB_BASIC_MOB_PATROL_AREA = null,
		BB_BASIC_MOB_FIND_NEW_AREA_TO_PATROL_COOLDOWN = 5 MINUTES,
		BB_BASIC_MOB_PATROL_AREA_ROLL_NEXT = 0,
		BB_BASIC_MOB_PATROL_AREA_DESIRED = list(
			/area/station/maintenance,
			/area/station/engineering/power_station,
		),
		BB_BASIC_MOB_PATROL_AREA_DESIRED_TYPECACHED = FALSE,
	)

	ai_movement = /datum/ai_movement/jps
	idle_behavior = /datum/idle_behavior/idle_random_walk
	planning_subtrees = list(
		/datum/ai_planning_subtree/target_retaliate,
		/datum/ai_planning_subtree/maintain_distance,
		/datum/ai_planning_subtree/basic_ranged_attack_subtree/zoey,
		/datum/ai_planning_subtree/basic_melee_attack_subtree,
		/datum/ai_planning_subtree/simple_find_target,
		/datum/ai_planning_subtree/cyberfox_self_repair,
		/datum/ai_planning_subtree/area_patrol,
		/datum/ai_planning_subtree/travel_to_point/and_clear_target/zoey,
	)

/datum/ai_controller/basic_controller/zoey/TryPossessPawn(atom/new_pawn)
	if(!istype(new_pawn, /mob/living/basic/pet/syndifox))
		return AI_CONTROLLER_INCOMPATIBLE
	return ..() //Run parent at end

// kill the frick out of vermins!
/datum/targeting_strategy/basic/verminhunter
	ignore_sight = TRUE
	var/list/vermins = list(
		/mob/living/basic/mouse,
		/mob/living/basic/cockroach,
		/mob/living/basic/frog,
		/mob/living/basic/spider,
		/mob/living/basic/carp,
	)
	var/static/list/vermin_cache = list()

/datum/targeting_strategy/basic/verminhunter/New()
	if(!LAZYLEN(vermin_cache))
		vermin_cache = typecacheof(vermins)
	. = ..()

/datum/ai_planning_subtree/basic_ranged_attack_subtree/zoey
	ranged_attack_behavior = /datum/ai_behavior/basic_ranged_attack/zoey

/datum/ai_behavior/basic_ranged_attack/zoey
	action_cooldown = 1 SECONDS
	required_distance = 15
	avoid_friendly_fire = TRUE

/// Returns true if any override checks pass for the given mob and target
/datum/targeting_strategy/basic/verminhunter/override_checks(mob/living/living_mob, mob/living/the_target)
	if(!isbasicmob(the_target))
		return FALSE
	var/mob/living/basic/bas = the_target
	if(bas.stat != CONSCIOUS || bas.health <= 0)
		return FALSE
	if(living_mob.faction_check_atom(the_target))
		return FALSE
	if(vermin_cache[bas.type])
		return TRUE
	return FALSE
/// go find somewhere in maints to go hunt for stuff!
/datum/ai_planning_subtree/area_patrol

/datum/ai_planning_subtree/area_patrol/SelectBehaviors(datum/ai_controller/controller, seconds_per_tick)
	. = ..()
	if(!controller.blackboard_key_exists(BB_BASIC_MOB_PATROL_AREA))
		controller.queue_behavior(/datum/ai_behavior/find_area_to_patrol)
	else if(!controller.blackboard[BB_BASIC_MOB_PATROL_AREA_TARGET_TURF])
		controller.queue_behavior(/datum/ai_behavior/find_turf_in_patrol_area)

/// Call out to all mobs in the specified range for help
/datum/ai_behavior/find_area_to_patrol

/datum/ai_behavior/find_area_to_patrol/perform(seconds_per_tick, datum/ai_controller/controller)
	. = ..()
	if (controller.blackboard[BB_BASIC_MOB_PATROL_AREA_ROLL_NEXT] > world.time)
		return AI_BEHAVIOR_FAILED
	if(seek_area_to_patrol(controller))
		controller.set_blackboard_key(BB_BASIC_MOB_PATROL_AREA_ROLL_NEXT, world.time + controller.blackboard[BB_BASIC_MOB_FIND_NEW_AREA_TO_PATROL_COOLDOWN])
		return AI_BEHAVIOR_SUCCEEDED
	return AI_BEHAVIOR_FAILED

/datum/ai_behavior/find_area_to_patrol/proc/seek_area_to_patrol(datum/ai_controller/controller)
	if(!controller.blackboard_key_exists(BB_BASIC_MOB_PATROL_AREA_DESIRED))
		return
	if(!controller.blackboard_key_exists(BB_BASIC_MOB_PATROL_AREA_DESIRED_TYPECACHED))
		var/list/typecached = typecacheof(controller.blackboard[BB_BASIC_MOB_PATROL_AREA_DESIRED])
		controller.set_blackboard_key(BB_BASIC_MOB_PATROL_AREA_DESIRED_TYPECACHED, typecached)
	var/list/areas2try = controller.blackboard[BB_BASIC_MOB_PATROL_AREA_DESIRED_TYPECACHED]
	if(!LAZYLEN(areas2try))
		return
	shuffle_inplace(areas2try)
	var/tries = 30
	var/i = 1
	var/area/good
	while(tries && !good)
		tries--
		var/area/lookat = LAZYACCESS(areas2try, i) // type
		if(!lookat)
			controller.set_blackboard_key(BB_BASIC_MOB_PATROL_AREA, null)
			return // oops ran out of list
		//check if any of the area is on our Z level
		var/list/areaturfs = get_area_turfs(lookat, target_z = controller.pawn.z)
		if(!LAZYLEN(areaturfs))
			i++
			continue
		good = lookat
		controller.set_blackboard_key(BB_BASIC_MOB_PATROL_AREA, good)
		return TRUE // found a suitable area, exit the loop
	controller.set_blackboard_key(BB_BASIC_MOB_PATROL_AREA, null) // couldnt find anything!

/// target the turf within the patrol area that this mob should move towards
/datum/ai_behavior/find_turf_in_patrol_area
/datum/ai_behavior/find_turf_in_patrol_area/perform(seconds_per_tick, datum/ai_controller/controller)
	. = ..()
	if(!controller.blackboard_key_exists(BB_BASIC_MOB_PATROL_AREA))
		controller.set_blackboard_key(BB_BASIC_MOB_PATROL_AREA, null)
		return
	var/turf/T = find_areaturf(controller)
	if(T)
		controller.set_blackboard_key(BB_BASIC_MOB_PATROL_AREA_TARGET_TURF, T)
		return AI_BEHAVIOR_SUCCEEDED
	else
		controller.set_blackboard_key(BB_BASIC_MOB_PATROL_AREA_TARGET_TURF, null)
		return AI_BEHAVIOR_FAILED

/datum/ai_behavior/find_turf_in_patrol_area/proc/find_areaturf(datum/ai_controller/controller)
	var/area/A = controller.blackboard[BB_BASIC_MOB_PATROL_AREA]
	if(!A)
		return null
	var/list/areaturfs = get_area_turfs(A, target_z = controller.pawn.z)
	if(!LAZYLEN(areaturfs))
		return null
	return pick(areaturfs)

/// travel there, JPSedly!
/datum/ai_planning_subtree/travel_to_point/and_clear_target/zoey
	location_key = BB_BASIC_MOB_PATROL_AREA_TARGET_TURF

/// heal yourself if hurt!
/datum/ai_planning_subtree/cyberfox_self_repair
/datum/ai_planning_subtree/cyberfox_self_repair/SelectBehaviors(datum/ai_controller/controller, seconds_per_tick)
	. = ..()
	controller.queue_behavior(/datum/ai_behavior/try_2_heal)

/datum/ai_behavior/try_2_heal
/datum/ai_behavior/try_2_heal/perform(seconds_per_tick, datum/ai_controller/controller)
	. = ..()
	var/mob/living/basic/pet/syndifox/S = controller.pawn
	if(!istype(S))
		return AI_BEHAVIOR_FAILED
	S.self_repair()
	return AI_BEHAVIOR_SUCCEEDED



