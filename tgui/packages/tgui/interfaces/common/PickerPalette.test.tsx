import { describe, expect, it, mock } from 'bun:test';
import { fireEvent, render, screen } from '@testing-library/react';
import { PickerPalette } from './PickerPalette';

describe('optional picker palette', () => {
  it('does not render without a supplied palette', () => {
    const { container, unmount } = render(<PickerPalette onSelect={mock()} />);
    expect(container.textContent).toBe('');
    unmount();
  });

  it('selects a supplied color', () => {
    const onSelect = mock();
    const { unmount } = render(
      <PickerPalette colors={['#112233', '#AABBCC']} onSelect={onSelect} />,
    );
    fireEvent.click(screen.getByLabelText('Palette color 2: #AABBCC'));
    expect(onSelect).toHaveBeenCalledWith('#AABBCC');
    unmount();
  });
});
