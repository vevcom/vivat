# vivat

Infrastructure for Sct. Omega Broderskab: what runs on the k3s cluster, deployed by
[Argo CD](https://argo-cd.readthedocs.io) from git. A change to the cluster is a pull request
to this repo, and Argo CD applies what `main` says.

```
clusters/
├── prod/           # The production cluster: root app, cluster resources and one overlay per service
└── local/          # A k3d cluster on a workstation, for trying changes first
platform/           # Operators the services depend on: cert-manager, CloudNativePG, Phase
cluster/            # Cluster-wide resources: the Let's Encrypt issuer
docs/developers/    # The documentation
```

A service's own repo holds the generic shape of an installation, and the overlay here fills in ours:

| Service | Repo | Overlay | Docs |
|---|---|---|---|
| omegaweb | [omegaweb-next](https://github.com/vevcom/omegaweb-next) | `clusters/prod/omegaweb` | [omegaweb](docs/developers/omegaweb/index.md) |
| mail | [mail-infrastructure](https://github.com/vevcom/mail-infrastructure) | `clusters/prod/mail` | [mail](docs/developers/mail/index.md) |
| chat | [chat-infrastructure](https://github.com/vevcom/chat-infrastructure) | `clusters/prod/chat` | [chat](docs/developers/chat/index.md) |
| docs server | None, the manifests are here | `clusters/prod/docs` | [The docs server](docs/developers/docs-server.md) |

## Documentation

The documentation is in [docs/developers](docs/developers/index.md). Read
[Before you change something](docs/developers/index.md#before-you-change-something) first: it lists what can
never change, what must agree in several places, and what is made by hand.

- [How it fits together](docs/developers/how-it-fits-together.md)
- [Releasing a service](docs/developers/releasing.md), and rolling back
- [Adding a service](docs/developers/adding-a-service.md)
- [The platform](docs/developers/platform.md): the operators and the certificates
- [Setting up the production cluster](docs/developers/clusters/production.md)
- [Trying it locally](docs/developers/clusters/local.md)

The docs follow the same rules as omegaweb-next's, see its
[Writing docs](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/writing-docs.md).
