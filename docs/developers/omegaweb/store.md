# The store

The originals of uploaded images and the ombul pdfs go to an S3 bucket on NTNU's object storage. The
resized variants of the images are on a volume in the cluster, since they can be made again. A file the
bucket refuses is kept on the volume instead, until the app can move it. How the app chooses, and what to do
before taking the bucket away, is in omegaweb-next's `deploy/README.md`.

The bucket is `STORE_S3_ENDPOINT` and `STORE_S3_BUCKET` in `clusters/prod/omegaweb/kustomization.yaml`.

## The keys

The keys come from Phase, as `STORE_S3_ACCESS_KEY_ID` and `STORE_S3_SECRET_ACCESS_KEY`. They are EC2
credentials, made with:

```bash
openstack ec2 credentials create
```

EC2 keys reach every bucket in the project, so the same ones are for the backups of [the database](database.md).

## Keeping the files safe

Both of these are done by hand, outside this repository.

**Turn on versioning for the bucket**, so a deleted file can be brought back after a database restore:

```bash
aws s3api put-bucket-versioning --bucket <bucket> --versioning-configuration Status=Enabled \
    --endpoint-url <endpoint>
```

**Copy the bucket somewhere else nightly** with `rclone copy`, since NTNU does not back it up. Use `copy`,
not `sync`, so deletes never reach the copy.
