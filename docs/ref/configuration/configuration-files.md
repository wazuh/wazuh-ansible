# Configuration Files

## Inventory File

The repository ships example inventories in `inventory/`, and an `ansible.cfg` that reads `inventory.ini` from the folder of the clone. Copy an example to `inventory.ini`, fill in the addresses, and run the playbooks from that folder with no `-i`:

```shell
cp inventory/cluster.ini.example inventory.ini   # or inventory/aio.ini.example
ansible-playbook wazuh-distributed.yml
```

`inventory.ini` is listed in `.gitignore`. `-i` on the command line still takes precedence over `ansible.cfg`.

Each host has:

- `ansible_host`: the address Ansible connects to, and the address agents enroll through, such as a public IP address or a DNS name. It is added to the Wazuh manager certificates (see `wazuh_manager_san_ansible_host` in [Variables](../variables.md)).
- `private_ip`: the address the components use between themselves. Use the same address as `ansible_host` on a local network.

The examples set `StrictHostKeyChecking=accept-new` for the hosts of the inventory: SSH accepts the host key of a new host and refuses a host whose key changed.

### Inventory file for AIO deployment

For an All-in-One (AIO) deployment, the inventory has a single host in the `aio` group (`inventory/aio.ini.example`):

```ini
[aio]
wazuh-aio ansible_host=<PUBLIC_IP_OR_DNS> private_ip=<PRIVATE_IP>

[agents]
# agent1 ansible_host=<AGENT1_IP>

[wazuh:children]
aio
agents

[wazuh:vars]
ansible_user=<USERNAME>
ansible_ssh_private_key_file=<PATH_TO_PRIVATE_KEY_FILE>
ansible_ssh_common_args='-o StrictHostKeyChecking=accept-new'
```

### Inventory file for Distributed deployment

For a distributed deployment, `wazuh-distributed.yml` builds the cluster from three inventory groups (`inventory/cluster.ini.example`):

- `indexers`: the Wazuh Indexer nodes.
- `managers`: the Wazuh Manager nodes. The first host is the master node, the others are workers.
- `dashboards`: the Wazuh Dashboard node.

To run two components on one machine, such as a Wazuh indexer node and a Wazuh manager node, give it one host name in each group, with the same `ansible_host` and `private_ip`.

Host names are free, and each group takes any number of hosts. Each node is named after its inventory host name; set `wazuh_node_name` on a host to name its node otherwise. The node name goes into its certificates and, on a Wazuh manager, into the cluster configuration.

The `private_ip` of the master node is the address the workers use to reach it on the cluster port (`1516`), and the master binds that port to it. Use its address on the network between the manager nodes. See [Cluster bind address](../roles/wazuh-manager.md#cluster-bind-address).

```ini
[indexers]
indexer-1 ansible_host=<PUBLIC_IP> private_ip=<PRIVATE_IP>
indexer-2 ansible_host=<PUBLIC_IP> private_ip=<PRIVATE_IP>
indexer-3 ansible_host=<PUBLIC_IP> private_ip=<PRIVATE_IP>

[managers]
manager-1 ansible_host=<PUBLIC_IP> private_ip=<PRIVATE_IP>
manager-2 ansible_host=<PUBLIC_IP> private_ip=<PRIVATE_IP>

[dashboards]
dashboard ansible_host=<PUBLIC_IP> private_ip=<PRIVATE_IP>

[agents]
# agent1 ansible_host=<AGENT1_IP>

[wazuh:children]
indexers
managers
dashboards
agents

[wazuh:vars]
ansible_user=<USERNAME>
ansible_ssh_private_key_file=<PATH_TO_PRIVATE_KEY_FILE>
ansible_ssh_common_args='-o StrictHostKeyChecking=accept-new'
```

To add a node to a running cluster, add its line to the group and run `wazuh-distributed.yml` again, without `--limit`: the existing Wazuh Indexer nodes must learn the new node (`plugins.security.nodes_dn`) before it can join.

The run starts by checking the inventory: each group with at least one host, each host in one group only, `private_ip` on every node and a different node name on each node. It stops before installing anything when a check fails, with a message that says what to fix.

#### Inventories without the groups

An inventory written for earlier versions, without the `indexers`, `managers` and `dashboards` groups, keeps working: the Wazuh Indexer nodes in the `wi_cluster` group, and the hosts `manager` (master node), `worker` (optional) and `dashboard`. Its nodes keep the names they had: `indexer`, `indexer-2` and `indexer-3` for the hosts `wi1`, `wi2` and `wi3` (`indexer-<n>` for `wi<n>`), `manager`, `manager-2` and `dashboard`.

To move such a deployment to the groups, keep the node names: set `wazuh_node_name` on each host to the name above. A node name that changes on an existing deployment no longer matches its certificates and its cluster configuration.

### Inventory file for Wazuh Agent deployment

`wazuh-agent.yml` installs the Wazuh agent on the hosts of the `agents` group, in the same inventory as the Wazuh manager or in its own one. Without a token set, the run creates it on the Wazuh manager of the inventory: the `aio` host, or the master node (the first host of `managers`, or the host `manager`). See [Enrollment (token-based)](../roles/wazuh-agent.md#enrollment-token-based).

```ini
[agents]
agent_linux_1 ansible_host=<agent1_ip>
agent_linux_2 ansible_host=<agent2_ip>
agent_windows ansible_host=<windows_agent_ip> ansible_user=<windows_agent_user> ansible_password=<windows_agent_password> ansible_connection=winrm ansible_port=5986 ansible_winrm_server_cert_validation=ignore

[agents:vars]
ansible_user=<USERNAME>
ansible_ssh_private_key_file=<PATH_TO_PRIVATE_KEY_FILE>
ansible_ssh_common_args='-o StrictHostKeyChecking=accept-new'
```

## Playbook Configuration

For more information on the deployment procedure refer to the [Deployment](../deployment.md) section.

### AIO Deployment Playbook

The AIO deployment playbook is preconfigured with default values, requiring only the inventory file to be defined for deployment.

The playbook `wazuh-aio.yml` includes:

- **Wazuh Indexer Role**: Manages configuration and certificate creation for each node, deploying a single Wazuh Indexer instance.
- **Wazuh Manager Role**: Sets up a Wazuh manager instance and establishes its connection to the Wazuh Indexer node.
- **Wazuh Dashboard Role**: Installs the Wazuh Dashboard on the same node and configures connections to both the Wazuh Indexer and Wazuh Manager nodes.
- **Summary** (`summary.yml`): Ends the run with the Wazuh dashboard address and the file with its password, and the state of each Wazuh service on each host of the run. See [Post-Deployment Steps](../deployment.md#post-deployment-steps).

### Distributed Deployment Playbook

The distributed deployment playbook builds the cluster from the inventory (see [Inventory file for Distributed deployment](#inventory-file-for-distributed-deployment)), with nothing to edit in it. The example inventory has three Wazuh Indexer nodes, two Wazuh Manager nodes (a master and a worker) and a Wazuh Dashboard node.

The playbook `wazuh-distributed.yml` includes:

- **Inventory check**: Checks the groups, `private_ip` and the node names before installing anything, also with `--limit`.
- Wazuh Indexer role: Handles the configuration and certificate generation for each node.
- Wazuh Manager role: Configures the master node (the first host of `managers`) and the workers, and their connectivity to the Indexer nodes.
- Wazuh Dashboard role: Configures connectivity to both the Wazuh Indexer and Wazuh Manager nodes.
- **Summary** (`summary.yml`): Ends the run with the Wazuh dashboard address and the file with its password, and the state of each Wazuh service on each host of the run. See [Post-Deployment Steps](../deployment.md#post-deployment-steps).

### Wazuh Agent Deployment Playbook

The Wazuh Agent deployment playbook is designed to install and configure the Wazuh agent service on multiple hosts. This playbook supports Linux, MacOS and Windows systems. Check the [Requirements](../getting-started/requirements.md) section for further details.

The playbook `wazuh-agent.yml` includes:

- **Package URLs Role**: Manages package sources for agent installation. It runs first, in its own play, and downloads the package URL file once per run, on the control node. That play is on the `agents` hosts, so it also runs with `--limit`.
- **Enrollment token**: When `wazuh_enrollment_token` is not set, a play creates one on the Wazuh manager of the inventory (the `aio` host, the first host of `managers`, or the `manager` host), delegated from the `agents` hosts, so it also runs with `--limit`. See [Enrollment (token-based)](../roles/wazuh-agent.md#enrollment-token-based).
- **Wazuh Agent Role**: Installs and configures the Wazuh agent on each host and enrolls to the Wazuh Manager node. Its play uses the `free` strategy: each agent goes through the role at its own pace.
- **Summary** (`summary.yml`): Ends the run with the state of the Wazuh agent on each host of the run, and flags an agent that runs without being enrolled. See [Post-Deployment Steps](../deployment.md#post-deployment-steps).

**Important:**
When the inventory has the Wazuh manager, the run creates the enrollment token itself. To use a token created beforehand (for example via `wazuh-manager-authd --create-enrollment-token --address <address>`), set `wazuh_enrollment_token` in the inventory, in `group_vars` or with `-e`; there is nothing to edit in `wazuh-agent.yml`. See the [wazuh-agent role docs](../roles/wazuh-agent.md#enrollment-token-based).
