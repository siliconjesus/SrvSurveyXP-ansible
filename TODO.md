# SrvSurveyXP-ansible TODO

- [ ] Package lists for Debian/Ubuntu (`libfuse2t64` vs `libfuse2` by release), Arch and openSUSE, from the upstream guide
- [ ] GitHub Actions: ansible-lint, yamllint, and `ansible-galaxy collection build`
- [ ] Optional portable `.tar.gz` install mode (the guide's fallback when FUSE isn't available)

## Log
- 2026-12-29: v1.1.0, first install picks the latest release and reads its checksum from release-index.json
- 2026-12-29: v1.0.1, fixed the srvsurvey_dir default failing argument validation
- 2026-12-29: v1.0.0, split out of ansible-workstation; Fedora 45 tested
