# Releases of omegaweb

A release reaches production as [Releasing a service](../releasing.md) says. This is what is particular to
omegaweb-next, which is the one service that builds its own images.

**The images must stay private**, since a key is built into them, see omegaweb-next's
[The key of the Server Actions](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/production/index.md#the-key-of-the-server-actions). The pods pull
them with the `ghcr-pull` secret, [made by hand](../clusters/production.md#the-secrets-made-by-hand), which
`clusters/prod/omegaweb/kustomization.yaml` adds to every Deployment and Job.

`release.yml` in omegaweb-next builds them, and opens the pull request here with
[the deploy app](../releasing.md#the-deploy-app).

The release is named in four places, and the pull request moves them all:

- Three in `clusters/prod/omegaweb/kustomization.yaml`: the `ref` of the base, and the `newTag` of each image.
- The `omegaweb` line of `docs-refs` in `clusters/prod/docs/kustomization.yaml`, see [The refs](../docs-server.md#the-refs).
