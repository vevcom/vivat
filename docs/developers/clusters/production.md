# Setting up the production cluster

The order is k3s and Argo CD, then the secrets made by hand, then the cluster's directory. The secrets come
before the directory, so that no service waits for one, and so that the namespaces are not already made by
Argo CD when you make them.

## Install k3s and Argo CD

Install k3s, then Argo CD:

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm install argocd argo/argo-cd --version 10.10.5 --namespace argocd --create-namespace --wait
```

**Do not set k3s up with `--disable-network-policy`.** Three ports are kept to omegaweb-next alone by a
NetworkPolicy, which k3s enforces: the mail server's
[listener for the application](../mail/application.md#who-reaches-the-listener), MAS's
[admin api](../chat/signing-in.md#the-admin-api) and [the docs server](../docs-server.md#who-reaches-it).

## The secrets made by hand

The secrets that cannot come from git are made by hand, once per cluster, and so are the namespaces they are
in. Read every token with `read -s` so it stays out of the shell history.

```bash
kubectl create namespace omegaweb-next
kubectl create namespace mail
kubectl create namespace chat
read -s PHASE_TOKEN
kubectl -n omegaweb-next create secret generic phase-service-token --from-literal=token="$PHASE_TOKEN"
kubectl -n mail create secret generic phase-service-token --from-literal=token="$PHASE_TOKEN"
kubectl -n chat create secret generic phase-service-token --from-literal=token="$PHASE_TOKEN"
read -s GHCR_TOKEN
kubectl -n omegaweb-next create secret docker-registry ghcr-pull --docker-server=ghcr.io \
    --docker-username=<user> --docker-password="$GHCR_TOKEN"
```

The token for `ghcr-pull` is a GitHub token with `read:packages`.

| Secret | Namespace | What it is for |
|---|---|---|
| `phase-service-token` | `omegaweb-next`, `mail` and `chat` | The Phase operator logs in to Phase with it, to write the service's other secrets |
| `ghcr-pull` | `omegaweb-next` | The pods pull omegaweb-next's images with it, which are [private](../omegaweb/releases.md) |

What waits when one is missing:

- **`phase-service-token`**: the operator cannot write the service's other secrets. In omegaweb the app, the
  worker and the migrate job wait for them, in mail Stalwart and the provision job, and in chat Synapse and
  MAS. The webmail and the chat client read no secret.
- **`ghcr-pull`**: omegaweb's app, worker and migrate job, whose images cannot be pulled.

## Apply the cluster's directory

Apply it once, from the root of this repository:

```bash
kubectl apply -k clusters/prod
```

Argo CD then installs the operators and every service, and follows `main` from there on.

## What else is outside git

- What the secrets hold is in Phase: see the secrets of [omegaweb](../omegaweb/secrets.md),
  [mail](../mail/secrets.md) and [chat](../chat/secrets.md).
- The DNS records: see [omegaweb](../omegaweb/domains.md), [mail](../mail/dns.md) and [chat](../chat/dns.md).
- The mail server is [restarted once](../mail/application.md#restart-stalwart-once) after its first sync.
- The bucket's [versioning and its copy](../omegaweb/store.md#keeping-the-files-safe).
