# The platform

What the services depend on is in `platform/`, the operators, and `cluster/`, the cluster-wide
resources. Both are in sync wave -1, before the services.

## The operators

Each file in `platform/` is an Argo CD `Application` that installs one upstream Helm chart.

| File | Namespace | What it is for |
|---|---|---|
| `platform/cert-manager.yaml` | `cert-manager` | Gets the certificates of the ingresses from Let's Encrypt, and renews them |
| `platform/cloudnative-pg.yaml` | `cnpg-system` | Runs the Postgres databases of omegaweb and chat, from the `Cluster` in each base, and makes their passwords |
| `platform/phase-secrets-operator.yaml` | `phase-system` | Writes secrets from [Phase](https://phase.dev) into Kubernetes secrets, as each service's `PhaseSecret` says |

**The chart versions are pinned**, as `targetRevision`, so an upgrade goes through a pull request like
any other change. The Phase operator's image tag is set in the same file, and moves with the chart.

Both clusters list `platform/` and follow `main`, so a merged upgrade reaches production and a
[local cluster](clusters/local.md) alike.

## Certificates

`cluster/cluster-issuer.yaml` is the `letsencrypt` issuer that the ingresses name. Let's Encrypt checks a
host by asking for a file on it over HTTP, through Traefik on port 80. So a host gets a certificate only
once its DNS record points at the node. The redirect to HTTPS does not get in the way: the challenge
comes in on an ingress of its own, which has no redirect.

The local cluster does not have the issuer, since nothing local can get a Let's Encrypt certificate.

Traefik, the ingress controller, is not installed from here. It comes with k3s.
