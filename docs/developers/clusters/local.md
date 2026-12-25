# Trying it locally

`deploy/k3d/up.sh --argocd` in omegaweb-next sets up a k3d cluster on your machine that follows
`clusters/local` on `main` of this repository. **Start from a fresh cluster**, since `up.sh` reuses one that
exists, with what is already in it. From the root of omegaweb-next:

```bash
k3d cluster delete omegaweb-next     # deletes the local cluster and its data
./deploy/k3d/up.sh --argocd
```

The address the site is then at, what you need installed, and how to open Argo CD's own page, is in omegaweb-next's
[`deploy/README.md`](https://github.com/vevcom/omegaweb-next/blob/main/deploy/README.md#trying-it-locally).

## Which branch it deploys

`clusters/local/omegaweb.yaml` names the branch of omegaweb-next it deploys, as `targetRevision`. To try
a branch, push it and set it there.

**The change to `targetRevision` has to be on `main` here to take effect**, since both `up.sh` and
`clusters/local/root.yaml` read `main`.

Argo CD takes the manifests from the branch on GitHub, and `up.sh` builds the images from the files on
your machine, so have the same branch checked out.

## How it differs from production

- The overlay is omegaweb-next's own, `deploy/overlays/local`, and not one in this repository.
- There is no `cluster.yaml`, so no certificates: nothing local can get one from Let's Encrypt.
- The secrets come from omegaweb-next's `.env` and from ones `up.sh` makes, not from Phase.

## Mail and chat

Neither has a local overlay. In development they run as compose stacks next to omegaweb-next, from
`dev/` in mail-infrastructure and chat-infrastructure, see omegaweb-next's
[Mail in development](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/getting-started/mail.md)
and [Chat in development](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/getting-started/chat.md).
