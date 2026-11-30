# yamcs-lab-deploy

Deployment configuration for [yamcs-lab](https://github.com/dafywinf-homelab-platform/yamcs-lab): which release of
Yamcs and of the simulator runs in each environment. Argo CD deploys this repo to the homelab k3s cluster; Renovate
keeps the versions current. Same pattern as
[ddd-microservices-lab-deploy](https://github.com/dafywinf-homelab-platform/ddd-microservices-lab-deploy).

How releases are made and reach this repo:
[Release and delivery](https://github.com/dafywinf-homelab-platform/yamcs-lab/blob/main/docs/release-and-delivery.md).

## Layout

```
charts/yamcs-server/          StatefulSet (archive on a Longhorn volume), Services (HTTP, UDP telemetry), Ingress
charts/simulator/             Deployment, Service (UDP commands)
environments/sit/
  yamcs-server.yaml           values per component: image (version@digest), resources, ingress host
  simulator.yaml
  infra/                      SealedSecret with Yamcs' signing key
argocd/sit/                   the Argo CD Applications for SIT: infra and simulator (wave -1), yamcs-server
renovate.json                 new releases are merged into SIT automatically
.github/workflows/validate.yml  renders every environment and checks it against the Kubernetes and CRD schemas
```

Each `environments/<env>/<component>.yaml` is rendered with `charts/<component>`.

## SIT

| | |
|---|---|
| Namespace | `yamcs-lab-sit` |
| Yamcs | https://yamcs-sit.home.dafydd-winfield.uk (web UI and API) |
| Argo CD | `yamcs-lab-sit` (app-of-apps, defined in homelab-gitops) → `-infra`, `-simulator`, `-yamcs-server` |
| Memory requests | ~800 Mi: Yamcs 768 Mi, simulator 32 Mi |
| Storage | 5 Gi Longhorn volume (2 replicas) for the archive, PVC `data-yamcs-server-0` |

Telemetry flows simulator → `yamcs-server-tm:10015/udp`; commands flow Yamcs → `simulator:10025/udp`. Both stay
inside the cluster. To send telemetry from the LAN, set `telemetry.serviceType: LoadBalancer` (MetalLB gives it an
address).

## How a release reaches SIT

1. yamcs-lab publishes `ghcr.io/dafywinf-homelab-platform/yamcs-server:<version>` or `yamcs-simulator:<version>`
   after each release and ticks "run again" on this repo's Dependency Dashboard.
2. Renovate opens a PR here that changes `image.tag` to `<version>@sha256:<digest>`.
3. **Validate** runs on the PR; when it passes, Renovate merges it (minor and patch releases; majors wait for
   approval in the Dependency Dashboard issue).
4. Argo CD sees the change on `main` (it polls every 60 s) and rolls out the new version.

## Common tasks

**Roll back:** set `image.tag` back to the earlier version and digest, and stop Renovate offering the bad one again
(an `allowedVersions` rule, or close its PR).

**Start the archive afresh:** delete the PVC `data-yamcs-server-0` and the pod; the StatefulSet makes a new volume.

**Replay the telemetry:** restart the simulator pod (it replays one day of data, then idles).

**Check locally before pushing:**

```sh
helm template yamcs-server charts/yamcs-server -f environments/sit/yamcs-server.yaml
```
