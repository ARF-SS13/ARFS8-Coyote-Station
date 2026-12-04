import { describe, expect, it } from 'bun:test';
import {
  categorizePreferences,
  orderedPreferenceEntries,
  PrefGroup,
  PrefPage,
  preferencePageIds,
  preferencePages,
} from './preferenceCategories';

describe('character preference pages', () => {
  const sources = {
    character_basics: {
      height_scaling: 1.2,
      horns_toggle: false,
      feature_horns: 'curved',
      flavor_text_nsfw: 'description',
      character_ad: 'hidden',
      unmapped_body: 1,
    },
    secondary_features: { hair_gradient: 'fade', quad_eyes: true },
    non_contextual: {
      age: 30,
      random_body: 0,
      erp_lust_tolerance_pref: 1,
      erp_sexual_potency_pref: 2,
      unmapped_lore: '',
    },
    ooc_preferences: { blooper_choice: 'voice', unmapped_ooc: false },
    silicon_preferences: { silicon_flavor_text: 'silicon' },
    game_preferences: {
      pda_theme: 'classic',
      age: 99,
      unrelated_game_setting: true,
    },
  };

  it('moves preferences and their related controls to the specified sections', () => {
    const result = categorizePreferences(sources);
    expect(result[PrefPage.Core]).toEqual({ height_scaling: 1.2 });
    expect(result[PrefPage.Standard]).toEqual({
      horns_toggle: false,
      feature_horns: 'curved',
      hair_gradient: 'fade',
    });
    expect(result[PrefPage.Exotic]).toEqual({ quad_eyes: true });
    expect(result[PrefPage.Information]).toEqual({
      flavor_text_nsfw: 'description',
      age: 30,
    });
    expect(result[PrefPage.Sound]).toEqual({
      blooper_choice: 'voice',
      pda_theme: 'classic',
    });
    expect(result[PrefPage.OOC]).toEqual({
      random_body: 0,
      unmapped_ooc: false,
    });
  });

  it('keeps unspecified character preferences accessible and hides only requested IDs', () => {
    const result = categorizePreferences(sources);
    expect(result[PrefPage.OtherBody]).toEqual({ unmapped_body: 1 });
    expect(result[PrefPage.OtherInformation]).toEqual({ unmapped_lore: '' });
    expect(result[PrefPage.Silicon]).toEqual({
      silicon_flavor_text: 'silicon',
    });
    const ids = Object.values(result).flatMap(Object.keys);
    expect(ids).not.toContain('character_ad');
    expect(ids).not.toContain('erp_lust_tolerance_pref');
    expect(ids).not.toContain('erp_sexual_potency_pref');
    expect(ids).not.toContain('unrelated_game_setting');
    expect(ids).not.toContain('feature_taur');
    expect(sources.character_basics.character_ad).toBe('hidden');
  });

  it('reflects newly available and unavailable species-dependent preferences', () => {
    const disabled = categorizePreferences(sources);
    expect(disabled[PrefPage.Exotic]).not.toHaveProperty('feature_taur');
    const enabled = categorizePreferences({
      ...sources,
      character_basics: {
        ...sources.character_basics,
        feature_taur: 'naga',
      },
    });
    expect(enabled[PrefPage.Exotic].feature_taur).toBe('naga');
    expect(categorizePreferences(sources)[PrefPage.Exotic]).not.toHaveProperty(
      'feature_taur',
    );
  });

  it('retains the configured ordering and alphabetical fallback ordering', () => {
    const entries: [string, unknown][] = [
      ['other_a', 1],
      ['other_b', 2],
      ['body_type', 3],
      ['height_scaling', 4],
    ];
    expect(
      orderedPreferenceEntries(entries, PrefPage.Core).map(([id]) => id),
    ).toEqual(['height_scaling', 'body_type', 'other_a', 'other_b']);
  });

  it('assigns every configured preference and page only once', () => {
    const pages = Object.values(preferencePages)
      .flat()
      .map(({ page }) => page);
    const ids = Object.values(preferencePageIds).flat();
    expect(new Set(pages).size).toBe(pages.length);
    expect(new Set(ids).size).toBe(ids.length);
    expect(preferencePages[PrefGroup.Body][0].page).toBe(PrefPage.Core);
    expect(preferencePages[PrefGroup.Embellishments][0].page).toBe(
      PrefPage.Sound,
    );
  });
});
