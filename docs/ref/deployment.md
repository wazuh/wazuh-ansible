# Deployment

## Overview

This guide explains how to deploy Wazuh using Ansible with the `wazuh-ansible` tool. This open-source tool facilitates the automated deployment of Wazuh across various operating systems and architectures ([Compatibility](introduction/compatibility.md)).

Before proceeding, create the Ansible inventory file (`inventory.ini`) for the deployment type you intend to perform: copy `inventory/aio.ini.example` or `inventory/cluster.ini.example` to `inventory.ini`, in the folder of the clone, and fill in the addresses. The `ansible.cfg` of the repository reads `inventory.ini`, so the commands below need no `-i` when they run from that folder. For more details on inventory configuration, refer to the [Configuration files](configuration/configuration-files.md) section.

Additionally, ensure you clone the `wazuh-ansible` repository and install the necessary dependencies:

```bash
  git clone --branch v5.0.1 https://github.com/wazuh/wazuh-ansible.git
  cd wazuh-ansible
  ansible-galaxy install -r requirements.yml
```

In a distributed deployment, the deployment playbooks create the passwords and the certificate authority of the deployment on the control node, with `openssl`, as the user running `ansible-playbook`. See [Credentials and certificates](#credentials-and-certificates).

## Deployment Types

Wazuh can be deployed in two primary ways, each tailored to different needs and scales:

- **All-in-One (AIO):** Installs all components on a single node, suitable for small environments or testing purposes.
- **Distributed:** Distributes components across multiple nodes, ideal for larger environments requiring scalability and redundancy.

Additionally, Wazuh Agents can be installed on one or multiple hosts, simplifying security management in diverse environments.

### All-in-One (AIO) Deployment

In an AIO deployment, all components are installed on a single node, including:

- Wazuh Indexer
- Wazuh Manager
- Wazuh Dashboard

To perform an AIO deployment, use the `wazuh-aio.yml` playbook. This playbook installs and configures all required components on one node.

```bash
  ansible-playbook wazuh-aio.yml
```

### Distributed Deployment

A distributed deployment spreads components across multiple nodes for improved scalability and redundancy. The nodes come from the inventory groups `indexers`, `managers` (the first host is the master node) and `dashboards`, with any host names and any number of nodes; the example inventory has:

- Three Wazuh Indexer nodes
- Two Wazuh Manager nodes (master and worker)
- One Wazuh Dashboard node

To execute a distributed deployment, use the `wazuh-distributed.yml` playbook, which installs and configures all necessary components across multiple nodes. There is nothing to edit in it. Inventories written for earlier versions (`wi_cluster` and the hosts `manager`, `worker` and `dashboard`) keep working, with the same node names. See [Inventory file for Distributed deployment](configuration/configuration-files.md#inventory-file-for-distributed-deployment).

```bash
  ansible-playbook wazuh-distributed.yml
```

### Wazuh Agent Deployment

For installing Wazuh Agents on one or more hosts, use the `wazuh-agent.yml` playbook. This playbook installs and configures the Wazuh Agent on the hosts of the `agents` group of the inventory.

```bash
  ansible-playbook wazuh-agent.yml
```

The agents enroll with an enrollment token. When `wazuh_enrollment_token` is not set and the inventory has the Wazuh manager (the `aio` host, or the master node of a distributed deployment: the first host of `managers`, or the host `manager`), the playbook creates the token on it, also with `--limit` on the agents, for an address its certificates name: the first of `agent_san`, `wazuh_manager_ips`, `ansible_host` and `private_ip`. To use your own token, set `wazuh_enrollment_token` in the inventory, `group_vars` or with `-e`. See [Enrollment (token-based)](roles/wazuh-agent.md#enrollment-token-based).

## Package signatures

The roles download the Wazuh packages from the URLs in `roles/vars/artifact_urls.yaml` and check, on each host, that every package is signed with the Wazuh GPG key before installing it. The key is downloaded from `wazuh_gpg_key_url` and only trusted if its fingerprint is in `wazuh_gpg_key_fingerprints`. The Windows and macOS agent packages are checked with their platform signature instead: the `.msi` must have a valid Authenticode signature from `wazuh_windows_signer_name`, and the `.pkg` must be signed with the Developer ID Installer certificate of the team `wazuh_macos_signer_team_id`. An unsigned or modified package, or a package signed with another key or certificate, stops the deployment before it is installed.

Development packages are not signed. To install them, set `wazuh_skip_package_signature_check` to `true`, for example with `--extra-vars wazuh_skip_package_signature_check=true`. A warning is printed for each package installed without the check. See [Variables](variables.md#package-urls).

## Credentials and certificates

The Wazuh Indexer, Wazuh Manager, and Wazuh Dashboard packages set up their own credentials and certificates when they are installed. Each package keeps them in its own configuration directory (`/etc/wazuh-indexer`, `/etc/wazuh-manager`, `/etc/wazuh-dashboard`):

- `local.env`: the values you supply, such as passwords and the names its certificates must carry.
- `ca/`: the certificate authority (CA) the package issues its certificates from.
- `export/`: what it publishes for the other components on the same host, such as the passwords of the accounts it owns and its CA certificate.
- `certs/<component>-ca.pem`: the CA of each other component it connects to.

What the deployment playbooks provide depends on the deployment type:

| | All-in-One (`wazuh-aio.yml`) | Distributed (`wazuh-distributed.yml`) |
|---|---|---|
| Passwords | Generated by the packages, except those you supply. Read back from each package's `export/credentials.env` and kept in `deployment-credentials/`. | Generated once on the control node, kept in `deployment-credentials/`, and written to each host's `local.env`. |
| CA | Each package mints its own; the others import it from its `export/` on the same host. | One CA for the whole deployment, created once on the control node. Its private key never leaves the control node: the hosts receive only its certificate. |
| Certificates | Issued by each package, with the names in `local.env`. | Issued on the control node from the CA of the deployment, and staged on each host before its package is installed. The packages use them and issue nothing. |

> **Before you start:** the passwords, and in a distributed deployment the CA with its private key and the certificates issued from it, are kept on the control node, in `deployment-credentials/` and `deployment-config-files/wazuh-ca/` (files `0600` in `0700` directories). Protect those directories, or supply the passwords from Ansible Vault with `wazuh_credentials_overrides`.

### Passwords

| Key | Account | Hosts that read it |
|-----|---------|--------------------|
| `WAZUH_INDEXER_ADMIN_PASSWORD` | `admin` (Wazuh Indexer; Wazuh Dashboard login) | Wazuh Indexer |
| `WAZUH_INDEXER_KIBANASERVER_PASSWORD` | `kibanaserver` (Wazuh Indexer) | Wazuh Indexer, Wazuh Dashboard |
| `WAZUH_INDEXER_MANAGER_PASSWORD` | `wazuh-manager` (Wazuh Indexer) | Wazuh Indexer, Wazuh Manager |
| `WAZUH_MANAGER_API_PASSWORD` | `wazuh` (Wazuh server API) | Wazuh Manager |
| `WAZUH_MANAGER_WUI_PASSWORD` | `wazuh-internal-client` (Wazuh server API; used by the Wazuh Dashboard, not a login account) | Wazuh Manager, Wazuh Dashboard |

- On the control node, they are kept in `deployment-credentials/`, next to the playbook, one file per key. Every later run reuses them.
- Before each package is installed, the keys its component reads that already have a value are written to `/etc/<package>/local.env` (`root:root`, `0600`), with the names its certificates must carry. In a distributed deployment that is every key; in an All-in-One deployment, the ones you supplied and the ones a component installed earlier on the host already published. The playbooks do not write the file again once the package is in place.
- Once installed, each package publishes the passwords of the accounts it owns in `/etc/<package>/export/credentials.env` (readable by root only). The health checks of the playbooks use those values. In an All-in-One deployment they are also copied to `deployment-credentials/`, and a run that updates a file there names its key; in a distributed deployment, a value that differs from `deployment-credentials/` prints a warning that names the key, never the value.
- To supply your own values, for example from Ansible Vault, set `wazuh_credentials_overrides`. They must follow the password policy of the packages. See [Variables](variables.md#wazuh-credentials).

No task prints a password.

### Certificates

Every certificate carries the names the playbooks set for it: `WAZUH_INDEXER_CERT_SANS`, `WAZUH_MANAGER_REMOTED_CERT_SANS` (agent listener), `WAZUH_MANAGER_APID_CERT_SANS` (Wazuh server API) and `WAZUH_DASHBOARD_CERT_SANS`, plus `localhost`, `127.0.0.1` and `::1`. See [Certificate names](roles/wazuh-manager.md#certificate-names) for the Wazuh Manager.

**All-in-One.** The playbooks stage no CA: each package mints its own CA, and the Wazuh Manager and Wazuh Dashboard packages import the Wazuh Indexer CA and the Wazuh Manager CA from the `export/` directories on the host.

**Distributed.** As the installation assistant does it: the playbooks create one CA for the whole deployment, once, on the control node, in `deployment-config-files/wazuh-ca/` (`root-ca.pem` and its private key, `root-ca.key`), and issue every certificate there. The private key never leaves the control node. Before each package is installed, each host receives:

| Component | `ca/` | `certs/` |
|-----------|-------|----------|
| Wazuh Indexer | `root-ca.pem` | `indexer.pem` / `indexer-key.pem` (the node) and `admin.pem` / `admin-key.pem` |
| Wazuh Manager | `root-ca.pem` | `remoted.pem` / `remoted-key.pem` (agent listener), `apid.pem` / `apid-key.pem` (Wazuh server API), `root-ca.pem` (the CA served to agents) and `indexer-ca.pem` |
| Wazuh Dashboard | — | `dashboard.pem` / `dashboard-key.pem`, `indexer-ca.pem` and `manager-ca.pem` |

With the CA certificate and no key in `ca/`, the packages use these certificates and issue none. The Wazuh Indexer and Wazuh Dashboard packages give the files in `certs/` the group of their service account when they are installed. After the Wazuh Manager package is installed, the playbooks give `certs/` to `root:wazuh-manager` (`0750`, files `0640`) and run its credential resolver again (`wazuh-manager-resolve-credentials --upgrade`), which issues nothing. The step is not required: on RPM systems the package checks the staged files before it gives them its group (it prints `UNSAFE … group is root, not wazuh-manager`), fixes their owner at the end of its installation, and resolves the rest when it first starts. Running the resolver again completes that resolution when the package is installed instead.

The certificates are RSA 2048, SHA-256, valid ten years, and valid from the day before they are issued, so a host whose clock is behind the control node accepts them. The pairs of each host are kept in `deployment-config-files/wazuh-ca/issued/<inventory host>/`.

To use your own CA, place its `root-ca.pem` and `root-ca.key` in `deployment-config-files/wazuh-ca/` before the first run. The playbooks only create a CA that is not there.

Each package refuses to start when its credentials or its trust material are missing, invalid, or unsafe, and names the file or the value to fix (`MISSING`, `INVALID`, `UNSAFE`). The playbooks check that each service started, and show those lines when it did not.

### What to keep

`deployment-credentials/` and `deployment-config-files/` belong to the deployment: they hold its passwords and, in a distributed deployment, its CA, the CA private key, and the certificates issued from it. Back them up and do not commit them: they are in `.gitignore`.

### Running a playbook again

Running the same playbook again, from the same directory, keeps the passwords, the CA, and the certificates. The packages do not create their credentials again.

In a distributed deployment, a host whose component already holds the CA of another deployment is refused before anything is written. This happens, for example, when the playbook runs from another directory, or after `deployment-config-files/` was removed. To deploy again from scratch, use new hosts, or first uninstall the Wazuh packages from the hosts and remove `/etc/wazuh-indexer`, `/etc/wazuh-manager` and `/etc/wazuh-dashboard` (uninstalling a package may keep part of them). On the control node, remove `deployment-credentials/` and `deployment-config-files/`. The playbooks provide the credentials and the CA of a component only before its package is installed.

To add a node to a distributed deployment, add its host to the inventory group and run the playbook again: its certificates are issued from the CA of the deployment and staged before its package is installed. The certificates of the nodes already installed are kept as they are. A new Wazuh Indexer node is accepted by the cluster only when the other nodes list it in `plugins.security.nodes_dn`, which the role writes from the nodes of the inventory, so the run must include every Wazuh Indexer node, not only the new one (no `--limit` to it). The nodes already installed are restarted to read the new list, one at a time (see below). The security configuration of the cluster is kept: it is loaded only when the cluster has none. When the new node was already in the inventory when the other nodes were installed, `--limit` to it is enough. When the run has `--limit` to the new node and the other nodes do not list it, the run stops without loading anything, with a message that asks for a run with every Wazuh Indexer node.

A run with `--limit` to Wazuh Indexer nodes already installed keeps `plugins.security.nodes_dn` with every node of the inventory, so it does not restart them or change the cluster. The list follows the order of the nodes in the inventory: on a deployment installed before this list was built this way, the first run rewrites it when that order differs from the order of the hosts in the inventory, and restarts every Wazuh Indexer node once, one at a time.

In a distributed deployment, the Wazuh Indexer nodes that were already running when the run started and must restart, because their configuration changed, restart one at a time. Each node waits for the previous one to join the cluster again, for up to `wazuh_indexer_restart_retries` attempts 10 seconds apart, and for the cluster to be as healthy as before that restart: green if it was green, yellow with no shard initializing if it was yellow. When the cluster was red before that restart, only the node joining the cluster is waited for. The cluster keeps a cluster manager during the restarts, but an index without replicas (for instance the `.opensearch-sap-*-alerts` indices, created with 0 replicas) is not available while the node that holds it restarts, so the cluster is red for that time. When a node does not join again in time, the run stops for every node: the nodes after it keep their previous configuration and restart on the next run. The nodes that were not running start before the restarts, and each of them must join the cluster before the first restart, so that no restart leaves the cluster without most of its nodes: when one of them does not start, or does not join the cluster in time, the run stops before any node restarts. A new node is the exception when nodes restart: a node added to a running cluster starts after the other nodes restarted, since they reject it until they read the new `plugins.security.nodes_dn`. In a new cluster, every node starts at the same time. The order needs the default `linear` strategy in the Wazuh Indexer play, and every Wazuh Indexer node in the same batch: a play with `serial` is refused with a message, while the `free` strategy cannot be detected and restarts the nodes without order. A package upgrade is not covered: the package scripts stop and restart the indexer while the package is installed, on every node of the run at the same time.

Running the playbook again with the same packages leaves them installed as they are and does not write `local.env` again. It skips their download and signature check, and restarts a service only when its package or its configuration changed.

### Upgrading

The playbooks are not an upgrade procedure. Between 5.x releases, upgrade each component as its documentation describes.

A Wazuh 4.x deployment cannot be upgraded to 5.0: it is migrated instead, on new hosts or on the same hosts. See [Migrating from Wazuh 4.x](migration.md).

## Post-Deployment Steps

`wazuh-aio.yml`, `wazuh-distributed.yml` and `wazuh-agent.yml` end with a summary (`summary.yml`): the Wazuh dashboard address, its user and the file on the control node with its password (never the password itself), and the state of each Wazuh service on each host of the run, also with `--limit`. A service that is not `active` shows its `systemctl is-active` state (on macOS, `not running`; on Windows, the service state). An agent that runs but whose enrollment the manager refused, for example for a duplicate name or an expired token, shows as `active, not enrolled`: its `client.keys` is empty, and the agent log has the reason.

After deployment, access the Wazuh Dashboard by navigating to `https://<WAZUH_DASHBOARD_IP_ADDRESS>` in your web browser. Log in as `admin`, with the password in `deployment-credentials/WAZUH_INDEXER_ADMIN_PASSWORD` on the control node:

```bash
  cat deployment-credentials/WAZUH_INDEXER_ADMIN_PASSWORD
```

### Change the passwords

The deployment playbooks do not rotate passwords. To change them, use the `wazuh-passwords-tool.sh` script of the [Wazuh installation assistant](https://github.com/wazuh/wazuh-installation-assistant), following its documentation. The tool only updates the host it runs on:

- **All-in-One.** Run `wazuh-passwords-tool.sh -a` on the host. It changes every password, updates the keystores and the credential files of the host, and restarts the services.
- **Distributed.**
  1. On a Wazuh Indexer node, run `wazuh-passwords-tool.sh -a`. It changes `admin`, `kibanaserver` and `wazuh-manager`.
  2. On the Wazuh Manager master node, run `wazuh-passwords-tool.sh -a`. It changes `wazuh` and `wazuh-internal-client`. These users live in the `rbac.db` of the master, which the cluster does not synchronize: a node promoted to master later keeps the passwords it was installed with, so change them again on it.
  3. On every Wazuh Manager node, write the new `WAZUH_INDEXER_MANAGER_PASSWORD` to the keystore (`wazuh-manager-keystore -f indexer -k password`) and to `/etc/wazuh-manager/local.env`, and restart `wazuh-manager`.
  4. On every Wazuh Dashboard node, write the new `WAZUH_INDEXER_KIBANASERVER_PASSWORD` (`opensearch.password`) and `WAZUH_MANAGER_WUI_PASSWORD` (`wazuh_core.hosts.default.password`) to the keystore and to `/etc/wazuh-dashboard/local.env`, and restart `wazuh-dashboard`. Write the keystore as root, then give it back to the service group:

     ```bash
     cd /
     printf '%s' '<new password>' | sudo OSD_PATH_CONF=/etc/wazuh-dashboard /usr/share/wazuh-dashboard/bin/opensearch-dashboards-keystore --allow-root add -f --stdin opensearch.password
     sudo chown root:wazuh-dashboard /etc/wazuh-dashboard/opensearch_dashboards.keystore
     sudo chmod 640 /etc/wazuh-dashboard/opensearch_dashboards.keystore
     ```

     Repeat the `printf` line with `wazuh_core.hosts.default.password` for the Wazuh server API password.

  The new values are in the `export/credentials.env` file of the node where the tool ran. The other nodes keep the previous values in their own `export/credentials.env`.

> **Note:** Change one user at a time, or use `-a`, and check that the tool finishes without errors before updating the other nodes. If it stops partway, the Wazuh Manager or Wazuh Dashboard keystore on that host may already hold a password that the Wazuh Indexer did not receive. See the documentation of the tool before running it again.

All-in-One, the next run of the playbooks takes the published values, copies them to `deployment-credentials/` on the control node and names the keys it updated: there is nothing to copy by hand. In a distributed deployment, after changing the passwords, copy each new value to the file of its key in `deployment-credentials/` on the control node: the health checks of the next run use `deployment-credentials/`, so a run before you copy them fails with the password rejected. A distributed run that finds a published password that differs from `deployment-credentials/` prints a warning that names the key: after a password change, it is expected on the nodes where the tool did not run.
