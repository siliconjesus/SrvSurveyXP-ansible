#!/usr/bin/env bash
# Run the SrvSurveyXP-ansible tests against the hosts in an inventory:
#   tests/run.sh path/to/inventory.yml [extra ansible-playbook args]
# Builds the collection from this working tree, then: prepare, install, install
# again (must change nothing), verify. Machines should be disposable: prepare.yml
# updates the whole system and adds a "srvtest" user.
set -euo pipefail
inv=${1:?usage: tests/run.sh inventory.yml [ansible-playbook args]}; shift
inv=$(readlink -f "$inv")
here=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
(cd "$here" && ansible-galaxy collection build --output-path "$work" >/dev/null && rm -rf .ansible)
ansible-galaxy collection install "$work"/siliconjesus-srvsurveyxp-*.tar.gz -p "$work/collections" >/dev/null
export ANSIBLE_COLLECTIONS_PATH="$work/collections:${ANSIBLE_COLLECTIONS_PATH:-$HOME/.ansible/collections:/usr/share/ansible/collections}"
export ANSIBLE_PIPELINING=True ANSIBLE_FORKS=${ANSIBLE_FORKS:-10} ANSIBLE_BECOME_ASK_PASS=False
cd "$here/tests"
status=0
echo "== prepare"; ansible-playbook -i "$inv" prepare.yml "$@" || status=1
echo "== install"; ansible-playbook -i "$inv" converge.yml "$@" || status=1
echo "== install again (idempotence)"
out=$(ansible-playbook -i "$inv" converge.yml "$@" 2>&1) || status=1
echo "$out" | sed -n '/PLAY RECAP/,$p'
if echo "$out" | sed -n '/PLAY RECAP/,$p' | grep -E 'changed=[1-9]' ; then
  echo "idempotence FAILED: the second run changed something"; status=1
fi
echo "== verify"; ansible-playbook -i "$inv" verify.yml "$@" || status=1
exit $status
