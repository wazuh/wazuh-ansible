#!/usr/bin/env bash
# Regression test for the "Create the enrollment token" play of wazuh-agent.yml (issue #2479).
#
# It takes the real play out of wazuh-agent.yml, replaces the wazuh-manager-authd command with a stub and the
# remote manager with ansible_connection=local, and runs it against four inventories:
#
#   1. wazuh_enrollment_token set, no manager      -> the play is skipped and the run goes on
#   2. wazuh_enrollment_token set in the inventory -> same, with the token coming from group vars
#   3. no token, with a manager                    -> the token is created on the manager and used
#   4. no token, no manager                        -> the run fails with the "no Wazuh manager" message
#   5. all-in-one (group aio) and distributed (group managers with a master and a worker), each with and
#      without a token: with a token the play is skipped; without one, the token is created on the aio host,
#      on the master (the first of managers) or, with wazuh_enrollment_token_manager, on the host that says
#   6. --limit on one agent: the token is created on a manager outside the limit, and a token with no manager
#      still skips the play
#   7. agents of two kinds (agents plus a windows group, as in the mixed Linux and Windows run of #2460), with
#      a token and no manager: run_once with more than one kind of agent
#
# No Wazuh and no root are needed. Usage: run.sh [path to ansible-playbook] [output directory]
set -u

ANSIBLE_PLAYBOOK="${1:-ansible-playbook}"
SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"
REPO_ROOT="$(realpath "$SCRIPT_DIR/../../..")"
WORK_DIR="${2:-$(mktemp -d)}"
mkdir -p "$WORK_DIR"
# An empty configuration file, so that no ansible.cfg of the caller applies.
: > "$WORK_DIR/ansible.cfg"
export ANSIBLE_CONFIG="$WORK_DIR/ansible.cfg"

BIN_DIR="$(dirname "$(command -v "$ANSIBLE_PLAYBOOK")")"
if [ -x "$BIN_DIR/python" ]; then
  PYTHON="$BIN_DIR/python"
else
  PYTHON="python3"
fi

export ANSIBLE_NOCOLOR=1
export ANSIBLE_FORCE_COLOR=0
export PYTHONWARNINGS=ignore
export ANSIBLE_LOCALHOST_WARNING=False
export ANSIBLE_INVENTORY_UNPARSED_WARNING=False

# A stand-in for wazuh-manager-authd: the token goes to stdout, the details to stderr, as the real one does.
STUB="$WORK_DIR/authd-stub.sh"
cat > "$STUB" <<'EOF'
#!/usr/bin/env bash
touch "$(dirname "$0")/authd-stub.called"
echo "id: example-token-id" >&2
echo "expires: 2099-01-01T00:00:00Z" >&2
echo "EXAMPLE_MINTED_TOKEN"
EOF
chmod +x "$STUB"

# Extract the play from wazuh-agent.yml, so the test follows the file and not a copy of it.
PLAYBOOK="$WORK_DIR/token-play.yml"
"$PYTHON" -I - "$REPO_ROOT/wazuh-agent.yml" "$STUB" "$PLAYBOOK" <<'EOF'
import sys
import yaml

source, stub, target = sys.argv[1:4]
with open(source) as handle:
    plays = yaml.safe_load(handle)
play = [p for p in plays if p.get("name") == "Create the enrollment token"][0]

def stub_command(tasks):
    for task in tasks:
        if "block" in task:
            stub_command(task["block"])
        command = task.get("ansible.builtin.command")
        if command:
            command["argv"][0] = stub
            task.pop("become", None)

stub_command(play["tasks"])

# What the "Deploy Wazuh agent(s)" play of wazuh-agent.yml receives.
deploy = {
    "name": "Deploy",
    "hosts": "agents",
    "gather_facts": False,
    "tasks": [{
        "name": "Show the token the agents get",
        "ansible.builtin.debug": {"msg": "token={{ wazuh_enrollment_token | default('UNSET') }}"},
    }],
}
with open(target, "w") as handle:
    yaml.safe_dump([play, deploy], handle, width=10000)
EOF
if [ -s "$PLAYBOOK" ]; then
  echo "play extracted from wazuh-agent.yml"
else
  echo "FAIL: could not extract the play from wazuh-agent.yml"
  exit 1
fi

write_inventory() {
  # $1 = file, $2 = manager layout (no|yes|aio|dist|mixed), $3 = token in the inventory (yes|no)
  {
    echo "[agents]"
    echo "agent1 ansible_connection=local"
    echo "agent2 ansible_connection=local"
    case "$2" in
      mixed)
        # Agents of two kinds, as in a Linux and Windows run (#2460): three agent hosts, no manager.
        echo "[windows]"
        echo "agent3 ansible_connection=local"
        echo "[agents:children]"
        echo "windows"
        ;;
      yes)
        echo "[managers]"
        echo "manager1 ansible_connection=local"
        ;;
      aio)
        # All-in-one: one host in the aio group.
        echo "[aio]"
        echo "aio1 ansible_connection=local"
        ;;
      dist)
        # Distributed: the master is the first host of managers.
        echo "[indexers]"
        echo "indexer1 ansible_connection=local"
        echo "[managers]"
        echo "master1 ansible_connection=local"
        echo "worker1 ansible_connection=local"
        ;;
    esac
    if [ "$3" = "yes" ]; then
      echo "[agents:vars]"
      echo "wazuh_enrollment_token=EXAMPLE_INVENTORY_TOKEN"
    fi
  } > "$1"
}

FAILURES=0

run_case() {
  # $1 = name, $2 = manager layout (no|yes|aio|dist|mixed), $3 = token in the inventory, $4 = extra vars, $5 = expected exit (zero|nonzero)
  local name="$1" manager="$2" invtoken="$3" extra="$4" expect="$5"
  local inventory="$WORK_DIR/$name.ini" log="$WORK_DIR/$name.log" rc
  rm -f "$WORK_DIR/authd-stub.called"
  write_inventory "$inventory" "$manager" "$invtoken"
  # shellcheck disable=SC2086
  "$ANSIBLE_PLAYBOOK" -i "$inventory" "$PLAYBOOK" $extra > "$log" 2>&1
  rc=$?
  echo "--- $name: ansible-playbook exit code $rc (expected $expect)"
  CASE_LOG="$log"
  CASE_RC="$rc"
  if [ "$expect" = "zero" ]; then
    if [ "$rc" -eq 0 ]; then check "the run succeeds" ok; else check "the run succeeds" no; fi
  else
    if [ "$rc" -eq 0 ]; then check "the run fails" no; else check "the run fails" ok; fi
  fi
}

check() {
  if [ "$2" = "ok" ]; then
    echo "    PASS: $1"
  else
    echo "    FAIL: $1"
    FAILURES=$((FAILURES + 1))
  fi
}

contains() {
  # $1 = description, $2 = fixed text expected in the log
  if grep -qF -- "$2" "$CASE_LOG"; then check "$1" ok; else check "$1" no; fi
}

lacks() {
  if grep -qF -- "$2" "$CASE_LOG"; then check "$1" no; else check "$1" ok; fi
}

host_gets() {
  # $1 = host, $2 = token the Deploy play shows for it
  if grep -A1 -F -- "ok: [$1] =>" "$CASE_LOG" | grep -qF -- "token=$2"; then
    check "$1 gets the token $2" ok
  else
    check "$1 gets the token $2" no
  fi
}

stub_ran() {
  # $1 = yes|no: whether the authd stub was expected to run
  local ran=no
  if [ -e "$WORK_DIR/authd-stub.called" ]; then ran=yes; fi
  if [ "$ran" = "$1" ]; then check "the authd command ran: $ran" ok; else check "the authd command ran: $ran, expected $1" no; fi
}

echo "ansible-playbook: $("$ANSIBLE_PLAYBOOK" --version 2>/dev/null | head -1)"

# 1. Token with -e, no manager: before the fix, "Empty hostname produced from delegate_to".
run_case token-set-no-manager no no "-e wazuh_enrollment_token=EXAMPLE_TOKEN" zero
contains "the agents get the given token" "token=EXAMPLE_TOKEN"
lacks "no task failed" "FAILED"
stub_ran no

# 2. Token from the inventory, no manager.
run_case token-in-inventory-no-manager no yes "" zero
contains "the agents get the inventory token" "token=EXAMPLE_INVENTORY_TOKEN"
lacks "no task failed" "FAILED"

# 3. No token, with a manager: the token is created as before.
run_case no-token-with-manager yes no "" zero
contains "the token is reported" "Created an enrollment token on manager1"
contains "the agents get the new token" "token=EXAMPLE_MINTED_TOKEN"
stub_ran yes

# 3b. Token set and a manager in the inventory: the token wins, nothing is created.
run_case token-set-with-manager yes no "-e wazuh_enrollment_token=EXAMPLE_TOKEN" zero
contains "the agents get the given token" "token=EXAMPLE_TOKEN"
stub_ran no

# 4. No token, no manager: the run must stop with the message that says what to set.
run_case no-token-no-manager no no "" nonzero
contains "the message names the missing manager" "the inventory has no Wazuh manager to create one on"
contains "the message says what to set" "set wazuh_enrollment_token"
lacks "the Deploy play did not run" "token=UNSET"

# 5. All-in-one and distributed inventories. Before the fix, a manager in the inventory never failed.
run_case aio-token "aio" no "-e wazuh_enrollment_token=EXAMPLE_TOKEN" zero
contains "the agents get the given token" "token=EXAMPLE_TOKEN"
lacks "no task failed" "FAILED"
stub_ran no

run_case aio-no-token "aio" no "" zero
contains "the token is created on the aio host" "Created an enrollment token on aio1"
contains "the agents get the new token" "token=EXAMPLE_MINTED_TOKEN"
stub_ran yes

run_case dist-token "dist" no "-e wazuh_enrollment_token=EXAMPLE_TOKEN" zero
contains "the agents get the given token" "token=EXAMPLE_TOKEN"
lacks "no task failed" "FAILED"
stub_ran no

run_case dist-no-token "dist" no "" zero
contains "the token is created on the master" "Created an enrollment token on master1"
lacks "the token is not created on the worker" "enrollment token on worker1"
contains "the agents get the new token" "token=EXAMPLE_MINTED_TOKEN"
stub_ran yes

run_case dist-no-token-worker "dist" no "-e wazuh_enrollment_token_manager=worker1" zero
contains "the token is created on the host wazuh_enrollment_token_manager names" "Created an enrollment token on worker1"
stub_ran yes

run_case dist-token-and-manager-var "dist" no "-e wazuh_enrollment_token=EXAMPLE_TOKEN -e wazuh_enrollment_token_manager=worker1" zero
contains "the agents get the given token" "token=EXAMPLE_TOKEN"
stub_ran no

# 6. --limit on an agent. The manager is outside the limit and still creates the token (delegate_to).
run_case limit-no-token-with-manager yes no "--limit agent1" zero
contains "the token is created on the manager outside the limit" "Created an enrollment token on manager1 for manager1, for 1 agent(s)"
host_gets agent1 EXAMPLE_MINTED_TOKEN
lacks "the other agent is left out" "agent2"
stub_ran yes

run_case limit-token-no-manager no no "--limit agent1 -e wazuh_enrollment_token=EXAMPLE_TOKEN" zero
host_gets agent1 EXAMPLE_TOKEN
lacks "no task failed" "FAILED"
lacks "the other agent is left out" "agent2"
stub_ran no

# 7. Agents of two kinds and a token, no manager: every agent gets the token and nothing fails.
run_case mixed-agents-token-no-manager mixed no "-e wazuh_enrollment_token=EXAMPLE_TOKEN" zero
lacks "no task failed" "FAILED"
host_gets agent1 EXAMPLE_TOKEN
host_gets agent2 EXAMPLE_TOKEN
host_gets agent3 EXAMPLE_TOKEN
stub_ran no

echo
if [ "$FAILURES" -eq 0 ]; then
  echo "RESULT: all checks passed (logs in $WORK_DIR)"
  exit 0
fi
echo "RESULT: $FAILURES check(s) failed (logs in $WORK_DIR)"
exit 1
