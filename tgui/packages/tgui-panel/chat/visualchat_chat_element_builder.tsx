/**
 * @file visualchat_chat_element_builder.tsx
 * @copyright 2026 Coyote ARFS (Fennicus hornificus)
 * @license You Break It You Bought It
 * @description Welcome to VisualChat, the gaudy thing that makes your chat
 * look like a silly anime visual novel! The way it works is that the backend
 * compiles a bunch of data about what was said, then this thing here turns that
 * into html clown vomit. its then directly injected into the chat message
 * payload in renderer.tsx. Enjoy!
 */
/** biome-ignore-all assist/source/organizeImports: eat me */

import { Box, Stack } from 'tgui-core/components';
import { resolveAsset } from 'tgui/assets';
import {
  type VCMessageData,
  type VCSettingDataPack,
  type VCSaymodeData,
  type VCAssemblerHolder,
  VCSettingRegion,
  VCSDPEnum,
  VCSaymode,
} from './visualchat_types';
import { GetVCEBStyle } from 'tgui/interfaces/VisualChatSetupWizard/visualchat_styles';
import {
  VCStylePackEnum,
  GetVCChatStylePack,
} from 'tgui/interfaces/VisualChatSetupWizard/visualchat_styles_for_chat';
import { createLogger } from 'tgui/logging';

const logger = createLogger('chatRenderer');

const DEFAULT_PROFILE_PICTURE = resolveAsset(
  'https://files.catbox.moe/rblpt6.png',
);

export function Nameify(name, saymode) {
  return Sanitate(`${name} ${saymode}, `);
}

export function Sanitate(str) {
  return str
    .replace(/<script*?>.*?<\/script>/gi, '')
    .replace(/\son\w+=".*?"/gi, (match) => {
      return `\u200B${match}\u200B`;
    });
}

// Sets the innerHTML of a chat message node (bscly a div) to a visual novel
// style chat message. Super customizable, for better or worse
// someday this'll have stuff like prefs to tone down the disco vomit nightmare!
export function VisualChatify(
  saymodeData: VCSaymodeData,
  messageData: VCMessageData,
  theme?: string,
): VCAssemblerHolder {
  const { name_displayed, displayed_saymode, body_text, compiled_message } =
    messageData;
  const settingsData = saymodeData.settings;

  const vcaOut: VCAssemblerHolder = {} as VCAssemblerHolder;

  vcaOut.pfpImageLink = saymodeData.pfp_image_link || ''; // || DEFAULT_PROFILE_PICTURE; // it remains here, waiting...

  vcaOut.saymode = saymodeData.saymode_kind;
  vcaOut.nameFull = Nameify(name_displayed, displayed_saymode); // WeedGoku says;
  vcaOut.body_text = Sanitate(body_text);
  vcaOut.compiled_message = Sanitate(compiled_message);

  if (!messageData.use_settings) {
    // use what we got, but good
    const stylePack = GetVCChatStylePack(
      theme === 'light' ? VCStylePackEnum.light : VCStylePackEnum.default,
      messageData.differentiator,
    );

    vcaOut.outerBoxStyle = {
      ...stylePack.Swag,
      ...stylePack.OuterBackground,
      ...stylePack.OuterBorders,
      ...stylePack.Text,
    };
    vcaOut.nameStyle = {
      ...stylePack.Swag,
      ...stylePack.InnerBackgrounds,
      ...stylePack.InnerBorders,
      ...stylePack.Text,
    };
    vcaOut.messageStyle = {
      ...stylePack.Swag,
      ...stylePack.InnerBackgrounds,
      ...stylePack.InnerBorders,
      ...stylePack.Text,
    };
    vcaOut.pfpBoxStyle = {
      ...stylePack.Swag,
      ...stylePack.PFPBorders,
      ...stylePack.PFPBackground,
      ...stylePack.Text,
    };
    vcaOut.pfpImageStyle = { ...stylePack.PFPImageStyle };
    vcaOut.hidePfp = messageData.hide_pfp;
    return vcaOut;
  }

  vcaOut.outerBoxStyle = GetVCEBStyle(settingsData, VCSettingRegion.OuterBox);
  vcaOut.pfpBoxStyle = GetVCEBStyle(settingsData, VCSettingRegion.PFP);
  vcaOut.messageStyle = GetVCEBStyle(settingsData, VCSettingRegion.Message);
  vcaOut.nameStyle = GetVCEBStyle(settingsData, VCSettingRegion.Name);

  vcaOut.pfpImageStyle = {
    width: `${settingsData[VCSDPEnum.pfp_image_width].value}px`,
    height: `${settingsData[VCSDPEnum.pfp_image_height].value}px`,
    opacity: `${settingsData[VCSDPEnum.pfp_image_opacity].value}%`,
    objectFit: 'contain',
    margin: '5px',
    borderRadius:
      settingsData[VCSDPEnum.pfp_image_shape].value === 'circle' ? '50%' : '0%',
  };

  return vcaOut;
}

// wraps a piece of the assembled element with `wrapRegion` so callers (like
// the setup wizard) can hang hover/click behavior off each region; the chat
// renderer just leaves it as a no-op passthrough
export function AssembleVisualChatElement(
  vch: VCAssemblerHolder,
  flash?: boolean,
): React.ReactElement {
  // so which builder do we use? yes it does matter
  let displayMode: VCDisplayMode = DetermineDisplayMode(vch.saymode);
  if (vch.hidePfp || !IsPFPLink(vch.pfpImageLink)) {
    switch (displayMode) {
      case VCDisplayMode.Full:
        displayMode = VCDisplayMode.FullWithoutImage;
        break;
      case VCDisplayMode.Combined:
        displayMode = VCDisplayMode.CombinedWithoutImage;
        break;
      case VCDisplayMode.PreCompiled:
        displayMode = VCDisplayMode.PreCompiledWithoutImage;
        break;
    }
  }

  // style inkection!
  const injectedStyle = (
    <style>{`
      @keyframes coolFlash {
        0% { color: inherit; }
        50% {
        filter: saturate(2);
      }
        100% { filter: saturate(1); }
      }
      .coolcoolflash {
        animation: coolFlash 1s;
      }
      `}</style>
  );

  const coolImage = (
    <Stack.Item
      shrink
      className="VisualChat__pfp"
      style={{ ...vch.pfpBoxStyle, height: '100cqv' }}
    >
      <img
        src={vch.pfpImageLink}
        referrerPolicy="no-referrer"
        decoding="async"
        style={{ ...vch.pfpImageStyle }}
        // objectFit="contain"
      />
    </Stack.Item>
  );

  switch (displayMode) {
    case VCDisplayMode.FullWithoutImage:
    case VCDisplayMode.Full:
      return (
        <Box className="VisualChat__outer" style={{ ...vch.outerBoxStyle }}>
          {injectedStyle}
          <Stack fill>
            {/* Profile picture */}
            {displayMode === VCDisplayMode.FullWithoutImage ? null : coolImage}
            {/* Name and message */}
            <Stack.Item grow>
              <Stack fill vertical>
                {/* Name box */}
                {/* <Stack.Item style={vch.nameStyle}>
                  <Box
                    as="span"
                    dangerouslySetInnerHTML={{
                      __html: vch.nameFull,
                    }}
                  />
                </Stack.Item> */}
                {/* Message box */}

                <Stack.Item
                  style={{ ...vch.messageStyle }}
                  className="coolcoolflash VisualChat__message"
                  grow
                >
                  <Box
                    id="vsname"
                    dangerouslySetInnerHTML={{ __html: vch.nameFull }}
                  />
                  <Box
                    id="vcmsg"
                    dangerouslySetInnerHTML={{ __html: vch.body_text }}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
          </Stack>
        </Box>
      );
    case VCDisplayMode.Combined:
    case VCDisplayMode.CombinedWithoutImage:
      return (
        <Box className="VisualChat__outer" style={{ ...vch.outerBoxStyle }}>
          <Stack fill>
            {/* Profile picture */}
            {displayMode === VCDisplayMode.CombinedWithoutImage
              ? null
              : coolImage}
            {/* Name and message */}
            <Stack.Item
              grow
              style={{ ...vch.messageStyle }}
              className="coolcoolflash VisualChat__message"
            >
              <span>{vch.nameFull}</span>
              <Box
                id="vcmsg"
                dangerouslySetInnerHTML={{ __html: vch.body_text }}
              />
            </Stack.Item>
          </Stack>
        </Box>
      );
    case VCDisplayMode.PreCompiled:
    case VCDisplayMode.PreCompiledWithoutImage:
      return (
        <Box className="VisualChat__outer" style={{ ...vch.outerBoxStyle }}>
          <Stack fill>
            {/* Profile picture */}
            {displayMode === VCDisplayMode.PreCompiledWithoutImage
              ? null
              : coolImage}
            {/* Name and message */}
            <Stack.Item
              grow
              style={{ ...vch.messageStyle }}
              className="coolcoolflash VisualChat__message"
            >
              <Box
                id="vcmsg"
                dangerouslySetInnerHTML={{ __html: vch.compiled_message }} // this one has everything
              />
            </Stack.Item>
          </Stack>
        </Box>
      );

    default:
      return (
        <div>
          {vch.nameFull}
          {vch.body_text}
        </div>
      );
  }
}

function IsPFPLink(link: string): boolean {
  try {
    const url = new URL(link);
    return url.protocol === 'http:' || url.protocol === 'https:';
  } catch {
    return false;
  }
}

enum VCDisplayMode {
  Full = 'Full',
  Combined = 'Combined',
  PreCompiled = 'PreCompiled',
  FullWithoutImage = 'FullWithoutImage',
  CombinedWithoutImage = 'CombinedWithoutImage',
  PreCompiledWithoutImage = 'PreCompiledWithoutImage',
}

function DetermineDisplayMode(saymode: VCSaymode): VCDisplayMode {
  let displayMode: VCDisplayMode;
  switch (saymode) {
    case VCSaymode.Emote:
    case VCSaymode.Subtle:
      displayMode = VCDisplayMode.PreCompiled;
      break;
    case VCSaymode.EmoteQuick:
      displayMode = VCDisplayMode.PreCompiledWithoutImage;
      break;
    case VCSaymode.Radio:
      displayMode = VCDisplayMode.PreCompiledWithoutImage;
      break;
    default:
      displayMode = VCDisplayMode.Full;
      break;
  }
  return displayMode;
}

// goes through every single setting provided, and logs what settings are not present
function DebugWhatsMissing(settingsData: VCSettingDataPack) {
  for (const key in VCSDPEnum) {
    if (settingsData[VCSDPEnum[key]] === undefined) {
      logger.error(`Missing settingsData for key: ${VCSDPEnum[key]}`);
      continue;
    }
    if (settingsData[VCSDPEnum[key]].value === undefined) {
      logger.error(`Missing value for settingsData key: ${VCSDPEnum[key]}`);
    }
  }
}

function cssPropertiesToString(style: React.CSSProperties): string {
  return Object.entries(style)
    .map(([key, value]) => `${key}: ${value}`)
    .join('; ');
}
