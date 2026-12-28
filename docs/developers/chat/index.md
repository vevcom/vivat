# chat

A [Matrix](https://matrix.org) homeserver whose users sign in with their omegaweb-next account, and whose
spaces omegaweb-next decides. It is three parts:

- [Synapse](https://github.com/element-hq/synapse), the homeserver,
- [MAS](https://github.com/element-hq/matrix-authentication-service), which signs users in to it,
- the [Element Web](https://github.com/element-hq/element-web) client.

What that is in Kubernetes is `deploy/base` in
[chat-infrastructure](https://github.com/vevcom/chat-infrastructure), whose
[pages](https://github.com/vevcom/chat-infrastructure/blob/main/docs/developers/index.md) explain the chat itself.
`clusters/prod/chat` is our installation of it, in the namespace `chat`.

- [Hosts and the server name](hosts.md): the three hosts, and the name that can never change.
- [Secrets](secrets.md): the keys, how each is made, and the ones omegaweb-next has too.
- [Signing in](signing-in.md): MAS as a client of omegaweb-next, and its admin api.
- [Notifications](notifications.md): how omegaweb-next hears what happens in the chat.
- [DNS](dns.md): the records.

## The overlay

| File in `clusters/prod/chat` | What to think of |
|---|---|
| `kustomization.yaml` | The release, [the hosts](hosts.md) and certificates, and [where Synapse sends its events](notifications.md) |
| `synapse-site.yaml`, `mas-site.yaml` | Our part of Synapse's and of MAS's config, where the server name and the hosts [must agree](hosts.md) with the other files |
| `element-config.json` | The client's config: which homeserver it is for |
| `admin-api.yaml` | Who may reach MAS. A new port on MAS has to be added there, see [The admin api](signing-in.md#the-admin-api) |

The other files are [the usual ones](../adding-a-service.md#the-usual-files-of-an-overlay).

The part of the configs that is the same for every installation is in chat-infrastructure's `deploy/base`.
