
/atom/movable/screen/shats_toggle
	name = "consent indicator"
	icon = 'modular_coyote/icons/consent_intent.dmi'
	icon_state = "con_int-holder"
	screen_loc = "EAST-5:21,SOUTH+1:5"
	var/hovered_thing = null

/atom/movable/screen/shats_toggle/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	update_icon()

/atom/movable/screen/shats_toggle/Click(location, control, params)
	var/mob/user = hud.mymob
	if(!user)
		return
	var/clicked_intent = decode_pixel_moused(params)
	if(clicked_intent)
		user.set_consent_intent(clicked_intent)
	update_icon()

/atom/movable/screen/shats_toggle/proc/decode_pixel_moused(params)
	var/list/modifiers = params2list(params)
	var/_x = text2num(modifiers["icon-x"])
	var/_y = text2num(modifiers["icon-y"])
	if(_x < 21)
		return null
	switch(_y)
		if(1 to 8)
			return CONSENT_INTENT_RED
		if(9 to 15)
			return CONSENT_INTENT_ORANGE
		if(16 to 22)
			return CONSENT_INTENT_GREEN
		if(23 to 29)
			return CONSENT_INTENT_BLUE
		else
			return null

/atom/movable/screen/shats_toggle/update_overlays()
	. = ..()
	var/mob/living/owner = hud?.mymob
	if(!owner)
		return
	for(var/coler in CONSENT_INTENTS)
		var/overlay_name = "con_int-[coler]"
		if(owner.consent_intent != coler)
			overlay_name += "-unselected"
		. += mutable_appearance(icon, overlay_name, layer + 1)
		// hoverstuff!
		if(coler == hovered_thing)
			. += mutable_appearance(icon, "hover-[coler]", layer + 2)

/atom/movable/screen/shats_toggle/MouseEntered(location, control, params)
	. = ..()
	MouseMove(location, control, params)

/atom/movable/screen/shats_toggle/MouseExited(location, control, params)
	var/was_hovering = hovered_thing
	hovered_thing = null
	update_tooltip()
	if(was_hovering)
		update_overlays()

/atom/movable/screen/shats_toggle/MouseMove(location, control, params)
	var/now_hovering = decode_pixel_moused(params)

	hovered_thing = now_hovering
	update_tooltip(location, control, params)
	update_overlays()

/atom/movable/screen/shats_toggle/proc/update_tooltip(location, control, params)
	if(!hovered_thing)
		closeToolTip(usr)
		return
	var/tooltip_title = ""
	var/tooltip_text = ""
	switch(hovered_thing)
		if(CONSENT_INTENT_RED)
			tooltip_title = "Set Consent Intent to Red"
			tooltip_text = "Shows others that you don't consent to any physical interactions or erotic activities.\n\n\n\n"
		if(CONSENT_INTENT_ORANGE)
			tooltip_title = "Set Consent Intent to Orange"
			tooltip_text = "Shows others that you're open to physical interaction or erotic activies, but to ask first before engaging.\n\n\n\n"
		if(CONSENT_INTENT_GREEN)
			tooltip_title = "Set Consent Intent to Green"
			tooltip_text = "Shows others that you're open to physical interaction, though you still want to be asked for any erotic things!\n\n\n\n"
		if(CONSENT_INTENT_BLUE)
			tooltip_title = "Set Consent Intent to Blue"
			tooltip_text = "Shows others that you're open to anything, horny or otherwise!\n\n\n\n"
	openToolTip(usr, src, params, title = tooltip_title, content = tooltip_text)


