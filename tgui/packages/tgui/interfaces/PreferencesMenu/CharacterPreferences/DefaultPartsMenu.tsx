import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Button, Stack } from 'tgui-core/components';
import type { PreferencesMenuData } from '../types';

const defaultPartOptions = [
  {
    mode: 'add',
    label: 'Add',
    tooltip: "Enable the species' default parts that are currently off.",
  },
  {
    mode: 'remove',
    label: 'Remove',
    tooltip: 'Disable parts that are not defaults for this species.',
  },
  {
    mode: 'both',
    label: 'Both',
    tooltip: "Match the species' default parts exactly.",
  },
];

export function DefaultPartsMenu() {
  const { act } = useBackend<PreferencesMenuData>();
  const [open, setOpen] = useState(false);
  return (
    <>
      <Button
        fluid
        icon="paw"
        selected={open}
        tooltip="Change the character's parts to match this species' defaults. Part styles are never changed on disabled parts."
        onClick={() => setOpen(!open)}
      >
        Species Default Parts
      </Button>
      {open && (
        <Stack fill>
          {defaultPartOptions.map(({ mode, label, tooltip }) => (
            <Stack.Item key={mode} grow>
              <Button
                fluid
                tooltip={tooltip}
                onClick={() => {
                  act('apply_species_default_parts', { mode });
                  setOpen(false);
                }}
              >
                {label}
              </Button>
            </Stack.Item>
          ))}
        </Stack>
      )}
    </>
  );
}
