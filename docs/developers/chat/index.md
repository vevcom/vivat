# chat

A [Matrix](https://matrix.org) homeserver whose users sign in with their omegaweb-next account, and whose
spaces omegaweb-next decides. It is three parts:

- [Synapse](https://github.com/element-hq/synapse), the homeserver,
- [MAS](https://github.com/element-hq/matrix-authentication-service), which signs users in to it,
- the [Element Web](https://github.com/element-hq/element-web) client, at `chat.omega.ntnu.no`.

What that is in Kubernetes is `deploy/base` in
[chat-infrastructure](https://github.com/vevcom/chat-infrastructure), whose README explains the chat itself.
`clusters/prod/chat` is our installation of it, in the namespace `chat`.

- [Hosts and the server name](hosts.md): the three hosts, and the name that can never change.
- [Secrets](secrets.md): the keys, how each is made, and the ones omegaweb-next has too.
- [Signing in](signing-in.md): MAS as a client of omegaweb-next, and its admin api.
- [Notifications](notifications.md): how omegaweb-next hears what happens in the chat.
- [DNS](dns.md): the records.

## The overlay

| File in `clusters/prod/chat` | What it is for |
|---|---|
| `kustomization.yaml` | The release, the hosts and certificates, and where Synapse sends its events |
| `synapse-site.yaml` | Our part of Synapse's config: the server name, its address, and the bot that may create spaces |
| `mas-site.yaml` | Our part of MAS's config: its address, omegaweb-next as the provider users sign in through, and as a client of the admin api |
| `element-config.json` | The client's config: which homeserver it is for |
| `admin-api.yaml` | Who may reach MAS: its admin api is for omegaweb-next alone |
| `phase-secret.yaml` | Where the secrets come from in Phase |
| `redirect-https.yaml` | Sends HTTP to HTTPS |
| `namespace.yaml` | The namespace |

The part of the configs that is the same for every installation is in chat-infrastructure's `deploy/base`.
