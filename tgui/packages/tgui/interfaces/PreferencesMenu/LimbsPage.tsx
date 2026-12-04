import { useState } from 'react';
import { Box, Button, Dropdown, Section, Stack } from 'tgui-core/components';
import { useBackend } from '../../backend';
import { CharacterPreview } from '../common/CharacterPreview';
import { useColorPalette } from './CharacterPreferences/ColorPalette';
import type { Limb, Organ, PreferencesMenuData } from './types';

export const RotateCharacterButtons = () => {
  const { act } = useBackend<PreferencesMenuData>();
  return (
    <Box mt={1}>
      <Button
        onClick={() => act('rotate', { backwards: false })}
        fontSize="22px"
        icon="redo"
        tooltip="Rotate Clockwise"
        tooltipPosition="bottom"
      />
      <Button
        onClick={() => act('rotate', { backwards: true })}
        fontSize="22px"
        icon="undo"
        tooltip="Rotate Counter-Clockwise"
        tooltipPosition="bottom"
      />
    </Box>
  );
};

export const Markings = ({ limb }: { limb: Limb }) => {
  const { act } = useBackend<PreferencesMenuData>();
  const palette = useColorPalette();
  const markings = limb.markings.markings_list;
  return (
    <Stack fill vertical>
      <Stack.Item>Markings:</Stack.Item>
      {markings.map((marking, index) => {
        const target = { limb_slot: limb.slot, marking_id: marking.marking_id };
        return (
          <Stack.Item
            key={marking.marking_id}
            style={{
              border: '1px solid var(--color-border)',
              borderRadius: '4px',
              padding: '4px',
              backgroundColor: 'var(--color-border)',
            }}
          >
            <Stack vertical g={1}>
              <Stack.Item>
                <Stack fill>
                  <Stack.Item>
                    <Button
                      icon="arrow-up"
                      aria-label="Move marking up"
                      tooltip="Move marking up"
                      disabled={index === 0}
                      onClick={() =>
                        act('move_marking', { ...target, direction: -1 })
                      }
                    />
                  </Stack.Item>
                  <Stack.Item grow>
                    <Dropdown
                      width="100%"
                      options={limb.markings.marking_choices}
                      selected={marking.name}
                      buttons
                      onSelected={(value) =>
                        act('change_marking', {
                          ...target,
                          marking_name: value,
                        })
                      }
                    />
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="trash"
                      aria-label="Remove marking"
                      color="bad"
                      onClick={() => act('remove_marking', target)}
                    />
                  </Stack.Item>
                </Stack>
              </Stack.Item>
              <Stack.Item>
                <Stack align="center">
                  <Stack.Item>
                    <Button
                      icon="arrow-down"
                      aria-label="Move marking down"
                      tooltip="Move marking down"
                      disabled={index === markings.length - 1}
                      onClick={() =>
                        act('move_marking', { ...target, direction: 1 })
                      }
                    />
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      aria-label="Change marking color"
                      onClick={() => act('color_marking', target)}
                    >
                      <Stack align="center" fill>
                        <Stack.Item>
                          <Box
                            style={{
                              background: marking.color,
                              border: '2px solid white',
                              height: '11px',
                              width: '11px',
                            }}
                          />
                        </Stack.Item>
                        <Stack.Item>
                          {marking.color
                            ? marking.color.toString().toUpperCase()
                            : 'No color'}
                        </Stack.Item>
                      </Stack>
                    </Button>
                  </Stack.Item>
                  {palette && (
                    <>
                      <Stack.Item>
                        <Button
                          icon="copy"
                          aria-label="Copy marking color to palette"
                          disabled={!palette.canCopy}
                          onClick={() => palette.copyColor(marking.color)}
                        />
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          icon="paste"
                          aria-label="Paste palette color to marking"
                          disabled={!palette.selectedColor}
                          onClick={() =>
                            act('color_marking', {
                              ...target,
                              color: palette.selectedColor,
                            })
                          }
                        />
                      </Stack.Item>
                    </>
                  )}
                  <Stack.Item>
                    <Button
                      color={marking.emissive ? 'good' : 'bad'}
                      tooltip="Toggle emissive"
                      onClick={() =>
                        act('change_emissive', {
                          ...target,
                          emissive: marking.emissive,
                        })
                      }
                    >
                      {marking.emissive ? 'Glowy' : 'Not glowy'}
                    </Button>
                  </Stack.Item>
                </Stack>
              </Stack.Item>
            </Stack>
          </Stack.Item>
        );
      })}
      <Stack.Item>
        <Button
          color="good"
          onClick={() => act('add_marking', { limb_slot: limb.slot })}
        >
          +
        </Button>
      </Stack.Item>
    </Stack>
  );
};

export const LimbPage = ({ limb }: { limb: Limb }) => (
  <Section title={limb.name}>
    <Markings limb={limb} />
  </Section>
);

export const AugmentationPage = ({ limb }: { limb: Limb }) => {
  const { act, data } = useBackend<PreferencesMenuData>();
  if (!limb.can_augment) {
    return null;
  }
  return (
    <Section title={limb.name}>
      <Stack vertical>
        <Stack.Item>
          <Stack align="center">
            <Stack.Item width="95px">Augmentation:</Stack.Item>
            <Stack.Item grow>
              <Dropdown
                width="100%"
                options={Object.values(limb.aug_choices)}
                selected={limb.chosen_aug}
                onSelected={(value) => {
                  if (-data.quirks_balance + limb.costs[value] > 0) {
                    return;
                  }
                  act('set_limb_aug', {
                    limb_slot: limb.slot,
                    augment_name: value,
                  });
                }}
              />
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <Stack.Item>
          <Stack align="center">
            <Stack.Item width="95px">Style:</Stack.Item>
            <Stack.Item grow>
              <Dropdown
                width="100%"
                options={data.robotic_styles}
                selected={limb.chosen_style}
                onSelected={(value) =>
                  act('set_limb_aug_style', {
                    limb_slot: limb.slot,
                    style_name: value,
                  })
                }
              />
            </Stack.Item>
          </Stack>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

export const OrganPage = ({ organ }: { organ: Organ }) => {
  const { act, data } = useBackend<PreferencesMenuData>();
  return (
    <Stack.Item>
      <Stack align="center" fill>
        <Stack.Item width="120px">{organ.name}:</Stack.Item>
        <Stack.Item grow>
          <Dropdown
            width="100%"
            options={Object.values(organ.organ_choices)}
            selected={organ.chosen_organ}
            onSelected={(value) => {
              if (-data.quirks_balance + organ.costs[value] > 0) {
                return;
              }
              act('set_organ_aug', {
                organ_slot: organ.slot,
                augment_name: value,
              });
            }}
          />
        </Stack.Item>
      </Stack>
    </Stack.Item>
  );
};

export const LimbsPage = () => {
  const { data, act } = useBackend<PreferencesMenuData>();
  const [rightTab, setRightTab] = useState<'organs' | 'augmentations'>(
    'organs',
  );
  const markings = data.marking_presets ?? [];
  const organsOrAugsButtons = (
    <>
      <Button
        selected={rightTab === 'organs'}
        onClick={() => setRightTab('organs')}
      >
        Organs
      </Button>
      <Button
        selected={rightTab === 'augmentations'}
        onClick={() => setRightTab('augmentations')}
      >
        Augmentations
      </Button>
    </>
  );
  return (
    <Stack fill style={{ minHeight: 0, height: '100%' }}>
      <Stack.Item basis="33%" grow style={{ minWidth: 0, minHeight: 0 }}>
        <Section fill scrollable title="Markings">
          <Dropdown
            width="100%"
            options={Object.values(markings)}
            selected={Object.values(markings)[1]}
            placeholder="Pick a preset:"
            onSelected={(value) => act('set_preset', { preset: value })}
          />
          {data.limbs_data.map((limb) => (
            <LimbPage key={limb.slot} limb={limb} />
          ))}
        </Section>
      </Stack.Item>
      <Stack.Item basis="33%" grow style={{ minWidth: 0, minHeight: 0 }}>
        <Section title="Character Preview" fill align="center">
          <CharacterPreview
            id={data.character_preview_view}
            height="50%"
            width="100%"
          />
          <RotateCharacterButtons />
          <Section title="Quirk Points Balance">
            <Box bold fontSize="1.2em">
              {-data.quirks_balance}
            </Box>
          </Section>
        </Section>
      </Stack.Item>
      <Stack.Item basis="33%" grow style={{ minWidth: 0, minHeight: 0 }}>
        <Stack vertical fill style={{ minHeight: 0 }}>
          <Stack.Item
            grow
            style={{ minHeight: 0 }}
            overflowY="auto"
            overflowX="hidden"
          >
            {rightTab === 'organs' ? (
              <Section title="Organs" buttons={organsOrAugsButtons}>
                <Stack vertical>
                  {data.organs_data.map((organ) => (
                    <OrganPage key={organ.slot} organ={organ} />
                  ))}
                </Stack>
              </Section>
            ) : (
              <Section title="Augmentations" buttons={organsOrAugsButtons}>
                {data.limbs_data.map((limb) => (
                  <AugmentationPage key={limb.slot} limb={limb} />
                ))}
              </Section>
            )}
          </Stack.Item>
        </Stack>
      </Stack.Item>
    </Stack>
  );
};
