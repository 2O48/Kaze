<p align="center">
  <img src="./readme/banner.svg" alt="Kaze icons on a Plasma desktop" width="100%">
</p>

<p align="center">
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2088EE?style=flat-square" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/KDE%20Plasma-6-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6">
  <img src="https://img.shields.io/badge/variants-dark%20%7C%20light%20%7C%20twilight-5A6978?style=flat-square" alt="Variants: dark, light and twilight">
</p>

<p align="center">
  <a href="#-whats-new">What's new</a> •
  <a href="#-preview">Preview</a> •
  <a href="#-install">Install</a> •
  <a href="#-contributing">Contributing</a> •
  <a href="#-credits">Credits</a>
</p>

**Kaze** (風, Japanese for "wind") is an unofficial refresh of KDE's Breeze icons. It keeps the shapes you already know and gives them a cleaner, more modern look, without loud colors or heavy effects that get tiring after a day of use. 🍃

## ✨ What's new

### 🎨 Folders that match your accent color

Pick an accent color in Plasma and your folders follow along. Want one folder to stay the same? `folder-blue` and `folder-yellow` never change.

<p align="center">
  <img src="./readme/accent.svg" alt="Folders changing with the accent color" width="90%">
</p>

### 🔔 A system tray that finally looks consistent

Colorful icons in the popup, clean outlines on the panel, and it works with display scaling too.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./readme/tray-dark.png">
    <img src="./readme/tray-light.png" alt="Tray icons in the popup and on the panel" width="90%">
  </picture>
</p>

### 🔋 Charging you can see at a glance

A bigger, bolder bolt, so you can tell you're plugged in even on a small screen.

<p align="center">
  <img src="./readme/charging.svg" alt="Battery charging from empty to full" width="45%">
</p>

### 🧩 And a few more

- ❄️ **Hibernate** has its own snowflake icon, so it no longer looks the same as Suspend
- 📐 **Projects** folder icon, for the new folder in your home directory
- ⛅ **Weather** icons for every condition, day and night

## 🖼️ Preview

<details open>
<summary><b>🚀 Apps</b></summary>
<br>
<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./readme/apps-dark.png">
    <img src="./readme/apps-light.png" alt="App icons" width="90%">
  </picture>
</p>
</details>

<details open>
<summary><b>🌦️ Weather, power and devices</b></summary>
<br>
<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./readme/status-dark.png">
    <img src="./readme/status-light.png" alt="Weather, power and device icons" width="90%">
  </picture>
</p>
</details>

<details>
<summary><b>📄 File types</b></summary>
<br>
<p align="center"><img src="./readme/Mimetypes.png" alt="File type icons" width="90%"></p>
</details>

<details>
<summary><b>⚙️ Preferences</b></summary>
<br>
<p align="center"><img src="./readme/Preferences.png" alt="Preferences icons" width="90%"></p>
</details>

<details>
<summary><b>🖱️ Actions</b></summary>
<br>
<p align="center"><img src="./readme/Actions.png" alt="Action icons" width="90%"></p>
</details>

## 📦 Install

### 📜 Install script

Use `optional.sh` if your distro has no Kaze package yet, or if you'd rather not use one. Download the project and run it:

```sh
git clone --depth 1 https://github.com/2O48/Kaze.git
cd Kaze
./optional.sh
```

It opens a menu with these options:

- 👤 **Install for me only**, no admin password needed
- 👥 **Install for all users** on the computer, which asks for your admin password
- 🗑️ **Uninstall** either one
- 🗂️ **Always monochrome sidebar** (optional). Dolphin's sidebar is already monochrome for the usual folders. This also covers drives at the Large size and folders you added yourself. You can also run `./optional.sh sidebar`, and `./optional.sh sidebar --undo` to go back. Run it again if you switch to another Kaze variant, or undo it if you switch away from Kaze

> [!NOTE]
> **Installing a package after using `optional.sh` or copying the icons by hand?** Remove that copy first, or the old icons may keep showing. Use either the script or the package, not both.
>
> - Installed just for you: `./optional.sh uninstall`
> - Installed for all users: `./optional.sh uninstall --system`

### 🎯 Pick a variant

Open **System Settings → Colors & Themes → Icons** and pick the one you like:

| Variant | Best for |
|---|---|
| 🌙 **Kaze-dark** | Dark color schemes |
| ☀️ **Kaze-light** | Light color schemes |
| 🌆 **Kaze-twilight** | Switching between the two. Its symbolic icons follow your color scheme |

If the panel still shows old icons, log out and back in, or restart Plasma:

```sh
systemctl --user restart plasma-plasmashell.service
```

### 🗑️ Uninstall

Switch to another icon theme first, then run `./optional.sh` again and pick one of the uninstall options.

<details>
<summary><b>🛠️ Prefer to do it by hand?</b></summary>
<br>

Install:

```sh
mkdir -p ~/.local/share/icons
cp -r Kaze-* ~/.local/share/icons/
```

Uninstall:

```sh
rm -r ~/.local/share/icons/Kaze-{dark,light,twilight}{,-sidebar}
```

</details>

## 🤝 Contributing

Spotted a missing icon, or one that looks out of place? [Open an issue](https://github.com/2O48/Kaze/issues) with a screenshot and, if you can, the icon's name.

If you'd like to draw something yourself, the original [Figma template](https://www.figma.com/design/WlM3gZ8lQ5zjlbzAaAKAIK/Kaze-icons?node-id=0-1&t=N9k8vPa9Q6y2NoLT-1) is a great place to start.

## 💙 Credits

- [2O48](https://github.com/2O48), who created Kaze and drew most of what you see here
- [Everyone who has contributed](https://github.com/2O48/Kaze/graphs/contributors)
- The [KDE Breeze](https://invent.kde.org/frameworks/breeze-icons) team, for the icons that started it all

## 📜 License

Kaze is available under the [GPL-3.0](./LICENSE) license.
