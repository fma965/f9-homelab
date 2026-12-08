# Platform: Kubernetes, Talos, storage, database, secrets

Use the Flux and Kubernetes connectors, or local `kubectl`, `flux` and `talosctl`.

## Flux and workloads

- Kustomizations, HelmReleases and sources not `Ready` or suspended (`flux get all -A`). A suspended object without a reason in git or the docs is a finding.
- The applied revision matches `origin/main`.
- Pods not `Running`/`Completed`; containers with recent or climbing restarts; OOMKilled; `ImagePullBackOff`; pending PVCs; Warning events.
- Deployments and StatefulSets short of replicas. A workload at zero may be the `zeroscaler` component doing its job: check the NFS probe before reporting it.
- Failed Jobs and CronJobs that have not succeeded within their schedule.
- Requests and limits against real use (`kubectl top`, Prometheus over 7 days): memory close to a limit, nodes that could not absorb one node's loss.

## Talos and hardware

- `talosctl health`; `talosctl service` on each node; `talosctl etcd status` and `talosctl etcd alarm list` (database size, alarms, leader changes).
- Node conditions, and the Talos and kubelet versions against `talos/cluster.yaml.j2`.
- `talosctl dmesg` for disk, NVMe, network link, thermal, memory (MCE/EDAC) and filesystem errors.
- Prometheus: `node_hwmon_temp_celsius`, `smartctl_device_smart_status` and wear or media-error metrics, interface errors, clock skew.

## Storage

- Ceph: `kubectl -n rook-ceph get cephcluster`, `ceph_health_status`, OSDs up and in, pool fill, slow operations, scrub age.
- PVC fill from `kubelet_volume_stats_available_bytes`; project days until full for anything growing.
- Leftover volumes: RBD images with no PersistentVolume, and images in the trash. Compare `rbd ls` with the volumes' `imageName`; report the space and never delete one during the review.

## Postgres

- `kubectl -n database get cluster`: all instances ready, a primary, replication lag, the `ContinuousArchiving` condition, recent failovers. Backups are covered in [backups.md](backups.md).

## Secrets and accounts plumbing

- Every `ExternalSecret` and the `ClusterSecretStore` is Ready (`externalsecret_status_condition`).
- 1Password Connect and Pocket ID pods healthy, with no repeated authentication errors in their logs.
- `tuppr`: `kubectl get talosupgrade,kubernetesupgrade` not stuck or failed.
