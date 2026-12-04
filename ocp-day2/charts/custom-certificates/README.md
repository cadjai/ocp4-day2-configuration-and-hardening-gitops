# custom-certificates

Helm equivalent of `ocp_day2_custom_certificates.yml` (ingress + API TLS, Proxy `trustedCA`).

## Standalone

```bash
helm template certs charts/ocp-day2/charts/custom-certificates \
  --set ingress.createSecret=true \
  --set-file ingress.tls.crt=/path/to/ingress.crt \
  --set-file ingress.tls.key=/path/to/ingress.key \
  --set api.createSecret=true \
  --set-file api.tls.crt=/path/to/api.crt \
  --set-file api.tls.key=/path/to/api.key
```

Prefer leaving `createSecret: false` and pointing `secretName` at secrets created out-of-band (ExternalSecrets / sealed secrets).

## Via ocp-day2 umbrella

Off by default. Enable with:

```bash
helm template release charts/ocp-day2 \
  --set custom-certificates.enabled=true \
  -f charts/ocp-day2/values-scenarios/custom-certificates.yaml
```

APIServer `namedCertificates` uses Server-Side Apply so it can coexist with the day-3 `apiserver` chart (encryption / audit).
