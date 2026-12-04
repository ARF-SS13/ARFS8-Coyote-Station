import { describe, expect, it } from 'bun:test';
import { fireEvent, render, screen } from '@testing-library/react';
import { useState } from 'react';
import { PreferenceTabs } from './PreferenceTabs';
import { PrefGroup, PrefPage } from './preferenceCategories';

function TestTabs() {
  const [group, setGroup] = useState(PrefGroup.Body);
  const [bodyPage, setBodyPage] = useState(PrefPage.Core);
  const [embellishmentPage, setEmbellishmentPage] = useState(PrefPage.Sound);
  const bodySelected = group === PrefGroup.Body;
  const page = bodySelected ? bodyPage : embellishmentPage;

  return (
    <>
      <PreferenceTabs
        group={group}
        setGroup={setGroup}
        page={page}
        setPage={bodySelected ? setBodyPage : setEmbellishmentPage}
      />
      <div data-testid="page">{page}</div>
    </>
  );
}

describe('character preference tab navigation', () => {
  it('switches groups and remembers the selected page in each group', () => {
    const { unmount } = render(<TestTabs />);
    expect(screen.getByTestId('page').textContent).toBe(String(PrefPage.Core));
    fireEvent.click(screen.getByText('Exotic Body Parts'));
    expect(screen.getByTestId('page').textContent).toBe(
      String(PrefPage.Exotic),
    );
    fireEvent.click(screen.getByText('Character Embellishments'));
    expect(screen.queryByText('Exotic Body Parts')).toBeNull();
    expect(screen.getByTestId('page').textContent).toBe(String(PrefPage.Sound));
    fireEvent.click(screen.getByText('Information Design'));
    expect(screen.getByTestId('page').textContent).toBe(
      String(PrefPage.Information),
    );
    fireEvent.click(screen.getByText('Body Design'));
    expect(screen.getByTestId('page').textContent).toBe(
      String(PrefPage.Exotic),
    );
    fireEvent.click(screen.getByText('Character Embellishments'));
    expect(screen.getByTestId('page').textContent).toBe(
      String(PrefPage.Information),
    );
    unmount();
  });
});
