# Adding a service

1. **The base.** Give the service a `deploy/base` in its own repository: the generic shape, with
   placeholder hosts and nothing about where it runs.
2. **The overlay.** Add a directory under `clusters/prod/` that pulls that base at a release tag and sets
   the namespace, the hosts, the certificates and the release. `clusters/prod/mail` is one to go by.
3. **The application.** Add an `Application` for the overlay next to `clusters/prod/omegaweb.yaml`, and
   list it in `clusters/prod/kustomization.yaml`. A file that is not listed there is not deployed.
4. **The secrets.** They come from the service's own Phase app, through a `PhaseSecret` in the overlay.
   The service token the operator logs in with, `phase-service-token`, is **created by hand** once per
   cluster and namespace, see
   [The secrets made by hand](clusters/production.md#the-secrets-made-by-hand).
5. **A private repository** needs credentials Argo CD can read it with. A GitHub App on the vevcom
   organization, stored as a `repo-creds` secret for `https://github.com/vevcom`, covers every
   repository at once.
6. **Releases.** Give the repository a `release.yml` that opens the pull request here, see
   [Releasing a service](releasing.md).
7. **The docs.** Add a folder for the service here, and a line for it in the tables of
   [How it fits together](how-it-fits-together.md) and `README.md`. The docs in the service's own repository
   are shown on the website once the docs server has them, see
   [Adding a repository](docs-server.md#adding-a-repository).

`.github/workflows/validate.yml` checks every directory under `clusters/prod/`, so a new overlay needs
nothing there.

## The usual files of an overlay

| File | What it is for |
|---|---|
| `kustomization.yaml` | The base and its release, the settings, and the patches with the hosts and certificates |
| `namespace.yaml` | The service's namespace |
| `phase-secret.yaml` | Which Phase app the secrets come from, and the Kubernetes secret they are written to |
| `redirect-https.yaml` | The Traefik middleware that sends HTTP to HTTPS, which each ingress names in an annotation as `<namespace>-redirect-https@kubernetescrd` |

An ingress gets its certificate from the annotation `cert-manager.io/cluster-issuer: letsencrypt` and a
`tls` entry, see [The platform](platform.md#certificates).

## Third-party software

Third-party software, such as Grafana, is installed from its upstream Helm chart like the operators in
`platform/`, with values kept in this repository.
