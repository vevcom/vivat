# Secrets of the mail

The mail app in Phase holds one secret, `STALWART_ADMIN_PASSWORD`: the password of `admin`. These log in with
it:

- Stalwart's admin ui, at `https://sanctus.omega.ntnu.no/admin`,
- the provision job,
- the weekly job that has Stalwart [read its certificate again](index.md#the-certificate),
- omegaweb-next's sync.

**The same value is in omegaweb-next's Phase app** as `EMAIL_ADMIN_PASSWORD`, see
[The application](application.md), so the two are changed together.

The operator writes it to the `mail-env` secret, as set up in `clusters/prod/mail/phase-secret.yaml`.
**Stalwart reads it when it starts, so a changed password needs a restart** of Stalwart, and of
[omegaweb-next](../omegaweb/secrets.md). The operator reads Phase every 60 seconds, so wait a minute after the
change, or check that `mail-env` has the new value, before you restart:

```bash
kubectl -n mail rollout restart statefulset/stalwart
kubectl -n omegaweb-next rollout restart deployment
```

`phase-service-token`, which the operator logs in to Phase with, is
[made by hand](../clusters/production.md#the-secrets-made-by-hand).
