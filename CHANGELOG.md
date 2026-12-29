# Changelog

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
