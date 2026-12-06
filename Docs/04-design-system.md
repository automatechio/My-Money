04: Design System & UI/UX Specification

Document Control

Item	Value
Product	Rasīd
Role	Authoritative UI, UX, theming and component reference
Default theme	Dark
Alternate themes	Light, Midnight Gold
Design method	Token-driven, component-first
Framework	Flutter (Material 3 base, custom theme layer)
Navigation	4 tabs + global quick-add
Accessibility target	WCAG AA contrast, 48 dp targets, reduced-motion support
Authority	Wins over other docs on visual and interaction matters; loses to docs/03-data-model.md on data and AGENTS.md on principles

Core idea for the agent: every colour, size, radius, spacing, duration and text style is a named token. Widgets never hard-code a raw value. A change to one token propagates to every screen, popup and component automatically. This is non-negotiable.

1. Design Philosophy

Rasīd should feel like a calm, precise financial instrument, not a noisy consumer app. Money apps earn trust through restraint, clarity and consistency.

1.1 Design principles

1. Clarity over decoration. Every pixel serves comprehension. Numbers are the hero.
2. Calm confidence. Deep, quiet backgrounds. Colour is used sparingly and meaningfully, mostly to signal financial state.
3. One primary action per screen. The eye should always know where to go next.
4. Motion with meaning. Animation explains change: a balance moving, a bar filling, a sheet arriving. Never animation for spectacle.
5. Reality legibility. A user glancing for two seconds must read their balance and budget state correctly.
6. Consistency is a feature. The same component looks and behaves identically everywhere, because it is literally the same component.
7. Accessible by default. Contrast, target size, text scaling and non-colour state cues are built in, not retrofitted.

1.2 Design personality

Attribute	Expression
Trustworthy	Stable layouts, precise alignment, tabular numerals
Modern	Soft shadows, generous radius, refined typography
Focused	Deep neutral canvas, single accent, disciplined colour
Responsive	Immediate visual feedback on every tap
Human	Friendly empty states, plain-language messages

2. Token Architecture

This is the backbone of the system. Follow it exactly.

2.1 Three token tiers
Tier 1: Primitive tokens Raw values. Never used directly in widgets. Tier 2: Semantic tokens Meaning-based. Used by components. Theme-aware. Tier 3: Component tokens Component-specific values derived from semantic tokens.

Text

Primitive example: violet500 = #6B3FE7, space4 = 16.0, radiusLg = 20.0.

Semantic example: colorAccent, colorSurface, colorTextPrimary, colorStateOver. These change per theme. A widget asks for colorSurface, not #15151F.

Component example: cardPadding, buttonHeight, progressBarTrackColor. Derived from semantic tokens.

2.2 Why three tiers
Designers change primitives to rebrand.
Themes remap semantics without touching widgets.
Components read semantics, so one theme switch restyles the whole app.
A new theme is just a new semantic map; zero widget edits.
2.3 File layout
lib/core/theme/ tokens/ primitive_colors.dart Tier 1 raw colours primitive_dimensions.dart Tier 1 spacing, radius, sizes primitive_durations.dart Tier 1 animation timings primitive_typography.dart Tier 1 font families, weights, raw sizes semantic/ app_color_scheme.dart Tier 2 colour contract (abstract) dark_color_scheme.dart Dark theme implementation light_color_scheme.dart Light theme implementation midnight_gold_color_scheme.dart Third theme implementation app_spacing.dart Tier 2 spacing semantics app_radii.dart Tier 2 radius semantics app_elevation.dart Tier 2 shadow semantics app_motion.dart Tier 2 motion semantics app_text_styles.dart Text style set, theme-aware app_theme.dart Assembles ThemeData + extensions per theme app_theme_extension.dart ThemeExtension carrying custom tokens

Text
Copy
2.4 How widgets read tokens
Custom tokens that Material's ThemeData does not natively carry are delivered through a ThemeExtension. Widgets read them like this:

dart
Copy
final tokens = Theme.of(context).extension<AppTokens>()!;
Container(color: tokens.color.surface, padding: EdgeInsets.all(tokens.space.md));
Rules:

A widget never writes Color(0xFF...), EdgeInsets.all(16), BorderRadius.circular(20) or Duration(milliseconds: 250) as a literal.
Every such value comes from tokens.
This guarantees that editing one token restyles every screen and popup.
3. Colour System
3.1 Primitive palette (Tier 1)
These are raw values. Widgets never use them directly.

Neutrals (shared scale):

Token	Hex
neutral0	#FFFFFF
neutral50	#F7F7FB
neutral100	#ECECF3
neutral200	#D9D9E3
neutral300	#B8B8C6
neutral400	#8E8EA0
neutral500	#6B6B7B
neutral600	#4A4A58
neutral700	#2E2E3A
neutral800	#1E1E28
neutral850	#181820
neutral900	#121218
neutral950	#0C0C11
Copy table
Copy for Sheets
Brand (violet):

Token	Hex
violet300	#B9A3F5
violet400	#8E6BEF
violet500	#6B3FE7
violet600	#5A32C9
violet700	#47269E
Copy table
Copy for Sheets
Financial-state colours (semantic meaning fixed across themes):

Token	Hex	Meaning
green400	#35C98A	Under budget, income, positive
green500	#1FA971	Strong positive
amber400	#F0B64B	Approaching limit, attention
amber500	#E8A317	Warning
red400	#F2686C	Over budget, expense emphasis
red500	#E5484D	Overspent, error
blue400	#4CA7F5	Information, transfers
teal400	#2FB8C4	Savings accent
Copy table
Copy for Sheets
Midnight Gold accent (third theme):

Token	Hex
gold300	#E8D28A
gold400	#D9B85C
gold500	#C79A3B
Copy table
Copy for Sheets
3.2 Semantic colour contract (Tier 2)
Every theme must implement this exact contract. Widgets only use these names.

dart
Copy
abstract interface class AppColorScheme {
  // Surfaces
  Color get background;        // app canvas
  Color get surface;           // cards, sheets
  Color get surfaceRaised;     // elevated card, menu
  Color get surfaceSunken;     // input wells, tracks
  Color get surfaceOverlay;    // scrim behind modals

  // Borders & dividers
  Color get border;            // default hairline
  Color get borderStrong;      // focused / emphasised
  Color get divider;

  // Text
  Color get textPrimary;       // balances, titles
  Color get textSecondary;     // labels, captions
  Color get textTertiary;      // hints, disabled
  Color get textOnAccent;      // text on accent fills
  Color get textInverse;       // text on opposite surface

  // Accent / brand
  Color get accent;            // primary actions
  Color get accentHover;
  Color get accentPressed;
  Color get accentSubtle;      // tinted background
  Color get accentOnSubtle;    // text/icon on accentSubtle

  // Financial state
  Color get income;            // positive money in
  Color get expense;           // money out emphasis
  Color get transfer;          // neutral movement
  Color get savings;           // savings accent

  // Budget state (progress)
  Color get stateNormal;       // < 70%
  Color get stateAttention;    // 70% to alert threshold
  Color get stateWarning;      // alert threshold to 100%
  Color get stateOver;         // > 100%

  // Feedback
  Color get success;
  Color get warning;
  Color get error;
  Color get info;

  // Interactive helpers
  Color get focusRing;
  Color get selectionTint;
  Color get skeletonBase;
  Color get skeletonHighlight;
}
3.3 Dark theme (default)
Semantic	Primitive
background	neutral950 (#0C0C11)
surface	neutral850 (#181820)
surfaceRaised	neutral800 (#1E1E28)
surfaceSunken	neutral900 (#121218)
surfaceOverlay	rgba(0,0,0,0.60)
border	rgba(255,255,255,0.08)
borderStrong	rgba(255,255,255,0.16)
divider	rgba(255,255,255,0.06)
textPrimary	#F4F4F8
textSecondary	#A9A9B8
textTertiary	#9999A9
textOnAccent	#FFFFFF
accent	violet500 (#6B3FE7)
accentHover	violet400
accentPressed	violet600
accentSubtle	rgba(107,63,231,0.16)
accentOnSubtle	violet300
income	green400
expense	#F4F4F8 (expense amounts use neutral text + minus sign, not red, to avoid alarm; red reserved for over-budget)
transfer	blue400
savings	teal400
stateNormal	green400
stateAttention	amber400
stateWarning	amber500
stateOver	red500
success	green400
warning	amber500
error	red500
info	blue400
focusRing	violet400
selectionTint	rgba(107,63,231,0.20)
skeletonBase	neutral800
skeletonHighlight	neutral700
Copy table
Copy for Sheets
3.4 Light theme
Semantic	Primitive
background	neutral50 (#F7F7FB)
surface	neutral0 (#FFFFFF)
surfaceRaised	neutral0
surfaceSunken	neutral100 (#ECECF3)
surfaceOverlay	rgba(18,18,24,0.40)
border	rgba(18,18,24,0.10)
borderStrong	rgba(18,18,24,0.20)
divider	rgba(18,18,24,0.07)
textPrimary	#16161E
textSecondary	#55556A
textTertiary	#666678
textOnAccent	#FFFFFF
accent	violet500
accentHover	violet600
accentPressed	violet700
accentSubtle	rgba(107,63,231,0.10)
accentOnSubtle	violet700
income	green500
expense	#16161E
transfer	#2B7FD0
savings	#148A94
stateNormal	green500
stateAttention	amber500
stateWarning	#CF8A00
stateOver	red500
success	green500
warning	amber500
error	red500
info	#2B7FD0
focusRing	violet500
selectionTint	rgba(107,63,231,0.12)
skeletonBase	neutral100
skeletonHighlight	neutral50
Copy table
Copy for Sheets
3.5 Midnight Gold theme (third, imagined)
A warm, premium dark theme: near-black ink-blue canvas with a champagne-gold accent. For users who want the calm of dark mode with a luxury feel. Financial-state colours stay readable but are tuned slightly warmer.

Semantic	Value
background	#0B0E14
surface	#141922
surfaceRaised	#1B222D
surfaceSunken	#0E131B
surfaceOverlay	rgba(2,4,8,0.64)
border	rgba(216,184,92,0.14)
borderStrong	rgba(216,184,92,0.30)
divider	rgba(255,255,255,0.06)
textPrimary	#F3EEE2
textSecondary	#AEB0A4
textTertiary	#A3A799
textOnAccent	#1A1405
accent	gold400 (#D9B85C)
accentHover	gold300
accentPressed	gold500
accentSubtle	rgba(217,184,92,0.14)
accentOnSubtle	gold300
income	#45C58C
expense	#F3EEE2
transfer	#6FB4E0
savings	#4FC9B0
stateNormal	#45C58C
stateAttention	#E8C062
stateWarning	#E0A23A
stateOver	#E86A66
success	#45C58C
warning	#E0A23A
error	#E86A66
info	#6FB4E0
focusRing	gold300
selectionTint	rgba(217,184,92,0.18)
skeletonBase	#1B222D
skeletonHighlight	#242C38
Copy table
Copy for Sheets
3.6 Colour usage rules
The tertiary text colours above were adjusted in A3 to meet 4.5:1 contrast on every standard surface. The original specified values did not meet that target.
Expense amounts are neutral text + a minus sign. Red is reserved exclusively for over-budget and error. This keeps the app calm; constant red on every purchase trains the eye to ignore it.
Income amounts use the income colour + a plus sign.
Never signal state by colour alone. Always pair with an icon, label, or the minus/plus sign (accessibility).
Accent is for primary action only. Do not paint large areas with accent. One accent button per screen region.
Budget-state colours map to progress only, never to decorative surfaces.
Contrast minimum: text on its surface must meet WCAG AA (4.5:1 for body, 3:1 for large text). The agent must verify in ticket for theme setup.
4. Typography
4.1 Font families
Role	Font	Fallback
Display / balances	Space Grotesk	system sans
Body / UI	Inter	system sans
Numbers	Inter with tabular figures (fontFeatures: [FontFeature.tabularFigures()])	—
Copy table
Copy for Sheets
Fonts are bundled as local assets for offline use, loaded through google_fonts with asset fallback. Never fetch fonts at runtime in release.

4.2 Type scale (Tier 2 text styles)
All sizes in logical pixels. Line heights as multipliers. All respect system text scaling.

Token	Font	Size	Weight	Line	Use
displayXL	Space Grotesk	40	600	1.1	Hero balance, net worth
displayL	Space Grotesk	32	600	1.15	Screen balance
headingL	Space Grotesk	24	600	1.2	Screen titles
headingM	Space Grotesk	20	600	1.25	Section titles, sheet titles
headingS	Inter	17	600	1.3	Card titles
bodyL	Inter	16	400	1.4	Primary body
bodyM	Inter	14	400	1.45	Default UI text
bodyS	Inter	13	400	1.45	Secondary text
label	Inter	13	500	1.3	Buttons, tabs, chips
caption	Inter	12	400	1.35	Captions, timestamps
overline	Inter	11	600	1.3	Uppercase section labels, +0.6 letter spacing
numericL	Inter tabular	28	600	1.1	Large amounts in lists
numericM	Inter tabular	16	500	1.2	Row amounts
numericS	Inter tabular	13	500	1.2	Small amounts, deltas
Copy table
Copy for Sheets
4.3 Typography rules
Money values always use a numeric* or display* style with tabular figures so digits align in columns.
Never exceed two font families on one screen.
Respect MediaQuery.textScaler. Test layouts at 1.3x text scale; nothing may clip or overlap.
Titles use Space Grotesk; everything else uses Inter.
Currency suffix (EGP) uses the same style as the amount but textSecondary colour and slightly reduced size where shown inline.
5. Spacing, Radius, Elevation
5.1 Spacing scale (Tier 1, 4 pt base)
Token	Value
space0	0
space1	4
space2	8
space3	12
space4	16
space5	20
space6	24
space8	32
space10	40
space12	48
space16	64
Copy table
Copy for Sheets
Semantic aliases: xs=4, sm=8, md=16, lg=24, xl=32, xxl=48.

Layout defaults: screen horizontal padding = md (16). Card padding = md. Section gap = lg (24). Between related rows = sm (8).

5.2 Radius scale
Token	Value	Use
radiusXs	8	Chips, small inputs
radiusSm	12	Buttons, fields
radiusMd	16	Cards
radiusLg	20	Sheets, large cards
radiusXl	28	Bottom-sheet top corners
radiusFull	999	Pills, avatars, FAB
Copy table
Copy for Sheets
5.3 Elevation (shadows)
Dark themes use subtle shadows plus a faint top highlight border for separation, since shadows read weakly on dark surfaces.

Token	Dark	Light
elevation0	none	none
elevation1	y2 blur8 rgba(0,0,0,0.40) + 1px top border highlight	y1 blur3 rgba(18,18,24,0.08)
elevation2	y6 blur20 rgba(0,0,0,0.50)	y4 blur12 rgba(18,18,24,0.10)
elevation3	y12 blur32 rgba(0,0,0,0.55)	y10 blur28 rgba(18,18,24,0.14)
Copy table
Copy for Sheets
Cards use elevation1, menus and sheets use elevation2, modals use elevation3.

6. Motion System
Motion must feel intentional, quick and natural. Every animation reads a token, so timing can be tuned globally or disabled for reduced-motion.

6.1 Duration tokens
Token	ms	Use
durationInstant	90	State tint on tap
durationFast	160	Button press, chip toggle, ripple
durationBase	240	Standard transitions, fades
durationMedium	340	Sheet in/out, progress fill
durationSlow	520	Donut sweep, savings jar fill
durationDeliberate	720	Celebratory moments only (goal reached)
Copy table
Copy for Sheets
6.2 Easing tokens
Token	Curve	Use
easeStandard	Cubic(0.2, 0, 0, 1)	Most transitions
easeDecelerate	Cubic(0.05, 0.7, 0.1, 1)	Entering elements
easeAccelerate	Cubic(0.3, 0, 1, 1)	Exiting elements
easeEmphasized	Cubic(0.2, 0, 0, 1) with longer duration	Hero changes
easeSpring	spring (stiffness 180, damping 22)	Playful feedback: FAB, toggles
Copy table
Copy for Sheets
6.3 Required micro-interactions
These are mandatory. Each must use motion tokens.

Interaction	Behaviour
Button press	Scale to 0.97, accent darkens to accentPressed, over durationFast, easeStandard. Release springs back.
Card tap	Surface lifts (elevation1 → elevation2) and scales to 0.99 on press.
Tab switch	Active icon fills and tints accent; label weight 500; a 2px accent indicator slides under the active tab over durationBase.
FAB open	FAB rotates its + to x, quick-action sheet rises with easeDecelerate over durationMedium; backdrop scrim fades in.
Amount keypad entry	Each digit press nudges the amount display up 2px and back (durationInstant), giving tactile feedback.
Save success	Button morphs to a check, brief success tint, then the sheet dismisses.
Balance change	New balance counts up/down from old to new value over durationMedium using an animated number (digit roll), not an instant swap.
Progress bar fill	On first appear and on value change, the fill animates from previous value to new over durationMedium, easeStandard. The pace marker stays fixed.
Branch crosses threshold	At 80% the bar colour cross-fades to attention; at 100% it crosses to over, and the overflow stripe slides in. A subtle one-time shake (3px, durationFast) draws attention.
Donut update	Slices sweep to new proportions over durationSlow, easeEmphasized.
Savings jar fill	Liquid rises to the funded level over durationSlow; a gentle wave shimmer loops while visible. At target, a check stamps with easeSpring.
Subscription chip paid	Grey chip flips (rotateY) to ticked state over durationBase.
List item delete	Row collapses height and fades over durationBase; an undo snackbar slides up.
Snackbar / toast	Slides up with easeDecelerate, auto-dismisses, swipe to dismiss.
Sheet / dialog	Scrim fades; sheet translates from bottom with easeDecelerate; dismiss reverses with easeAccelerate.
Pull to refresh	Custom indicator using accent, not default spinner.
Pressable ripple	Ripple tinted selectionTint, radius-clipped to the component shape.
Error shake	Invalid save shakes the field 4px twice over durationFast.
Skeleton loading	Shimmer sweeps skeletonBase → skeletonHighlight on a 1.2s loop.
Copy table
Copy for Sheets
6.4 Reduced motion
When the OS reduced-motion setting is on, or AppMotion.reducedMotion is true:

Replace translate/scale/number-roll animations with simple opacity cross-fades at durationFast.
Keep the final visual state identical.
Disable looping shimmer and jar wave; show static states.
Never remove feedback entirely; a tap must still confirm visually.
The agent must route every animation through a MotionConfig helper that checks this flag, so the whole app honours it from one switch.

6.5 Performance rules for motion
Animate only transform, opacity and custom-painter progress. Avoid animating layout where it causes relayout of large lists.
Progress visuals use CustomPainter with shouldRepaint gated on value change.
No animation runs when its widget is off-screen.
60 fps is the target; 120 fps where the device supports it.
7. Iconography
Use a single consistent icon set (outlined, 2px stroke, 24px grid). Recommended: Lucide or Phosphor, bundled locally.
Inline SVG or an icon font, never emoji, for UI icons (menu, cart, add, filters, state).
Financial-state cues pair an icon with colour: up-right arrow for income, down-left for expense, horizontal arrows for transfer, scale icon for rebalance.
Container and branch custom icons come from a curated icon registry (~40 icons) mapped by string key. The registry is the single source; both containers and branches pick from it.
Icon sizes: iconSm=16, iconMd=20, iconLg=24, iconXl=32.
8. Component Library
This is the heart of the design system. Every component is defined once in lib/shared/presentation/widgets/ and reused everywhere. A change to a component updates every screen and popup that uses it. Do not re-implement a card, button or bar inside a feature screen.

8.1 Component conventions
Every component reads tokens from the theme. No literals.
Every component exposes a small, typed API (named parameters), documented with a doc comment.
Every interactive component has: default, hover (where relevant), pressed, focused, disabled and loading states.
Every component is RTL-safe (directional padding/alignment).
Every component declares its semantics label for screen readers.
Each component has a widget test and, where visual, a golden test.
Components never fetch data or call repositories. They receive view data and emit callbacks.
8.2 Core components
AppButton

Variants: primary (accent fill), secondary (surfaceRaised fill), tonal (accentSubtle), ghost (text only), danger (error).
Sizes: sm (36h), md (48h), lg (56h).
States: idle, pressed (scale 0.97), loading (inline spinner, label hidden), disabled (reduced opacity, no ripple), success (check morph).
Full-width option for primary CTAs.
Props: label, onPressed, variant, size, leadingIcon, trailingIcon, isLoading, isFullWidth.
AppIconButton — square tap target ≥44, ripple clipped to circle, optional badge dot.

AppCard — surface, radiusMd, elevation1, md padding, optional onTap (adds press animation), optional leading icon slot, trailing slot.

MoneyText — renders a Money value. Props: money, style, showSign, showCurrency, colorBySign, obscured. Handles tabular figures, plus/minus sign, currency suffix, and the hide-balances obscured state (•••• EGP). Every amount in the app uses this; changing money display is a one-file change.

AnimatedMoneyText — same API, animates digit roll on value change (durationMedium), honouring reduced motion.

ContainerCard — icon chip (container colour), name, type/last-activity caption, MoneyText balance, optional rebalance-due badge. Press animation. Used on Home and in pickers.

BalanceHeader — large displayL balance via AnimatedMoneyText, currency, subtitle (last activity / last rebalanced), used on container detail and Home total.

ProgressBarWithPace — the key budget component.

Track (surfaceSunken), fill (state colour), rounded caps.
A thin vertical pace marker at elapsedFraction.
Overflow state: beyond 100%, fill clamps and a diagonal striped stateOver segment slides in past the end cap with a +over label.
Props: usedBp, paceBp, state, height, showOverflow.
Animates fill on value change; pace marker fixed. CustomPainter.
BudgetDonut — ring split by branch colour, each slice sized by limit, fill saturation rising with usage. Centre slot shows "Left this month" via MoneyText. Animated sweep on data change. Tap a slice → branch detail. CustomPainter.

SavingsProgress (jar) — vessel that fills to funded fraction with a looping wave (static when reduced motion). Check stamp at target. Props: fundedBp, target, reached.

SubscriptionChips — wrap of chips, each flips grey→ticked when paid. Props: items (label, paid).

StatePill — small label+icon pill showing budget state text ("On track", "Watch pace", "Overspent"). Never colour alone.

AmountKeypad — large numeric pad (0–9, decimal, backspace). Opens first on entry forms. Big targets (≥56h keys), haptic-feel nudge on press, long-press backspace clears. Emits a validated Money.

AppTextField — label, input, helper, error, leading/trailing icon, focus ring, error shake. States: default, focused, error, disabled.

AppSheet — standardised bottom sheet: grab handle, title row (title + close), scrollable body, pinned footer action area. All modals use this so popups are visually identical everywhere.

AppDialog — centered dialog using the same tokens for destructive confirmations.

IconColorPicker — grid of registry icons + palette swatches. Shared by container and branch editors. Live preview chip.

SegmentedToggle — e.g. the % / EGP switch on branch limits, and Purchase/Income direction. Animated thumb slide.

FilterBar / FilterChips — horizontal scroll of toggleable chips for Activity and logs.

EmptyState — illustration slot (simple line art or icon), title, one-line body, one primary action. Every list uses it.

ErrorState — icon, plain message mapped from a typed failure, retry action.

LoadingSkeleton — shimmer placeholders shaped like the real content (card skeleton, row skeleton, donut skeleton).

AppSnackbar — success/info/error variants, optional undo action, swipe to dismiss.

SectionHeader — overline label + optional trailing action ("See all").

QuickActionSheet — the FAB sheet: Purchase, Income, Transfer, each a large tappable row with icon and subtitle.

AppTabBar — the 4-tab bottom bar: icon + label, animated fill and sliding indicator, elevated surface, safe-area aware, FAB notch or floating FAB above it.

8.3 Component state matrix (apply to all interactive components)
State	Visual cue
Default	Base tokens
Hover (pointer devices)	Slight surface lighten / accentHover
Pressed	Scale 0.97–0.99, pressed colour, durationFast
Focused	focusRing 2px outline offset 2px
Selected	selectionTint background / accent indicator
Disabled	Opacity ~0.4, no ripple, no press scale
Loading	Inline spinner, content hidden, width preserved
Error	Error border + shake
Success	Brief success tint / check morph
Copy table
Copy for Sheets
9. Layout & Navigation
9.1 Four-tab shell
Tab	Icon	Root content
Home	wallet	Net worth header, this-month mini donut, container cards
Plan	donut/chart	Income plan, branch cards, progress
Activity	list	Combined entry log, search, filters
Settings	gear	Security, preferences, categories, backup
Copy table
Copy for Sheets
Bottom bar uses AppTabBar, elevation2, safe-area padding, blurred/solid surface.
Active tab: filled icon, accent tint, label weight 500, sliding 2px indicator.
A single FAB (accent, radiusFull, elevation2) floats above the bar on Home, Plan, Activity. Opens QuickActionSheet. Hidden on Settings.
Tapping the active tab scrolls its root to top, then pops to root.
9.2 Screen scaffold
Every screen uses AppScaffold:

Large-title app bar that collapses to a compact title on scroll.
Consistent horizontal padding (md).
Scroll-aware elevation on the app bar.
Pull-to-refresh where data benefits.
Standard empty/loading/error slots.
9.3 Responsive rules
Design baseline: 360–430 dp width phones.
Scale gracefully to 600 dp+ (large phones, foldables) by increasing max content width and using a centered column (max ~560 dp) rather than stretching cards edge to edge.
All touch targets ≥48 dp.
Never hide primary content behind horizontal scroll.
9.4 RTL
Use EdgeInsetsDirectional, AlignmentDirectional, start/end everywhere.
Progress bars, donuts and pace markers must mirror correctly in RTL.
Icons that imply direction (back, transfer arrows) mirror; brand and state icons do not.
Build Arabic-ready now even though MVP ships English.
10. Theming Mechanics
10.1 AppTokens ThemeExtension
A single AppTokens object carries all custom semantics into the theme:

dart
Copy
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  final AppColorScheme color;
  final AppSpacing space;
  final AppRadii radius;
  final AppElevation elevation;
  final AppMotion motion;
  final AppTextStyles text;
  // copyWith + lerp implemented for smooth theme transitions.
}
lerp is implemented so switching themes cross-fades smoothly over durationMedium instead of snapping.
Material's ColorScheme, TextTheme, button themes, input themes etc. are also populated from the same tokens, so stock Material widgets match.
10.2 Theme selection
settings.theme_mode stores system | light | dark | midnight_gold. (Extend the enum in the schema if adding the third option; note it in a schema version bump.)
Default on first launch: Dark.
"System" maps to Dark or Light by OS setting; Midnight Gold is an explicit choice.
Theme is applied at MaterialApp.theme/darkThemeThemeMode plus the selected AppTokens extension.
Changing theme in Settings previews live (the whole app cross-fades).
10.3 Adding a future theme
To add a theme later, implement one new AppColorScheme and register it. No widget changes, no screen changes. This is the payoff of the token system. Document each new theme in this file.

11. Screen-by-Screen Visual Notes
Brief visual intent per screen. Behaviour and data live in docs/01-prd.md.

Home — Big net-worth balance up top (AnimatedMoneyText, displayXL). Hide-balances eye toggle. A compact BudgetDonut mini-card with "left this month" and top-3 attention branches. Then a vertical list of ContainerCards with drag-to-reorder. FAB floating bottom-right.

Container detail — BalanceHeader, a row of four actions (Purchase, Income, Transfer, Rebalance) as tonal buttons, rebalance-due hint if applicable, then the day-grouped log with running balance and branch tags. Backdated entries clearly dated.

Entry form (purchase/income) — Opens as AppSheet. AmountKeypad is primary and focused. Below: container picker, title, category, branch (with live budget hint line that recolours), date, note. SegmentedToggle for direction. Primary "Save" + "Save & add another".

Transfer — From/To container pickers with a swap button between them (tapping swaps source/destination with a quick animation), amount, fee, note.

Rebalance — Shows app balance large, an input for the real amount, then a prominent animated difference figure (green if positive, neutral/red if negative), then reason options as selectable rows. History list below.

Plan — Period selector at top, BudgetDonut overview with "left this month" centre, a day/pace line, then branch cards each with ProgressBarWithPace, StatePill, remaining and safe-per-day. Unassigned/Over chip prominent. Add-income and add-branch actions.

Branch detail — Large progress visual appropriate to kind (bar for spend/bills, SavingsProgress jar for save, shrinking bar for debt), safe-per-day, pace status, tagged-entry list, 6-month history mini-bars.

Activity — Search field, FilterChips row, infinite list of entry rows (icon, title, container, branch tag, MoneyText). Sticky day headers.

Settings — Grouped list: Appearance (theme selector with live swatches for Dark/Light/Midnight Gold), Security, Plan (month start day, reminders), Categories & branch mapping, Backup, About.

12. Accessibility
Contrast meets WCAG AA in all three themes; verify each semantic text-on-surface pair.
All interactive targets ≥48 dp.
State never by colour alone: pair icon/label/sign.
Respect textScaler; test at 1.0, 1.3, 1.6. No clipping.
Every icon-only button has a semantics label.
Charts (donut, bars) expose a textual summary for screen readers ("Food, 64% used, 1,800 EGP left").
Honour reduced-motion.
Focus order is logical; keyboard/switch navigation works on forms.
Error messages are specific and tell the user how to fix the problem.
Minimum body text size 13; avoid lighter than textSecondary for essential text.
13. Design-to-Code Contract (for designers and developers)
So a real designer or another developer can read and extend the code:

Single source of truth is tokens. Designers hand off token values (colour, spacing, type, motion); developers map them in lib/core/theme/. A redesign changes tokens, not widgets.
Naming parity. Design tool styles use the same names as code tokens (surfaceRaised, headingM, durationMedium). No translation layer.
One component, one file, one API. Each component's props mirror the design component's properties. Reviewers can diff a component in isolation.
Doc comments on every component describing purpose, props and states.
Golden tests capture each component in each theme so visual regressions are caught.
A living component gallery screen (debug-only route /_gallery) renders every component in every state and every theme. This is the developer's and designer's shared reference. Build it alongside the components.
No magic numbers in feature code. If a reviewer sees a raw literal, it is a bug.
Changelog for the design system kept at the bottom of this file; every token or component change is noted.
14. Definition of Done (UI tickets)
A UI ticket is done only when:

 No raw colour, size, radius, duration or text-size literal appears in feature or widget code; all come from tokens.
 The component/screen renders correctly in Dark, Light and Midnight Gold.
 Default, pressed, focused, disabled, loading, empty and error states exist where applicable.
 Layout is RTL-safe and survives 1.3x text scale with no clipping.
 Reduced-motion path is handled.
 Semantics labels are present; contrast meets AA.
 Reusable components are used, not re-implemented inline.
 Widget test present; golden test for visual components.
 The component appears in the gallery screen.
15. Design System Changelog
Date	Change
2026-12-05	Initial design system: token architecture, three themes (Dark default, Light, Midnight Gold), typography, motion, component library.
Copy table
Copy for Sheets
Every future visual or token change adds a row here.

16. Next Step
Use these tokens and components to drive the build. The next file, docs/05-build-plan.md, orders the work into tickets. Theme tokens and the core component library (section 8) plus the gallery screen (section 13.6) should be built early, right after the database, so every later screen composes from ready-made, theme-aware components.
