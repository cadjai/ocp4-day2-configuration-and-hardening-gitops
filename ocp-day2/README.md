# ocp-day2 (unified)

Single umbrella chart covering day 1 day2 and day3 configuration for a branch new OpenShift Container Platform cluster.

Sync-waves enforce order:

| Wave | Charts | Phase |
|------|--------|-------|
| 0-1 | `iac-serviceaccount`, `stash-creds` | Day-1 bootstrap |
| 2-7 | auth, OLM, infra, observability, placement | Day-2 platform |
| 9 | `custom-certificates` (optional, off by default) | Custom ingress/API TLS |
| 10-15 | banners, MCP/MC, gitops, autoscaler, ACM | Day-2 config |
| 20-24 | `apiserver`, compliance, auditd, registries, aide, kubeadmin | Day-3 hardening |

## CR ownership (Server-Side Apply)

Partial owners use `argocd.argoproj.io/sync-options: ServerSideApply=true` so fields merge instead of full-replace:

| Resource | Owner(s) | Fields |
|----------|----------|--------|
| `APIServer/cluster` | `apiserver` | `encryption`, `audit` (unless `manageAudit=false`) |
| | `custom-certificates` | `servingCerts.namedCertificates` |
| | `audit-log-policy` | `audit` only — enable only with `apiserver.manageAudit=false` |
| `OAuth/cluster` | `htpasswd` | `identityProviders` |
| | `oauth-timeouts` | `tokenConfig` |
| `IngressController/default` | `infra-placement` | `nodePlacement` |
| | `custom-certificates` | `defaultCertificate` |
| `Proxy/cluster` | `custom-certificates` | `trustedCA` |
| `Image/cluster` | `allowed-registries` | registry allow lists |
| `ConfigMap/cluster-monitoring-config` | `observability` | full monitoring config (+ infra placement when scenario says so). `infra-placement.manageMonitoring` defaults **false**. |

Shared helpers live in `lib/templates/_helpers.tpl` (symlinked into each subchart). Scenario flags belong under root `scenario` / `global.scenario` (not copied per subchart).

## Install / render

```bash
helm dependency update ocp-day2   # regenerates *.tgz (gitignored)
helm template release ocp-day2
helm template release ocp-day2 -f ocp-day2/values-scenarios/no-infra-no-sts.yaml
helm template release ocp-day2 -f ocp-day2/values-scenarios/infra-with-sts.yaml
helm template release ocp-day2 -f ocp-day2/values-scenarios/sample-hardening.yaml
helm template release ocp-day2 -f ocp-day2/values-scenarios/hardening-no-auto-remediate.yaml
helm template release ocp-day2 -f ocp-day2/values-scenarios/custom-certificates.yaml
./ocp-day2/ci/lint-scenarios.sh
```

CI: `.github/workflows/ocp-day2-helm.yml` runs `ci/lint-scenarios.sh` on changes under `ocp-day2/`.

### Optional `custom-certificates`

```bash
helm template release ocp-day2 --set custom-certificates.enabled=true
helm template certs ocp-day2/custom-certificates
```

### Jobs

Imperative Jobs use Argo `Sync` hooks (not Helm hooks), pinned `global.jobImage` / `global.jobImageTag` (default tag `4.16`, not `latest`), optional `global.imagePullSecrets`, and chart-specific `job.rbac.rules`.

**Namespace policy:** Jobs run in `openshift-platform-infra` by default (`global.jobNamespace`). The `openshift-gitops` chart uses `openshift-gitops`. Do not schedule Jobs in `openshift-config` / operator namespaces unless the Job must run in-target — then list the chart or NS under `jobAllowInTargetNamespaces`.

**Default-on imperative Jobs** (intentional leftovers — not fully expressible as static CRs):

| Chart | Namespace | Why a Job remains |
|-------|-----------|-------------------|
| `htpasswd` | `openshift-platform-infra` | Build htpasswd Secret from `job.existingSecret` users/password |
| `installplan-manual` | `openshift-platform-infra` | Patch pre-existing Subscriptions to `installPlanApproval: Manual` |
| `infra-odf-nodes` | `openshift-platform-infra` | Poll MachineSet readiness after scale |
| `acm-join` | `openshift-platform-infra` | Hub/managed join using tokens from Secret |
| `openshift-gitops` | `openshift-gitops` | Optional repo TLS / secret bootstrap in the GitOps NS |

All other chart Jobs default to `job.enabled: false` (declarative path or optional).

### GitOps Application

See `gitops/helm-policy-application.yaml`: Git `path: ocp-day2` + `valueFiles` scenario overlay + `valuesObject` for cluster identity (`global.scenario` / `scenario`). Pick the overlay that matches the cluster (`sample-infra-no-sts`, `infra-with-sts`, hardening, certs).
