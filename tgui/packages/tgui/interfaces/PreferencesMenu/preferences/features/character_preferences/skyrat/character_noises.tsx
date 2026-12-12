import type { FeatureChoiced } from '../../base';
import { FeatureDropdownWithPreviewButton } from '../../dropdowns';

export const character_scream: FeatureChoiced = {
  name: 'Character Scream',
  component: FeatureDropdownWithPreviewButton(
    'play_sound_preview',
    'Preview scream',
    { preview_type: 'scream' },
  ),
};
export const character_laugh: FeatureChoiced = {
  name: 'Character Laugh',
  component: FeatureDropdownWithPreviewButton(
    'play_sound_preview',
    'Preview laugh',
    { preview_type: 'laugh' },
  ),
};
export const footstep_sound: FeatureChoiced = {
  name: 'Footstep Sound',
  description: 'The type of sound you will make when you walk around barefoot.',
  component: FeatureDropdownWithPreviewButton(
    'play_sound_preview',
    'Preview footstep sound',
    { preview_type: 'footstep' },
  ),
};
