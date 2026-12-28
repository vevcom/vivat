# Infrastructure

vivat holds what runs on the k3s cluster of Sct. Omega Broderskab, deployed by
[Argo CD](https://argo-cd.readthedocs.io) from git. **A change to the cluster is a pull request to
this repository**, and Argo CD applies what `main` says. A change made on the cluster by hand to
something git describes is put back.

These pages are for people and agents who change what runs there. New here? Read
[How it fits together](how-it-fits-together.md), then the pages of the service you are changing.

## The repository

```
clusters/
├── prod/           # The production cluster: root app, cluster resources and one overlay per service
│   ├── omegaweb/   # omega.ntnu.no and its sites: domains, certificate, database, Phase secrets, S3 store
│   ├── mail/       # Mail for omega.ntnu.no: Stalwart and the webmail, the relay, the certificates
│   ├── chat/       # Chat for omega.ntnu.no: Synapse, MAS and the client, the hosts, the Phase secrets
│   └── docs/       # The docs server: the docs of every repository, which omega.ntnu.no/docs is read from
└── local/          # A k3d cluster on a workstation, for trying changes first
platform/           # Operators the services depend on: cert-manager, CloudNativePG, Phase
cluster/            # Cluster-wide resources: the Let's Encrypt issuer
docs/developers/    # These pages
```

## The pages

- [How it fits together](how-it-fits-together.md): bases and overlays, the root application, and the
  order things are applied in.
- [Releasing a service](releasing.md): how a release reaches production, and how to roll back.
- [Adding a service](adding-a-service.md).
- [The platform](platform.md): the operators, how secrets come from Phase, and the certificate issuer.
- [Clusters](clusters/index.md): setting up the production cluster, and trying changes locally.
- [omegaweb](omegaweb/index.md): the website, its secrets, domains, store and database.
- [mail](mail/index.md): the mail server and the webmail.
- [chat](chat/index.md): the Matrix homeserver, its sign in and its client.
- [The docs server](docs-server.md): the docs of every repository, for `/docs` on the website.

## Before you change something

These are the things that break when they are missed. Each is explained on its page.

**Can never change**

- The chat's server name, `chat.omega.ntnu.no`: see [The server name](chat/hosts.md#the-server-name).
- The chat's `MAS_ENCRYPTION_SECRET`: see [Secrets](chat/secrets.md).

**Must agree in several places**

- The website's hosts, in `sites.json` and `ingress-patch.yaml`: see [Domains](omegaweb/domains.md).
- The webmail's host, in the mail and omegaweb overlays: see
  [The webmail's host](mail/signing-in.md#the-webmails-host).
- The host of the chat's sign in, in the chat and omegaweb overlays: see
  [Signing in](chat/signing-in.md#the-host-of-mas).
- The release of a service, in its own overlay and in the docs server's: see [The refs](docs-server.md#the-refs).
- The docs server's `nginx.conf`, here and in omegaweb-next: see [The overlay](docs-server.md#the-overlay).
- Three secrets the chat and omegaweb share, and the mail admin's password: see the chat's
  [Secrets](chat/secrets.md) and the mail's [Secrets](mail/secrets.md).

**Made by hand, and not in git**

- The secrets `phase-service-token` and `ghcr-pull`: see
  [The secrets made by hand](clusters/production.md#the-secrets-made-by-hand). The namespaces are in git, as each
  overlay's `namespace.yaml`, and are made by hand first only so that these secrets have somewhere to go.
- The DNS records: see [Domains](omegaweb/domains.md), [mail](mail/dns.md) and [chat](chat/dns.md).
- A restart after a secret has changed in Phase: see the secrets of [omegaweb](omegaweb/secrets.md),
  [mail](mail/secrets.md) and [chat](chat/secrets.md).

## Writing docs

The same rules hold here as in omegaweb-next, see its
[Writing docs](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/writing-docs.md). Two of them matter most here:

- **Explain and point, do not repeat.** A page says what a manifest is for, why it is as it is and what must agree with it,
  and names the file. It does not repeat what the file says clearly, such as a host, a port or a size. What is in no file,
  such as a DNS record or a key in Phase, stays on the page.
- **Do not name what another repository sets.** The page says that the other one sets it, and links to its docs. Our domains
  and hosts are set here, so a page points to the manifest that names them.

The long form is under
[Explain and point, do not repeat](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/writing-docs.md#explain-and-point-do-not-repeat).

`.github/workflows/docs.yml` checks the titles, links, folders and names on every pull request that touches the docs or `README.md`.
