import { createContext, type ReactNode, useContext, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Box, Button, NoticeBox, Stack } from 'tgui-core/components';
import type { PreferencesMenuData } from '../types';

type Selection =
  | { kind: 'character'; index: number }
  | { kind: 'extra'; color: string; index: number };

type PaletteContextValue = {
  characterColors: string[];
  selectedColor: string | undefined;
  copyColor: (color: string) => void;
  canCopy: boolean;
  extraColors: string[];
  selection: Selection;
  selectedExtraIndex: number;
  setSelection: (selection: Selection) => void;
  paletteAvailable: boolean;
};

const PaletteContext = createContext<PaletteContextValue | undefined>(
  undefined,
);

export function useColorPalette() {
  return useContext(PaletteContext);
}

export function isPaletteColor(value: unknown): value is string {
  return typeof value === 'string' && /^#?[a-f\d]{6}$/i.test(value);
}

function normalizeColor(color: string) {
  return `#${color.replace(/^#/, '').toUpperCase()}`;
}

export function ColorPaletteProvider({ children }: { children: ReactNode }) {
  const { act, data } = useBackend<PreferencesMenuData>();
  const characterValue =
    data.character_preferences.character_basics?.mutant_colors_color;
  const paletteValue =
    data.character_preferences.manually_rendered_features
      ?.character_color_palette;
  const characterColors =
    Array.isArray(characterValue) &&
    characterValue.length === 3 &&
    characterValue.every(isPaletteColor)
      ? characterValue.map(normalizeColor)
      : [];
  const paletteAvailable =
    Array.isArray(paletteValue) && paletteValue.every(isPaletteColor);
  const extraColors = paletteAvailable ? paletteValue.map(normalizeColor) : [];
  const [selection, setSelection] = useState<Selection>({
    kind: 'character',
    index: 0,
  });
  const selectedColor =
    selection.kind === 'character'
      ? characterColors[selection.index]
      : selection.index >= 0
        ? extraColors[selection.index]
        : selection.color;

  const copyColor = (color: string) => {
    const normalized = normalizeColor(color);
    act('copy_character_palette_color', { color: normalized });
    setSelection({ kind: 'extra', color: normalized, index: -1 });
  };

  const selectedExtraIndex =
    selection.kind === 'extra'
      ? selection.index >= 0 && selection.index < extraColors.length
        ? selection.index
        : extraColors.lastIndexOf(selection.color)
      : -1;

  return (
    <PaletteContext.Provider
      value={{
        characterColors,
        selectedColor,
        copyColor,
        canCopy: paletteAvailable,
        extraColors,
        selection,
        selectedExtraIndex,
        setSelection,
        paletteAvailable,
      }}
    >
      {children}
    </PaletteContext.Provider>
  );
}

export function ColorPaletteBar() {
  const { act } = useBackend<PreferencesMenuData>();
  const palette = useColorPalette();
  if (!palette) {
    return null;
  }
  const {
    characterColors,
    extraColors,
    selection,
    selectedExtraIndex,
    setSelection,
    paletteAvailable,
  } = palette;
  return (
    <Box backgroundColor="rgba(0, 0, 0, 0.35)" p={0.5} overflowX="auto">
      <Stack align="center">
        <Stack.Item bold>Color Palette</Stack.Item>
        {characterColors.map((color, index) => (
          <Stack.Item key={`character-${index}`}>
            <PaletteSwatch
              color={color}
              selected={
                selection.kind === 'character' && selection.index === index
              }
              label={`Character color ${index + 1}: ${color}`}
              onClick={() => setSelection({ kind: 'character', index })}
            />
          </Stack.Item>
        ))}
        {extraColors.map((color, index) => (
          <Stack.Item key={`extra-${index}`}>
            <PaletteSwatch
              color={color}
              selected={
                selection.kind === 'extra' && selectedExtraIndex === index
              }
              label={`Saved color ${index + 1}: ${color}`}
              onClick={() => setSelection({ kind: 'extra', color, index })}
            />
          </Stack.Item>
        ))}
        <Stack.Item>
          <Button
            icon="plus"
            aria-label="Add a palette color"
            tooltip="Add a palette color"
            disabled={!paletteAvailable}
            onClick={() => act('add_character_palette_color')}
          />
        </Stack.Item>
        {selection.kind === 'extra' && (
          <Stack.Item>
            <Button
              icon="pen"
              aria-label="Edit selected palette color"
              tooltip="Edit selected palette color"
              disabled={selectedExtraIndex < 0}
              onClick={() => {
                setSelection({
                  kind: 'extra',
                  color: selection.color,
                  index: selectedExtraIndex,
                });
                act('edit_character_palette_color', {
                  index: selectedExtraIndex + 1,
                });
              }}
            />
            <Button
              icon="trash"
              aria-label="Remove selected palette color"
              tooltip="Remove selected palette color"
              disabled={selectedExtraIndex < 0}
              onClick={() => {
                act('remove_character_palette_color', {
                  index: selectedExtraIndex + 1,
                });
                setSelection({ kind: 'character', index: 0 });
              }}
            />
          </Stack.Item>
        )}
        {selection.kind === 'character' && (
          <Stack.Item>
            <Button
              icon="pen"
              aria-label="Edit selected character color"
              tooltip="Edit selected character color"
              disabled={!characterColors[selection.index]}
              onClick={() =>
                act('set_tricolor_preference', {
                  preference: 'mutant_colors_color',
                  value: selection.index + 1,
                })
              }
            />
          </Stack.Item>
        )}
      </Stack>
      {!characterColors.length && (
        <NoticeBox>
          Character colors are unavailable; reset actions are disabled.
        </NoticeBox>
      )}
      {!paletteAvailable && (
        <NoticeBox danger>Saved palette colors are unavailable.</NoticeBox>
      )}
    </Box>
  );
}

function PaletteSwatch(props: {
  color: string;
  selected: boolean;
  label: string;
  onClick: () => void;
}) {
  return (
    <Button
      selected={props.selected}
      tooltip={props.label}
      aria-label={props.label}
      onClick={props.onClick}
    >
      <Box
        style={{
          background: props.color,
          width: '16px',
          height: '16px',
          border: '1px solid white',
        }}
      />
    </Button>
  );
}
