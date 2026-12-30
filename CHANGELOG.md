## [v5.0.4]

### Added

| Issue | Comment |
| - | - |

### Changed

| Issue | Comment |
| - | - |
| [#2511](https://github.com/wazuh/wazuh-ansible/issues/2511) | Stop downloading the Ansible collections from Ansible Galaxy: install the `ansible` 9.13.0 package from PyPI, which includes them, in the documentation and in the `5_check_integration_tools.yaml` workflow. Pin the versions in `requirements.yml` and remove the unused `community.docker` and `community.windows` |
| [#2256](https://github.com/wazuh/wazuh-ansible/pull/2256) | Adapt Allocator install and invocation to the new installable Python package |

### Removed

| Issue | Comment |
| - | - |

### Fixed

| Issue | Comment |
| - | - |
| [#1339](https://github.com/wazuh/wazuh-installation-assistant/issues/1339) | `tools/repository_bumper.sh` bumps a version that follows an underscore, such as the one of `wazuh-agent_X.Y.Z_amd64.deb`, and leaves a longer number alone, such as `5.0.10` in a `5.0.4` bump. The DEB package name of the `wazuh_package_revision` description and of `check_installed.yml` is on `5.0.4` |
| [#2316](https://github.com/wazuh/wazuh-ansible/issues/2316) | Fix "Wait for Wazuh indexer API" task using the removed default user (wazuh-admin) in the wazuh-indexer role |
| [#2303](https://github.com/wazuh/wazuh-ansible/issues/2303) | Fix node_name undefined in the wazuh-indexer role when generate_certs is false |
| [#2277](https://github.com/wazuh/wazuh-ansible/issues/2277) | Fix wazuh-dashboard role failing to detect SSL certificate/key paths when opensearch_dashboards.yml uses single-quoted values |
| [#2255](https://github.com/wazuh/wazuh-ansible/issues/2255) | Adapt certificate deployment to the unified manager certificate layout (root:wazuh-manager 0640, dir 1770) |
| [#2246](https://github.com/wazuh/wazuh-ansible/issues/2246) | Report skipped bumps in the repository bumper workflow |
| [#2233](https://github.com/wazuh/wazuh-ansible/issues/2233) | Fix changelog check to accept Prior versions entries |
| [#2218](https://github.com/wazuh/wazuh-ansible/issues/2218) | RedHat-based agent install task does not set WAZUH_REGISTRATION_PASSWORD, breaking auto-enrollment. |
| [#2206](https://github.com/wazuh/wazuh-ansible/issues/2206) | Wazuh-manager master and worker nodes keys do not match. |
| [#2195](https://github.com/wazuh/wazuh-ansible/pull/2195) | Fix bumper workflow failure when bump produces no changes |
| [#2159](https://github.com/wazuh/wazuh-ansible/issues/2159) | Bumper script issue when the tag is set to false |
| [#2045](https://github.com/wazuh/wazuh-ansible/issues/2045) | Ansible deployment fails on needrestart task when no services require restart |
| [#2056](https://github.com/wazuh/wazuh-ansible/issues/2056) | No idempotency for the `opensearch.yml` configurations |
| [#1344](https://github.com/wazuh/wazuh-installation-assistant/issues/1344) | `tools/repository_bumper.sh` updates `CHANGELOG.md` in the archived format: it renames the first section to the new version, keeps the entries not published yet, adds the old version to `Prior versions`, and fails when it cannot do it |

## Prior versions

- [v5.0.1](https://github.com/wazuh/wazuh-ansible/blob/v5.0.1/CHANGELOG.md)
- [v5.0.0](https://github.com/wazuh/wazuh-ansible/blob/v5.0.0/CHANGELOG.md)
