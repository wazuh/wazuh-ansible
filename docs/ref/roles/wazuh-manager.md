# wazuh-manager Role

## Description

The `wazuh-manager` role installs and configures the Wazuh Manager on the target node.

The role supports both RHEL-based and Debian-based Linux distributions. It handles providing the node's credentials and, in a distributed deployment, its certificates issued on the control node before the package is installed, downloading and installing the package for the target architecture, handing the staged certificates to the service after the installation (distributed), configuring `wazuh-manager.conf`, and ensuring the service is running and enabled.

The role supports both single-node and multi-node deployments. In a distributed setup, nodes can be designated as either `master` or `worker` using the `node_type` variable.

The configuration directory of the Wazuh Manager is `/etc/wazuh-manager` (`wazuh_manager_conf_dir`).

## Tasks

| Task | Description |
|------|-------------|
| Import variables | Loads shared variables from `vars/main.yml` and `vars/artifact_urls.yaml`. |
| Validate config path | Verifies that the `local_configs_path` directory exists on the control node before proceeding. |
| Certificate names | Builds `WAZUH_MANAGER_REMOTED_CERT_SANS` and `WAZUH_MANAGER_APID_CERT_SANS`. See [Certificate names](#certificate-names). |
| Provide credentials and CA | Runs the [`wazuh-credentials`](wazuh-credentials.md) role: the manager keys and the certificate names in `/etc/wazuh-manager/local.env`, and, in a distributed deployment, the CA certificate in `/etc/wazuh-manager/ca/` and, in `certs/`, the agent listener (`remoted.pem`) and Server API (`apid.pem`) pairs issued on the control node, the CA as `root-ca.pem` and `indexer-ca.pem`. All-in-One, the package mints its CA, issues its pairs and imports the indexer trust from the Wazuh Indexer on the host. |
| Create download directory | Ensures the package download directory exists on the target node. |
| Download package (RHEL) | Downloads the `.rpm` package for `x86_64` or `aarch64` architectures. |
| Verify package signature | Checks that the downloaded package is signed with the Wazuh GPG key before it is installed, with `verify_package_signature.yml` from the [package-urls](package-urls.md) role. |
| Install package (RHEL) | Installs the downloaded `.rpm` package using `dnf`. |
| Download package (Debian) | Downloads the `.deb` package for `amd64` or `arm64` architectures. |
| Verify package signature | Checks that the downloaded package is signed with the Wazuh GPG key before it is installed, with `verify_package_signature.yml` from the [package-urls](package-urls.md) role. |
| Install package (Debian) | Installs the downloaded `.deb` package using `apt`. |
| Hand the certificates to the service | Distributed only: gives `certs/` to `root:wazuh-manager` (`0750`, files `0640`) and runs `wazuh-manager-resolve-credentials --upgrade`, with `peer_trust.yml` from the [`wazuh-credentials`](wazuh-credentials.md) role. Not required: on RPM systems the package checks the staged files before it gives them its group, fixes their owner at the end of its installation and resolves the rest at its first start; the step completes that resolution at install time. |
| Check indexer trust | Checks that the `<indexer><ssl>` block of `wazuh-manager.conf` verifies the Wazuh Indexer against `certs/indexer-ca.pem`. |
| Configure `wazuh-manager.conf` | Sets the Wazuh Indexer hosts and the cluster settings (node name, node type, key, bind address, nodes). See [Cluster bind address](#cluster-bind-address). |
| Start service | Starts the `wazuh-manager` service and checks that it stays active, with `start_service.yml` from the [`wazuh-credentials`](wazuh-credentials.md) role. Then checks the Wazuh server API on `127.0.0.1` as `wazuh` with the password the package published (master), or, on a worker, that it reaches the cluster port (`1516`) of the master at its `private_ip` and the cluster with `cluster_control -l`. |

## Cluster bind address

Only the master listens on the cluster port (`1516`), on the `<bind_addr>` of `<cluster>` in `wazuh-manager.conf`. The role sets it on every run:

| Deployment | Cluster `<bind_addr>` |
|------------|-----------------------|
| All-in-One, or a single manager node in `instances` | `127.0.0.1`, the package default. |
| Master of a cluster with two or more manager nodes in `instances`, or of a play without `instances` | Its `private_ip`, the address the workers dial, when it is an address of the host. A DNS name is used when, on the master, it resolves to an address of the host other than loopback, and to no address outside the host: the master binds every address the name resolves to. |
| Worker | `0.0.0.0`. |

The master can only listen on an address of its host. When its `private_ip` is not one, nor such a name, for example a NAT address the workers reach, the role keeps `0.0.0.0` and prints a warning: set `wazuh_manager_cluster_bind_addr` on the master to its address on the management network and run the playbook again. When `wazuh_manager_cluster_bind_addr` is set, the role writes it as is on that node. The role reads the addresses of the host from the network facts, and gathers them when the play did not. The agent listener's `<remote><https><bind_addr>` is not changed.

On a worker, the role checks that it reaches the master's `private_ip` on port `1516` and stops with a message that names the address when it does not.

## Certificate names

The agent listener certificate (`remoted.pem`, served on ports 1515 and 1517 for agents to pin) and the Server API certificate (`apid.pem`, served on port 55000) are issued on the control node in a distributed deployment, and by the package All-in-One, with the names the role writes in `local.env`. A name agents or API clients dial must be in the certificate, or they reject it.

| Certificate | Names |
|-------------|-------|
| `remoted.pem` (`WAZUH_MANAGER_REMOTED_CERT_SANS`) | The `name`, host name, `ip`, `extra_ips` and `ansible_host` of the node, `wazuh_manager_ips` (single-node only), and `agent_san`. |
| `apid.pem` (`WAZUH_MANAGER_APID_CERT_SANS`) | The `name`, host name, `ip`, `extra_ips` and `ansible_host` of the node, `wazuh_manager_ips` (single-node only), and `api_san`. |

`localhost`, `127.0.0.1` and `::1` are added to both. `ansible_host`, the address Ansible reaches the node at, is added when the inventory sets it and it is not a loopback address, so agents and API clients can use the same public IP address or DNS name without setting it again in `wazuh_manager_ips` or `extra_ips`; set `wazuh_manager_san_ansible_host: false` to leave it out. A bare value in `agent_san` or `api_san` is taken as an IP address when it is an IPv4 address or contains a colon, and as a DNS name otherwise; `IP:` and `DNS:` prefixes are kept.

Each node's certificates name that node only. Enrollment tokens are minted on the master only, and `wazuh-manager-authd --create-enrollment-token --address <address>` refuses an address that is not in the master's agent listener certificate, so in a multi-node cluster agents enroll through an address shared by every manager node, such as a load balancer or a DNS name that resolves to the workers: set it in `agent_san` and mint the tokens for it. A token minted for the address of a single worker is refused.

In a single-node deployment, `wazuh_manager_ips` adds extra addresses (public IP, EIP, NAT). In a multi-node cluster, each manager node gets its own extra addresses through the `extra_ips` list on its entry in `instances` instead (`wazuh-distributed.yml` takes it from the `extra_ips` variable of the host in the inventory); `wazuh_manager_ips` is rejected there. `agent_san` and `api_san` add addresses that are not tied to a single node, such as a load balancer. See [Variables](../variables.md#wazuh-manager).

Re-running the deployment playbook keeps the CA and every certificate, so agents enrolled earlier keep trusting the manager. A name added later, such as a new `agent_san` value or the `ansible_host` of a node deployed before it was named, is only in certificates issued after the change.

## Usage

This role is used in the `wazuh-aio.yml` and `wazuh-distributed.yml` playbooks. In a distributed deployment with multiple manager nodes, the first host of the `managers` inventory group (or the host `manager`, in an inventory without the groups) acts as the `master` and the rest as `worker` nodes; the workers join the master at the `private_ip` of `wazuh_cluster_master`. `wazuh-distributed.yml` builds `instances` from the inventory and gives the manager plays the same `instances` as the indexer play, so that each manager node takes its `name`, `ip` and `extra_ips` from its own entry.

## Related

- [Variables](../variables.md#wazuh-manager)
- [wazuh-credentials](wazuh-credentials.md)
- [Deployment](../deployment.md#credentials-and-certificates)
