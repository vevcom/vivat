# Signing in to the chat

MAS takes no password. It signs users in through omegaweb-next, the OpenID Connect provider on
[the auth domain](../omegaweb/domains.md#the-auth-domain). A user's account is made the
first time they sign in, as what omegaweb-next says they are called on the homeserver.

## The host of MAS

MAS is a client of omegaweb-next, named by its own host. **That host is in three places that must
agree:**

- `client_id` and `public_base` in `clusters/prod/chat/mas-site.yaml`,
- the `mas` ingress in `clusters/prod/chat/kustomization.yaml`,
- `CHAT_AUTH_URL` in `clusters/prod/omegaweb/kustomization.yaml`, by which omegaweb-next knows the client.

## The admin api

`clusters/prod/chat/admin-api.yaml` lets only omegaweb-next's namespace reach MAS's admin api, which has a port of its own
that no ingress publishes. The api deactivates accounts and hands out admin access to Synapse. The port browsers and Synapse
use is named in the same policy as open to all, since a policy closes every port it does not name.

omegaweb-next reaches Synapse and the admin api inside the cluster, by `CHAT_HOMESERVER_URL` and `CHAT_MAS_URL` in
`clusters/prod/omegaweb/kustomization.yaml`.
