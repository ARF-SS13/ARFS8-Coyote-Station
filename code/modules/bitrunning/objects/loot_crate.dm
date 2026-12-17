#define ORE_MULTIPLIER_IRON 3
#define ORE_MULTIPLIER_GLASS 2
#define ORE_MULTIPLIER_PLASMA 1
#define ORE_MULTIPLIER_SILVER 0.7
#define ORE_MULTIPLIER_GOLD 0.6
#define ORE_MULTIPLIER_TITANIUM 0.5
#define ORE_MULTIPLIER_URANIUM 0.4
#define ORE_MULTIPLIER_DIAMOND 0.3
#define ORE_MULTIPLIER_BLUESPACE_CRYSTAL 0.2

/obj/structure/closet/crate/secure/bitrunning // Base class. Do not spawn this.
	name = "base class cache"
	desc = "Talk to a coder."
	icon_state = "bitrunning"
	base_icon_state = "bitrunning"

/// The virtual domain - side of the bitrunning crate. Deliver to the send location.
/obj/structure/closet/crate/secure/bitrunning/encrypted
	name = "encrypted cache"
	desc = "Needs to be decrypted at the safehouse to be opened."
	locked = TRUE
	damage_deflection = 30
	resistance_flags =  INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

/obj/structure/closet/crate/secure/bitrunning/encrypted/can_unlock(mob/living/user, obj/item/card/id/player_id, obj/item/card/id/registered_id)
	return FALSE

/// The bitrunner den - side of the bitrunning crate. Appears in the receive location.
/obj/structure/closet/crate/secure/bitrunning/decrypted
	name = "decrypted cache"
	desc = "Compiled from the virtual domain. The reward of a successful bitrunner."
	locked = FALSE

/obj/structure/closet/crate/secure/bitrunning/decrypted/Initialize(
	mapload,
	datum/lazy_template/virtual_domain/completed_domain,
	rewards_multiplier = 1,
	)
	. = ..()
	playsound(src, 'sound/effects/magic/blink.ogg', 50, TRUE)

	if(isnull(completed_domain))
		return

	PopulateContents(completed_domain.reward_points, completed_domain.completion_loot, rewards_multiplier)

/obj/structure/closet/crate/secure/bitrunning/decrypted/PopulateContents(reward_points, list/completion_loot, rewards_multiplier)
	. = ..()
	spawn_loot(completion_loot)

	// and materials!
	var/static/list/materials_easy = list(
		/obj/item/stack/ore/iron = 15,
		/obj/item/stack/ore/glass = 15,
		/obj/item/stack/ore/silver = 5,
		/obj/item/stack/ore/titanium = 5,
		/obj/item/stack/ore/plasma = 5,
		/obj/item/stack/sheet/plastic = 5,
	)
	var/static/list/materials_medium = list(
		/obj/item/stack/sheet/plastic = 15,
		/obj/item/stack/ore/silver = 15,
		/obj/item/stack/ore/titanium = 15,
		/obj/item/stack/ore/plasma = 15,
	)
	var/static/list/materials_hard = list(
		/obj/item/stack/ore/silver = 10,
		/obj/item/stack/ore/titanium = 10,
		/obj/item/stack/ore/plasma = 10,
		/obj/item/stack/ore/gold = 25,
		/obj/item/stack/ore/uranium = 25,
		/obj/item/stack/ore/diamond = 2,
		/obj/item/stack/ore/bluespace_crystal = 2,
	)
	var/static/list/materials_extreme = list(
		/obj/item/stack/ore/bananium = 10,
		/obj/item/stack/sheet/mineral/abductor = 10,
		/obj/item/stack/sheet/cobolterium = 50,
		/obj/item/stack/sheet/copporcitite = 50,
		/obj/item/stack/sheet/tinumium = 50,
		/obj/item/stack/sheet/brussite = 50,
	)
	var/list/we_get = materials_easy.Copy()
	if(reward_points >= BITRUNNER_REWARD_LOW)
		counterlist_combine(we_get, materials_medium)
	if(reward_points >= BITRUNNER_REWARD_MEDIUM)
		counterlist_combine(we_get, materials_hard)
	if(reward_points >= BITRUNNER_REWARD_HIGH)
		counterlist_combine(we_get, materials_extreme)
	if(reward_points >= BITRUNNER_REWARD_EXTREME)
		counterlist_combine(we_get, materials_extreme)

	for(var/obj/item/stack/ore/ore_type as anything in we_get)
		var/amount = we_get[ore_type]
		if(amount <= 0)
			continue
		amount = rand(amount * 0.5, amount * 1.1) * rewards_multiplier
		amount = ceil(amount)
		new ore_type(src, amount)

	// new /obj/item/stack/ore/iron(src, calculate_loot(reward_points, rewards_multiplier, ORE_MULTIPLIER_IRON))
	// new /obj/item/stack/ore/glass(src, calculate_loot(reward_points, rewards_multiplier, ORE_MULTIPLIER_GLASS))

	// if(reward_points > 1)
	// 	new /obj/item/stack/ore/silver(src, calculate_loot(reward_points, rewards_multiplier, ORE_MULTIPLIER_SILVER))
	// 	new /obj/item/stack/ore/titanium(src, calculate_loot(reward_points, rewards_multiplier, ORE_MULTIPLIER_TITANIUM))

	// if(reward_points > 2)
	// 	new /obj/item/stack/ore/plasma(src, calculate_loot(reward_points, rewards_multiplier, ORE_MULTIPLIER_PLASMA))
	// 	new /obj/item/stack/ore/gold(src, calculate_loot(reward_points, rewards_multiplier, ORE_MULTIPLIER_GOLD))
	// 	new /obj/item/stack/ore/uranium(src, calculate_loot(reward_points, rewards_multiplier, ORE_MULTIPLIER_URANIUM))

	// if(reward_points > 3)
	// 	new /obj/item/stack/ore/diamond(src, calculate_loot(reward_points, rewards_multiplier, ORE_MULTIPLIER_DIAMOND))
	// 	new /obj/item/stack/ore/bluespace_crystal(src, calculate_loot(reward_points, rewards_multiplier, ORE_MULTIPLIER_BLUESPACE_CRYSTAL))

/// Handles generating random numbers & calculating loot totals
/obj/structure/closet/crate/secure/bitrunning/decrypted/proc/calculate_loot(reward_points, rewards_multiplier, ore_multiplier)
	PRIVATE_PROC(TRUE)

	var/base = rewards_multiplier + reward_points
	var/random_sum = (rand(1,3)) * base
	// yeah lemme just
	return max(ROUND_UP(random_sum * ore_multiplier), 1)

/// Handles spawning completion loot. This tries to handle bad flat and assoc lists
/obj/structure/closet/crate/secure/bitrunning/decrypted/proc/spawn_loot(list/completion_loot)
	for(var/path in completion_loot)
		if(!ispath(path))
			return FALSE

		if(isnull(completion_loot[path]))
			return FALSE

		for(var/i in 1 to completion_loot[path])
			new path(src)

	return TRUE

#undef ORE_MULTIPLIER_IRON
#undef ORE_MULTIPLIER_GLASS
#undef ORE_MULTIPLIER_PLASMA
#undef ORE_MULTIPLIER_SILVER
#undef ORE_MULTIPLIER_GOLD
#undef ORE_MULTIPLIER_TITANIUM
#undef ORE_MULTIPLIER_URANIUM
#undef ORE_MULTIPLIER_DIAMOND
#undef ORE_MULTIPLIER_BLUESPACE_CRYSTAL
