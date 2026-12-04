import { sortBy } from 'es-toolkit';
import {
  type ComponentType,
  createElement,
  type ReactNode,
  useEffect,
  useState,
} from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  Dropdown,
  Input,
  NumberInput,
  Slider,
  Stack,
  TextArea, // SKYRAT EDIT ADDITION
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import {
  isPaletteColor,
  useColorPalette,
} from '../../CharacterPreferences/ColorPalette';
import {
  type CharacterPreferencesData,
  createSetPreference,
  type PreferencesMenuData,
} from '../../types';
import { useServerPrefs } from '../../useServerPrefs';

export function sortChoices(array: [string, ReactNode][]) {
  return sortBy(array, [([name]) => name]);
}

export type Feature<
  TReceiving,
  TSending = TReceiving,
  TServerData = undefined,
> = {
  name: string;
  component: FeatureValue<TReceiving, TSending, TServerData>;
  category?: string;
  description?: string;
};

/**
 * Represents a preference.
 * TReceiving = The type you will be receiving
 * TSending = The type you will be sending
 * TServerData = The data the server sends through preferences.json
 */
type FeatureValue<
  TReceiving,
  TSending = TReceiving,
  TServerData = undefined,
> = ComponentType<FeatureValueProps<TReceiving, TSending, TServerData>>;

export type FeatureValueProps<
  TReceiving,
  TSending = TReceiving,
  TServerData = undefined,
> = Readonly<{
  featureId: string;
  handleSetValue: (newValue: TSending) => void;
  serverData: TServerData | undefined;
  shrink?: boolean;
  value: TReceiving;
  character_preferences: CharacterPreferencesData;
}>;

export function FeatureColorInput(props: FeatureValueProps<string>) {
  const { act } = useBackend<PreferencesMenuData>();
  const { featureId, shrink, value } = props;
  const palette = useColorPalette();
  const bgColor = value.startsWith('#') ? value : `#${value}`;
  const bgColorText = bgColor.toString().toUpperCase();

  return (
    <Stack align="center" wrap>
      <Stack.Item>
        <Button
          onClick={() => {
            act('set_color_preference', {
              preference: featureId,
            });
          }}
        >
          <Stack align="center" fill>
            <Stack.Item>
              <Box
                style={{
                  background: bgColor,
                  border: '2px solid white',
                  boxSizing: 'content-box',
                  height: '11px',
                  width: '11px',
                  ...(shrink
                    ? {
                        margin: '1px',
                      }
                    : {}),
                }}
              />
            </Stack.Item>

            {!shrink && <Stack.Item>{bgColorText}</Stack.Item>}
          </Stack>
        </Button>
      </Stack.Item>
      {palette && (
        <ColorPaletteActions
          color={value}
          selectedColor={palette.selectedColor}
          onCopy={palette.copyColor}
          canCopy={palette.canCopy}
          onPaste={props.handleSetValue}
          resetColor={palette.characterColors[0]}
          onReset={props.handleSetValue}
        />
      )}
    </Stack>
  );
}

function ColorPaletteActions(props: {
  color: string;
  selectedColor: string | undefined;
  onCopy: (color: string) => void;
  canCopy: boolean;
  onPaste: (color: string) => void;
  resetColor?: string;
  onReset?: (color: string) => void;
}) {
  return (
    <>
      <Stack.Item>
        <Button
          icon="copy"
          aria-label="Copy color to palette"
          tooltip="Copy color to palette"
          disabled={!props.canCopy || !isPaletteColor(props.color)}
          onClick={() => props.onCopy(props.color)}
        />
      </Stack.Item>
      <Stack.Item>
        <Button
          icon="paste"
          aria-label="Paste selected palette color"
          tooltip="Paste selected palette color"
          disabled={!props.selectedColor}
          onClick={() => {
            if (props.selectedColor) {
              props.onPaste(props.selectedColor);
            }
          }}
        />
      </Stack.Item>
      {props.onReset && (
        <Stack.Item>
          <Button.Confirm
            icon="undo"
            aria-label="Reset to first character color"
            tooltip="Reset to the first character color"
            confirmContent="Reset?"
            disabled={!props.resetColor}
            onClick={() => {
              if (props.resetColor && props.onReset) {
                props.onReset(props.resetColor);
              }
            }}
          />
        </Stack.Item>
      )}
    </>
  );
}

export type FeatureToggle = Feature<BooleanLike, boolean>;

export function CheckboxInput(props: FeatureValueProps<BooleanLike, boolean>) {
  const { handleSetValue, value } = props;

  return (
    <Button.Checkbox
      checked={!!value}
      onClick={() => {
        handleSetValue(!value);
      }}
    />
  );
}

export function CheckboxInputInverse(
  props: FeatureValueProps<BooleanLike, boolean>,
) {
  const { handleSetValue, value } = props;

  return (
    <Button.Checkbox
      checked={!value}
      onClick={() => {
        handleSetValue(!value);
      }}
    />
  );
}

export function createDropdownInput<T extends string | number = string>(
  // Map of value to display texts
  choices: Record<T, ReactNode>,
  dropdownProps?: Record<T, unknown>,
): FeatureValue<T> {
  return (props: FeatureValueProps<T>) => {
    const { handleSetValue, value } = props;

    return (
      <Dropdown
        selected={choices[value] as string}
        onSelected={handleSetValue}
        width="100%"
        options={sortChoices(Object.entries(choices)).map(
          ([dataValue, label]) => {
            return {
              displayText: label,
              value: dataValue,
            };
          },
        )}
        {...dropdownProps}
      />
    );
  };
}

export type FeatureChoicedServerData = {
  choices: string[];
  display_names?: Record<string, string>;
  icons?: Record<string, string>;
};

export type FeatureChoiced = Feature<string, string, FeatureChoicedServerData>;

export type FeatureNumericData = {
  minimum: number;
  maximum: number;
  step: number;
};

export type FeatureNumeric = Feature<number, number, FeatureNumericData>;

export function FeatureNumberInput(
  props: FeatureValueProps<number, number, FeatureNumericData>,
) {
  const { serverData, handleSetValue, value } = props;

  return (
    <NumberInput
      onChange={(value) => handleSetValue(value)}
      disabled={!serverData}
      minValue={serverData?.minimum || 0}
      maxValue={serverData?.maximum || 100}
      step={serverData?.step || 1}
      value={value}
    />
  );
}

export function FeatureSliderInput(
  props: FeatureValueProps<number, number, FeatureNumericData>,
) {
  const { serverData, handleSetValue, value } = props;

  return (
    <Slider
      onChange={(e, value) => {
        handleSetValue(value);
      }}
      disabled={!serverData}
      minValue={serverData?.minimum || 0}
      maxValue={serverData?.maximum || 100}
      step={serverData?.step || 1}
      value={value}
      stepPixelSize={10}
    />
  );
}

type FeatureValueInputProps = {
  feature: Feature<unknown>;
  featureId: string;
  shrink?: boolean;
  value: unknown;
};

export function FeatureValueInput(props: FeatureValueInputProps) {
  const { act, data } = useBackend<PreferencesMenuData>();

  const feature = props.feature;

  const [predictedValue, setPredictedValue] = useState(props.value);

  function changeValue(newValue: unknown) {
    setPredictedValue(newValue);
    createSetPreference(act, props.featureId)(newValue);
  }

  useEffect(() => {
    setPredictedValue(props.value);
  }, [data.active_slot, props.value]);

  const serverData = useServerPrefs();

  return createElement(feature.component, {
    featureId: props.featureId,
    serverData: serverData?.[props.featureId] as any,
    shrink: props.shrink,
    handleSetValue: changeValue,
    value: predictedValue,
    character_preferences: data.character_preferences,
  });
}

type FeatureShortTextData = {
  maximum_length: number;
};

export function FeatureShortTextInput(
  props: FeatureValueProps<string, string, FeatureShortTextData>,
) {
  const { serverData, value, handleSetValue } = props;

  return (
    <Input
      disabled={!serverData}
      fluid
      value={value}
      maxLength={serverData?.maximum_length}
      onBlur={handleSetValue}
    />
  );
}
// SKYRAT EDIT ADDITION START - SKYRAT FEATURES DOWN HERE

export const FeatureTextInput = (
  props: FeatureValueProps<string, string, FeatureShortTextData>,
) => {
  if (!props.serverData) {
    return <Box>Loading...</Box>;
  }

  return (
    <TextArea
      height="156px"
      fluid
      value={props.value}
      maxLength={props.serverData.maximum_length}
      onBlur={props.handleSetValue}
    />
  );
};

export const FeatureTriColorInput = (props: FeatureValueProps<string[]>) => {
  const { act } = useBackend();
  const palette = useColorPalette();
  const buttonFromValue = (index: number) => {
    const bgColor = props.value[index].startsWith('#')
      ? props.value[index]
      : `#${props.value[index]}`;
    const bgColorText = bgColor.toString().toUpperCase();
    return (
      <Stack.Item
        key={index}
        style={{
          border: '1px solid',
          borderColor: 'var(--color-border)',
          borderRadius: '4px',
          padding: '4px',
        }}
      >
        <Stack align="center">
          <Stack.Item>
            <Button
              onClick={() => {
                act('set_tricolor_preference', {
                  preference: props.featureId,
                  value: index + 1,
                });
              }}
            >
              <Stack align="center" fill>
                <Stack.Item>
                  <Box
                    style={{
                      background: bgColor,
                      border: '2px solid white',
                      height: '11px',
                      width: '11px',
                      ...(props.shrink
                        ? {
                            margin: '1px',
                          }
                        : {}),
                    }}
                  />
                </Stack.Item>

                {!props.shrink && <Stack.Item>{bgColorText}</Stack.Item>}
              </Stack>
            </Button>
          </Stack.Item>
          {palette && (
            <ColorPaletteActions
              color={props.value[index]}
              selectedColor={palette.selectedColor}
              onCopy={palette.copyColor}
              canCopy={palette.canCopy}
              onPaste={(color) => {
                const colors = [...props.value];
                colors[index] = color;
                props.handleSetValue(colors);
              }}
            />
          )}
        </Stack>
      </Stack.Item>
    );
  };
  return (
    <Stack align="center" fill wrap>
      {buttonFromValue(0)}
      {buttonFromValue(1)}
      {buttonFromValue(2)}
      {palette && props.featureId !== 'mutant_colors_color' && (
        <Stack.Item>
          <Button.Confirm
            icon="undo"
            aria-label="Reset to character colors"
            tooltip="Reset all three colors to character colors"
            confirmContent="Reset colors?"
            disabled={palette.characterColors.length !== 3}
            onClick={() => props.handleSetValue([...palette.characterColors])}
          />
        </Stack.Item>
      )}
    </Stack>
  );
};

export const FeatureTriBoolInput = (props: FeatureValueProps<boolean[]>) => {
  const buttonFromValue = (index) => {
    return (
      <Stack.Item align="center">
        <Button.Checkbox
          checked={!!props.value[index]}
          onClick={() => {
            const currentValue = [...props.value];
            currentValue[index] = !currentValue[index];
            props.handleSetValue(currentValue);
          }}
        />
      </Stack.Item>
    );
  };
  return (
    <Stack align="center" fill>
      {buttonFromValue(0)}
      {buttonFromValue(1)}
      {buttonFromValue(2)}
    </Stack>
  );
};
// SKYRAT EDIT ADDITION END

export const FeatureTwoButtonInput = (props: FeatureValueProps<string[]>) => {
  const { act } = useBackend();
  const buttonFromValue = (index) => {
    return (
      <Stack.Item grow>
        <Button
          onClick={() => {
            act('set_two_button_preference', {
              preference: props.featureId,
              value: index + 1,
            });
          }}
        >
          <Stack align="center" fill>
            <Stack.Item>{props.value[index]}</Stack.Item>
          </Stack>
        </Button>
      </Stack.Item>
    );
  };
  return (
    <Stack align="center" fill>
      {buttonFromValue(0)}
      {buttonFromValue(1)}
    </Stack>
  );
};
