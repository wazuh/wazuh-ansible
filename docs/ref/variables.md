# Variables

This page documents all configurable variables available in the `wazuh-ansible` project, organized by scope. General variables are shared across all roles and are defined in `roles/vars/main.yml`. Role-specific variables are defined in each role's `defaults/main.yml` file and can be overridden in the inventory or playbook.

---

## General Variables

These variables are defined in `roles/vars/main.yml` and are automatically loaded by every role.

---

**Variable:** `wazuh_version_data`  
**Description:** Parsed JSON object read from `VERSION.json` in the playbook directory. Contains the full version metadata used by other computed variables.  
**Default value:** `{{ lookup('file', playbook_dir + '/VERSION.json') | from_json }}`

---

**Variable:** `wazuh_full_version`  
**Description:** The full Wazuh version string (e.g. `5.0.0`) extracted from `wazuh_version_data`.  
**Default value:** `{{ wazuh_version_data.version }}`

---

**Variable:** `wazuh_major_minor_version`  
**Description:** The major and minor version components only (e.g. `5.0`), derived from `wazuh_full_version`.  
**Default value:** `{{ wazuh_version_data.version.split('.')[0:2] | join('.') }}`

---

**Variable:** `wazuh_major_version`  
**Description:** The major version string in `X.x` format (e.g. `5.x`), used in package repository URL paths.  
**Default value:** `{{ wazuh_version_data.version.split('.')[0] }}.x`

---

**Variable:** `wazuh_package_revision`  
**Description:** The package revision number appended to package filenames. Increment this when a new package revision is released for the same version. A rerun skips the download and installation of a component already installed at the version and revision in the name of its package URL (`wazuh-indexer-5.0.0-latest.x86_64.rpm`, `wazuh-indexer_5.0.0-1_amd64.deb`), so development packages need no change here; this revision is used only for a URL whose name does not have them, or whose name has a pre-release stage instead (`wazuh-indexer-5.0.0-rc2.x86_64.rpm`, which installs `5.0.0-1`). On Windows the installed agent is compared with `wazuh_full_version` only.  
**Default value:** `1`

---

**Variable:** `wazuh_stage`  
**Description:** The release stage of the current version (e.g. `alpha`, `beta`, `rc`, `stable`). Used to construct pre-release package URLs.  
**Default value:** `{{ wazuh_version_data.stage }}`

---

**Variable:** `local_configs_path`  
**Description:** Path on the control node to the directory containing deployment configuration files (e.g. the CA of the deployment in `wazuh-ca/`). This directory must exist before running any deployment playbook.  
**Default value:** `{{ playbook_dir }}/deployment-config-files`

---

**Variable:** `urls_file`  
**Description:** Filename of the artifact URLs YAML file that is downloaded by the `package-urls` role and subsequently loaded by all other roles to resolve package download URLs.  
**Default value:** `artifact_urls.yaml`

---

## Distributed deployment variables

`wazuh-distributed.yml` builds the cluster from the inventory: the groups `indexers`, `managers` (the first host is the master node) and `dashboards`, or, in an inventory without them, the group `wi_cluster` and the hosts `manager`, `worker` and `dashboard`. It sets `instances`, `wazuh_indexer_hosts`, `indexer_cluster_nodes`, `wazuh_manager_master_address`, `wazuh_cluster_master`, `manager_node_name` and `dashboard_node_name` from them. See [Inventory file for Distributed deployment](configuration/configuration-files.md#inventory-file-for-distributed-deployment).

---

**Variable:** `wazuh_node_name`  
**Description:** Inventory host variable. Name of the node of this host: it goes into its certificates and, on a Wazuh manager, into the cluster configuration. Each node needs a different name. Do not change it on an existing deployment.  
**Default value:** unset: the inventory host name, or, in an inventory without the groups, the name the node had before them (`indexer`, `indexer-<n>` for the host `wi<n>`, `manager`, `manager-2` for the host `worker`, `dashboard`).

---

**Variable:** `extra_ips`  
**Description:** Inventory host variable of a Wazuh manager node of a cluster. Additional IPv4/IPv6 addresses (public IP, EIP, NAT) unique to that node, added to its agent listener (`remoted.pem`) and Server API (`apid.pem`) certificates. See [Certificate names](roles/wazuh-manager.md#certificate-names).  
**Default value:** `[]`

---

## package-urls

These variables are defined in `roles/package-urls/defaults/main.yml` and control where the artifact URL definitions file is fetched from, and how the signature of the downloaded packages is checked.

---

**Variable:** `source`  
**Description:** Determines which package source to use when downloading the artifact URL definitions file. Accepted values are `production` (public release packages) and `prerelease` (staging packages for pre-release versions). With any other value (for example `custom`), nothing is downloaded and the roles use the `roles/vars/artifact_urls.yaml` file already in place.  
**Default value:** `production`

---

**Variable:** `package_urls_file_uri`  
**Description:** URI path (relative to the production package host) used to download the artifact URL definitions file when `source` is set to `production`.  
**Default value:** `packages.wazuh.com/production/{{ wazuh_major_version }}/artifact-urls/artifact_urls_{{ wazuh_full_version }}.yaml`

---

**Variable:** `package_urls_file_uri_prerelease`  
**Description:** URI path (relative to the staging package host) used to download the artifact URL definitions file when `source` is set to `prerelease`.  
**Default value:** `packages-staging.xdrsiem.wazuh.info/pre-release/{{ wazuh_major_version }}/artifact-urls/artifact_urls_{{ wazuh_full_version }}-{{ wazuh_stage }}.yaml`

---

**Variable:** `wazuh_gpg_key_url`  
**Description:** URL of the Wazuh GPG key, downloaded on each Linux host to check the signature of every `.rpm` and `.deb` Wazuh package before it is installed. On hosts without access to `packages.wazuh.com`, point it to a mirror or to a copy of the key on the host (`file:///path/to/GPG-KEY-WAZUH`). The key is only trusted if the file holds a single key whose fingerprint is in `wazuh_gpg_key_fingerprints`.  
**Default value:** `https://packages.wazuh.com/key/GPG-KEY-WAZUH`

---

**Variable:** `wazuh_gpg_key_fingerprints`  
**Description:** Fingerprints of the Wazuh GPG key accepted when checking the package signatures. A key whose expiry date is extended keeps its fingerprint.  
**Default value:** `["0DCFCA5547B19D2A6099506096B3EE5F29111145"]`

---

**Variable:** `wazuh_skip_package_signature_check`  
**Description:** When set to `true`, the packages are installed without checking their signature, and a warning is printed for each one. Use it only with unsigned development packages: released Wazuh packages are signed, and an unsigned or modified package otherwise stops the deployment before it is installed.  
**Default value:** `false`

---

**Variable:** `wazuh_windows_signer_name`  
**Description:** CN and O that the signer certificate of the Windows agent `.msi` must have. The package is only installed if `Get-AuthenticodeSignature` reports its signature as `Valid` and both names match exactly. The certificate is not pinned by thumbprint, since it is renewed every few days.  
**Default value:** `Wazuh, Inc`

---

**Variable:** `wazuh_windows_signer_eku`  
**Description:** Optional extended key usage OID that the signer certificate of the Windows agent `.msi` must also carry, on top of `wazuh_windows_signer_name`. For example, the per-identity EKU of the Azure Artifact Signing account that signs the Wazuh packages, `1.3.6.1.4.1.311.97.415559463.325010792.534504411.28932238`. Empty, it is not checked. If the EKU changes, for example when the identity is validated again, the packages are refused until this value is updated.  
**Default value:** `""`

---

**Variable:** `wazuh_macos_signer_team_id`  
**Description:** Apple team ID of the `Developer ID Installer` certificate that must sign the macOS agent `.pkg`. The team ID is kept when the certificate is renewed.  
**Default value:** `KLZK8P68R5`

---

## wazuh-credentials

These variables are defined in `roles/wazuh-credentials/defaults/main.yml`. The role is included by the `wazuh-indexer`, `wazuh-manager`, and `wazuh-dashboard` roles. See [wazuh-credentials](roles/wazuh-credentials.md).

---

**Variable:** `wazuh_credentials_path`  
**Description:** Directory on the control node where the passwords of the deployment are kept, one file per key (`0600`). They are generated the first time a playbook runs and reused on every later run. Keep this directory: it is the only record of the passwords.  
**Default value:** `{{ playbook_dir }}/deployment-credentials`

---

**Variable:** `wazuh_credentials_overrides`  
**Description:** Optional passwords to use instead of generated ones, keyed by name (`WAZUH_INDEXER_ADMIN_PASSWORD`, `WAZUH_INDEXER_KIBANASERVER_PASSWORD`, `WAZUH_INDEXER_MANAGER_PASSWORD`, `WAZUH_MANAGER_API_PASSWORD`, `WAZUH_MANAGER_WUI_PASSWORD`), for example from Ansible Vault. Each value must be 12 to 64 characters from `A-Z a-z 0-9 . , _ + : @ % ^ = ~ -`, with at least one upper case letter, one lower case letter, one digit, and one symbol. Only used the first time a deployment is created.  
**Default value:** `{}`

---

**Variable:** `wazuh_credentials_aio`  
**Description:** Whether the deployment is All-in-One. All-in-One, the packages mint their own CAs, issue their certificates and generate the passwords nobody supplied, and the roles stage no certificate; otherwise one CA for the whole deployment is created on the control node, every certificate is issued there, and each host receives its certificates and the CA certificate, never its key. Follows `single_node`.  
**Default value:** `{{ single_node | default(false) | bool }}`

---

**Variable:** `wazuh_ca_path`  
**Description:** Directory on the control node where the CA of a distributed deployment is kept: `root-ca.pem` and its private key `root-ca.key`, created the first time a playbook runs when they are not there and never replaced, so you can place your own CA there before the first run. It also holds the pairs issued from it: `admin.pem` and the pairs of each host in `issued/<inventory host>/`. Keep this directory: it is the only record of the CA and its key, which never leaves the control node. Not used in an All-in-One deployment.  
**Default value:** `{{ local_configs_path }}/wazuh-ca`

---

**Variable:** `wazuh_service_settle_seconds`  
**Description:** Seconds a Wazuh service must stay active after it started before the role moves on. A service that stops in that time fails the run, with the reason its pre-start check gave.  
**Default value:** `5`

---

## wazuh-indexer

These variables are defined in `roles/wazuh-indexer/defaults/main.yml`.

---

**Variable:** `single_node`  
**Description:** When set to `true`, configures the Wazuh Indexer as a single-node cluster, disabling cluster bootstrapping requirements. Set to `false` for multi-node deployments.  
**Default value:** `false`

---

**Variable:** `instances`  
**Description:** A mapping that defines the nodes of the deployment, keyed by inventory host name. Each entry specifies the node `name`, its `ip` address, and its `role` (`aio`, `indexer`, `manager`, `dashboard`); manager entries also take `node_type` (`master` or `worker`) and an optional `extra_ips` list of additional IPv4/IPv6 addresses (public IP, EIP, NAT) unique to that node. The `wazuh-indexer` role uses the indexer entries to configure the cluster, and the `wazuh-manager` role uses the entry of each manager node for the names of its certificates (see [Certificate names](roles/wazuh-manager.md#certificate-names)). `wazuh-distributed.yml` builds it from the inventory (the `indexers`, `managers` and `dashboards` groups, or `wi_cluster` and the hosts `manager`, `worker` and `dashboard`) and gives every play the same `instances`; see [Distributed deployment variables](#distributed-deployment-variables).  
**Default value:**  
```yaml
instances:
  aio_node:
    name: indexer
    ip: "{{ hostvars[inventory_hostname].private_ip }}"
    role: aio
```

---

**Variable:** `wazuh_indexer_package_download_path`  
**Description:** Path on the target node where the Wazuh Indexer package file will be downloaded before installation.  
**Default value:** `/tmp/wazuh-indexer`

---

**Variable:** `wazuh_indexer_security_init_force`  
**Description:** When set to `true`, the run loads the security configuration files of the first indexer node of the play (`/etc/wazuh-indexer/wazuh-indexer-security/`) into the cluster again with `indexer-security-init.sh`, even if the cluster already has one. This replaces the internal users, roles, role mappings and passwords of the cluster with those of the files. By default, the configuration is loaded only on a new cluster: in a distributed deployment, when the cluster has no security index (`HEAD /.opendistro_security`, asked with the `admin` certificate); All-in-One, when the node does not report it loaded, and the run stops instead when the node was installed by an earlier run. After an All-in-One first run that stopped before the upload, run again with this variable set to `true`.  
**Default value:** `false`

---

**Variable:** `wazuh_indexer_security_init_timeout`  
**Description:** Seconds `indexer-security-init.sh` may take before it is stopped and the run fails. `securityadmin.sh` waits without end for a cluster with a manager, for instance when the other nodes reject this one.  
**Default value:** `600`

---

**Variable:** `wazuh_indexer_api_retries`  
**Description:** Attempts, 5 seconds apart, of each wait on the Wazuh Indexer API: the cluster manager and the security index before the security initialization, and the healthy cluster after it.  
**Default value:** `24`

---

**Variable:** `wazuh_indexer_restart_retries`  
**Description:** Attempts, 10 seconds apart, of the wait after a Wazuh Indexer node of a running cluster restarts, before the next node restarts: the node must join the cluster again, and the cluster must be as healthy as before that restart (green if it was green, yellow with no shard initializing if it was yellow). Also the attempts of the wait for a stopped node to join the cluster before the first restart. When a wait ends without it, the run stops and the remaining nodes restart on the next run.  
**Default value:** `60`

---

**Variable:** `wazuh_indexer_package_name`  
**Description:** Base filename (without architecture suffix or extension) of the Wazuh Indexer package to download and install.  
**Default value:** `wazuh-indexer-{{ wazuh_full_version }}-{{ wazuh_package_revision }}`

---

**Variable:** `wazuh_indexer_heap_size`  
**Description:** JVM heap size for the Wazuh Indexer, specified as a string with a size unit (e.g. `2g`, `512m`). When empty (the default), the heap size is set to one quarter of the host's total RAM in AIO deployments (`single_node: true`), where the other components share the host, and to half of it on a dedicated indexer node.  
**Default value:** `""` (auto-calculated)

---

**Variable:** `wazuh_indexer_setup_config`  
**Description:** Content of `/etc/wazuh-indexer/wazuh-indexer-setup/setup.yml`, the file where the setup plugin of the Wazuh Indexer reads the settings of the index templates it creates and the switch of each ISM policy. The role writes it on every indexer node, replacing the packaged file as a whole, before the first start of the service. When empty (the default), the packaged file is left as it is. See [Setup configuration](roles/wazuh-indexer.md#setup-configuration).  
**Default value:** `""`

```yaml
wazuh_indexer_setup_config: |
  templates.streams.events.settings.index.number_of_shards: 3
  templates.streams.events.settings.index.auto_expand_replicas: "0-2"
```

---

**Variable:** `wazuh_indexer_setup_policies`  
**Description:** Default ISM policies to replace, as a mapping of the policy id to the content of its `<policy-id>.json` file (the `policy` object, written as YAML). The role writes each one in `/etc/wazuh-indexer/wazuh-indexer-setup/` on every indexer node. The plugin uses a file only when `setup.yml` sets `policies.<policy-id>.custom: true`. When empty (the default), the packaged files are left as they are. See [Setup configuration](roles/wazuh-indexer.md#setup-configuration).  
**Default value:** `{}`

---

## wazuh-manager

These variables are defined in `roles/wazuh-manager/defaults/main.yml`.

---

**Variable:** `single_node`  
**Description:** When set to `true`, configures the Wazuh Manager for a single-node deployment. Set to `false` for multi-node setups where a master and one or more worker nodes are used.  
**Default value:** `false`

---

**Variable:** `node_type`  
**Description:** Defines the role of this manager node within the cluster. Accepted values are `master` (primary node that coordinates the cluster) and `worker` (secondary node that forwards data to the master).  
**Default value:** `master`

---

**Variable:** `manager_node_name`  
**Description:** The logical name assigned to this manager node. Used in the manager configuration file to identify the node within the cluster. `wazuh-distributed.yml` sets it to the node name of each host (see `wazuh_node_name`).  
**Default value:** `manager`

---

**Variable:** `wazuh_cluster_master`  
**Description:** Inventory host name of the master node: a worker joins the cluster at its `private_ip`, and checks it reaches it on the cluster port (`1516`) before its health check. `wazuh-distributed.yml` sets it to the first host of `managers`, or to the host `manager`.  
**Default value:** `manager`

---

**Variable:** `wazuh_indexer_hosts`  
**Description:** List of Wazuh Indexer hosts that this manager node will connect to. Each entry specifies a `host` address and the `port` to use for the connection. `wazuh-distributed.yml` sets it to the `private_ip` of each Wazuh Indexer node of the inventory, port `9200`.  
**Default value:**  
```yaml
wazuh_indexer_hosts:
  - host: "{{ hostvars[inventory_hostname].private_ip }}"
    port: 9200
```

---

**Variable:** `wazuh_manager_package_download_path`  
**Description:** Path on the target node where the Wazuh Manager package file will be downloaded before installation.  
**Default value:** `/tmp/wazuh-manager`

---

**Variable:** `wazuh_manager_package_name`  
**Description:** Base filename (without architecture suffix or extension) of the Wazuh Manager package to download and install.  
**Default value:** `wazuh-manager-{{ wazuh_full_version }}-{{ wazuh_package_revision }}`

---

**Variable:** `wazuh_manager_install_path`  
**Description:** Filesystem path where the Wazuh Manager is installed on the target node.  
**Default value:** `/var/wazuh-manager/`

---

**Variable:** `wazuh_manager_conf_dir`  
**Description:** Directory where the Wazuh Manager reads its configuration (`wazuh-manager.conf`, `certs/`) on the target node.  
**Default value:** `/etc/wazuh-manager`

---

**Variable:** `wazuh_manager_ips`  
**Description:** Optional list of additional IPv4/IPv6 addresses (public IP, EIP, NAT) added to the agent listener (`remoted.pem`) and Server API (`apid.pem`) certificates of the manager node. **Single-node deployments only**: the role fails if it is set in a multi-node cluster. For a cluster, set the `extra_ips` host variable on each manager node instead (see [Distributed deployment variables](#distributed-deployment-variables)).  
**Default value:** `[]`

---

**Variable:** `agent_san`  
**Description:** Optional list of IP/DNS values (e.g. a load balancer, VIP or DNS name shared by a manager cluster, not owned by any single node) added to the agent listener certificate (`remoted.pem`) of every manager node, on top of the node's own names and addresses. In a multi-node cluster, agents enroll through one of these values: the master mints enrollment tokens only for addresses in its own certificate. A bare IPv4 address, or a value with a colon, is an IP entry; any other value a DNS entry. See [Certificate names](roles/wazuh-manager.md#certificate-names).  
**Default value:** `[]`

---

**Variable:** `wazuh_manager_san_ansible_host`  
**Description:** Add the address Ansible reaches the node at (`ansible_host`) to its agent listener (`remoted.pem`) and Server API (`apid.pem`) certificates, when the inventory sets it and it is not `localhost`, `127.0.0.1` or `::1`. It is usually the address agents and API clients use too, such as a public IP address or a DNS name, so tokens can be minted for it on the master without setting `wazuh_manager_ips` or `extra_ips`. Set it to `false` to leave it out. Only certificates issued after the change carry it: a re-run keeps the existing ones. See [Certificate names](roles/wazuh-manager.md#certificate-names).  
**Default value:** `true`

---

**Variable:** `wazuh_manager_cluster_bind_addr`  
**Description:** The `<bind_addr>` of `<cluster>` in `wazuh-manager.conf`, the address the master listens on for the cluster port (`1516`). Empty, the role chooses it: `127.0.0.1` All-in-One or with a single manager node, the `private_ip` of the master when it is an address of the host, or a name that resolves only to addresses of the host (`0.0.0.0` and a warning otherwise), and `0.0.0.0` on workers. Set it on the master when its `private_ip` is not an address of the host, such as a NAT address, to its address on the management network. The value is written as is, not checked. See [Cluster bind address](roles/wazuh-manager.md#cluster-bind-address).  
**Default value:** `""`

---

**Variable:** `api_san`  
**Description:** Optional list of IP/DNS values added to the Server API certificate (`apid.pem`) of every manager node, on top of the node's own names and addresses, such as a published name or a load balancer in front of the Server API. Classified as in `agent_san`.  
**Default value:** `[]`

---

## wazuh-dashboard

These variables are defined in `roles/wazuh-dashboard/defaults/main.yml`.

---

**Variable:** `dashboard_node_name`  
**Description:** The logical name assigned to this dashboard node. Used to identify the node in configuration and certificate files. `wazuh-distributed.yml` sets it to the node name of the host (see `wazuh_node_name`).  
**Default value:** `dashboard`

---

**Variable:** `wazuh_manager_master_address`  
**Description:** IP address or hostname of the Wazuh Manager master node. The dashboard uses this address to configure the Wazuh server URL in `opensearch_dashboards.yml`. `wazuh-distributed.yml` sets it to the `private_ip` of the master node.  
**Default value:** `{{ hostvars[inventory_hostname].private_ip }}`

---

**Variable:** `indexer_cluster_nodes`  
**Description:** List of IP addresses or hostnames of the Wazuh Indexer nodes. The dashboard uses this list to configure the `opensearch.hosts` entries in `opensearch_dashboards.yml`. `wazuh-distributed.yml` sets it to the `private_ip` of each Wazuh Indexer node of the inventory.  
**Default value:**  
```yaml
indexer_cluster_nodes:
  - "{{ hostvars[inventory_hostname].private_ip }}"
```

---

**Variable:** `wazuh_dashboard_package_download_path`  
**Description:** Path on the target node where the Wazuh Dashboard package file will be downloaded before installation.  
**Default value:** `/tmp/wazuh-dashboard`

---

**Variable:** `wazuh_dashboard_package_name`  
**Description:** Base filename (without architecture suffix or extension) of the Wazuh Dashboard package to download and install.  
**Default value:** `wazuh-dashboard-{{ wazuh_full_version }}-{{ wazuh_package_revision }}`

---

## wazuh-agent

These variables are defined in `roles/wazuh-agent/defaults/main.yml`.

---

**Variable:** `wazuh_agent_package_download_path`  
**Description:** Path on the Linux or macOS target node where the Wazuh Agent package file will be downloaded before installation.  
**Default value:** `/tmp/wazuh-agent`

---

**Variable:** `wazuh_agent_win_package_download_path`  
**Description:** Path on the Windows target node where the Wazuh Agent package file will be downloaded before installation.  
**Default value:** `C:\Temp\wazuh-agent`

---

**Variable:** `wazuh_agent_package_name`  
**Description:** Base filename (without architecture suffix or extension) of the Wazuh Agent package to download and install.  
**Default value:** `wazuh-agent-{{ wazuh_full_version }}-{{ wazuh_package_revision }}`

---

**Variable:** `wazuh_enrollment_token`  
**Description:** Enrollment token for 5.x agents — Linux, Windows and macOS alike — maps to the `WAZUH_ENROLLMENT_TOKEN` install-time variable. The manager address always travels inside the token; the CA either travels with it too (a token minted with `--embed-ca`) or is fetched separately over `/cacerts` on the agent's first start and verified against the token's pin. Either way, no separate manager-address or CA variable exists in this role. Set it in the inventory, `group_vars` or with `-e`. Empty, `wazuh-agent.yml` mints one on the Wazuh manager of the inventory before installing the agents; the role alone does not mint tokens. See [Enrollment (token-based)](roles/wazuh-agent.md#enrollment-token-based).  
**Default value:** `""`

---

**Variable:** `wazuh_enrollment_token_manager`  
**Description:** Optional. Inventory host on which `wazuh-agent.yml` mints the enrollment token when `wazuh_enrollment_token` is not set: the master node, or the single manager. Unset, the first host of the `aio` group, else the first host of the `managers` group, else the `manager` host.  
**Default value:** unset

---

**Variable:** `wazuh_enrollment_token_address`  
**Description:** Optional. Address written into the enrollment token minted by `wazuh-agent.yml`, which the agents connect to. It must be named by the manager's agent listener certificate (`remoted.pem`), or the manager refuses the token. Unset, the first of the manager host's `agent_san`, `wazuh_manager_ips`, `ansible_host` (when `wazuh_manager_san_ansible_host` adds it to the certificates) and `private_ip`.  
**Default value:** unset

---

**Variable:** `wazuh_enrollment_token_ttl`  
**Description:** Optional. Lifetime of the enrollment token minted by `wazuh-agent.yml`, in the `wazuh-manager-authd --ttl` format (`30d`, `12h`, `45m`, `90s`). The token allows one enrollment for each agent host of the run.  
**Default value:** `1d`

---

**Variable:** `wazuh_ssl_verification`  
**Description:** Optional. Agent TLS verification posture, mapped to the `WAZUH_SSL_VERIFICATION` install-time variable and written to `<agent><ssl><verification_mode>`. One of `full` (verify against the CA **and** check the manager's hostname), `certificate` (verify against the CA only), `system` (trust the OS store) or `none` (no verification, for lab/CI). Empty leaves the tag unset. **Do not set `full` or `certificate` on a fresh install with `wazuh_enrollment_token`**: `wazuh-agentd` validates `<certificate_authorities>` before it will start, but that file is only written by the enrollment-token bootstrap, which runs on the very first start the validation just refused — a deadlock that leaves the agent needing to be reinstalled. Leaving this empty does not disable verification: the agent bootstraps its trust anchor and verifies against it from then on, also after a restart. Re-running this role does not apply a changed value to an agent that is already installed — see [Existing agents are not reconfigured](roles/wazuh-agent.md#existing-agents-are-not-reconfigured).  
**Default value:** `""`

---

**Variable:** `wazuh_agent_install_path` / `wazuh_agent_macos_install_path` / `wazuh_agent_win_install_path`  
**Description:** Agent installation directory per platform (Linux, macOS, Windows). They do not change where the package installs the agent. `wazuh_agent_macos_install_path` and `wazuh_agent_win_install_path` only name the location of the agent log in the error shown when the agent does not stay running after it is started; `wazuh_agent_install_path` is not read by any task.  
**Default value:** `/var/ossec`, `/Library/Ossec`, `{{ ansible_facts.env['ProgramFiles(x86)'] | default('C:\Program Files (x86)', true) }}\ossec-agent`
