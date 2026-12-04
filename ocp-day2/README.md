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

## Install / render

```bash
helm dependency update ocp-day2
helm template release ocp-day2
helm template release ocp-day2 -f ocp-day2/values-scenarios/no-infra-no-sts.yaml
helm template release ocp-day2 -f ocp-day2/values-scenarios/infra-with-sts.yaml
helm template release ocp-day2 -f ocp-day2/values-scenarios/sample-hardening.yaml
helm template release ocp-day2 -f ocp-day2/values-scenarios/custom-certificates.yaml
```

### Optional `custom-certificates`

Off by default (`custom-certificates.enabled: false`). Enable in the umbrella or run standalone:

```bash
# Umbrella
helm template release ocp-day2 --set custom-certificates.enabled=true

# Standalone
helm template certs ocp-day2/custom-certificates
```

Feature flags live under `scenario` / `global.scenario` and each subchart `enabled` key.
