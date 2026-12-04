/** biome-ignore-all assist/source/organizeImports: mouns */
import { sortBy } from 'es-toolkit';
import { Fragment } from 'react';
import type { PreferenceListProps } from './MainPage';
import { useBackend } from 'tgui/backend';
import { createSetRandomization } from './MainPage';
import { LabeledList, Stack } from 'tgui-core/components';
import { RandomizationButton } from '../components/RandomizationButton';
import { features } from '../preferences/features';
import { FeatureValueInput } from '../preferences/features/base';
import type { PreferencesMenuData } from '../types';

// cus autogenerating preferences from components or whatever is for *pussies*
// bespoke is where its at

export function CoolPrefsCoreDesign(props: PreferenceListProps) {
  const { act } = useBackend<PreferencesMenuData>();
  const { preferences, randomizations, maxHeight, mixins, children } = props;

  return <Stack fill vertical></Stack>;
}
