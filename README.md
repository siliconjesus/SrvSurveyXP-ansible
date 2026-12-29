# SrvSurveyXP-ansible

The `siliconjesus.srvsurveyxp` Ansible collection installs
[SrvSurvey-XP](https://github.com/Fenris159/SrvSurvey), the cross-platform
(Avalonia) build of the Elite Dangerous companion
[SrvSurvey](https://github.com/njthomson/SrvSurvey), on a Linux desktop.
It follows the upstream
[Linux install guide](https://github.com/Fenris159/SrvSurvey/blob/SrvSurvey-Avalonia/docs/INSTALL_LINUX.md).

Tested on Fedora 45 Workstation (GNOME, Wayland with XWayland) with
ansible-core 2.22. Requires ansible-core 2.15 or newer.

## What the `srvsurvey` role does

1. Installs the libraries from the upstream guide: FUSE 2, the X11 libraries,
   fontconfig, XWayland, `libsecret` (for `secret-tool`), and PipeWire with
   `xdg-desktop-portal` for game capture on Wayland.
2. Downloads the SrvSurvey-XP AppImage **once**, checks its SHA-256, and saves it
   as `~/Applications/SrvSurvey/SrvSurvey.AppImage`, owned by the user.
3. Adds a desktop menu entry that starts the app from that folder.

**Updates are SrvSurvey's job, not this role's.** The app's own updater replaces
the AppImage in place (checksum-verified, with a rollback copy), so the folder must
be writable by the user and the file must keep its name. Later playbook runs see
the AppImage is there and leave it alone; they never roll it back to the pinned
version.

## Install

`requirements.yml`:

```yaml
collections:
  - name: https://github.com/siliconjesus/SrvSurveyXP-ansible.git
    type: git
    version: v1.0.0
```

```bash
ansible-galaxy collection install -r requirements.yml
```

## Use

```yaml
- name: Gaming desktop
  hosts: desktop
  become: true
  roles:
    - role: siliconjesus.srvsurveyxp.srvsurvey
      vars:
        srvsurvey_user: youruser
```

Or run the bundled playbook:

```bash
ansible-playbook siliconjesus.srvsurveyxp.install -K -e srvsurvey_user=youruser
```

## Variables

| Variable | Default | Meaning |
|---|---|---|
| `srvsurvey_user` | (required) | User who runs SrvSurvey and Elite Dangerous |
| `srvsurvey_home` | looked up | That user's home folder |
| `srvsurvey_dir` | `~/Applications/SrvSurvey` | Install folder; must be writable by the user |
| `srvsurvey_version` | `2.1.3.0-rc.77.42` | Release downloaded on first install |
| `srvsurvey_appimage_sha256` | that release's digest | SHA-256 of the AppImage (listed on the release page) |
| `srvsurvey_appimage_url` | built from the version | Download URL |
| `srvsurvey_install_packages` | `true` | Install the distribution libraries |
| `srvsurvey_menu_entry` | `true` | Add the desktop menu entry |

To start a fresh install on a newer release, set `srvsurvey_version` and
`srvsurvey_appimage_sha256` together.

## After installing

- **Wayland:** the app runs through XWayland. The first time it needs game
  pixels (FSS tuning, rig detection), the desktop asks what to share: pick the
  **monitor** showing Elite.
- **Frontier account linking** needs a running, unlocked Secret Service keyring
  (oo7-daemon or GNOME Keyring on GNOME, KWallet's Secret Service on KDE).
- **Journals** in Steam, Heroic, Lutris, Bottles and Wine prefixes are found
  automatically. Other folders can be added under Settings → Data.
- Run SrvSurvey as the same desktop user as Elite, never with `sudo`.

See the upstream guide for Gamescope, Steam Deck and troubleshooting.

## Supported platforms

Fedora (x86_64) only for now: the role stops with a clear error elsewhere. Other
distributions need a `roles/srvsurvey/vars/<Distribution>.yml` package list;
the upstream guide lists the packages for Debian/Ubuntu, Arch and openSUSE.

## License

GPL-3.0-or-later, the same license family as SrvSurvey-XP (GPL-3.0) and Ansible.
See [LICENSE](LICENSE). This project only installs SrvSurvey-XP; it contains none
of its code.
