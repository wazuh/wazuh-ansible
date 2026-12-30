# Requirements

Here is a detailed outline of the requirements needed to implement Wazuh using wazuh-ansible. This document serves as a comprehensive guide covering software, hardware, network, and permission requirements to ensure a successful deployment.

**Supported Platforms**: Refer to the [Compatibility](../introduction/compatibility.md) section for detailed information on supported platforms.
**Setup Development Environment**: Refer to the [Set up the development environment](../../dev/setup.md) section for instructions on configuring the development environment for Wazuh Ansible.

## Software Requirements

**Control Node Requirements**:

- **Ansible**: Install the `ansible` package from PyPI, version 9.13.0 (it includes ansible-core 2.16).
- **Python**: Use Python version 3.10 or newer.
- **Additional Tools**:
  - Git: Required for cloning the wazuh-ansible repository.
  - SSH: Necessary for connecting to remote servers.
  - OpenSSL: Used to create the certificate authority of a distributed deployment and issue its certificates.
  - pywinrm: Required only to manage Windows endpoints over WinRM. Install it in the same Python environment as Ansible: `pip install pywinrm`.
- **Privileges**: the deployment playbooks need no `sudo` on the control node: they create the passwords and the certificate authority of the deployment as the user running `ansible-playbook`.
- **Ansible Collections**: the collections listed in the `requirements.yml` file (`community.general` and `ansible.windows`) come with the `ansible` package, so they are not downloaded from Ansible Galaxy.

  Install the `ansible` package in a virtual environment: recent distributions, such as Ubuntu 24.04, refuse `pip install` outside of one (`externally-managed-environment`). On Debian and Ubuntu, install the `python3-venv` package first.

  ```bash
  python3 -m venv ~/venv-wazuh-ansible
  source ~/venv-wazuh-ansible/bin/activate
  pip install ansible==9.13.0
  ```

- **Inventory Configuration**: Create an `inventory.ini` file, in the folder of the clone, to list your target hosts: copy `inventory/aio.ini.example` or `inventory/cluster.ini.example` and fill in the addresses. The `ansible.cfg` of the repository reads it, so `-i inventory.ini` is optional when the commands run from that folder.
  - Ensure target nodes are accessible via SSH and have Python installed.
  - Administrative (root) privileges are required on the target nodes to install and configure Wazuh components.
  - Verify connectivity (optional):
    - For Linux/MacOS hosts, use the `ping`module.

      ```bash
        ansible -i inventory.ini all -m ping
      ```

    - For Windows hosts, use the `win_ping` module.

      ```bash
        ansible -i inventory.ini all -m win_ping
      ```

  - Refer to the [Configuration files](../configuration/configuration-files.md) section for more details on how to configure the inventory file.

**Target Node Requirements**:

- **Python**: Python 3.9 or newer; the default `python3` of RHEL 9 works. The version of ansible-core on the control node may require a newer one: see the [Ansible support matrix](https://docs.ansible.com/ansible/latest/reference_appendices/release_and_maintenance.html).
- **Additional Tools**:
  - For Linux: Ensure SSH is configured and accessible for remote connections.
  - For Debian-based Linux: `gpgv`, installed by default with `apt`, to check the signature of the `.deb` packages.
  - For Windows: the `Microsoft Identity Verification Root Certificate Authority 2020` certificate in the Trusted Root Certification Authorities store, to trust the signature of the `.msi` package. Windows installs it with the automatic root certificates update; on hosts where that update is disabled or that are offline, import it by hand (see [KB5022661](https://support.microsoft.com/topic/kb5022661-windows-support-for-the-azure-code-signing-program-4b505a31-fa1e-4ea6-85dd-6630229e8ef4)).
- **Network**: Access to `packages.wazuh.com` to download the Wazuh GPG key that the Linux package signatures are checked against, or a copy of the key set in `wazuh_gpg_key_url`.
  - For Windows: Configure and enable the `winrm` service for remote access.

## Hardware and Network Requirements

Depending on the deployment method (AIO or distributed) and the scale of your environment, hardware requirements can vary.

| Deployment Type | Control Nodes | Target Nodes  | Node Roles                                                    |
|-----------------|---------------|---------------|---------------------------------------------------------------|
| AIO             | 1             | 1             | -                                                             |
| Distributed     | 1             | 6             | Wazuh Indexer: 3<br>Wazuh Manager: 2<br>Wazuh Dashboard: 1    |

Refer to the official documentation of each Wazuh component for detailed hardware requirements:

- **Wazuh Indexer**: [Installation Guide](https://documentation.wazuh.com/current/installation-guide/wazuh-indexer/index.html)
- **Wazuh Manager**: [Installation Guide](https://documentation.wazuh.com/current/installation-guide/wazuh-server/index.html)
- **Wazuh Dashboard**: [Installation Guide](https://documentation.wazuh.com/current/installation-guide/wazuh-dashboard/index.html)
- **Wazuh Agent**: [Installation Guide](https://documentation.wazuh.com/current/installation-guide/wazuh-agent/index.html)

For detailed network requirements, refer to the official Wazuh architecture documentation:

- **Architecture - Required Ports**: [Details Here](https://documentation.wazuh.com/current/getting-started/architecture.html#required-ports)
