<p align="center">
  <img src="assets/banner.png" alt="VoidGlass" width="100%">
</p>

<p align="center">
  <b>English</b> · <a href="README.ru.md">Русский</a>
</p>

# VoidGlass

A rootless SpringBoard tweak for **iOS 15** (Dopamine) that gives your home screen a
glassy, animated look inspired by the Android launcher *Void Launcher*.

> **Status:** pre-1.0. The tweak hooks private SpringBoard classes, so some features
> can behave differently on your device. Bug reports with screenshots are welcome.

## Features

**Look**
- Icon styles: colorful, dark, transparent, tinted (hue and brightness sliders)
- Icon size, corner radius and opacity
- Glass dock and folders, blur levels, saturated glass, optional tint and soft shadow
- Animated highlight: shimmer, pulse, breathe
- Custom home screen background: gradients, solid color, your own photo, living gradient

**Animations**
- App-launch effects: blur, waves, glow
- Page-swipe effects: scale, carousel, fan, plus blur while swiping
- Spring press on icons and ripples on the wallpaper

**Home screen**
- "Search" pill and a Siri button instead of page dots, with a built-in app search and its own keyboard (RU/EN)
- Edit-mode panel with wallpaper, home, widgets and quick settings
- Hide labels, hide the dock

**System UI**
- Control Center tiles, volume panel, lock screen notifications and clock (color, weight)

**Settings**
- Dark settings app in the Void style with sections, search, profiles (3 slots), backup, a "Soon" roadmap screen
- Welcome screen and "What's new" after every update

## Requirements

- iOS 15, rootless jailbreak (Dopamine)
- `mobilesubstrate` (ElleKit) and `preferenceloader`

## Installation

1. Download the latest `.deb` from [Releases](../../releases) (or from the GitHub Actions artifact).
2. Open it with Filza or Sileo and install.
3. Respring. Open **Settings → VoidGlass**.

## Building

The project uses [Theos](https://theos.dev). Builds run in GitHub Actions
(`.github/workflows/build.yml`) on every push:

```sh
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
```

Before building, replace `yourname` with your own identifier in `control`,
`Tweak.x`, `prefs/VGRootListController.m`, `prefs/Resources/Info.plist` and
`layout/Library/PreferenceLoader/Preferences/VoidGlass.plist`.

## Project layout

| Path | What it is |
| --- | --- |
| `Tweak.x` | The tweak: SpringBoard hooks and effects |
| `prefs/` | The settings bundle (dark UI, search, profiles) |
| `layout/` | PreferenceLoader entry |
| `assets/` | Logo, icon, banner |
| `.github/workflows/` | CI build |

## Roadmap

See the **Soon** screen in the settings: lock screen customization, glass refraction
(Metal shader), gestures, home screen widgets, unlock animation.

## Credits

- Visual style inspired by **Void Launcher** (AnonLab). VoidGlass is an independent project and is not affiliated with it.
- Animated highlight, shadow and tint ideas come from [LiquidGlassKit](https://github.com/muhittincamdali/LiquidGlassKit) (MIT). See `NOTICE.md` and `THIRD_PARTY/`.
