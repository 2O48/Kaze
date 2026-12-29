Download the package for your distro, then install it from the folder you saved it in:

| Distro | File | Command |
|---|---|---|
| Arch Linux | `.pkg.tar.zst` | `sudo pacman -U ./kaze-icon-theme-*.pkg.tar.zst` |
| Fedora | `.rpm` | `sudo dnf install ./kaze-icon-theme-*.rpm` |
| Debian / Ubuntu | `.deb` | `sudo apt install ./kaze-icon-theme_*.deb` |

**Already installed Kaze with `optional.sh` or by hand?** Remove that copy first, or the old icons may keep showing. Use either the script or the package, not both.

- Installed just for you: `./optional.sh uninstall`
- Installed for all users: `./optional.sh uninstall --system`

The icons go in `/usr/share/icons` for everyone on the computer. Pick **Kaze-dark**, **Kaze-light** or **Kaze-twilight** in System Settings > Colors & Themes > Icons.

To uninstall, remove the `kaze-icon-theme` package with your package manager.
