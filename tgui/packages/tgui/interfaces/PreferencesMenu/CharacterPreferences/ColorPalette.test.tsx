import { beforeEach, describe, expect, it, mock, spyOn } from 'bun:test';
import { act, fireEvent, render, screen } from '@testing-library/react';
import type { ReactNode } from 'react';
import * as actions from 'tgui/events/act';
import { gameDataAtom, store } from 'tgui/events/store';
import {
  FeatureColorInput,
  FeatureTriColorInput,
} from '../preferences/features/base';
import { ColorPaletteBar, ColorPaletteProvider } from './ColorPalette';

function TestPalette({ children }: { children: ReactNode }) {
  return (
    <ColorPaletteProvider>
      <ColorPaletteBar />
      {children}
    </ColorPaletteProvider>
  );
}

const characterPreferences = {
  character_basics: { mutant_colors_color: ['#112233', '#445566', '#778899'] },
  manually_rendered_features: { character_color_palette: ['#ABCDEF'] },
};

beforeEach(() => {
  store.set(gameDataAtom, { character_preferences: characterPreferences });
});

describe('character color palette', () => {
  it('selects a character color and pastes it into one color channel', () => {
    const handleSetValue = mock();
    const { unmount } = render(
      <TestPalette>
        <FeatureTriColorInput
          featureId="wings_color"
          value={['#000000', '#000001', '#000002']}
          handleSetValue={handleSetValue}
          serverData={undefined}
          character_preferences={store.get(gameDataAtom).character_preferences}
        />
      </TestPalette>,
    );
    fireEvent.click(screen.getByLabelText('Character color 2: #445566'));
    fireEvent.click(
      screen.getAllByLabelText('Paste selected palette color')[2],
    );
    expect(handleSetValue).toHaveBeenLastCalledWith([
      '#000000',
      '#000001',
      '#445566',
    ]);
    unmount();
  });

  it('copies a single color, selects it, and pastes it into a feature', () => {
    const handleSetValue = mock();
    const sendAct = spyOn(actions, 'sendAct');
    const { unmount } = render(
      <TestPalette>
        <FeatureColorInput
          featureId="eye_color"
          value="#ABC123"
          handleSetValue={handleSetValue}
          serverData={undefined}
          character_preferences={store.get(gameDataAtom).character_preferences}
        />
      </TestPalette>,
    );
    fireEvent.click(screen.getByLabelText('Copy color to palette'));
    expect(sendAct).toHaveBeenCalledWith('copy_character_palette_color', {
      color: '#ABC123',
    });
    fireEvent.click(screen.getByLabelText('Paste selected palette color'));
    expect(handleSetValue).toHaveBeenLastCalledWith('#ABC123');
    sendAct.mockRestore();
    unmount();
  });

  it('removes the explicitly selected saved slot even when colors are duplicated', () => {
    const sendAct = spyOn(actions, 'sendAct');
    store.set(gameDataAtom, {
      character_preferences: {
        ...characterPreferences,
        manually_rendered_features: {
          character_color_palette: ['#ABCDEF', '#ABCDEF'],
        },
      },
    });
    const { unmount } = render(<TestPalette>Content</TestPalette>);
    fireEvent.click(screen.getByLabelText('Saved color 1: #ABCDEF'));
    fireEvent.click(screen.getByLabelText('Remove selected palette color'));
    expect(sendAct).toHaveBeenCalledWith('remove_character_palette_color', {
      index: 1,
    });
    sendAct.mockRestore();
    unmount();
  });

  it('opens the palette color picker when adding a color', () => {
    const sendAct = spyOn(actions, 'sendAct');
    const { unmount } = render(<TestPalette>Content</TestPalette>);
    fireEvent.click(screen.getByLabelText('Add a palette color'));
    expect(sendAct).toHaveBeenCalledWith('add_character_palette_color');
    sendAct.mockRestore();
    unmount();
  });

  it('edits the selected saved and character colors', () => {
    const sendAct = spyOn(actions, 'sendAct');
    const { unmount } = render(<TestPalette>Content</TestPalette>);
    fireEvent.click(screen.getByLabelText('Edit selected character color'));
    expect(sendAct).toHaveBeenLastCalledWith('set_tricolor_preference', {
      preference: 'mutant_colors_color',
      value: 1,
    });
    fireEvent.click(screen.getByLabelText('Saved color 1: #ABCDEF'));
    fireEvent.click(screen.getByLabelText('Edit selected palette color'));
    expect(sendAct).toHaveBeenLastCalledWith('edit_character_palette_color', {
      index: 1,
    });
    sendAct.mockRestore();
    unmount();
  });

  it('keeps a copied palette slot selected after editing it', () => {
    const handleSetValue = mock();
    const renderContents = () => (
      <TestPalette>
        <FeatureColorInput
          featureId="eye_color"
          value="#ABC123"
          handleSetValue={handleSetValue}
          serverData={undefined}
          character_preferences={store.get(gameDataAtom).character_preferences}
        />
      </TestPalette>
    );
    const { rerender, unmount } = render(renderContents());
    fireEvent.click(screen.getByLabelText('Copy color to palette'));
    act(() => {
      store.set(gameDataAtom, {
        character_preferences: {
          ...characterPreferences,
          manually_rendered_features: {
            character_color_palette: ['#ABCDEF', '#ABC123'],
          },
        },
      });
    });
    rerender(renderContents());
    fireEvent.click(screen.getByLabelText('Edit selected palette color'));
    act(() => {
      store.set(gameDataAtom, {
        character_preferences: {
          ...characterPreferences,
          manually_rendered_features: {
            character_color_palette: ['#ABCDEF', '#123456'],
          },
        },
      });
    });
    rerender(renderContents());
    fireEvent.click(screen.getByLabelText('Paste selected palette color'));
    expect(handleSetValue).toHaveBeenLastCalledWith('#123456');
    unmount();
  });

  it('requires confirmation before resetting a single color', () => {
    const handleSetValue = mock();
    const { unmount } = render(
      <TestPalette>
        <FeatureColorInput
          featureId="eye_color"
          value="#ABC123"
          handleSetValue={handleSetValue}
          serverData={undefined}
          character_preferences={store.get(gameDataAtom).character_preferences}
        />
      </TestPalette>,
    );
    fireEvent.click(screen.getByLabelText('Reset to first character color'));
    expect(handleSetValue).not.toHaveBeenCalled();
    fireEvent.click(screen.getByText('Reset?'));
    expect(handleSetValue).toHaveBeenLastCalledWith('#112233');
    unmount();
  });

  it('requires confirmation before resetting all feature colors', () => {
    const handleSetValue = mock();
    const { unmount } = render(
      <TestPalette>
        <FeatureTriColorInput
          featureId="wings_color"
          value={['#000000', '#000001', '#000002']}
          handleSetValue={handleSetValue}
          serverData={undefined}
          character_preferences={store.get(gameDataAtom).character_preferences}
        />
      </TestPalette>,
    );
    fireEvent.click(screen.getByLabelText('Reset to character colors'));
    expect(handleSetValue).not.toHaveBeenCalled();
    fireEvent.click(screen.getByText('Reset colors?'));
    expect(handleSetValue).toHaveBeenLastCalledWith([
      '#112233',
      '#445566',
      '#778899',
    ]);
    unmount();
  });

  it('uses the current character colors after the server changes them', () => {
    const handleSetValue = mock();
    const renderContents = () => (
      <TestPalette>
        <FeatureTriColorInput
          featureId="wings_color"
          value={['#000000', '#000001', '#000002']}
          handleSetValue={handleSetValue}
          serverData={undefined}
          character_preferences={store.get(gameDataAtom).character_preferences}
        />
      </TestPalette>
    );
    const { rerender, unmount } = render(renderContents());
    store.set(gameDataAtom, {
      character_preferences: {
        ...characterPreferences,
        character_basics: {
          mutant_colors_color: ['#FFFFFF', '#EEEEEE', '#DDDDDD'],
        },
      },
    });
    rerender(renderContents());
    fireEvent.click(screen.getByLabelText('Reset to character colors'));
    fireEvent.click(screen.getByText('Reset colors?'));
    expect(handleSetValue).toHaveBeenLastCalledWith([
      '#FFFFFF',
      '#EEEEEE',
      '#DDDDDD',
    ]);
    unmount();
  });

  it('leaves normal color controls unchanged outside the character palette', () => {
    const { unmount } = render(
      <FeatureColorInput
        featureId="eye_color"
        value="#ABC123"
        handleSetValue={mock()}
        serverData={undefined}
        character_preferences={store.get(gameDataAtom).character_preferences}
      />,
    );
    expect(screen.queryByLabelText('Copy color to palette')).toBeNull();
    expect(screen.getByText('#ABC123')).toBeDefined();
    unmount();
  });

  it('does not offer a reset for the character colors themselves', () => {
    const { unmount } = render(
      <TestPalette>
        <FeatureTriColorInput
          featureId="mutant_colors_color"
          value={characterPreferences.character_basics.mutant_colors_color}
          handleSetValue={mock()}
          serverData={undefined}
          character_preferences={store.get(gameDataAtom).character_preferences}
        />
      </TestPalette>,
    );
    expect(screen.queryByLabelText('Reset to character colors')).toBeNull();
    unmount();
  });
});
