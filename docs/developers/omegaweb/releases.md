# Releases of omegaweb

A release reaches production as [Releasing a service](../releasing.md) says. This is what is particular to
omegaweb-next, which is the one service that builds its own images.

**Both GHCR packages must stay private**, since the server actions key is inside the images. The pods pull
them with the `ghcr-pull` secret, [made by hand](../clusters/production.md#the-secrets-made-by-hand), which
`clusters/prod/omegaweb/kustomization.yaml` adds to every Deployment and Job.

| Image | What runs it |
|---|---|
| `ghcr.io/vevcom/omegaweb-next` | The app |
| `ghcr.io/vevcom/omegaweb-next-tools` | The worker and the migrate job |

`release.yml` in omegaweb-next builds them with the repository secret `NEXT_SERVER_ACTIONS_ENCRYPTION_KEY`
and the variable `NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY`, and opens the pull request here with
[the deploy app](../releasing.md#the-deploy-app).

The release is named in four places, and all four move together:

- Three in `clusters/prod/omegaweb/kustomization.yaml`, which the pull request moves: the `ref` of the base, and the
  `newTag` of each image.
- The `omegaweb` line of `docs-refs` in `clusters/prod/docs/kustomization.yaml`, which is moved by hand, see
  [The refs](../docs-server.md#the-refs).
