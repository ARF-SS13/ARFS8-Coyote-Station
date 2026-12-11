//Coyote UI functions pulled from CB/CBT

/atom/movable/screen/posebutton
	name = "Set Pose"
	icon = 'icons/hud/screen_gen.dmi'
	icon_state = "pose"
	screen_loc = "EAST-1:28,SOUTH+2:35"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/posebutton/Click()
	if(isliving(usr))
		var/mob/living/user = usr
		user.set_temporary_flavor()

/atom/movable/screen/rolltry
	name = "Try to do Something!"
	desc = "Rolls for whether or not you succeed at doing something! Doing what? You decide!"
	icon = 'icons/obj/toys/dice.dmi'
	icon_state = "d8"
	screen_loc = "EAST-1:28,SOUTH+2:2"
	mouse_over_pointer = MOUSE_HAND_POINTER

/atom/movable/screen/rolltry/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	update_icon()

/atom/movable/screen/rolltry/Click()
	if(isliving(usr))
		var/mob/living/user = usr
		user.emote("try")
		update_icon()

/atom/movable/screen/rolltry/update_overlays()
	. = ..()
	. += "[icon_state]-[rand(1,8)]"
