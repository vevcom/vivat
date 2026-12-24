# Secrets of omegaweb

**After changing a secret in Phase, wait a minute and restart the app**:

```bash
kubectl -n omegaweb-next rollout restart deployment
```

The app's environment lives in Phase. The Phase operator reads it into the `omegaweb-next-env` secret, as
set up in `clusters/prod/omegaweb/phase-secret.yaml`, and keeps it in sync, reading Phase every 60 seconds. A
pod started before that gets the old value, so wait the minute, or check that `omegaweb-next-env` has the new
value. The operator does not restart the app, since Argo CD would revert its edit to the Deployment.

The variables are those of `.env.default` in omegaweb-next. These have to match something outside the app:

- `STORE_S3_ACCESS_KEY_ID` and `STORE_S3_SECRET_ACCESS_KEY`: see [The store](store.md).
- The `EMAIL_` variables: see [The application](../mail/application.md).
- `CHAT_AS_TOKEN`, `CHAT_HS_TOKEN` and `CHAT_MAS_CLIENT_SECRET`, which have the same values in the chat's
  Phase app: see the chat's [Secrets](../chat/secrets.md).

The database's address and password are not in Phase. CloudNativePG makes them, in the secret
`omegaweb-next-db-app`.

`phase-service-token`, which the operator logs in with, and `ghcr-pull`, which the images are pulled with,
are [made by hand](../clusters/production.md#the-secrets-made-by-hand).
