# Hosts and the server name

The chat has three hosts. The ingresses in `clusters/prod/chat/kustomization.yaml` name them:

| Ingress | What its host is for |
|---|---|
| `element` | The client. Also the server name, so Synapse answers `/.well-known/matrix` on it |
| `synapse` | Synapse, as clients reach it |
| `mas` | MAS, where users are sent to sign in |

## The server name

**The server name is `chat.omega.ntnu.no`, and it can never change.** It is in every user id and room id, so a user
is `@<name>:chat.omega.ntnu.no`. A homeserver with another name is another, empty homeserver.

It is written in these places, which all say the same:

- `clusters/prod/chat/synapse-site.yaml`: `server_name`, and the id of the bot in `space_creator`,
- `clusters/prod/chat/mas-site.yaml`: `homeserver`,
- `clusters/prod/chat/element-config.json`: `server_name` and `room_directory`,
- `clusters/prod/chat/kustomization.yaml`: `CHAT_SERVER_NAME`,
- `clusters/prod/omegaweb/kustomization.yaml`: `CHAT_SERVER_NAME`.

The client is on the same host, which is also in:

- `clusters/prod/chat/kustomization.yaml`: the `element` ingress, as its rule and on its certificate,
- `clusters/prod/omegaweb/kustomization.yaml`: `CHAT_CLIENT_URL`.

## Moving a host

The two other hosts can be moved, by changing them here and in [DNS](dns.md):

- **Synapse's**: `public_baseurl` in `synapse-site.yaml`, `base_url` in `element-config.json`, and the `synapse`
  ingress in `kustomization.yaml`.
- **MAS's**: the places listed under [The host of MAS](signing-in.md#the-host-of-mas), one of which is in the
  omegaweb overlay.
