STS credentials for day-two components (`ocp_comp_sts_to_configure` / SA annotations).

Default components:
- `openshift-aws-efs-csi-driver`
- `openshift-storage-noobaa`
- `tempo-s3-sts`
- `cluster-logging-lokistack`
- `cluster-netobserv-lokistack`
- `openshift-aws-ebs-csi-driver` (controller SA + cloud-cred secret; `patchSubscription: false`)

Set `scenario.useStsCreds=true` and per-component `roleArn` (see `values-scenarios/infra-with-sts.yaml`).
