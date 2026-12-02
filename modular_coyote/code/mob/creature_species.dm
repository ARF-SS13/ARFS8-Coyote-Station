/datum/species
	var/rotate_on_lying = FALSE
	/// The width of the simple_icon file. Used to auto-center your sprite.
	var/icon_width = 32
	/// The icon file to use if your species has a non-humanoid body. (TRAIT_FERAL)
	var/simple_icon
	/// Horizontal offset added after the feral icon is automatically centered.
	var/simple_icon_pixel_x = 0
	/// Vertical offset for the feral icon.
	var/simple_icon_pixel_y = 0
	/// Standing icon state for a feral species; falls back to the species id if unset.
	var/simple_icon_state = ""
	/// Full icon state used when dead; falls back to the standing state if unset.
	var/simple_icon_state_dead
	/// Full icon state used when resting or incapacitated; falls back to the standing state if unset.
	var/simple_icon_state_rest
	/// If set to true, will force it into the roundstart races list regardless of what the config says
	var/roundstart = FALSE
	/// If they're a slime, this is their face.
	var/slime_mood
	var/ordering = 999
	/// Set to a path, and this'll count as a category for all its children
	/// it'll show up in the list, but not actually make you be that species, like 'pokemon'
	var/datum/species/category_master
	/// stuff in this category
	var/category
	/// same as category, but its a subspecies of a species, like a kind of pokemon
	var/datum/species/sub_category_master
	var/sub_category
	var/datum/species/sub_sub_category_master
	var/sub_sub_category
	// ^^ if either of these are set, the species will show up in the prefs menu, BUT, and this is BUT
	// BUT, they wont actually set your character to that species! it'll instead set it to whatevers set
	// as default for the category or sub_category... or the first one in the list, or something
	var/datum/species/default_species
	/// set by init
	var/is_folder
	/// custom sorting
	var/sort_key

/datum/species/feral
	name = "REPORT THIS AS A BUG"
	id = "feral_base"
	changesource_flags = MIRROR_BADMIN | WABBAJACK | MIRROR_PRIDE | MIRROR_MAGIC | RACE_SWAP | ERT_SPAWN
	inherent_biotypes = MOB_ORGANIC
	meat = /obj/item/food/meat/slab
	inherent_biotypes = MOB_ORGANIC|MOB_BEAST
	inherent_traits = list(
		TRAIT_ADVANCEDTOOLUSER,
		TRAIT_CAN_STRIP,
		TRAIT_LITERATE,
		TRAIT_FERAL,
		TRAIT_HARD_SOLES,
		TRAIT_NO_UNDERWEAR,
		TRAIT_NODISMEMBER,
		TRAIT_CAN_MOUNT_HUMANS,
		TRAIT_CAN_MOUNT_CYBORGS,
		)
	bodypart_overrides = list(
		BODY_ZONE_L_ARM = /obj/item/bodypart/arm/left/feral,
		BODY_ZONE_R_ARM = /obj/item/bodypart/arm/right/feral,
		BODY_ZONE_HEAD = /obj/item/bodypart/head/feral,
		BODY_ZONE_L_LEG = /obj/item/bodypart/leg/left/feral,
		BODY_ZONE_R_LEG = /obj/item/bodypart/leg/right/feral,
		BODY_ZONE_CHEST = /obj/item/bodypart/chest/feral,
	)

/obj/item/bodypart/head/feral
	show_icon = FALSE
/obj/item/bodypart/chest/feral
	show_icon = FALSE
/obj/item/bodypart/arm/left/feral
	show_icon = FALSE
/obj/item/bodypart/arm/right/feral
	show_icon = FALSE
/obj/item/bodypart/leg/left/feral
	show_icon = FALSE
/obj/item/bodypart/leg/right/feral
	show_icon = FALSE

//Start Pokemon//
//Alphabetical Please//
//though it doesnt really matter//

/datum/species/feral/pokemon
	name = "Pokemon" // Feral
	id = "pokemon_category"
	simple_icon_state_dead = "pokemon_category_d"
	simple_icon_state_rest = "pokemon_category_rest"
	simple_icon = 'modular_coyote/icons/mob/pokemon64.dmi'
	roundstart = TRUE // this is a category, so it wont actually be selectable
	icon_width = 64
	ordering = 20 // under the normal species, above the ones i dont like
	category = "pogies" // propagation!
	category_master = /datum/species/feral/pokemon
	default_species = /datum/species/feral/pokemon/fennekin/braixen

/datum/species/feral/pokemon/aerodactyl
	name = "Aerodactyl" // Feral
	id = "Aerodactyl"
	simple_icon_state = "Aerodactyl"
	simple_icon_state_dead = "Aerodactyl_d"
	simple_icon_state_rest = "Aerodactyl_rest"

/datum/species/feral/pokemon/absol
	name = "Absol" // Feral
	id = "absol"
	simple_icon_state = "absol"
	simple_icon_state_dead = "absol_d"
	simple_icon_state_rest = "absol_rest"
	ordering = 359
	default_species = TRUE
	sort_key = "Absol1"

/datum/species/feral/pokemon/absol/megaabsol
	name = "Mega Absol" // Feral
	id = "megaabsol"
	simple_icon_state = "megaabsol"
	simple_icon_state_dead = "megaabsol_d"
	simple_icon_state_rest = "megaabsol_rest"
	ordering = 359
	sort_key = "Absol2"

/datum/species/feral/pokemon/growlithe
	name = "Growlithe" // Feral
	id = "growlithe"
	simple_icon_state = "growlith"
	simple_icon_state_dead = "growlith_d"
	simple_icon_state_rest = "growlith_rest"
	ordering = 58
	sort_key = "growlithe1"

/datum/species/feral/pokemon/growlithe/arcanine
	name = "Arcanine" // Feral
	id = "arcanine"
	simple_icon_state = "arcanine"
	simple_icon_state_dead = "arcanine_d"
	simple_icon_state_rest = "arcanine_rest"
	ordering = 59
	sort_key = "arcanine1"

/datum/species/feral/pokemon/fennekin
	name = "Fennekin" // Feral
	id = "fennekin"
	simple_icon_state = "fennekin"
	simple_icon_state_dead = "fennekin_d"
	simple_icon_state_rest = "fennekin_rest"
	ordering = 653
	sort_key = "Braixen1"

/datum/species/feral/pokemon/fennekin/braixen
	name = "Braixen" // Feral
	id = "braixen"
	simple_icon_state = "braixen"
	simple_icon_state_dead = "braixen_d"
	simple_icon_state_rest = "braixen_rest"
	ordering = 654
	sort_key = "Braixen2"

// braixen with flop over action!
/datum/species/feral/pokemon/fennekin/braixen2
	name = "Braixen (flop)" // Feral
	id = "braixen2"
	rotate_on_lying = TRUE
	simple_icon_state = "braixen"
	simple_icon_state_dead = "braixen_d"
	simple_icon_state_rest = "braixen"
	ordering = 654
	sort_key = "Braixen3"

/datum/species/feral/pokemon/fennekin/braixen/delphox
	name = "Delphox"
	id = "delphox"
	simple_icon = 'modular_coyote/icons/mob/delphox.dmi'
	simple_icon_state = "stand"
	simple_icon_state_dead = "dead"
	simple_icon_state_rest = "sleep"
	ordering = 655
	simple_icon_pixel_x = -8
	simple_icon_pixel_y = -40
	sort_key = "Braixen4"

/datum/species/feral/pokemon/fennekin/braixen/delphox2
	name = "Delphox (flop)"
	id = "delphox2"
	rotate_on_lying = TRUE
	simple_icon = 'modular_coyote/icons/mob/delphox.dmi'
	simple_icon_state = "stand"
	simple_icon_state_dead = "dead"
	simple_icon_state_rest = "stand"
	ordering = 655
	simple_icon_pixel_x = -8
	simple_icon_pixel_y = -40
	sort_key = "Braixen5"

/datum/species/feral/pokemon/eevee
	name = "Eevee" // Feral
	id = "eevee"
	simple_icon_state = "eevee"
	simple_icon_state_dead = "eevee_d"
	simple_icon_state_rest = "eevee_rest"
	// Old Color Eevee: has no states; missing oldeevee, oldeevee_d, and oldeevee_rest.
	ordering = 133
	sort_key = "Eeveelution1"

/datum/species/feral/pokemon/eevee/vaporeon
	name = "Vaporeon" // Feral
	id = "vaporeon"
	simple_icon_state = "vaporeon"
	simple_icon_state_dead = "vaporeon_d"
	simple_icon_state_rest = "vaporeon_rest"
	// Old Color Vaporeon: has no states; missing oldvaporeon, oldvaporeon_d, and oldvaporeon_rest.
	ordering = 134
	sort_key = "Eeveelution2"

/datum/species/feral/pokemon/eevee/jolteon
	name = "Jolteon" // Feral
	id = "jolteon"
	simple_icon_state = "jolteon"
	simple_icon_state_dead = "jolteon_d"
	simple_icon_state_rest = "jolteon_rest"
	// Old Color Jolteon: has no states; missing oldjolteon, oldjolteon_d, and oldjolteon_rest.
	ordering = 135
	sort_key = "Eeveelution3"

/datum/species/feral/pokemon/eevee/flareon
	name = "Flareon" // Feral
	id = "flareon"
	simple_icon_state = "flareon"
	simple_icon_state_dead = "flareon_d"
	simple_icon_state_rest = "flareon_rest"
	ordering = 136
	sort_key = "Eeveelution4"

/datum/species/feral/pokemon/eevee/flareon/old_color
	name = "Flareon (Old Color)"
	id = "oldflareon"
	simple_icon_state = "oldflareon"
	simple_icon_state_dead = "oldflareon_d"
	simple_icon_state_rest = "oldflareon_rest"
	sort_key = "Eeveelution4a"

/datum/species/feral/pokemon/eevee/espeon
	name = "Espeon" // Feral
	id = "espeon"
	simple_icon_state = "espeon"
	simple_icon_state_dead = "espeon_d"
	simple_icon_state_rest = "espeon_rest"
	// Old Color Espeon: has oldespeon and oldespeon_rest; missing oldespeon_d.
	// TalkingCactus, your horny Espeon needs a proper corpse sprite before it can lie down forever.
	ordering = 196
	sort_key = "Eeveelution5"

/datum/species/feral/pokemon/eevee/umbreon
	name = "Umbreon" // Feral
	id = "umbreon"
	simple_icon_state = "umbreon"
	simple_icon_state_dead = "umbreon_d"
	simple_icon_state_rest = "umbreon_rest"
	ordering = 197
	sort_key = "Eeveelution6"

/datum/species/feral/pokemon/eevee/umbreon/old_color
	name = "Umbreon (Old Color)"
	id = "oldumbreon"
	simple_icon_state = "oldumbreon"
	simple_icon_state_dead = "oldumbreon_d"
	simple_icon_state_rest = "oldumbreon_rest"
	sort_key = "Eeveelution6a"

/datum/species/feral/pokemon/eevee/leafeon
	name = "Leafeon" // Feral
	id = "leafeon"
	simple_icon_state = "leafeon"
	simple_icon_state_dead = "leafeon_d"
	simple_icon_state_rest = "leafeon_rest"
	// Old Color Leafeon: has no states; missing oldleafeon, oldleafeon_d, and oldleafeon_rest.
	ordering = 470
	sort_key = "Eeveelution7"

/datum/species/feral/pokemon/eevee/glaceon
	name = "Glaceon" // Feral
	id = "glaceon"
	simple_icon_state = "glaceon"
	simple_icon_state_dead = "glaceon_d"
	simple_icon_state_rest = "glaceon_rest"
	// Old Color Glaceon: has no states; missing oldglaceon, oldglaceon_d, and oldglaceon_rest.
	ordering = 471
	sort_key = "Eeveelution8"

/datum/species/feral/pokemon/eevee/sylveon
	name = "Sylveon" // Feral
	id = "sylveon"
	simple_icon_state = "sylveon"
	simple_icon_state_dead = "sylveon_d"
	simple_icon_state_rest = "sylveon_rest"
	// Old Color Sylveon: has no states; missing oldsylveon, oldsylveon_d, and oldsylveon_rest.
	ordering = 700
	sort_key = "Eeveelution9"

/datum/species/feral/pokemon/aggron
	name = "Aggron" // Feral
	id = "aggron"
	simple_icon_state = "aggron"
	simple_icon_state_dead = "aggron_d"
	simple_icon_state_rest = "aggron_rest"
	ordering = 306

/datum/species/feral/pokemon/articuno
	name = "Articuno" // Feral
	id = "articuno"
	simple_icon_state = "articuno"
	simple_icon_state_dead = "articuno_d"
	simple_icon_state_rest = "articuno_rest"
	ordering = 144
	simple_icon = 'modular_coyote/icons/mob/pokemon96.dmi'
	icon_width = 96

/datum/species/feral/pokemon/blastoise
	name = "Blastoise" // Feral
	id = "blastoise"
	simple_icon_state = "blastoise"
	simple_icon_state_dead = "blastoise_d"
	simple_icon_state_rest = "blastoise_rest"
	ordering = 9

/datum/species/feral/pokemon/celebi
	name = "Celebi" // Feral
	id = "celebi"
	simple_icon_state = "celebi"
	simple_icon_state_dead = "celebi_d"
	simple_icon_state_rest = "celebi_rest"
	ordering = 251

/datum/species/feral/pokemon/charmander
	name = "Charmander" // Feral
	id = "charmander"
	simple_icon_state = "charmander"
	simple_icon_state_dead = "charmander_d"
	simple_icon_state_rest = "charmander_rest"
	ordering = 4
	sort_key = "Charmander1"

/datum/species/feral/pokemon/charmander/charizard
	name = "Charizard" // Feral
	id = "charizard"
	simple_icon_state = "charizard"
	simple_icon_state_dead = "charizard_d"
	simple_icon_state_rest = "charizard_rest"
	ordering = 6
	sort_key = "Charmander2"

/datum/species/feral/pokemon/cubone
	name = "Cubone" // Feral
	id = "cubone"
	simple_icon_state = "cubone"
	simple_icon_state_dead = "cubone_d"
	simple_icon_state_rest = "cubone_rest"
	ordering = 104

/datum/species/feral/pokemon/ditto
	name = "Ditto" // Feral
	id = "ditto"
	simple_icon_state = "ditto"
	simple_icon_state_dead = "ditto_d"
	simple_icon_state_rest = "ditto_rest"
	ordering = 132

/datum/species/feral/pokemon/dratini
	name = "Dratini" // Feral
	id = "dratini"
	simple_icon_state = "dratini"
	simple_icon_state_dead = "dratini_d"
	simple_icon_state_rest = "dratini_rest"
	ordering = 147
	sort_key = "Dragonair1"

/datum/species/feral/pokemon/dratini/dragonair
	name = "Dragonair" // Feral
	id = "dragonair"
	simple_icon_state = "dragonair"
	simple_icon_state_dead = "dragonair_d"
	simple_icon_state_rest = "dragonair_rest"
	ordering = 148
	sort_key = "Dragonair2"

/datum/species/feral/pokemon/dratini/shinydragonair
	name = "Shiny Dragonair" // Feral
	id = "shinydragonair"
	simple_icon_state = "shinydragonair"
	simple_icon_state_dead = "shinydragonair_d"
	simple_icon_state_rest = "shinydragonair_rest"
	ordering = 148
	sort_key = "Dragonair3"

/datum/species/feral/pokemon/dratini/dragonair/dragonite
	name = "Dragonite" // Feral
	id = "dragonite"
	simple_icon_state = "dragonite"
	simple_icon_state_dead = "dragonite_d"
	simple_icon_state_rest = "dragonite_rest"
	ordering = 149
	sort_key = "Dragonair4"

/datum/species/feral/pokemon/dunsparce
	name = "Dunsparce" // Feral
	id = "dunsparce"
	simple_icon_state = "dunsparce"
	simple_icon_state_dead = "dunsparce_d"
	simple_icon_state_rest = "dunsparce_rest"
	ordering = 206

/datum/species/feral/pokemon/flygon
	name = "Flygon" // Feral
	id = "flygon"
	simple_icon_state = "flygon"
	simple_icon_state_dead = "flygon_d"
	simple_icon_state_rest = "flygon_rest"
	ordering = 330

/datum/species/feral/pokemon/furret
	name = "Furret" // Feral
	id = "furret"
	simple_icon_state = "furret"
	simple_icon_state_dead = "furret_d"
	simple_icon_state_rest = "furret_rest"
	ordering = 162
	sort_key = "Furret1"

/datum/species/feral/pokemon/furret/shiny
	name = "Shiny Furret" // Feral
	id = "furret_shiny"
	simple_icon_state = "furret_shiny"
	simple_icon_state_dead = "furret_shiny_d"
	simple_icon_state_rest = "furret_shiny_rest"
	ordering = 162
	sort_key = "Furret2"

/datum/species/feral/pokemon/gardevoir
	name = "Gardevoir" // Feral
	id = "gardevoir"
	simple_icon_state = "gardevoir"
	simple_icon_state_dead = "gardevoir_d"
	simple_icon_state_rest = "gardevoir_rest"
	ordering = 282
	sort_key = "Gardevoir1"

/datum/species/feral/pokemon/gardevoir/gallade
	name = "Gallade" // Feral
	id = "gallade"
	simple_icon_state = "gallade"
	simple_icon_state_dead = "gallade_d"
	simple_icon_state_rest = "gallade_rest"
	ordering = 475
	sort_key = "Gardevoir2"

/datum/species/feral/pokemon/gastly
	name = "Gastly" // Feral
	id = "gastly"
	simple_icon_state = "gastly"
	simple_icon_state_dead = "gastly_d"
	simple_icon_state_rest = "gastly_rest"
	ordering = 92
	sort_key = "Gastly1"

/datum/species/feral/pokemon/gastly/haunter
	name = "Haunter" // Feral
	id = "haunter"
	simple_icon_state = "haunter"
	simple_icon_state_dead = "haunter_d"
	simple_icon_state_rest = "haunter_rest"
	ordering = 93
	sort_key = "Gastly2"

/datum/species/feral/pokemon/gastly/haunter/gengar
	name = "Gengar" // Feral
	id = "gengar"
	simple_icon_state = "gengar"
	simple_icon_state_dead = "gengar_d"
	simple_icon_state_rest = "gengar_rest"
	ordering = 94
	sort_key = "Gastly3"

/datum/species/feral/pokemon/jirachi
	name = "Jirachi" // Feral
	id = "jirachi"
	simple_icon_state = "jirachi"
	simple_icon_state_dead = "jirachi_d"
	simple_icon_state_rest = "jirachi_rest"
	ordering = 385

/datum/species/feral/pokemon/kabuto
	name = "Kabuto" // Feral
	id = "Kabuto"
	simple_icon_state = "Kabuto"
	simple_icon_state_dead = "Kabuto_d"
	simple_icon_state_rest = "Kabuto_rest"
	ordering = 140

/datum/species/feral/pokemon/larvitar
	name = "Larvitar" // Feral
	id = "larvitar"
	simple_icon_state = "larvitar"
	simple_icon_state_dead = "larvitar_d"
	simple_icon_state_rest = "larvitar_rest"
	ordering = 248

/datum/species/feral/pokemon/lapras
	name = "Lapras" // Feral
	id = "lapras"
	simple_icon_state = "lapras"
	simple_icon_state_dead = "lapras_d"
	simple_icon_state_rest = "lapras_rest"
	ordering = 131

/datum/species/feral/pokemon/lickitung
	name = "Lickitung" // Feral
	id = "lickitung"
	simple_icon_state = "lickitung"
	simple_icon_state_dead = "lickitung_d"
	simple_icon_state_rest = "lickitung_rest"
	ordering = 108

/datum/species/feral/pokemon/lugia
	name = "Lugia" // Feral
	id = "lugia"
	simple_icon_state = "lugia"
	simple_icon_state_dead = "lugia_d"
	simple_icon_state_rest = "lugia_rest"
	ordering = 249
	simple_icon = 'modular_coyote/icons/mob/pokemon96.dmi'
	icon_width = 96

/datum/species/feral/pokemon/lycanroc
	name = "Lycanroc" // Feral
	id = "lycanroc"
	simple_icon_state = "lycanroc"
	simple_icon_state_dead = "lycanroc_d"
	simple_icon_state_rest = "lycanroc_rest"
	ordering = 772

/datum/species/feral/pokemon/magicarp
	name = "Magicarp" // Feral
	id = "magicarp"
	simple_icon_state = "magicarp"
	simple_icon_state_dead = "magicarp_d"
	simple_icon_state_rest = "magicarp_rest"
	ordering = 129

/datum/species/feral/pokemon/magmar
	name = "Magmar" // Feral
	id = "magmar"
	simple_icon_state = "magmar"
	simple_icon_state_dead = "magmar_d"
	simple_icon_state_rest = "magmar_rest"
	ordering = 126

/datum/species/feral/pokemon/mareep
	name = "Mareep" // Feral
	id = "mareep"
	simple_icon_state = "mareep"
	simple_icon_state_dead = "mareep_d"
	simple_icon_state_rest = "mareep_rest"
	ordering = 179
	sort_key = "Mareep1"

/datum/species/feral/pokemon/mareep/flaaffy
	name = "Flaaffy" // Feral
	id = "flaaffy"
	simple_icon_state = "flaaffy"
	simple_icon_state_dead = "flaaffy_d"
	simple_icon_state_rest = "flaaffy_rest"
	ordering = 180
	sort_key = "Mareep2"

/datum/species/feral/pokemon/mareep/flaaffy/ampharos
	name = "Ampharos" // Feral
	id = "ampharos"
	simple_icon_state = "ampharos"
	simple_icon_state_dead = "ampharos_d"
	simple_icon_state_rest = "ampharos_rest"
	ordering = 181
	sort_key = "Mareep3"

/datum/species/feral/pokemon/mew
	name = "Mew" // Feral
	id = "mew"
	simple_icon_state = "mew"
	simple_icon_state_dead = "mew_d"
	simple_icon_state_rest = "mew_rest"
	ordering = 151

/datum/species/feral/pokemon/mewtwo
	name = "Mewtwo" // Feral
	id = "mewtwo"
	simple_icon_state = "mewtwo"
	simple_icon_state_dead = "mewtwo_d"
	simple_icon_state_rest = "mewtwo_rest"
	ordering = 150

// // --- POOCHYENA FOLDER --- //
// /datum/species/feral/pokemon/poochyena
// 	name = "Poochyena" // Feral
// 	id = "poochyenaFolder"
// 	sub_category = /datum/species/feral/pokemon/poochyena
// 	default_species = /datum/species/feral/pokemon/poochyena/poochyena
// 	ordering = 261

/datum/species/feral/pokemon/poochyena
	name = "Poochyena" // Feral
	id = "poochyena"
	simple_icon_state = "poochyena"
	simple_icon_state_dead = "poochyena_d"
	simple_icon_state_rest = "poochyena_rest"
	ordering = 261
	sort_key = "Poochyena1"

/datum/species/feral/pokemon/poochyena/mightyena
	name = "Mightyena" // Feral
	id = "mightyena"
	simple_icon_state = "mightyena"
	simple_icon_state_dead = "mightyena_d"
	simple_icon_state_rest = "mightyena_rest"
	ordering = 262
	sort_key = "Poochyena2"

/datum/species/feral/pokemon/miltank
	name = "Miltank" // Feral
	id = "miltank"
	simple_icon_state = "miltank"
	simple_icon_state_dead = "miltank_d"
	simple_icon_state_rest = "miltank_rest"
	ordering = 241

/datum/species/feral/pokemon/vulpix
	name = "Vulpix" // Feral
	id = "vulpix"
	simple_icon_state = "vulpix"
	simple_icon_state_dead = "vulpix_d"
	simple_icon_state_rest = "vulpix_rest"
	ordering = 37
	sort_key = "Vulpix"

/datum/species/feral/pokemon/vulpix/alolanvulpix
	name = "Alolan Vulpix" // Feral
	id = "alolanvulpix"
	simple_icon_state = "alolanvulpix"
	simple_icon_state_dead = "alolanvulpix_d"
	simple_icon_state_rest = "alolanvulpix_rest"
	ordering = 37
	sort_key = "Vulpix2"

/datum/species/feral/pokemon/vulpix/ninetales
	name = "Ninetales" // Feral
	id = "ninetales"
	simple_icon_state = "ninetales"
	simple_icon_state_dead = "ninetales_d"
	simple_icon_state_rest = "ninetales_rest"
	ordering = 38
	sort_key = "Vulpix3"

/datum/species/feral/pokemon/omanyte
	name = "Omanyte" // Feral
	id = "omanyte"
	simple_icon_state = "omanyte"
	simple_icon_state_dead = "omanyte_d"
	simple_icon_state_rest = "omanyte_rest"
	ordering = 138

// // --- PIKACHU FOLDER --- //
// /datum/species/feral/pokemon/pikachu
// 	name = "Pikachu" // Feral
// 	id = "pikachuFolder"
// 	sub_category = /datum/species/feral/pokemon/pikachu
// 	default_species = /datum/species/feral/pokemon/pikachu/pikachu
// 	ordering = 25

/datum/species/feral/pokemon/pikachu
	name = "Pikachu" // Feral
	id = "pikachu"
	simple_icon_state = "pikachu"
	simple_icon_state_dead = "pikachu_d"
	simple_icon_state_rest = "pikachu_rest"
	ordering = 25
	simple_icon = 'modular_coyote/icons/mob/pmon/pikachu.dmi'
	sort_key = "Pikachu1"

/datum/species/feral/pokemon/pikachu/female
	name = "Pikachu (Female)"
	id = "fpikachu"
	simple_icon_state = "fpikachu"
	simple_icon_state_dead = "fpikachu_d"
	simple_icon_state_rest = "fpikachu_rest"
	sort_key = "Pikachu1a"

/datum/species/feral/pokemon/pikachu/raichu
	name = "Raichu" // Feral
	id = "raichu"
	simple_icon_state = "raichu"
	simple_icon_state_dead = "raichu_d"
	simple_icon_state_rest = "raichu_rest"
	ordering = 26
	simple_icon = 'modular_coyote/icons/mob/pmon/raichu.dmi'
	sort_key = "Pikachu2"

/datum/species/feral/pokemon/pikachu/raichu/female
	name = "Raichu (Female)"
	id = "fraichu"
	simple_icon_state = "fraichu"
	simple_icon_state_dead = "fraichu_d"
	simple_icon_state_rest = "fraichu_rest"
	sort_key = "Pikachu2a"

/datum/species/feral/pokemon/pikachu/alolanraichu
	name = "Alolan Raichu" // Feral
	id = "alolanraichu"
	simple_icon_state = "alolanraichu"
	simple_icon_state_dead = "alolanraichu_d"
	simple_icon_state_rest = "alolanraichu_rest"
	// Female Alolan Raichu: has no states; missing falolanraichu, falolanraichu_d, and falolanraichu_rest.
	ordering = 27
	simple_icon = 'modular_coyote/icons/mob/pmon/raichu.dmi'
	sort_key = "Pikachu3"

/datum/species/feral/pokemon/ponyta
	name = "Ponyta" // Feral
	id = "ponyta"
	simple_icon_state = "ponyta"
	simple_icon_state_dead = "ponyta_d"
	simple_icon_state_rest = "ponyta_rest"
	ordering = 77

// // --- PURRLOIN FOLDER --- //
// /datum/species/feral/pokemon/purrloin
// 	name = "Purrloin" // Feral
// 	id = "purrloinFolder"
// 	sub_category = /datum/species/feral/pokemon/purrloin
// 	default_species = /datum/species/feral/pokemon/purrloin/purrloin
// 	ordering = 509

/datum/species/feral/pokemon/purrloin
	name = "Purrloin" // Feral
	id = "purrloin"
	simple_icon_state = "purrloin"
	simple_icon_state_dead = "purrloin_d"
	simple_icon_state_rest = "purrloin_rest"
	ordering = 509
	sort_key = "Purrloin1"

/datum/species/feral/pokemon/purrloin/liepard
	name = "Liepard" // Feral
	id = "liepard"
	simple_icon_state = "liepard"
	simple_icon_state_dead = "liepard_d"
	simple_icon_state_rest = "liepard_rest"
	ordering = 510
	sort_key = "Purrloin2"

/datum/species/feral/pokemon/rattata
	name = "Rattata" // Feral
	id = "rattata"
	simple_icon_state = "rattata"
	simple_icon_state_dead = "rattata_d"
	simple_icon_state_rest = "rattata_rest"
	ordering = 19
	sort_key = "Rattata1"

/datum/species/feral/pokemon/rattata/raticate
	name = "Raticate" // Feral
	id = "raticate"
	simple_icon_state = "raticate"
	simple_icon_state_dead = "raticate_d"
	simple_icon_state_rest = "raticate_rest"
	ordering = 20
	sort_key = "Rattata2"

/datum/species/feral/pokemon/rayquaza
	name = "Rayquaza" // Feral
	id = "rayquaza"
	simple_icon_state = "rayquaza"
	simple_icon_state_dead = "rayquaza_d"
	simple_icon_state_rest = "rayquaza_rest"
	ordering = 384
	simple_icon = 'modular_coyote/icons/mob/pokemon96.dmi'
	icon_width = 96

/datum/species/feral/pokemon/salazzle
	name = "Salazzle" // Feral
	id = "salazzle"
	simple_icon_state = "salazzle"
	simple_icon_state_dead = "salazzle_d"
	simple_icon_state_rest = "salazzle_rest"
	ordering = 758
	simple_icon = 'modular_coyote/icons/mob/pmon/salazzle.dmi'

/datum/species/feral/pokemon/skuntank
	name = "Skuntank" // Feral
	id = "skuntank"
	simple_icon_state = "skuntank"
	simple_icon_state_dead = "skuntank_d"
	simple_icon_state_rest = "skuntank_rest"
	ordering = 435

/datum/species/feral/pokemon/snivy
	name = "Snivy" // Feral
	id = "snivy"
	simple_icon_state = "snivy"
	simple_icon_state_dead = "snivy_d"
	simple_icon_state_rest = "snivy_rest"
	ordering = 495

/datum/species/feral/pokemon/snorlax
	name = "Snorlax" // Feral
	id = "snorlax"
	simple_icon_state = "snorlax"
	simple_icon_state_dead = "snorlax_d"
	simple_icon_state_rest = "snorlax_rest"
	ordering = 143

/datum/species/feral/pokemon/sprigatito
	name = "Sprigatito" // Feral
	id = "sprigatito"
	simple_icon_state = "sprigatito"
	simple_icon_state_dead = "sprigatito_d"
	simple_icon_state_rest = "sprigatito_rest"
	ordering = 909
	sort_key = "Sprigatito1"

/datum/species/feral/pokemon/sprigatito/floragato
	name = "Floragato"
	id = "floragato"
	rotate_on_lying = TRUE
	simple_icon = 'modular_coyote/icons/mob/floragato.dmi'
	simple_icon_state = "stand"
	simple_icon_state_dead = "dead"
	simple_icon_state_rest = "stand"
	ordering = 910
	simple_icon_pixel_x = -9
	simple_icon_pixel_y = -38
	sort_key = "Sprigatito2"

/datum/species/feral/pokemon/sprigatito/floragato2
	name = "Floragato (flop)"
	id = "floragato2"
	rotate_on_lying = TRUE
	simple_icon = 'modular_coyote/icons/mob/floragato.dmi'
	simple_icon_state = "stand"
	simple_icon_state_dead = "dead"
	simple_icon_state_rest = "sleep"
	ordering = 910
	simple_icon_pixel_x = -9
	simple_icon_pixel_y = -38
	sort_key = "Sprigatito3"

/datum/species/feral/pokemon/sprigatito/floragato/meowscarada
	name = "Meowscarada"
	id = "meowscarada"
	rotate_on_lying = TRUE
	simple_icon = 'modular_coyote/icons/mob/meowscarada.dmi'
	simple_icon_state = "stand"
	simple_icon_state_dead = "dead"
	simple_icon_state_rest = "stand"
	ordering = 911
	simple_icon_pixel_x = -13
	simple_icon_pixel_y = -46
	sort_key = "Sprigatito4"

/datum/species/feral/pokemon/sprigatito/floragato/meowscarada2
	name = "Meowscarada (flop)"
	id = "meowscarada2"
	rotate_on_lying = TRUE
	simple_icon = 'modular_coyote/icons/mob/meowscarada.dmi'
	simple_icon_state = "stand"
	simple_icon_state_dead = "dead"
	simple_icon_state_rest = "sleep"
	ordering = 911
	simple_icon_pixel_x = -13
	simple_icon_pixel_y = -46
	sort_key = "Sprigatito5"

/datum/species/feral/pokemon/tentacruel
	name = "Tentacruel" // Feral
	id = "tentacruel"
	simple_icon_state = "tentacruel"
	simple_icon_state_dead = "tentacruel_d"
	simple_icon_state_rest = "tentacruel_rest"
	ordering = 73

/datum/species/feral/pokemon/thievul
	name = "Thievul" // Feral
	id = "thievul"
	simple_icon_state = "thievul"
	simple_icon_state_dead = "thievul_d"
	simple_icon_state_rest = "thievul_rest"
	ordering = 828

/datum/species/feral/pokemon/zigzagoon
	name = "Zigzagoon" // Feral
	id = "zigzagoon"
	simple_icon_state = "zigzagoon"
	simple_icon_state_dead = "zigzagoon_d"
	simple_icon_state_rest = "zigzagoon_rest"
	ordering = 263

// // --- ZORUA FOLDER --- //
// /datum/species/feral/pokemon/zorua
// 	name = "Zorua" // Feral
// 	id = "zoruaFolder"
// 	sub_category = /datum/species/feral/pokemon/zorua
// 	default_species = /datum/species/feral/pokemon/zorua/zorua
// 	ordering = 570

/datum/species/feral/pokemon/zorua
	name = "Zorua" // Feral
	id = "zorua"
	simple_icon_state = "zorua"
	simple_icon_state_dead = "zorua_d"
	simple_icon_state_rest = "zorua_rest"
	ordering = 570
	sort_key = "Zorua1"

/datum/species/feral/pokemon/zorua/zorua_hisuian
	name = "Hisuian Zorua" // Feral
	id = "zorua_hisuian"
	simple_icon_state = "zorua_hisuian"
	simple_icon_state_dead = "zorua_hisuian_d"
	simple_icon_state_rest = "zorua_hisuian_rest"
	ordering = 571
	sort_key = "Zorua2"

/datum/species/feral/pokemon/zorua/zoroark
	name = "Zoroark" // Feral
	id = "zoroark"
	simple_icon_state = "zoroark"
	simple_icon_state_dead = "zoroark_d"
	simple_icon_state_rest = "zoroark_rest"
	ordering = 572
	sort_key = "Zorua3"

/datum/species/feral/pokemon/zubat
	name = "Zubat" // Feral
	id = "zubat"
	simple_icon_state = "zubat"
	simple_icon_state_dead = "zubat_d"
	simple_icon_state_rest = "zubat_rest"
	ordering = 41

// woke creatures

/datum/species/feral/awakened
	name = "Critters" // Feral
	id = "critters_category"
	simple_icon_state_dead = "critters_category_d"
	simple_icon_state_rest = "critters_category_rest"
	simple_icon = 'modular_coyote/icons/mob/vore64x32.dmi'
	roundstart = TRUE // this is a category, so it wont actually be selectable
	icon_width = 64
	ordering = 21 // under the normal species, above the ones i dont like
	category = "critters" // propagation!
	category_master = /datum/species/feral/awakened
	default_species = /datum/species/feral/awakened/scrotie

/datum/species/feral/awakened/scrotie
	name = "Scrotie" // Feral
	id = "scrotie"
	simple_icon_state = "scrotie"
	simple_icon_state_dead = "scrotie_d"
	simple_icon_state_rest = "scrotie_rest"

/datum/species/feral/awakened/otie
	name = "Otie" // Feral
	id = "otie"
	simple_icon_state = "otie"
	simple_icon_state_dead = "otie_d"
	simple_icon_state_rest = "otie_rest"

/datum/species/feral/awakened/hotie
	name = "Otie (flop)" // Feral
	id = "hotiec"
	simple_icon_state = "hotiec"
	simple_icon_state_dead = "hotiec_d"
	simple_icon_state_rest = "hotiec_rest"

/datum/species/feral/awakened/photie
	name = "Photie" // Feral
	id = "photie"
	simple_icon_state = "photie"
	simple_icon_state_dead = "photie_d"
	simple_icon_state_rest = "photie_rest"

/datum/species/feral/awakened/secphotie
	name = "Secphotie" // Feral
	id = "secphotie"
	simple_icon_state = "secphotie"
	simple_icon_state_dead = "secphotie_d"
	simple_icon_state_rest = "secphotie_rest"

/datum/species/feral/awakened/badboi
	name = "Scruphund" // Feral
	id = "badboi"
	simple_icon_state = "badboi"
	simple_icon_state_dead = "badboi_d"
	simple_icon_state_rest = "badboi_rest"

/datum/species/feral/awakened/rous
	name = "Rous" // Feral
	id = "rous"
	simple_icon_state = "rous"
	simple_icon_state_dead = "rous_d"
	simple_icon_state_rest = "rous_rest"

/datum/species/feral/awakened/sechotie
	name = "Security Otie" // Feral
	id = "sech_otie"
	simple_icon_state = "sech_otie"
	simple_icon_state_dead = "sech_otie_d"
	simple_icon_state_rest = "sech_otie_rest"

/datum/species/feral/awakened/fatotie
	name = "Fat Otie" // Feral
	id = "fat_otie"
	simple_icon_state = "fat_otie"
	simple_icon_state_dead = "fat_otie_d"
	simple_icon_state_rest = "fat_otie_rest"

/datum/species/feral/awakened/fsotie
	name = "Fat Security Otie" // Feral
	id = "fsotie"
	simple_icon_state = "fsotie"
	simple_icon_state_dead = "fsotie_d"
	simple_icon_state_rest = "fsotie_rest"

/datum/species/feral/awakened/armoreddirewolf
	name = "Direwolf" // Feral
	id = "armored_direwolf"
	simple_icon_state = "armored_direwolf"
	simple_icon_state_dead = "armored_direwolf_d"
	simple_icon_state_rest = "armored_direwolf_rest"

/datum/species/feral/awakened/andrews
	name = "Hyotie" // Feral
	id = "andrews"
	simple_icon_state = "andrews"
	simple_icon_state_dead = "andrews_d"
	simple_icon_state_rest = "andrews_rest"

/datum/species/feral/awakened/rykka
	name = "Rykian Otie" // Feral
	id = "rykka"
	simple_icon_state = "rykka"
	simple_icon_state_dead = "rykka_d"
	simple_icon_state_rest = "rykka_rest"

/datum/species/feral/awakened/hscrotie
	name = "Scrotie (flop)" // Feral
	id = "h_scrotie"
	simple_icon_state = "h_scrotie"
	simple_icon_state_dead = "h_scrotie_d"
	simple_icon_state_rest = "h_scrotie_rest"

/datum/species/feral/awakened/otie
	name = "Otie" // Feral
	id = "otie"
	simple_icon_state = "otie"
	simple_icon_state_dead = "otie_d"
	simple_icon_state_rest = "otie_rest"

/datum/species/feral/awakened/secscrotie
	name = "Security Scrotie" // Feral
	id = "s_scrotie"
	simple_icon_state = "s_scrotie"
	simple_icon_state_dead = "s_scrotie_d"
	simple_icon_state_rest = "s_scrotie_rest"

/datum/species/feral/awakened/fatscrotie
	name = "Fat Scrotie" // Feral
	id = "fat_scrotie"
	simple_icon_state = "fat_scrotie"
	simple_icon_state_dead = "fat_scrotie_d"
	simple_icon_state_rest = "fat_scrotie_rest"

/datum/species/feral/awakened/teacupscrotie
	name = "Tea Cup Scrotie" // Feral
	id = "cup_scrotie"
	simple_icon_state = "cup_scrotie"
	simple_icon_state_dead = "cup_scrotie_d"
	simple_icon_state_rest = "cup_scrotie_rest"

/datum/species/feral/awakened/teacupsecscrotie
	name = "Security Scrotie (Teacup)" // Feral
	id = "scup_scrotie"
	simple_icon_state = "scup_scrotie"
	simple_icon_state_dead = "scup_scrotie_d"
	simple_icon_state_rest = "scup_scrotie_rest"

/datum/species/feral/awakened/otiepede
	name = "Otiepede" // Feral
	id = "otiepede"
	simple_icon_state = "otiepede"
	simple_icon_state_dead = "otiepede_d"
	simple_icon_state_rest = "otiepede_rest"

/datum/species/feral/awakened/scrotiepede
	name = "Scrotiepede" // Feral
	id = "scrotiepede"
	simple_icon_state = "scrotiepede"
	simple_icon_state_dead = "scrotiepede_d"
	simple_icon_state_rest = "scrotiepede_rest"

/datum/species/feral/awakened/snotie
	name = "Snotie" // Feral
	id = "snotie"
	simple_icon_state = "snotie"
	simple_icon_state_dead = "snotie_d"
	simple_icon_state_rest = "snotie_rest"

/datum/species/feral/awakened/direwolf
	name = "Direwolf" // Feral
	id = "direwolf"
	simple_icon_state = "direwolf"
	simple_icon_state_dead = "direwolf_d"
	simple_icon_state_rest = "direwolf_rest"

/datum/species/feral/awakened/scrotschund
	name = "Scrotschund" // Feral //I do not ask for forgiveness. ~TK4206341
	id = "scrorcshund"
	simple_icon_state = "scrorcshund"
	simple_icon_state_dead = "scrorcshund_d"
	simple_icon_state_rest = "scrorcshund_rest"
