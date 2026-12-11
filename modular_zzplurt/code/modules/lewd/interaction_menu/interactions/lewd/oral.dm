/datum/interaction/lewd/oral_vagina
	name = "Perform Cunnilingus"
	description = "Stimulate their vagina with your tongue."
	interaction_requires = list(INTERACTION_REQUIRE_SELF_MOUTH)
	target_required_parts = list(ORGAN_SLOT_VAGINA = REQUIRE_GENITAL_EXPOSED)
	cum_genital = list(CLIMAX_POSITION_TARGET = CLIMAX_VAGINA)
	cum_target = list(CLIMAX_POSITION_TARGET = CLIMAX_TARGET_MOUTH)
	message = list(
		"buries their face in %TARGET%'s pussy.",
		"nuzzles %TARGET%'s wet sex.",
		"finds their face caught between %TARGET%'s thighs.",
		"kneels down between %TARGET%'s legs.",
		"grips %TARGET%'s legs, pushing them apart.",
		"sinks their face in between %TARGET%'s thighs."
	)
	user_messages = list(
		"You feel %TARGET%'s warmth on your tongue.",
		"You swirl your tongue around %TARGET%'s clit.",
		"You press your tongue deeper into %TARGET%'s folds.",
		"Your tongue glides across %TARGET%'s clit."
	)
	target_messages = list(
		"%USER%'s tongue explores your pussy.",
		"You feel %USER%'s hot breath against your sex.",
		"The warmth of %USER%'s tongue sends shivers up your spine.",
		"You feel the slick texture of %USER%'s tongue glide across your clit."
	)
	sound_possible = list(
		'modular_zzplurt/sound/interactions/fingering01.ogg',
		'modular_zzplurt/sound/interactions/fingering02.ogg',
		'modular_zzplurt/sound/interactions/fingering03.ogg',
		'modular_zzplurt/sound/interactions/fingering04.ogg',
		'modular_zzplurt/sound/interactions/fingering05.ogg',
		'modular_zzplurt/sound/interactions/fingering06.ogg',
		'modular_zzplurt/sound/interactions/fingering07.ogg',
		'modular_zzplurt/sound/interactions/fingering08.ogg',
		'modular_zzplurt/sound/interactions/fingering09.ogg',
		'modular_zzplurt/sound/interactions/fingering10.ogg',
		'modular_zzplurt/sound/interactions/fingering11.ogg',
		'modular_zzplurt/sound/interactions/fingering12.ogg',
		'modular_zzplurt/sound/interactions/fingering13.ogg'
	)
	sound_range = 1
	sound_use = TRUE
	user_pleasure = 0
	target_pleasure = 5
	user_arousal = 3
	target_arousal = 7

/datum/interaction/lewd/oral_vagina/act(mob/living/user, mob/living/target)
	var/default_sounds = sound_possible.Copy()
	if(user.gender == FEMALE)
		sound_possible += list(
			'modular_zzplurt/sound/interactions/girlmouth (1).ogg',
			'modular_zzplurt/sound/interactions/girlmouth (2).ogg'
		)
	else
		sound_possible += list(
			'modular_zzplurt/sound/interactions/guymouth (1).ogg',
			'modular_zzplurt/sound/interactions/guymouth (2).ogg',
			'modular_zzplurt/sound/interactions/guymouth (3).ogg',
			'modular_zzplurt/sound/interactions/guymouth (4).ogg',
			'modular_zzplurt/sound/interactions/guymouth (5).ogg'
		)
	. = ..()
	sound_possible = default_sounds

/datum/interaction/lewd/oral_penis
	name = "Perform Fellatio"
	description = "Use your tongue to stimulate their penis."
	interaction_requires = list(INTERACTION_REQUIRE_SELF_MOUTH)
	target_required_parts = list(ORGAN_SLOT_PENIS = REQUIRE_GENITAL_EXPOSED)
	cum_genital = list(CLIMAX_POSITION_TARGET = CLIMAX_PENIS)
	cum_target = list(CLIMAX_POSITION_TARGET = CLIMAX_TARGET_MOUTH)
	message = list(
		"takes %TARGET%'s cock into their mouth.",
		"wraps their lips around %TARGET%'s cock.",
		"finds their face between %TARGET%'s thighs.",
		"kneels down between %TARGET%'s legs.",
		"grips %TARGET%'s legs, kissing at the tip of their cock.",
		"goes down on %TARGET%."
	)
	user_messages = list(
		"Your tongue glides across %TARGET%'s cock.",
		"The taste of %TARGET%'s precum lingers on your tongue.",
		"You swirl your tongue around %TARGET%'s cock.",
		"Your tongue glides under the head of %TARGET%'s penis."
	)
	target_messages = list(
		"%USER%'s tongue swirls around your cock.",
		"You feel %USER%'s hot mouth envelope you.",
		"The texture of %USER%'s tongue makes you twitch.",
		"The sensation of %USER%'s tongue under the head of your penis makes you shiver."
	)
	sound_possible = list(
		'modular_zzplurt/sound/interactions/fingering01.ogg',
		'modular_zzplurt/sound/interactions/fingering02.ogg',
		'modular_zzplurt/sound/interactions/fingering03.ogg',
		'modular_zzplurt/sound/interactions/fingering04.ogg',
		'modular_zzplurt/sound/interactions/fingering05.ogg',
		'modular_zzplurt/sound/interactions/fingering06.ogg',
		'modular_zzplurt/sound/interactions/fingering07.ogg',
		'modular_zzplurt/sound/interactions/fingering08.ogg',
		'modular_zzplurt/sound/interactions/fingering09.ogg',
		'modular_zzplurt/sound/interactions/fingering10.ogg',
		'modular_zzplurt/sound/interactions/fingering11.ogg',
		'modular_zzplurt/sound/interactions/fingering12.ogg',
		'modular_zzplurt/sound/interactions/fingering13.ogg'
	)
	sound_range = 1
	sound_use = TRUE
	user_pleasure = 0
	target_pleasure = 5
	user_arousal = 3
	target_arousal = 7

/datum/interaction/lewd/oral_penis/act(mob/living/user, mob/living/target)
	var/default_sounds = sound_possible.Copy()
	if(user.gender == FEMALE)
		sound_possible += list(
			'modular_zzplurt/sound/interactions/girlmouth (1).ogg',
			'modular_zzplurt/sound/interactions/girlmouth (2).ogg'
		)
	else
		sound_possible += list(
			'modular_zzplurt/sound/interactions/guymouth (1).ogg',
			'modular_zzplurt/sound/interactions/guymouth (2).ogg',
			'modular_zzplurt/sound/interactions/guymouth (3).ogg',
			'modular_zzplurt/sound/interactions/guymouth (4).ogg',
			'modular_zzplurt/sound/interactions/guymouth (5).ogg'
		)
	. = ..()
	sound_possible = default_sounds

/datum/interaction/lewd/oral_penis/post_interaction(mob/living/carbon/human/user, mob/living/carbon/human/target)
	. = ..()
	if(!ishuman(target))
		return
	if(prob((target.dna.features["sexual_potency"] * 10) + 15))
		user.adjust_oxy_loss(3)
		target.adjust_arousal(10)
		target.adjust_pleasure(10, user, interaction = src, position = CLIMAX_POSITION_TARGET)

/datum/interaction/lewd/tonguejob
	name = "Tonguejob"
	description = "Jerk them off with your tongue."
	interaction_requires = list(INTERACTION_REQUIRE_SELF_MOUTH)
	target_required_parts = list(ORGAN_SLOT_PENIS = REQUIRE_GENITAL_EXPOSED)
	cum_genital = list(CLIMAX_POSITION_TARGET = CLIMAX_PENIS)
	cum_target = list(CLIMAX_POSITION_TARGET = null)
	additional_details = list(INTERACTION_FILLS_CONTAINERS)
	message = list(
		"jerks %TARGET% off using their tongue",
		"tongue pumps %TARGET%'s shaft",
		"wanks %TARGET%'s cock hard with their tongue"
	)
	cum_message_text_overrides = list(
		CLIMAX_POSITION_TARGET = list(
			"%CUMMING% cums all over %CAME_IN%'s tongue.",
			"%CUMMING% shoots their load across %CAME_IN%'s tongue.",
			"%CUMMING% covers %CAME_IN%'s tongue in cum."
		)
	)
	cum_self_text_overrides = list(
		CLIMAX_POSITION_TARGET = list(
			"you cum all over %CAME_IN%'s tongue.",
			"you shoot your load across %CAME_IN%'s tongue.",
			"you cover %CAME_IN%'s tongue in cum."
		)
	)
	cum_partner_text_overrides = list(
		CLIMAX_POSITION_TARGET = list(
			"%CUMMING% cums all over your tongue.",
			"%CUMMING% shoots their load across your tongue.",
			"%CUMMING% covers your tongue in cum."
		)
	)
	sound_possible = list(
		'modular_zzplurt/sound/interactions/fingering01.ogg',
		'modular_zzplurt/sound/interactions/fingering02.ogg',
		'modular_zzplurt/sound/interactions/fingering03.ogg',
		'modular_zzplurt/sound/interactions/fingering04.ogg',
		'modular_zzplurt/sound/interactions/fingering05.ogg',
		'modular_zzplurt/sound/interactions/fingering06.ogg',
		'modular_zzplurt/sound/interactions/fingering07.ogg',
		'modular_zzplurt/sound/interactions/fingering08.ogg',
		'modular_zzplurt/sound/interactions/fingering09.ogg',
		'modular_zzplurt/sound/interactions/fingering10.ogg',
		'modular_zzplurt/sound/interactions/fingering11.ogg',
		'modular_zzplurt/sound/interactions/fingering12.ogg',
		'modular_zzplurt/sound/interactions/fingering13.ogg'
	)
	sound_range = 1
	sound_use = TRUE
	user_pleasure = 0
	user_arousal = 10
	target_pleasure = 7
	target_arousal = 10

/datum/interaction/lewd/tonguejob/post_interaction(mob/living/carbon/human/user, mob/living/carbon/human/target)
	. = ..()
	if(!ishuman(target))
		return
	if(prob((target.dna.features["sexual_potency"] * 10) + 15))
		user.adjust_oxy_loss(3)
		target.adjust_arousal(10)
		target.adjust_pleasure(10, user, interaction = src, position = CLIMAX_POSITION_TARGET)
