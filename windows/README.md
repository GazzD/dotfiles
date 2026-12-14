# Windows setup

This folder contains my desktop and terminal configuration for Windows.

## What is currently updated here

```text
windows/
└── .config/
    ├── fastfetch/    # Fastfetch
    ├── komorebi/     # Komorebi + AutoHotkey hotkeys + app rules
    ├── mise/         # mise global tools (java, node)
    ├── powershell/   # PowerShell profile
    ├── wezterm/      # WezTerm terminal
    └── yasb/         # YASB bar + styles
```

## Main components

- **Komorebi:** `komorebi.json`, `applications.json`, `komorebi.bar.json`, and `komorebi.ahk` (hotkeys, Win-based).
- **YASB:** top bar with workspaces, active window, clock, weather, media, CPU, memory, language, notifications, and power menu.
- **PowerShell:** minimal UTF-8 profile, helper functions, and `fastfetch` on startup.
- **WezTerm:** OpenGL, translucent background, WSL as the default domain, splits, and pane navigation keybindings.
- **Fastfetch:** visual system summary consistent with the rest of the setup.

## Installation

Every package lives under `windows/.config/<app>`, mirroring `%USERPROFILE%\.config\<app>`.
Either stow the whole package (`stow windows -t ~`) or link each app folder individually
(PowerShell as admin, or with Developer Mode enabled):

```powershell
$repo = "D:\development\dotfiles\windows\.config"
foreach ($app in "fastfetch","komorebi","mise","powershell","wezterm","yasb") {
    New-Item -ItemType SymbolicLink -Path "$HOME\.config\$app" -Target "$repo\$app" -Force
}
```

Komorebi reads its config from `%KOMOREBI_CONFIG_HOME%`, so set it to `%USERPROFILE%\.config\komorebi`.

### PowerShell

`.config/powershell/profile.ps1` is kept as a plain file. Load it from your real `$PROFILE`, e.g.:

```powershell
. "$HOME\.config\powershell\profile.ps1"
```

## Notes

- Some app paths, monitor layouts, and scaling values are specific to my machine.
- Back up existing configs before replacing them.
- On Windows this repo works best when installed component by component, not all at once.
- **YASB secrets:** the weather API key is read from `.env` in the YASB config dir (`YASB_WEATHER_API_KEY`). Copy `.config/yasb/.env.example` to `.env` and fill it in; `.env` is git-ignored.
