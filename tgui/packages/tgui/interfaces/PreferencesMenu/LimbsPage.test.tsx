import { beforeEach, describe, expect, it, spyOn } from 'bun:test';
import { fireEvent, render, screen } from '@testing-library/react';
import * as actions from 'tgui/events/act';
import { gameDataAtom, store } from 'tgui/events/store';
import {
  ColorPaletteBar,
  ColorPaletteProvider,
} from './CharacterPreferences/ColorPalette';
import { LimbsPage, Markings } from './LimbsPage';
import type { Limb } from './types';

const limb: Limb = {
  slot: 'head',
  name: 'Head',
  can_augment: true,
  chosen_aug: 'None',
  chosen_style: 'None',
  aug_choices: {},
  costs: {},
  markings: {
    marking_choices: ['First', 'Second'],
    markings_list: [
      {
        name: 'First',
        marking_id: 'head_1',
        color: '#123456',
        emissive: false,
      },
      {
        name: 'Second',
        marking_id: 'head_2',
        color: '#654321',
        emissive: true,
      },
    ],
  },
};

beforeEach(() => {
  store.set(gameDataAtom, {
    character_preferences: {
      character_basics: {
        mutant_colors_color: ['#112233', '#445566', '#778899'],
      },
      manually_rendered_features: { character_color_palette: [] },
    },
  });
});

describe('markings editor', () => {
  it('moves markings and copies or pastes their color', () => {
    const sendAct = spyOn(actions, 'sendAct');
    const { unmount } = render(
      <ColorPaletteProvider>
        <ColorPaletteBar />
        <Markings limb={limb} />
      </ColorPaletteProvider>,
    );
    fireEvent.click(screen.getAllByLabelText('Move marking up')[0]);
    expect(sendAct).not.toHaveBeenCalled();
    fireEvent.click(screen.getAllByLabelText('Move marking up')[1]);
    expect(sendAct).toHaveBeenLastCalledWith('move_marking', {
      limb_slot: 'head',
      marking_id: 'head_2',
      direction: -1,
    });
    fireEvent.click(
      screen.getAllByLabelText('Copy marking color to palette')[0],
    );
    expect(sendAct).toHaveBeenLastCalledWith('copy_character_palette_color', {
      color: '#123456',
    });
    fireEvent.click(
      screen.getAllByLabelText('Paste palette color to marking')[1],
    );
    expect(sendAct).toHaveBeenLastCalledWith('color_marking', {
      limb_slot: 'head',
      marking_id: 'head_2',
      color: '#123456',
    });
    fireEvent.click(screen.getAllByLabelText('Change marking color')[0]);
    expect(sendAct).toHaveBeenLastCalledWith('color_marking', {
      limb_slot: 'head',
      marking_id: 'head_1',
    });
    sendAct.mockRestore();
    unmount();
  });

  it('switches between organs and augmentations without moving the tab buttons', () => {
    store.set(gameDataAtom, {
      character_preferences: {
        character_basics: {
          mutant_colors_color: ['#112233', '#445566', '#778899'],
        },
        manually_rendered_features: { character_color_palette: [] },
      },
      limbs_data: [limb],
      organs_data: [
        {
          slot: 'heart',
          name: 'Heart',
          chosen_organ: 'Default',
          organ_choices: { default: 'Default' },
          costs: { Default: 0 },
        },
      ],
      marking_presets: [],
      robotic_styles: ['None'],
      quirks_balance: 0,
      character_preview_view: 'test',
    });
    const { unmount } = render(
      <ColorPaletteProvider>
        <LimbsPage />
      </ColorPaletteProvider>,
    );
    expect(screen.getByText('Heart:')).toBeDefined();
    fireEvent.click(
      screen.getByText('Augmentations', { selector: '.Button__content' }),
    );
    expect(screen.queryByText('Heart:')).toBeNull();
    expect(screen.getByText('Augmentation:')).toBeDefined();
    fireEvent.click(
      screen.getByText('Organs', { selector: '.Button__content' }),
    );
    expect(screen.getByText('Heart:')).toBeDefined();
    unmount();
  });
});
