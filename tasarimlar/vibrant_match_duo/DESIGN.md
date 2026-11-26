---
name: Vibrant Match Duo
colors:
  surface: '#fcf8ff'
  surface-dim: '#dad5ff'
  surface-bright: '#fcf8ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f6f1ff'
  surface-container: '#f0ebff'
  surface-container-high: '#eae5ff'
  surface-container-highest: '#e4dfff'
  on-surface: '#1a163c'
  on-surface-variant: '#474555'
  inverse-surface: '#2f2c52'
  inverse-on-surface: '#f3eeff'
  outline: '#787587'
  outline-variant: '#c8c4d8'
  surface-tint: '#5741e2'
  primary: '#3f20cb'
  on-primary: '#ffffff'
  primary-container: '#5842e3'
  on-primary-container: '#dbd5ff'
  inverse-primary: '#c6bfff'
  secondary: '#b42529'
  on-secondary: '#ffffff'
  secondary-container: '#fe5b57'
  on-secondary-container: '#600009'
  tertiary: '#634000'
  on-tertiary: '#ffffff'
  tertiary-container: '#835600'
  on-tertiary-container: '#ffd397'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#e4dfff'
  primary-fixed-dim: '#c6bfff'
  on-primary-fixed: '#160066'
  on-primary-fixed-variant: '#3e1eca'
  secondary-fixed: '#ffdad7'
  secondary-fixed-dim: '#ffb3ad'
  on-secondary-fixed: '#410004'
  on-secondary-fixed-variant: '#920415'
  tertiary-fixed: '#ffddb2'
  tertiary-fixed-dim: '#ffb94e'
  on-tertiary-fixed: '#291800'
  on-tertiary-fixed-variant: '#624000'
  background: '#fcf8ff'
  on-background: '#1a163c'
  surface-variant: '#e4dfff'
typography:
  display-score:
    fontFamily: Rubik
    fontSize: 44px
    fontWeight: '800'
    lineHeight: 48px
    letterSpacing: -0.02em
  display-score-mobile:
    fontFamily: Rubik
    fontSize: 36px
    fontWeight: '800'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Rubik
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 38px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Rubik
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 30px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Rubik
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 26px
  body-lg:
    fontFamily: Rubik
    fontSize: 16px
    fontWeight: '500'
    lineHeight: 24px
  body-md:
    fontFamily: Rubik
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-lg:
    fontFamily: Rubik
    fontSize: 14px
    fontWeight: '700'
    lineHeight: 18px
    letterSpacing: 0.04em
  label-md:
    fontFamily: Rubik
    fontSize: 12px
    fontWeight: '700'
    lineHeight: 16px
    letterSpacing: 0.06em
  label-sm:
    fontFamily: Rubik
    fontSize: 10px
    fontWeight: '600'
    lineHeight: 14px
    letterSpacing: 0.08em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 0.75rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 0.75rem
  space-lg: 1rem
  space-xl: 1.5rem
---

## Brand & Style

This design system establishes an energetic, tactile, and delightfully competitive atmosphere tailored for a head-to-head mobile memory card game. The visual personality balances casual arcade playfulness with crisp, modern digital product design. 

The aesthetic blends **modern tactile minimalism** with **subtle dimensional depth**. Cards, scoreboards, and action triggers possess a gentle, touch-friendly physical feel without drifting into full skeuomorphism. The design evokes focused excitement, delight during combo streaks, and immediate clarity during turn transitions. Key visual anchors include pill-shaped counters, rhythmic geometric card backs, and bouncy, high-visibility celebratory cues.

## Colors

The palette revolves around an electric indigo/violet foundation combined with warm, high-energy accents designed to differentiate Player 1 and Player 2.

- **Primary (`#5842E3`)**: Electric Indigo. Represents the core game mechanics, default interactive buttons, card backs, and Player 1's signature theme.
- **Secondary (`#FF5C58`)**: Coral Pop. Dedicated to Player 2, high-tempo alert states, and energetic counter-balances.
- **Tertiary (`#FFAE1A`)**: Radiant Amber. Used for star bonuses, matching combo streaks, multiplier badges, and celebration glows.
- **Neutral (`#232046`)**: Midnight Berry. A rich, high-contrast dark indigo for typography, structural borders, and critical UI accents.
- **Surface Canvas**: A creamy, ultra-soft lavender tint (`#F6F5FD`) forms the game board surface, preventing eye fatigue while making bright cards leap off the screen.

## Typography

Rubik powers the entire typography hierarchy. Its rounded corners and open geometric rhythm impart an instant warmth without sacrificing legible density at small sizes.

- Numbers and scores are set in high-weight variants (`display-score`, 800) with slight negative letter tracking for impactful tally readouts.
- UI badges, turn pills, and quick status labels leverage uppercase `label-*` tiers with expanded letter spacing to ensure rapid glanceability during active turn transitions.

## Layout & Spacing

The layout is built for mobile portrait viewports, optimized for single-thumb play and two-player split viewing.

- **Board Grid**: Cards adapt to either a 4x4 (16 cards) or 4x5 (20 cards) fluid grid, constrained to a maximum centered width of 480px. Gutters stay tight (`0.75rem`) to maximize tactile target size.
- **Player Scoreboard Zone**: Pinned to the top edge (or split vertically into top/bottom opposing consoles for face-to-face tabletop mode), occupying fixed heights with consistent padding.
- **Bottom Navigation / Action Bar**: Floating, pill-shaped control center housing surrender, hint, sound, and restart actions.

## Elevation & Depth

Visual hierarchy uses **tonal layering and tactile bottom-offset shadows** rather than blurry drop shadows, reinforcing a physical board game feeling:

- **Board Ground**: Flat, matte, pale lavender background (`#F6F5FD`).
- **Inactive / Idle Cards**: Crisp white face or patterned indigo back, supported by a 3px solid edge offset (`rgba(35, 32, 70, 0.12)`) simulating real card stock thickness.
- **Lifted / Selected Card**: Elevated with an 8px offset ambient shadow (`rgba(88, 66, 227, 0.28)`) and a subtle 1.04x scale transform.
- **Active Turn Indicator**: A pulsating, luminous halo (`0 0 16px rgba(88, 66, 227, 0.35)` for Player 1, or Coral for Player 2) that wraps the active player's HUD module.
- **Modals & Win Overlay**: 40% midnight berry backdrop blur with frosted white glass modal containers.

## Shapes

The interface embraces smooth, approachable contours (Level 2: Rounded). 

- Standard cards use `rounded-lg` (16px) corners for a pocket-sized deck feel.
- Interactive buttons, player turn badges, and score counters use pill shapes (`rounded-full`) to invite touch.
- Match icons and modal cards use consistent 16px to 24px corner radii to maintain friendly uniformity across all game panels.

## Components

### Memory Cards (Tiles)
- **Aspect Ratio**: 1:1 or 3:4 rounded rectangular tiles.
- **Back Face (Concealed)**: Deep indigo background adorned with a dual-tone geometric optical pattern (interlocking rings or geometric dice pips) in low-opacity lavender.
- **Front Face (Revealed)**: Pure white background with high-contrast, vibrantly rendered category symbols (fruits, retro toys, animals) centered with 20% internal padding.
- **Matched State**: Subtly reduced opacity (85%), framed by a 2px solid ring matching the player color who claimed the pair, then settled onto the board.

### Player Scoreboards
- Dual-capsule layout. Player 1 (Indigo) and Player 2 (Coral).
- Each capsule contains: avatar badge, player alias, current pairs matched counter, and streak multiplier chip.
- **Active State**: The active player's module expands subtly (+4px horizontal padding), gains a vivid border matching their theme, and displays an animated bouncing arrow indicator. The inactive player's module dims to 65% opacity.

### Interactive Buttons
- **Primary Arcade Button**: Solid fill with a 4px darker bottom lip shadow for a tactile click response. On press, the button translates down 2px.
- **Icon / Utility Action**: Pill-shaped or circular buttons with white background, 1.5px neutral outline, and vibrant color-fill icons.

### Combo & Turn Chips
- Pill chips carrying bold uppercase labels like `TURBO x2`, `P1 TURN`, or `MATCH!`.
- Rendered in radiant amber (`#FFAE1A`) with midnight text for instant status readouts.

### Celebration & Win Modal
- Emerges from the center with celebratory confetti bursts.
- Displays victorious player's avatar crowned in amber, finalized pair counts, accuracy percentage, and a full-width primary CTA button (`YENİDEN OYNA` / `PLAY AGAIN`).