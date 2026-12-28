# Secrets of the chat

**`MAS_ENCRYPTION_SECRET` can never change.** MAS encrypts what it stores with it.

The chat app in Phase holds these keys, which the operator writes to the `chat-env` secret as set up in
`clusters/prod/chat/phase-secret.yaml`. What each is for is under chat-infrastructure's
[The secrets](https://github.com/vevcom/chat-infrastructure/blob/main/docs/developers/installation.md#the-secrets).

| Key | Made with | Restart after a change |
|---|---|---|
| `SYNAPSE_MACAROON_SECRET`, `SYNAPSE_FORM_SECRET` | `openssl rand -base64 32`, one each | Synapse |
| `MAS_SHARED_SECRET` | `openssl rand -base64 32` | Synapse and MAS |
| `MAS_ENCRYPTION_SECRET` | `openssl rand -hex 32` | It can never change |
| `MAS_SIGNING_KEY` | `openssl genrsa 2048`, the whole PEM with its line breaks | MAS |
| `CHAT_AS_TOKEN`, `CHAT_HS_TOKEN` | `openssl rand -base64 32`, one each | Synapse and omegaweb-next |
| `CHAT_MAS_CLIENT_SECRET` | `openssl rand -base64 32` | MAS and omegaweb-next |

## After changing a secret

**A secret changed in Phase is not in use until those who read it are restarted.** Wait until the operator
[has read it](../platform.md#secrets-from-phase), and restart those the table names:

```bash
kubectl -n chat rollout restart statefulset/synapse
kubectl -n chat rollout restart deployment/mas
kubectl -n omegaweb-next rollout restart deployment
```

- **Synapse** gets `CHAT_AS_TOKEN` and `CHAT_HS_TOKEN` through a file that its init container, `prepare`, writes
  when the pod starts.
- **MAS** has its secrets as files, and nothing in its manifest restarts it when they change.
- **omegaweb-next** has its secrets as environment variables, see its [Secrets](../omegaweb/secrets.md).

## Shared with omegaweb-next

**`CHAT_AS_TOKEN`, `CHAT_HS_TOKEN` and `CHAT_MAS_CLIENT_SECRET` are omegaweb-next's too**, which acts on the
homeserver with them. They are in the omegaweb app in Phase under the same names, with the same values, so they are
changed in both, and omegaweb-next is restarted along with the chat.

## Not in Phase

- The database's password: CloudNativePG makes it.
- `phase-service-token`, which the operator logs in to Phase with. It is
  [made by hand](../clusters/production.md#the-secrets-made-by-hand) in the `chat` namespace, as for the other
  services.
