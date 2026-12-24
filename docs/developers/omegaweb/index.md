# omegaweb

The website: omega.ntnu.no and its sites, from
[omegaweb-next](https://github.com/vevcom/omegaweb-next). What it is in Kubernetes is that repository's
`deploy/base`, which its `deploy/README.md` describes. `clusters/prod/omegaweb` is our installation of
it, in the namespace `omegaweb-next`.

- [Secrets](secrets.md): the environment from Phase, and the restart a change needs.
- [Domains](domains.md): the sites' hosts, the auth domain, and adding a host.
- [The store](store.md): the S3 bucket of the uploaded files.
- [The database](database.md): its size, and what its backups need.
- [Releases](releases.md): the images, and why they are private.

## The overlay

| File in `clusters/prod/omegaweb` | What it is for |
|---|---|
| `kustomization.yaml` | The release, named by the base's `ref` and the tag of the two images, and the settings that are no secret |
| `sites.json` | The hosts of each site, and the auth domain |
| `ingress-patch.yaml` | Routes every host in `sites.json` and lists it on the certificate |
| `phase-secret.yaml` | Where the environment comes from in Phase |
| `database-patch.yaml` | The size of the database's volume |
| `database-backup.yaml` | The manifest of the daily backup, see [The database](database.md) |
| `redirect-https.yaml` | Sends HTTP to HTTPS |
| `namespace.yaml` | The namespace |

## The settings

The settings that are no secret are the `omegaweb-next-config` literals in `kustomization.yaml`. A key
there wins over the same key in Phase.

| Setting | What it is | More |
|---|---|---|
| `STORE_S3_ENDPOINT`, `STORE_S3_BUCKET` | The bucket of the uploaded files | [The store](store.md) |
| `EMAIL_WEBMAIL_URL` | The webmail. Its host must be the same as in the mail overlay | [The webmail's host](../mail/signing-in.md#the-webmails-host) |
| `CHAT_AUTH_URL` | The chat's sign in. Its host must be the same as in the chat overlay | [The host of MAS](../chat/signing-in.md#the-host-of-mas) |
| `CHAT_CLIENT_URL` | The chat client, which omegaweb-next links its users to | [Hosts](../chat/hosts.md) |
| `CHAT_HOMESERVER_URL`, `CHAT_MAS_URL`, `CHAT_SERVER_NAME` | The homeserver, as omegaweb-next reaches it inside the cluster | [The admin api](../chat/signing-in.md#the-admin-api) |
