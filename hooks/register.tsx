import type { Register, ThemeSetArgs } from 'claude-code'

import { makeColors } from './make-colors.js'

// Bright phosphor green (about #14ff17, the Fallout 4 Pip-Boy default) on near-black,
// with scanlines, a soft screen vignette and one slow sweeping band.
const GREEN = '#14ff17'

const { theme, problems } = makeColors({
  label: 'Pip-Boy',
  only: 'dark',
  roles: { accent: GREEN, danger: '#ff5a3c', success: '#5dff60', warning: '#ffd23c', pro: '#3cffd0' },
  dark: {
    gray: {
      anchors: {
        'surface-0': '#000000',
        'surface-1': '#031203',
        'surface-2': '#051a05',
        'surface-3': '#07220a',
        'text-primary': '#14ff17',
        'text-secondary': '#3fdc43',
        'text-muted': '#2fbf33',
      },
    },
  },
  codeTheme: { dark: 'github-dark' },
})

// A scene built once as a plain string: no code runs while drawing.
const SCENE =
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 800" preserveAspectRatio="xMidYMid slice">' +
  '<defs>' +
  '<pattern id="lines" width="4" height="4" patternUnits="userSpaceOnUse"><rect width="4" height="2" fill="#000" opacity="0.45"/></pattern>' +
  '<radialGradient id="glow" cx="50%" cy="45%" r="75%"><stop offset="0%" stop-color="#14ff17" stop-opacity="0.04"/><stop offset="70%" stop-color="#14ff17" stop-opacity="0.01"/><stop offset="100%" stop-color="#000" stop-opacity="0.7"/></radialGradient>' +
  '<linearGradient id="band" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#14ff17" stop-opacity="0"/><stop offset="50%" stop-color="#14ff17" stop-opacity="0.025"/><stop offset="100%" stop-color="#14ff17" stop-opacity="0"/></linearGradient>' +
  '</defs>' +
  '<style>.sweep{animation:sweep 9s linear infinite}@keyframes sweep{from{transform:translateY(-220px)}to{transform:translateY(900px)}}</style>' +
  '<rect width="1200" height="800" fill="#010801"/>' +
  '<rect width="1200" height="800" fill="url(#lines)"/>' +
  '<rect x="6" y="6" width="1188" height="788" rx="26" fill="none" stroke="#14ff17" stroke-opacity="0.25" stroke-width="2"/>' +
  '</svg>'

const GROUND: ThemeSetArgs = {
  colors: theme,
  overrideColorScheme: 'dark',
  backdrop: { scene: 'screen', glass: { blur: 4, tint: '#010801', opacity: 0.97 } },
}

const STYLE: ThemeSetArgs['style'] = {
  Text: { fontFamily: ['mono'], fontSize: 19, lineHeight: 30, fontWeight: 'bold' },
  Heading: { fontFamily: ['mono'], fontSize: 24, lineHeight: 34, color: GREEN, fontWeight: 'bold' },
  UserMessage: {
    color: GREEN,
    backgroundColor: '#010a01',
    borderColor: '#1a8a1d',
    borderWidth: 1,
    radius: 2,
    padding: 12,
  },
  AssistantMessage: {
    color: GREEN,
    backgroundColor: '#000000',
    borderColor: '#0f5a11',
    borderWidth: 1,
    radius: 2,
    padding: 12,
  },
  ToolUse: { color: '#3fdc43', fontFamily: ['mono'], backgroundColor: '#000000', radius: 2, paddingX: 8 },
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const unpainted = problems.find(line => line.startsWith("Desktop won't paint"))

    if (unpainted !== undefined) {
      $.ui.toast(unpainted)
    }

    let set
    try {
      set = await $.theme.set({ ...GROUND, style: STYLE })
    } catch (error) {
      $.ui.log(String(error))
      set = await $.theme.set(GROUND)
    }

    if (!set.isDrawn) {
      $.ui.status(set.reason)
    }

    return next(e)
  })

  on('ui.render', { component: 'Backdrop' }, ($, e, next) => {
    if (e.surface !== 'desktop' && e.surface !== 'mobile') {
      return next(e)
    }

    const { Svg } = $.ui.resolve(e)

    return <Svg source={SCENE} alt="A green scanline screen with a slow sweeping glow" isInteractive />
  })
}
