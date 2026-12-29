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
the AppImage is there and leave it alone, without any network calls; they never
roll it back.

## Install

`requirements.yml`:

```yaml
collections:
  - name: https://github.com/siliconjesus/SrvSurveyXP-ansible.git
    type: git
    version: v1.2.0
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
| `srvsurvey_version` | `latest` | Release downloaded on first install: `latest` or a version such as `2.1.3.0-rc.77.42` |
| `srvsurvey_allow_prereleases` | `true` | Let `latest` pick pre-releases (every SrvSurvey-XP build so far is one) |
| `srvsurvey_github_repo` | `Fenris159/SrvSurvey` | Where releases come from |
| `srvsurvey_appimage_sha256` | from the release index | Pin the AppImage SHA-256 yourself |
| `srvsurvey_appimage_url` | from the release index | Pin the download URL yourself |
| `srvsurvey_install_packages` | `true` | Install the distribution libraries |
| `srvsurvey_menu_entry` | `true` | Add the desktop menu entry |

**Where the checksum comes from.** Each SrvSurvey-XP release publishes a
`release-index.json` listing every package with its size and SHA-256; it is the
same file the app's own updater checks against. On a first install the role
finds the newest `xp2-v` release (or the one in `srvsurvey_version`), reads that
index, and downloads the `linux-x64-appimage` package with its checksum verified.
This guards against a corrupted or truncated download. It doesn't protect against
a compromised release, since the index and the AppImage come from the same place.
For that, pin both `srvsurvey_appimage_sha256` and `srvsurvey_appimage_url` to a
release you have checked.

The lookups use the GitHub API without a token (60 requests an hour per address),
and only happen on a first install.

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

x86_64 only.

| Distribution | Package list | Tested (2026-12-29) |
|---|---|---|
| Fedora | `vars/Fedora.yml` | Fedora 45 |
| Debian, Ubuntu | `vars/Debian.yml` (`libfuse2t64` on Ubuntu 24.04+ and Debian 13+) | Ubuntu 26.04, Ubuntu 24.04, Debian 13 |
| Arch, Manjaro, CachyOS | `vars/Archlinux.yml` | Arch (cloud image) |
| openSUSE Leap, Tumbleweed | `vars/Suse.yml` | Leap 16.0, Tumbleweed |

"Tested" means a fresh cloud image, fully updated, passed `tests/` (below): the
install, an unchanged second run, every library the AppImage's binaries load,
and a 60-second headless launch.

**ICU.** SrvSurvey-XP is a .NET app and exits at start without the ICU library
("Couldn't find a valid ICU package"). The upstream guide doesn't list it, and
minimal Debian and openSUSE installs lack it, so the role installs it too:
`libicu` (Fedora), `icu` (Arch), and on Debian/Ubuntu and openSUSE the newest
versioned `libicuNN` the distribution offers.

The package lists come from the upstream install guide, plus ICU. Other
distributions fail with a missing vars file; add `vars/<Distribution>.yml` or
`vars/<os_family>.yml`, or set `srvsurvey_install_packages: false` and install
the libraries yourself.

## Testing

`tests/` holds a test suite for disposable machines: `tests/run.sh inventory.yml`
builds the collection from the working tree, updates each machine and adds a
`srvtest` user (`prepare.yml`), installs twice (the second run must change
nothing), then checks the install (`verify.yml`): FUSE 2, `secret-tool`, `ldd` on
every binary in the unpacked AppImage, and a 60-second headless launch under Xvfb.
See `tests/inventory.example.yml`.

## License

GPL-3.0-or-later, the same license family as SrvSurvey-XP (GPL-3.0) and Ansible.
See [LICENSE](LICENSE). This project only installs SrvSurvey-XP; it contains none
of its code.
