export enum PrefGroup {
  Body,
  Embellishments,
}

export enum PrefPage {
  Core,
  Standard,
  Exotic,
  Genitals,
  OtherBody,
  Sound,
  Art,
  Information,
  EroticInformation,
  OOC,
  Silicon,
  OtherInformation,
}

export const preferencePages: Record<
  PrefGroup,
  { page: PrefPage; name: string }[]
> = {
  [PrefGroup.Body]: [
    { page: PrefPage.Core, name: 'Core Design' },
    { page: PrefPage.Standard, name: 'Standard Body Parts' },
    { page: PrefPage.Exotic, name: 'Exotic Body Parts' },
    { page: PrefPage.Genitals, name: 'Genital Selection' },
    // { page: PrefPage.OtherBody, name: 'Other Body' },
  ],
  [PrefGroup.Embellishments]: [
    { page: PrefPage.Sound, name: 'Sound Design' },
    { page: PrefPage.Art, name: 'Art Design' },
    { page: PrefPage.Information, name: 'Information Design' },
    { page: PrefPage.EroticInformation, name: 'Erotic Textual Information' },
    { page: PrefPage.OOC, name: 'OOC Preferences' },
    { page: PrefPage.Silicon, name: 'Silicon Preferences' },
    // { page: PrefPage.OtherInformation, name: 'Other Information' },
  ],
};

// Preference IDs are listed in display order. Add an ID here to override its
// backend category; only preferences sent by the server can be displayed.
export const preferencePageIds: Partial<Record<PrefPage, readonly string[]>> = {
  [PrefPage.Core]: [
    'height_scaling',
    'body_size',
    'body_width',
    // 'body_scale_link',
    // 'body_scale_ratio',
    'body_type',
    'display_gender',
  ],
  [PrefPage.Standard]: [
    'mutant_colors_color',
    'skin_tone',
    'allow_mismatched_hair_color_toggle',
    'feature_hair_opacity_toggle',
    'feature_hair_opacity',
    'hair_gradient',
    'hair_gradient_color',
    'hair_gradient_2',
    'hair_gradient_color_2',
    'facial_hair_gradient',
    'facial_hair_gradient_color',
    'digitigrade_legs',
    'horns_toggle',
    'feature_horns',
    'horns_color',
    'horns_emissive',
    'ears_toggle',
    'feature_ears',
    'ears_color',
    'ears_emissive',
    'feature_cat_ears',
    'eye_color',
    'eyes_opacity',
    'eye_emissives',
    'moth_antennae_toggle',
    'feature_moth_antennae',
    'moth_antennae_color',
    'moth_antennae_emissive',
    'snout_toggle',
    'feature_snout',
    'snout_color',
    'snout_emissive',
    'fluff_toggle',
    'feature_fluff',
    'fluff_color',
    'fluff_emissive',
    'frills_toggle',
    'feature_frills',
    'frills_color',
    'frills_emissive',
    'wings_toggle',
    'feature_wings',
    'wings_color',
    'wings_emissive',
    'tail_toggle',
    'feature_tail',
    'tail_color',
    'tail_emissive',
    'feature_cat_tail',
    'feature_monkey_tail',
    'feature_lizard_tail',
  ],
  [PrefPage.Exotic]: [
    'custom_blood_color',
    'blood_color',
    'allow_emissives_toggle',
    'scaled_appearance',
    'limb_alpha_per_limb',
    'limb_alpha_head',
    'limb_alpha_chest',
    'limb_alpha_l_arm',
    'limb_alpha_r_arm',
    'limb_alpha_l_leg',
    'limb_alpha_r_leg',
    'taur_toggle',
    'feature_taur',
    'taur_color',
    'taur_emissive',
    'naga_sole',
    'synthetic_taur',
    'ipc_antenna_toggle',
    'feature_ipc_antenna',
    'ipc_antenna_color',
    'ipc_antenna_emissive',
    'xenohead_toggle',
    'feature_xenohead',
    'xenohead_color',
    'xenohead_emissive',
    'xenodorsal_toggle',
    'feature_xenodorsal',
    'xenodorsal_color',
    'xenodorsal_emissive',
    'skrell_hair_toggle',
    'feature_skrell_hair',
    'skrell_hair_color',
    'skrell_hair_emissive',
    'caps_toggle',
    'feature_caps',
    'caps_color',
    'caps_emissive',
    'mandibles_toggle',
    'feature_mandibles',
    'mandibles_color',
    'spinneret_toggle',
    'feature_spinneret',
    'spinneret_color',
    'quad_eyes',
    'quad_eyes_offset',
    'quad_eyes_offset_width',
    'arachnid_legs_toggle',
    'feature_arachnid_legs',
    'arachnid_legs_color',
    'spines_toggle',
    'feature_spines',
    'spines_color',
    'spines_emissive',
    'feature_lizard_spines',
  ],
  [PrefPage.Genitals]: [
    'allow_genitals_toggle',
    'feature_anus',
    'anus_skin_tone',
    'anus_skin_color',
    'anus_color',
    'anus_emissive',
    'feature_belly',
    'belly_size',
    'belly_skin_tone',
    'belly_skin_color',
    'belly_color',
    'belly_emissive',
    'feature_breasts',
    'breasts_size',
    'breasts_skin_tone',
    'breasts_skin_color',
    'breasts_color',
    'breasts_emissive',
    'breasts_lactation_toggle',
    'feature_butt',
    'butt_size',
    'butt_skin_tone',
    'butt_skin_color',
    'butt_color',
    'butt_emissive',
    'feature_penis',
    'penis_length',
    'penis_girth',
    'penis_sheath',
    'penis_skin_tone',
    'penis_skin_color',
    'penis_color',
    'penis_emissive',
    'penis_taur_mode_toggle',
    'feature_testicles',
    'balls_size',
    'testicles_skin_tone',
    'testicles_skin_color',
    'testicles_color',
    'testicles_emissive',
    'feature_vagina',
    'vagina_skin_tone',
    'vagina_skin_color',
    'vagina_color',
    'vagina_emissive',
    'feature_womb',
  ],
  [PrefPage.Sound]: [
    'blooper_choice',
    'blooper_pitch',
    'blooper_pitch_range',
    'blooper_speed',
    'character_scream',
    'character_laugh',
    'footstep_sound',
    'ic_chat_color',
    'pda_ringtone',
    'pda_theme',
  ],
  [PrefPage.Art]: ['art_ref', 'art_ref_nsfw', 'headshot', 'headshot_nsfw'],
  [PrefPage.Information]: [
    'chrono_age',
    'age',
    'custom_species_lore',
    'custom_species',
    'flavor_text',
    'flavor_text_nsfw',
    'the_actual_rumors',
    'general_record',
    'medical_record',
    'security_record',
  ],
  [PrefPage.EroticInformation]: [
    'ooc_notes',
    'low_arousal_text',
    'medium_arousal_text',
    'high_arousal_text',
    'custom_smell',
    'custom_taste',
    'show_flavor_text_nsfw',
    'attraction',
    'erp_status_pref_hypnosis',
    'erp_status_pref_mechanics',
    'erp_status_pref_nc',
    'erp_status_pref',
    'erp_status_pref_v',
  ],
  [PrefPage.OOC]: [
    'loadout_override_preference',
    'persistent_scars',
    'random_body',
    'prefered_security_department',
    'uplink_loc',
    'be_round_removed',
    'knots_partners_pref',
    'erp_status_pref_extm',
  ],
};

const hiddenPreferenceIds = new Set([
  'allow_mismatched_parts_toggle',
  'character_ad',
  'erp_lust_tolerance_pref',
  'erp_sexual_potency_pref',
]);

type PreferenceSources = {
  character_basics: Record<string, unknown>;
  secondary_features: Record<string, unknown>;
  non_contextual: Record<string, unknown>;
  ooc_preferences: Record<string, unknown>;
  silicon_preferences: Record<string, unknown>;
  game_preferences: Record<string, unknown>;
};

export type CategorizedPreferences = Record<PrefPage, Record<string, unknown>>;

export function categorizePreferences(
  sources: PreferenceSources,
): CategorizedPreferences {
  // Include every page, even ones without a tab, so fallbacks never crash.
  const result = Object.fromEntries(
    Object.values(PrefPage)
      .filter((page): page is PrefPage => typeof page === 'number')
      .map((page) => [page, {}]),
  ) as CategorizedPreferences;
  const overrides = new Map<string, PrefPage>();
  for (const { page } of Object.values(preferencePages).flat()) {
    for (const id of preferencePageIds[page] ?? []) {
      overrides.set(id, page);
    }
  }

  const addPreferences = (
    preferences: Record<string, unknown>,
    fallback: PrefPage,
  ) => {
    for (const [id, value] of Object.entries(preferences)) {
      if (!hiddenPreferenceIds.has(id)) {
        result[overrides.get(id) ?? fallback][id] = value;
      }
    }
  };

  addPreferences(sources.character_basics, PrefPage.OtherBody);
  addPreferences(sources.secondary_features, PrefPage.OtherBody);
  addPreferences(sources.non_contextual, PrefPage.OtherInformation);
  addPreferences(sources.ooc_preferences, PrefPage.OOC);
  addPreferences(sources.silicon_preferences, PrefPage.Silicon);

  // Only explicitly assigned game preferences belong in the character editor.
  for (const [id, value] of Object.entries(sources.game_preferences)) {
    const page = overrides.get(id);
    if (page !== undefined && !Object.hasOwn(result[page], id)) {
      result[page][id] = value;
    }
  }

  return result;
}

export function orderedPreferenceEntries(
  preferences: [string, unknown][],
  page: PrefPage,
): [string, unknown][] {
  const order = preferencePageIds[page] ?? [];
  const positions = new Map(order.map((id, index) => [id, index]));
  return preferences.sort(([a], [b]) => {
    const aPosition = positions.get(a);
    const bPosition = positions.get(b);
    if (aPosition !== undefined || bPosition !== undefined) {
      return (aPosition ?? order.length) - (bPosition ?? order.length);
    }
    return 0;
  });
}
