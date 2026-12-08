# Backups and recovery readiness

`docs/storage/backups-and-recovery.md` in the private repository is the list of what should be protected, how often and where. Check **every row of it** against the live system, and look for data that has appeared since and has no row (new PVC, dataset or database).

## Did it run?

| Path                           | Check                                                                                                                                                                                                                                    |
| ------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Kopiur                         | `kubectl get snapshotpolicies.kopiur.home-operations.com -A` (last snapshot, last verified, suspended); `kopiur_snapshot_consecutive_failures`, `kopiur_policy_last_backup_success_timestamp_seconds`; maintenance and repository health |
| Kopiur off-site copies         | `kubectl get repositoryreplications,snapshotreplications -A`: last successful run                                                                                                                                                        |
| CloudNativePG                  | `kubectl -n database get scheduledbackup,backups.postgresql.cnpg.io`; `barman_cloud_cloudnative_pg_io_last_available_backup_timestamp`; WAL archiving                                                                                    |
| Logical dumps and UniFi backup | The CronJobs' last success, and the newest files' age and size on the NAS                                                                                                                                                                |
| TrueNAS                        | Cloud sync, replication, rsync and snapshot tasks                                                                                                                                                                                        |
| Home Assistant                 | Covered by Kopiur and Postgres above; check its snapshot specifically                                                                                                                                                                    |

- A **disabled** or never-run task still shows its old `SUCCESS`. Check `enabled` and the finish time, and compare disabled tasks with what the docs say is intended.
- A successful job that copied nothing, or a backup whose size dropped sharply, needs a look.

## Could we restore?

- Read the "Restore tests" table. A test older than a quarter, or never done, is a finding. Do not run a restore during the review; offer one afterwards.
- Off-site copies are present, recent and independent of the NAS.
- Each off-site target has room to grow. If its free space or quota cannot be read, mark it not checked.
- The recovery prerequisites the docs name (repository password and credentials in 1Password, deploy keys) are still referenced correctly. Check names only, never values.
- Recovery steps still match reality: bucket, host, resource and path names.
