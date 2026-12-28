# Releasing a service

**Merging the release's pull request here is the deploy, and reverting it is the rollback.** Nothing
merged to `main` of a service's repository reaches production until a release names it.

1. Publish a GitHub release of the service's repository.
2. Its `release.yml` opens a pull request here, on the branch `deploy/<service>-<tag>`, that points the
   overlay at the release: the ref the base is pulled at, and the image tags where the service builds
   images. Only omegaweb-next does. Mail and chat run upstream images, pinned in their bases. The overlay of mail pins one
   too, `stalwartlabs/cli`, which the pull request does not move: a new version in the base is written in
   `clusters/prod/mail/kustomization.yaml` by hand.
3. `.github/workflows/validate.yml` runs on the pull request and checks the built manifests against their
   schemas. `PhaseSecret` resources are not checked, since there is no schema for them.
4. **Read the pull request's diff before you merge it**: the `ref`, and the image tags where there are any, are
   those of the release you mean to deploy.
5. See that the pull request moves the ref of the service's docs too. That of the chat is moved by hand, see
   [The refs](docs-server.md#the-refs).
6. Merge it, and Argo CD applies it.

A release marked as a pre-release opens no pull request.

## Rolling back

Revert the pull request that deployed the release, and merge the revert. It brings back the manifests
and the images of the release before.

**A revert does not undo what the release wrote to a database:**

- **omegaweb**: what a migration did stays. Migrations are therefore written to work with the release before
  them, see omegaweb-next's
  [Migrations](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/database/migrations.md).
- **mail**: what the plans wrote to the mail server's settings stays. Applying an older plan sets what it
  names, and removes nothing a newer one added, see [The plan](mail/index.md#the-plan).
- **chat**: MAS migrates its own database when it starts, and a revert does not take that back.

## Trying a change first

A change to omegaweb-next's manifests is tried on a [local cluster](clusters/local.md) before it is
released. Mail and chat have no local overlay, and are tried as compose stacks, see
[Mail and chat](clusters/local.md#mail-and-chat).

## The deploy app

The pull requests are opened by a GitHub App on the vevcom organization, installed on this repository.
A workflow's own token can neither write to another repository nor start the checks here. Each service
repository holds the app's id as the variable `DEPLOY_APP_ID` and its private key as the secret
`DEPLOY_APP_PRIVATE_KEY`.
