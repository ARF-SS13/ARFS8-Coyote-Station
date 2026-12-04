import type { Dispatch, SetStateAction } from 'react';
import { Button, Stack } from 'tgui-core/components';
import { PageButton } from '../components/PageButton';
import {
  PrefGroup,
  type PrefPage,
  preferencePages,
} from './preferenceCategories';

type PreferenceTabsProps = {
  group: PrefGroup;
  setGroup: Dispatch<SetStateAction<PrefGroup>>;
  page: PrefPage;
  setPage: Dispatch<SetStateAction<PrefPage>>;
};

export function PreferenceTabs({
  group,
  setGroup,
  page,
  setPage,
}: PreferenceTabsProps) {
  return (
    <>
      <Stack>
        <Stack.Item grow={2}>
          <PageButton
            currentPage={group}
            page={PrefGroup.Body}
            setPage={setGroup}
          >
            Body Design
          </PageButton>
        </Stack.Item>
        <Stack.Item grow={2}>
          <PageButton
            currentPage={group}
            page={PrefGroup.Embellishments}
            setPage={setGroup}
          >
            Character Embellishments
          </PageButton>
        </Stack.Item>
      </Stack>
      <Stack wrap>
        {preferencePages[group].map((entry) => (
          <Stack.Item key={entry.page} grow>
            <Button
              fluid
              textAlign="center"
              style={{
                border: '1px solid',
                borderColor: 'var(--color-border)',
                borderRadius: '4px',
              }}
              fontSize="0.9em"
              color="transparent"
              selected={page === entry.page}
              onClick={() => setPage(entry.page)}
            >
              {entry.name}
            </Button>
          </Stack.Item>
        ))}
      </Stack>
    </>
  );
}
