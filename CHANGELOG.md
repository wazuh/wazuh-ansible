## [v5.0.0]

### Added

| Issue | Comment |
| - | - |
| [#2441](https://github.com/wazuh/wazuh-ansible/issues/2441) | Write the setup configuration file and the ISM policy files of the Wazuh Indexer setup plugin from the `wazuh_indexer_setup_config` and `wazuh_indexer_setup_policies` variables in the wazuh-indexer role, and stop the run when the plugin reports the setup failed |
| [#2355](https://github.com/wazuh/wazuh-ansible/issues/2355) | Verify the signature of the Windows (Authenticode) and macOS (Developer ID Installer) agent packages before installing them |
| [#2308](https://github.com/wazuh/wazuh-ansible/issues/2308) | Support additional manager IPs and agent-san addresses in config.yml (wazuh-indexer role) |
| [#2289](https://github.com/wazuh/wazuh-ansible/issues/2289) | Deploy the agent listener certificate (remoted.pem/remoted-key.pem) in the wazuh-manager role |
| [#2279](https://github.com/wazuh/wazuh-ansible/issues/2279) | Add documentation for the default password change procedure in AIO and Distributed deployments |
| [#2278](https://github.com/wazuh/wazuh-ansible/issues/2278) | Provision the manager CA and TLS verification mode for the agent install, and verify the CA was applied |
| [#2267](https://github.com/wazuh/wazuh-ansible/issues/2267) | Add optional wazuh_manager_endpoint support to wazuh-agent role |
| [#2173](https://github.com/wazuh/wazuh-ansible/pull/2173) | Added bump-issue-link support for Revert Stage Bump. |
| [#2166](https://github.com/wazuh/wazuh-ansible/pull/2166) | Add integration test module docs |
| [#1920](https://github.com/wazuh/wazuh-ansible/issues/1920) | Implement the wazuh-ansible integration testing module |
| [#2095](https://github.com/wazuh/wazuh-ansible/pull/2095) | Add new tags on PR tests |
| [#2088](https://github.com/wazuh/wazuh-ansible/pull/2088) | Add roles and variables documentation |
| [#2019](https://github.com/wazuh/wazuh-ansible/issues/2019) | Support Revert bump functionality in wazuh-ansible |
| [#1991](https://github.com/wazuh/wazuh-ansible/issues/1991) | Add `--set-as-main` flag support to repository bumper — `wazuh-ansible` |
| [#1643](https://github.com/wazuh/wazuh-ansible/issues/1643) | Bring missing workflows to `main` |
| [#1520](https://github.com/wazuh/wazuh-ansible/issues/1520) | Add initial documentation structure to docs directory |
| [#1519](https://github.com/wazuh/wazuh-ansible/issues/1519) | Implement ansible-lint and solve violations |

### Changed

| Issue | Comment |
| - | - |
| [#2465](https://github.com/wazuh/wazuh-ansible/issues/2465) | Name `/etc/wazuh-indexer/wazuh-indexer-security/`, the configuration directory of the renamed Wazuh indexer security plugin, in the `wazuh_indexer_security_init_force` description |
| [#2456](https://github.com/wazuh/wazuh-ansible/issues/2456) | Build the distributed cluster from the `indexers`, `managers` and `dashboards` inventory groups, with any host names and any number of nodes and nothing to edit in `wazuh-distributed.yml`, naming each node after its host or `wazuh_node_name`; keep inventories with `wi_cluster` and the hosts `manager`, `worker` and `dashboard` working with the same node names; check the inventory at the start of the run; take the master node from the inventory in the wazuh-manager role and in the enrollment token of `wazuh-agent.yml`; add `ansible.cfg` and the `inventory/aio.ini.example` and `inventory/cluster.ini.example` inventories, with `StrictHostKeyChecking=accept-new` |
| [#2458](https://github.com/wazuh/wazuh-ansible/issues/2458) | End the All-in-One, distributed and agent playbooks with a summary of the Wazuh dashboard address, the file with its password and the state of each Wazuh service, flagging agents that run without being enrolled; report the passwords an All-in-One run updates in deployment-credentials from the published values, instead of warning to copy them by hand |
| [#2457](https://github.com/wazuh/wazuh-ansible/issues/2457) | Create the agent enrollment token on the Wazuh manager of the inventory when `wazuh_enrollment_token` is not set, and set it from the inventory, `group_vars` or `-e` instead of editing `wazuh-agent.yml`; add the `ansible_host` of each manager node to its agent listener and Server API certificates when it is not a loopback address, so agents enroll through the address Ansible uses, and add `wazuh_manager_san_ansible_host` to leave it out |
| [#2454](https://github.com/wazuh/wazuh-ansible/issues/2454) | Bind the cluster port of the master to its `private_ip` when it is an address of the host, or a name that resolves only to addresses of the host, keep `127.0.0.1` All-in-One and `0.0.0.0` on workers, leave the agent listener's `<bind_addr>` unchanged, add `wazuh_manager_cluster_bind_addr` to set it, check that workers reach the master, and check the Server API of the master on `127.0.0.1` |
| [#2440](https://github.com/wazuh/wazuh-ansible/issues/2440) | Move the 4.x migration to its own page and document the new hosts and same hosts paths, and which configuration later runs of the playbooks keep |
| [#2436](https://github.com/wazuh/wazuh-ansible/pull/2436) | Describe the 5.0.0 product in the docs and the role comments without the pre-release chronology, document the enrollment token check of `validate.yml`, fix the manager installation guide link and pin the `wazuh/wazuh` links to `v5.0.0` |
| [#2426](https://github.com/wazuh/wazuh-ansible/issues/2426) | Restart the running indexer nodes of a cluster one at a time, each after the previous one joined the cluster again, instead of all at the same time |
| [#2375](https://github.com/wazuh/wazuh-ansible/issues/2375) | Align the docs with the 5.0.0 code and packages: upgrades and the 4.x migration, the RPM manager certificate step, password changes in a cluster, the target Python requirement and the README |
| [#2367](https://github.com/wazuh/wazuh-ansible/issues/2367) | Adapt the roles to the 5.0.0 RC 2 per-package credentials: local.env under /etc/<package> instead of /etc/wazuh, the certificates issued by the packages instead of wazuh-certs-tool, each package's own CA in All-in-One and, in distributed deployments, one CA on the control node with the certificates issued there and staged on each host, as the installation assistant does |
| [#2354](https://github.com/wazuh/wazuh-ansible/issues/2354) | Deploy the Server API certificate (apid.pem/apid-key.pem) issued by wazuh-certs-tool in the wazuh-manager role, and add api_san |
| [#2348](https://github.com/wazuh/wazuh-ansible/issues/2348) | Rename the wazuh-wui Server API user to wazuh-internal-client in the documentation |
| [#2350](https://github.com/wazuh/wazuh-ansible/pull/2350) | Start the Ansible integration tests from PR labels |
| [#2307](https://github.com/wazuh/wazuh-ansible/issues/2307) | Adopt WAZUH_ENROLLMENT_TOKEN in the wazuh-agent role for Linux, Windows and macOS, replacing WAZUH_MANAGER/WAZUH_REGISTRATION_PASSWORD/WAZUH_REGISTRATION_CA |
| [#2306](https://github.com/wazuh/wazuh-ansible/issues/2306) | Adapt the roles to install-time credential generation: passwords generated once on the control node and provided to each host before install, certificates staged before install with the root CA kept on the control node, and the certs tool run as root |
| [#2248](https://github.com/wazuh/wazuh-ansible/pull/2248) | Change Codebuild runners to Github runners. |
| [#2213](https://github.com/wazuh/wazuh-ansible/pull/2213) | Change upload and download methods. |
| [#2203](https://github.com/wazuh/wazuh-ansible/issues/2203) | Update deployment for Wazuh Indexer 5.0.0 RBAC. |
| [#2189](https://github.com/wazuh/wazuh-ansible/issues/2189) | Set Wazuh Indexer JVM heap size to one quarter of the host total memory for AIO deployments. |
| [#2205](https://github.com/wazuh/wazuh-ansible/pull/2205) | Add new WF for changelog check |
| [#2186](https://github.com/wazuh/wazuh-ansible/issues/2186) | Set authd password in agents installation. |
| [#2153](https://github.com/wazuh/wazuh-ansible/pull/2153) | Migrate the GHA runner to CodeBuild |
| [#2142](https://github.com/wazuh/wazuh-ansible/pull/2142) | Change file and workflow names for PR Revamp tasks |
| [#2093](https://github.com/wazuh/wazuh-ansible/pull/2093) | Forbid run test in draft PRs |
| [#2044](https://github.com/wazuh/wazuh-ansible/issues/2044) | Update Wazuh manager certificates handling |
| [#2036](https://github.com/wazuh/wazuh-ansible/issues/2036) | Change the destination path of the artifact_urls file in wazuh-ansible |
| [#1982](https://github.com/wazuh/wazuh-ansible/issues/1982) | Adapt the Ansible deployment according to the config.yml changes |
| [#1992](https://github.com/wazuh/wazuh-ansible/issues/1992) | Ansible - Standarize Artifact URL keys |
| [#1986](https://github.com/wazuh/wazuh-ansible/pull/1986) | Update package artifact URLs and standardize artifact file extension |
| [#1981](https://github.com/wazuh/wazuh-ansible/pull/1981) | Fixed INSTALLATION.md file. |
| [#1980](https://github.com/wazuh/wazuh-ansible/pull/1980) | Updated wazuh-ansible documentation config and tooling versions to meet new standards. |
| [#1948](https://github.com/wazuh/wazuh-ansible/issues/1948) | URL presigned file - Update the Wazuh ansible tests workflows |
| [#1941](https://github.com/wazuh/wazuh-ansible/issues/1941) | Development - Separate Agent/Manager - Ansible - E2E Tests |
| [#1955](https://github.com/wazuh/wazuh-ansible/issues/1955) | Wazuh Manager/agent Separation - Breaking changes summary |
| [#1937](https://github.com/wazuh/wazuh-ansible/issues/1937) | Development - Separate Agent/Manager - Ansible - Roles and playbooks update |
| [#1938](https://github.com/wazuh/wazuh-ansible/issues/1938) | Development - Separate Agent/Manager - Ansible - GitHub playbooks and workflows updates |
| [#1939](https://github.com/wazuh/wazuh-ansible/issues/1939) | Development - Separate Agent/Manager - Ansible - Documentation update |
| [#1922](https://github.com/wazuh/wazuh-ansible/pull/1922) | Update workflows to include installation-assistant in COMMIT_LIST |
| [#1925](https://github.com/wazuh/wazuh-ansible/pull/1925) | Update outdated references to branch v5.0.0 |
| [#1912](https://github.com/wazuh/wazuh-ansible/pull/1912) | Adapt main branch to latest changes |
| [#1896](https://github.com/wazuh/wazuh-ansible/pull/1896) | Composite names update |
| [#1860](https://github.com/wazuh/wazuh-ansible/pull/1860) | Implement pending adaptation tasks |
| [#1855](https://github.com/wazuh/wazuh-ansible/pull/1855) | Replace all occurrences of Wazuh server with Wazuh manager |
| [#1852](https://github.com/wazuh/wazuh-ansible/pull/1852) | Documentation backport and adaptation |
| [#1846](https://github.com/wazuh/wazuh-ansible/pull/1846) | GHA workflows backport and adaptation |
| [#1842](https://github.com/wazuh/wazuh-ansible/pull/1842) | Logs gathering playbook backport and adaptation |
| [#1840](https://github.com/wazuh/wazuh-ansible/pull/1840) | Distributed deployment adaptation from backport |
| [#1834](https://github.com/wazuh/wazuh-ansible/pull/1834) | Agent role backport and adaptation |
| [#1831](https://github.com/wazuh/wazuh-ansible/pull/1831) | Dashboard role backport and adaptation |
| [#1825](https://github.com/wazuh/wazuh-ansible/pull/1825) | Server role backport and adaptation |
| [#1823](https://github.com/wazuh/wazuh-ansible/pull/1823) | Indexer role backport and adaptation |
| [#1819](https://github.com/wazuh/wazuh-ansible/pull/1819) | Ansible base configuration files and directories backport |
| [#1735](https://github.com/wazuh/wazuh-ansible/issues/1735) | Remove Wazuh Manager deprecated daemons and CLI tools |
| [#1714](https://github.com/wazuh/wazuh-ansible/pull/1714) | Bucket migrate from packages-dev.wazuh.com to xdrsiem-packages-dev |
| [#1697](https://github.com/wazuh/wazuh-ansible/issues/1697) | DevOps - Ansible - OpenSearch 3.0 deprecated settings |
| [#1709](https://github.com/wazuh/wazuh-ansible/pull/1709) | Bucket migration for packages-dev.wazuh.com |

### Removed

| Issue | Comment |
| - | - |
| [#2435](https://github.com/wazuh/wazuh-ansible/issues/2435) | Stop issuing and staging the manager's indexer client certificate (indexer-connector.pem) in distributed deployments, and remove wazuh_manager_indexer_client_certificate, which inventories must drop |
| [#2239](https://github.com/wazuh/wazuh-ansible/issues/2239) | Remove unnecessary `debhelper` install-time dependency from the `wazuh-dashboard` role. |

### Fixed

| Issue | Comment |
| - | - |
| [#2479](https://github.com/wazuh/wazuh-ansible/issues/2479) | Skip the enrollment token play of wazuh-agent.yml when wazuh_enrollment_token is set and the inventory has no Wazuh manager, instead of failing with `Empty hostname produced from delegate_to` |
| [#2424](https://github.com/wazuh/wazuh-ansible/issues/2424) | Recognize an installed pre-release package, named after its stage (rc2) but released as 1, so a rerun with source=prerelease does not download the packages and the GPG key again |
| [#2414](https://github.com/wazuh/wazuh-ansible/issues/2414) | Write plugins.security.nodes_dn from every indexer node of instances, so a run with --limit keeps the cluster, load the security configuration only when the cluster has no security index, and stop indexer-security-init.sh after a timeout instead of waiting without end |
| [#2407](https://github.com/wazuh/wazuh-ansible/issues/2407) | Download the package URL file once per run of wazuh-agent.yml, in its own play before the agent play, so the free strategy of the agent play no longer ignores run_once |
| [#2406](https://github.com/wazuh/wazuh-ansible/issues/2406) | Report the passwords the packages generated on the first All-in-One run as saved to deployment-credentials, instead of warning that they do not match |
| [#2397](https://github.com/wazuh/wazuh-ansible/pull/2397) | Fixing integration tests |
| [#2380](https://github.com/wazuh/wazuh-ansible/issues/2380) | Restart a service only when its package or configuration changed, also on the next run when a run stopped before the restart, keep the indexer hosts of the manager and the dashboard stable across runs, skip the download of a package already installed at the version in the name of its package URL, and run needrestart only after the dashboard dependencies changed, so a rerun on an unchanged host changes nothing |
| [#2389](https://github.com/wazuh/wazuh-ansible/issues/2389) | Load the indexer security configuration only on a new cluster, so a rerun keeps the users, roles and passwords changed later |
| [#2390](https://github.com/wazuh/wazuh-ansible/issues/2390) | Restart the agent only when its package changed and skip the download of an agent already installed, so a rerun changes nothing on Linux and Windows, and skips the download and the signature check on macOS too |
| [#2351](https://github.com/wazuh/wazuh-ansible/pull/2351) | Verify the signature of every downloaded Wazuh package with the Wazuh GPG key before installing it, with `wazuh_skip_package_signature_check` to install unsigned development packages |
| [#2316](https://github.com/wazuh/wazuh-ansible/issues/2316) | Fix "Wait for Wazuh indexer API" task using the removed default user (wazuh-admin) in the wazuh-indexer role |
| [#2303](https://github.com/wazuh/wazuh-ansible/issues/2303) | Fix node_name undefined in the wazuh-indexer role when generate_certs is false |
| [#2277](https://github.com/wazuh/wazuh-ansible/issues/2277) | Fix wazuh-dashboard role failing to detect SSL certificate/key paths when opensearch_dashboards.yml uses single-quoted values |
| [#2255](https://github.com/wazuh/wazuh-ansible/issues/2255) | Adapt certificate deployment to the unified manager certificate layout (root:wazuh-manager 0640, dir 1770) |
| [#2246](https://github.com/wazuh/wazuh-ansible/issues/2246) | Report skipped bumps in the repository bumper workflow |
| [#2233](https://github.com/wazuh/wazuh-ansible/pull/2233) | Fix changelog check to accept Prior versions entries |
| [#2218](https://github.com/wazuh/wazuh-ansible/issues/2218) | RedHat-based agent install task does not set WAZUH_REGISTRATION_PASSWORD, breaking auto-enrollment. |
| [#2206](https://github.com/wazuh/wazuh-ansible/issues/2206) | Wazuh-manager master and worker nodes keys do not match. |
| [#2185](https://github.com/wazuh/wazuh-ansible/issues/2185) | Fix bumper workflow failure when bump produces no changes |
| [#2159](https://github.com/wazuh/wazuh-ansible/issues/2159) | Bumper script issue when the tag is set to false |
| [#2045](https://github.com/wazuh/wazuh-ansible/issues/2045) | Ansible deployment fails on needrestart task when no services require restart |
| [#2056](https://github.com/wazuh/wazuh-ansible/issues/2056) | No idempotency for the `opensearch.yml` configurations |
| [#1519](https://github.com/wazuh/wazuh-ansible/issues/1519) | Fix indentation issues in distributed deployments |


## Prior versions

- []()
