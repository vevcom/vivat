# The database

The database is the CloudNativePG cluster `omegaweb-next-db`, one instance, from omegaweb-next's
`deploy/base/database.yaml`. `clusters/prod/omegaweb/database-patch.yaml` gives it a volume of 20Gi. The
version of Postgres comes with the base, and so with the release.

## Backups

The backups use the [keys of the store](store.md#the-keys).

The two `AWS_` variables in `database-patch.yaml` are for the backups: some S3-compatible stores reject the
checksums newer AWS clients add to every request.
