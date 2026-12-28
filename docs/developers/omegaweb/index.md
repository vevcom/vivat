# omegaweb

The website: omega.ntnu.no and its sites, from
[omegaweb-next](https://github.com/vevcom/omegaweb-next). What it is in Kubernetes is that repository's
`deploy/base`, which its `deploy/README.md` describes. `clusters/prod/omegaweb` is our installation of
it, in the namespace `omegaweb-next`.

- [Secrets](secrets.md): the environment from Phase, and the restart a change needs.
- [Domains](domains.md): the sites' hosts, the auth domain, and adding a host.
- [The store](store.md): the S3 bucket of the uploaded files.
- [The database](database.md): where it comes from, and the files that are ours.
- [Releases](releases.md): the images, and why they are private.

## The overlay

| File in `clusters/prod/omegaweb` | What to think of |
|---|---|
| `kustomization.yaml` | Names the release in [three places](releases.md), and has [the settings](#the-settings) that are no secret |
| `sites.json`, `ingress-patch.yaml` | They name the same hosts, and [must agree](domains.md) |
| `database-patch.yaml`, `database-backup.yaml` | What is ours of [the database](database.md) |

The other files are [the usual ones](../adding-a-service.md#the-usual-files-of-an-overlay).

## The settings

The settings that are no secret are the `omegaweb-next-config` literals in `kustomization.yaml`. **A key there wins over the
same key in Phase.** Some of them must agree with another overlay:

- the host of `EMAIL_WEBMAIL_URL` with the mail's, see [The webmail's host](../mail/signing-in.md#the-webmails-host),
- the host of `CHAT_AUTH_URL` with the chat's, see [The host of MAS](../chat/signing-in.md#the-host-of-mas),
- `CHAT_SERVER_NAME` and the host of `CHAT_CLIENT_URL` with the chat's, see
  [The server name](../chat/hosts.md#the-server-name),
- `DOCS_URL` with the Service and the namespace of [the docs server](../docs-server.md).

The bucket is under [The store](store.md), and how the app reaches the homeserver under
[The admin api](../chat/signing-in.md#the-admin-api).
