# Changelog

## v1.2.0 (2026-12-29)

- Tested on fresh Fedora 45, Ubuntu 26.04 and 24.04, Debian 13, Arch, openSUSE
  Tumbleweed and Leap 16.0 cloud images: install, unchanged rerun, `ldd` on every
  binary in the AppImage, and a headless launch all pass.
- Fix: installs ICU, without which SrvSurvey-XP (.NET) exits at start on
  Debian and openSUSE: `libicu` (Fedora), `icu` (Arch), the newest versioned
  `libicuNN` on Debian/Ubuntu and openSUSE.
- `tests/verify.yml` reports a missing AppImage instead of failing on it.

## v1.1.0 (2026-12-29)

- `srvsurvey_version` now defaults to `latest`: a first install downloads the
  newest `xp2-v` release instead of a pinned one.
- The AppImage SHA-256 and file name come from the release's
  `release-index.json` (the file SrvSurvey's updater trusts), so nothing needs
  bumping by hand. `srvsurvey_appimage_sha256` and `srvsurvey_appimage_url` still
  pin both when set.
- New `srvsurvey_allow_prereleases` (default `true`) and `srvsurvey_github_repo`.
- Reruns make no network calls once the AppImage exists.
- Package lists for Debian/Ubuntu, Arch and openSUSE from the upstream guide
  (not yet tested), chosen by distribution, then OS family.
- Menu entry category is just `Game` (two main categories listed it twice).
- `tests/`: prepare, converge and verify playbooks plus `run.sh` for disposable
  test machines.

## v1.0.1 (2026-12-29)

- Fix: runs without `srvsurvey_dir` failed in argument validation
  (`'srvsurvey_home_resolved' is undefined`). `srvsurvey_dir` now defaults to
  empty, meaning `~/Applications/SrvSurvey` of `srvsurvey_user`, worked out after
  the user's home folder is looked up.

## v1.0.0 (2026-12-29)

- First release: `srvsurvey` role installs SrvSurvey-XP on Fedora (libraries,
  first-install AppImage download with SHA-256 check, menu entry) and leaves
  updates to SrvSurvey's own updater. Pinned starting release 2.1.3.0-rc.77.42.
- `install` playbook for running the role on its own.
