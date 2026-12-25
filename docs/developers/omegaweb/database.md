# The database

The database is the CloudNativePG cluster `omegaweb-next-db`, from omegaweb-next's `deploy/base/database.yaml`. The
version of Postgres comes with the base, and so with the release.

What is ours is in two files in `clusters/prod/omegaweb`:

- `database-patch.yaml` changes the base's cluster: the size of its volume, and two settings for writing to an S3 store.
- `database-backup.yaml` is the manifest for the schedule of a backup. A file is only deployed when `resources` in
  `kustomization.yaml` lists it.

## Backups

What holds for backups now is in the comments of `database-patch.yaml`. The two `AWS_` variables there are for them.
Backups use [the keys of the store](store.md#the-keys).
