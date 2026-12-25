# Domains

**`sites.json` and `ingress-patch.yaml` must agree.** Every host in `clusters/prod/omegaweb/sites.json`,
aliases included, is also in `clusters/prod/omegaweb/ingress-patch.yaml`, which routes it and lists it on
the certificate. The aliases are there because the app itself sends them on to their domain.

`sites.json` says which site each host shows. The app, the worker and the migrate job mount it, and none
start without it. A changed file rolls the pods.

## Adding a host

1. Give it an A record pointing at the node, like the others: `<host>. A <node ip>`. Do this first, since
   all the hosts share one certificate and Let's Encrypt checks each of them.
2. Add it to `sites.json`, as a domain of its own or among the `aliases` of one.
3. Add it to `ingress-patch.yaml` twice: under `tls` and as a rule.

A new host needs nothing at Feide.

## The auth domain

The auth domain is the entry in `sites.json` marked `"auth": true`. Everyone signs in there, and
every site's domain gets its own session from it through the app's OpenID Connect provider, see
omegaweb-next's
[Signing in](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/production/signing-in.md).
It belongs to no site and serves nothing but the sign in, sign up and password pages.

So Feide is registered once, with this address:

```
https://<auth domain>/api/auth/callback/feide
```

The mail and the chat sign their users in there too, and name it in their overlays:
`clusters/prod/mail/site.ndjson`, `clusters/prod/mail/kustomization.yaml` and
`clusters/prod/chat/mas-site.yaml`. Moving the auth domain means changing those and Feide as well.

If the file marked no auth domain, the main domain of Omega's site would sign users in.
