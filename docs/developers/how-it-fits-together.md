# How it fits together

## Bases and overlays

A service's repository holds the generic shape of one installation: a `deploy/base` kustomization
that names no domain, no certificate and no release. Everything about *our* installation is the
overlay here: it pulls that base at a release tag and fills in the rest.

So a change to what the service *is* belongs in its own repository, and a change to where and how
*we* run it belongs here.

| Service | Repository | Overlay | Namespace |
|---|---|---|---|
| [omegaweb](omegaweb/index.md) | [omegaweb-next](https://github.com/vevcom/omegaweb-next) | `clusters/prod/omegaweb` | `omegaweb-next` |
| [mail](mail/index.md) | [mail-infrastructure](https://github.com/vevcom/mail-infrastructure) | `clusters/prod/mail` | `mail` |
| [chat](chat/index.md) | [chat-infrastructure](https://github.com/vevcom/chat-infrastructure) | `clusters/prod/chat` | `chat` |
| [The docs server](docs-server.md) | None | `clusters/prod/docs` | `docs` |

The docs server is the exception: it has no base, and its overlay holds the manifests themselves.

The release a service runs at is the `ref` in its overlay's `kustomization.yaml`:

```yaml
resources:
    - https://github.com/vevcom/mail-infrastructure//deploy/base?ref=<release tag>
```

## The root application

Each cluster has a root application, `root.yaml`, that syncs its directory in `clusters/`, itself
included. It is applied by hand once, and from then on git decides. What the directory's
`kustomization.yaml` lists is what the cluster has. For `clusters/prod`:

- `root.yaml`, the root application itself.
- `../../platform`, one `Application` per operator, see [The platform](platform.md).
- `cluster.yaml`, an `Application` for the cluster-wide resources in `cluster/`.
- `omegaweb.yaml`, `mail.yaml`, `chat.yaml` and `docs.yaml`, one `Application` per service, which points at the
  service's overlay on `main`.

Every application has `prune` and `selfHeal` on. So a resource removed from what an application deploys is
removed from the cluster, and an edit made on the cluster to something git describes is reverted.

**Deleting the manifest of a database, a volume or a namespace deletes the data in it.** Pruning makes no
exception for them, and it is the same whether the manifest went from the overlay or from the base. For
example, omegaweb's database is the `Cluster` in its base, and its files are on a `PersistentVolumeClaim` there.

**Taking an `Application` itself out of the list does not remove what it deployed.** No `Application` here has
the finalizer `resources-finalizer.argocd.argoproj.io`, so only the `Application` goes. What it deployed keeps
running, managed by nothing, until it is removed by hand.

## The order of a sync

Applications sync in waves, by the annotation `argocd.argoproj.io/sync-wave`: the operators and the
cluster resources come before the services. The first sync of a fresh cluster still runs before the
operators' resource types exist, so the root, `cluster` and service applications retry for a while.

Within a service its own manifests decide the order, by the same annotation, in the service's `deploy/base` and in the
overlay here. What waits for what:

| Service | The order |
|---|---|
| omegaweb | The database, the secrets and the settings, then the migrations and the store's volume, then the app and the worker |
| mail | The secrets, then Stalwart and the webmail, then the job that applies the mail server's plans |
| chat | The database, then MAS's database in it, then the secrets, then Synapse, MAS and the client |
| The docs server | Everything at once |

A step that fails stops the sync. So when a migration of omegaweb fails, the old pods keep serving.
