# How to run the tests

The Wazuh Ansible project has been developed to adhere to code quality and testing standards using the [Ansible Lint](https://ansible-lint.readthedocs.io/en/latest/) tool.

## Prerequisites

Before running the tests, ensure you have Ansible and Ansible Lint installed. You can install Ansible Lint via pip using the following command: `pip install ansible-lint`.

Additionally, you need to download the required Ansible collections specified in the `requirements.yml` file of the project. To install these collections, run: `ansible-galaxy collection install -r requirements.yml`.

## Running the Tests

To perform linting tests, execute the following command:

```bash
ansible-lint wazuh-agent.yml wazuh-aio.yml wazuh-distributed.yml .github/playbooks/gather_agent_logs.yml .github/playbooks/gather_central_logs.yml .
```

Example Output:

```bash
  $ ansible-lint wazuh-agent.yml wazuh-aio.yml wazuh-distributed.yml .github/playbooks/gather_agent_logs.yml .github/playbooks/gather_central_logs.yml .

  `WARNING Skipped installing collection dependencies due to running in offline mode.
  Passed: 0 failure(s), 0 warning(s) on 26 files. Profile 'production' was required, but only 'production' profile passed.`

  This command will run Ansible Lint on the specified playbook files, ensuring that the playbooks and roles follow best practices, patterns, and conventions recommended by the Ansible community.
```

## Enrollment token play tests

`.github/tests/enrollment-token/run.sh` runs the "Create the enrollment token" play of `wazuh-agent.yml` with the `wazuh-manager-authd` command stubbed and every host on `ansible_connection=local`, so it needs neither Wazuh nor root. It checks that the play is skipped when `wazuh_enrollment_token` is set and the inventory has no manager, that it creates the token on the manager when it is not set, and that without a token and without a manager the run stops with the message that says what to set.

```bash
python3 -m venv /tmp/ansible-venv
/tmp/ansible-venv/bin/pip install ansible-core
.github/tests/enrollment-token/run.sh /tmp/ansible-venv/bin/ansible-playbook
```

The workflow `5_enrollment_token_test.yml` runs it on pull requests that change `wazuh-agent.yml`, with ansible-core 2.15, 2.17, 2.18 and the latest release.
