import { Box, Button, Stack } from 'tgui-core/components';

type PickerPaletteProps = {
  colors?: string[];
  onSelect: (color: string) => void;
};

export function PickerPalette({ colors, onSelect }: PickerPaletteProps) {
  if (!colors) {
    return null;
  }
  return (
    <Box style={{ overflowX: 'auto', whiteSpace: 'nowrap' }}>
      <Stack align="center">
        <Stack.Item>Palette</Stack.Item>
        {colors.map((color, index) => (
          <Stack.Item key={index}>
            <Button
              aria-label={`Palette color ${index + 1}: ${color}`}
              tooltip={color}
              onClick={() => onSelect(color)}
            >
              <Box
                style={{
                  background: color,
                  width: '16px',
                  height: '16px',
                  border: '1px solid white',
                }}
              />
            </Button>
          </Stack.Item>
        ))}
      </Stack>
    </Box>
  );
}
