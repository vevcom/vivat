# Notifications

omegaweb-next makes its notifications for the chat from what Synapse tells it. Synapse sends every event to
`CHAT_APPSERVICE_URL` in `clusters/prod/chat/kustomization.yaml`:

```
http://omegaweb-next.omegaweb-next/api/chat/appservice
```

That is omegaweb-next's service, inside the cluster and through no ingress. The events are signed with
`CHAT_HS_TOKEN`, one of the secrets [both have](secrets.md#shared-with-omegaweb-next). omegaweb-next answers that
one path for any host, so the address is not in `sites.json`.

`CHAT_CLIENT_URL` in `clusters/prod/omegaweb/kustomization.yaml` is the client, which omegaweb-next links its users
to.
