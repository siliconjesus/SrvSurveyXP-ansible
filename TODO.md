# SrvSurveyXP-ansible TODO

- [x] Package lists for Debian/Ubuntu, Arch and openSUSE (v1.1.0), tested on all of them (v1.2.0)
- [ ] GitHub Actions: ansible-lint, yamllint, and `ansible-galaxy collection build`
- [ ] Optional portable `.tar.gz` install mode (the guide's fallback when FUSE isn't available)

## Log
- 2026-12-29: v1.2.0, cross-distro tests pass on 7 distros (homelab test VMs); added ICU
- 2026-12-29: v1.1.0, first install picks the latest release and reads its checksum from release-index.json
- 2026-12-29: v1.0.1, fixed the srvsurvey_dir default failing argument validation
- 2026-12-29: v1.0.0, split out of ansible-workstation; Fedora 45 tested
