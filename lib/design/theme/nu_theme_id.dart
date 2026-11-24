/// The 8 themes defined in `design/nucatch-design-consistency-rules.md` §3, plus two
/// seasonal themes (`christmasNewYear`, `lunarNewYear`) added later — see
/// `.plans/seasonal-holiday-themes/PLAN.md` for their reference images and auto-activation
/// windows.
///
/// Not every id has a registered [NuTheme]/[NuMotion] pair yet —
/// `NuThemeRegistry.implemented` reports which ones do.
enum NuThemeId {
  tealGlow,
  neonArcade,
  clayToy,
  cosmic,
  retroPixel,
  boldSwiss,
  doodleNotebook,
  holoHud,
  christmasNewYear,
  lunarNewYear,
}
