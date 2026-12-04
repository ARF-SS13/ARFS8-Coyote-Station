import { describe, expect, it, spyOn } from 'bun:test';
import { fireEvent, render, screen } from '@testing-library/react';
import * as actions from 'tgui/events/act';
import { DefaultPartsMenu } from './DefaultPartsMenu';

describe('species default parts menu', () => {
  it.each([
    ['Add missing parts', 'add'],
    ['Remove non-default parts', 'remove'],
    ['Add and remove', 'both'],
  ])('sends the %s mode', (label, mode) => {
    const sendAct = spyOn(actions, 'sendAct');
    const { unmount } = render(<DefaultPartsMenu />);
    expect(screen.queryByText(label)).toBeNull();
    fireEvent.click(screen.getByText('Species Default Parts'));
    fireEvent.click(screen.getByText(label));
    expect(sendAct).toHaveBeenCalledWith('apply_species_default_parts', {
      mode,
    });
    expect(screen.queryByText(label)).toBeNull();
    sendAct.mockRestore();
    unmount();
  });
});
