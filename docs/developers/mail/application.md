# The application

omegaweb-next keeps the server's mailboxes and mailing lists in step with its aliases and users, and sends its
mail through the server. So its Phase app has these, next to its other variables:

```
EMAIL_SERVER=stalwart.mail.svc.cluster.local
EMAIL_PORT=2525                           # the listener for the application, which asks for no login
EMAIL_SECURE=false
EMAIL_TLS_SERVERNAME=sanctus.omega.ntnu.no   # the name on the server's certificate, which it is verified by
EMAIL_ADMIN_URL=http://stalwart.mail.svc.cluster.local:8080
EMAIL_ADMIN_USER=admin
EMAIL_ADMIN_PASSWORD=<STALWART_ADMIN_PASSWORD>
```

`EMAIL_WEBMAIL_URL` is no secret and is set in `clusters/prod/omegaweb/kustomization.yaml` instead, see
[The webmail's host](signing-in.md#the-webmails-host).

omegaweb-next has no account on the server, and so no `EMAIL_USER` or `EMAIL_PASSWORD`: the
[directory](signing-in.md) could not sign one in.

## Who reaches the listener

mail-infrastructure's base plan gives Stalwart a listener that relays as any address without a login, see its
[How the application sends](https://github.com/vevcom/mail-infrastructure/blob/main/docs/developers/sending.md). It is on the
service inside the cluster alone, and `clusters/prod/mail/application-listener.yaml` lets only omegaweb-next's namespace
reach it.

**That policy is the whole of the port's security**, and it holds because k3s enforces NetworkPolicy; a
cluster set up with `--disable-network-policy` would leave the port open to every pod.

A policy that selects a pod closes every port it does not name. So the policy also names the ports that stay
open to all. **A new port on Stalwart has to be added there**, or nothing reaches it.

## Restart Stalwart once

Stalwart opens a listener when it starts, and not when its settings are reloaded. So the first time the base
plan is applied to a new server, restart it once, or nothing answers on the listener:

```bash
kubectl -n mail rollout restart statefulset/stalwart
```
