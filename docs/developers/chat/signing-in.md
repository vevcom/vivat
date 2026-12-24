# Signing in to the chat

MAS takes no password. It signs users in through omegaweb-next, the OpenID Connect provider on
`login.omega.ntnu.no`, see [The auth domain](../omegaweb/domains.md#the-auth-domain). A user's account is made the
first time they sign in, as what omegaweb-next says they are called on the homeserver.

## The host of MAS

MAS is a client of omegaweb-next, named by its own host, `account.chat.omega.ntnu.no`. **That host is in three
places that must agree:**

- `client_id` and `public_base` in `clusters/prod/chat/mas-site.yaml`,
- the `mas` ingress in `clusters/prod/chat/kustomization.yaml`,
- `CHAT_AUTH_URL` in `clusters/prod/omegaweb/kustomization.yaml`, by which omegaweb-next knows the client.

## The admin api

`clusters/prod/chat/admin-api.yaml` lets only omegaweb-next's namespace reach MAS's admin api, port 8081 of the
`mas` service, which no ingress publishes. The api deactivates accounts and hands out admin access to Synapse.
Port 8080, which browsers and Synapse use, is named in the same policy as open to all, since a policy closes every
port it does not name.

omegaweb-next reaches the homeserver inside the cluster, by these settings in
`clusters/prod/omegaweb/kustomization.yaml`:

| Setting | Value | What |
|---|---|---|
| `CHAT_HOMESERVER_URL` | `http://synapse.chat:8008` | Synapse |
| `CHAT_MAS_URL` | `http://mas.chat:8081` | MAS's admin api |
| `CHAT_SERVER_NAME` | `chat.omega.ntnu.no` | [The server name](hosts.md#the-server-name) |
