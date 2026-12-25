# The docs server

The docs of every vevcom repository are markdown in the repository itself, in `docs/users` and
`docs/developers`. omegaweb-next shows them all at `/docs` on omega.ntnu.no, and reads them from the docs server:
nginx over one tree with the docs of each repository, at the ref named here. How the app reads it is in
omegaweb-next's [The docs service](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/architecture/docs.md).

The server is `clusters/prod/docs`, in the namespace `docs`. No other repository has a base for it, so the overlay
holds the manifests themselves. It has no secrets, since the repositories are public, and no volume that outlives the
pod, since everything in it comes from git.

**The app does not read it yet.** It reads the server at the address in its setting `DOCS_URL`, and `/docs` is a 404
while that is unset. The value will be `http://docs.docs`, among the `omegaweb-next-config` literals in
`clusters/prod/omegaweb/kustomization.yaml`, once a release that has the `/docs` pages runs.

## The overlay

Start in `docs.yaml`, whose comments say how the parts hang together. The refs and git-sync's settings are in
`kustomization.yaml`. `sparse-checkout` is what is checked out of a repository: `docs/`, and the files at its root.

**`nginx.conf` must stay the same as `docs-server/nginx.conf` in omegaweb-next**, which the app's development server
runs with. Otherwise the app meets another server in production than the one it is developed against. The image tag of
nginx in `docs.yaml` is likewise the one in the app's `docker-compose.dev.yml`.

## The tree

```
/users/<source>/...
/developers/<source>/...
```

| Source | Repository |
|---|---|
| `omegaweb` | omegaweb-next |
| `mail` | mail-infrastructure |
| `chat` | chat-infrastructure |
| `infrastructure` | vivat, these pages |

The docs of a service are shown at the release that runs, and vivat's at `main`.

The pod has one [git-sync](https://github.com/kubernetes/git-sync) container per repository, which looks for a new
commit at its ref again and again. After each new checkout it runs `publish.sh`, which points
`users/<source>` and `developers/<source>` in the tree at the checkout's `docs/users` and `docs/developers`. How often it
looks, and the rest of what the containers have in common, is `git-sync-settings` in `kustomization.yaml`.

- A new version takes the place of the old in one step, without a restart. The old checkout is kept for a while, so the
  links to it hold until they are moved.
- A folder the repository does not have is not in the tree.
- The app keeps what it has read for some minutes, so a change shows after that and one more view, see
  [The tree and the address of a page](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/architecture/docs.md#the-tree-and-the-address-of-a-page) in omegaweb-next.

## The refs

The refs are the `docs-refs` literals in `clusters/prod/docs/kustomization.yaml`, one line per source:

```yaml
- mail=<release tag>
```

**The ref of a service's docs moves with its release**, so that the docs describe what runs. It must be the same as
the release in the service's own overlay. The `release.yml` of omegaweb-next and of mail-infrastructure moves its own
line, in the pull request that deploys the release. No workflow moves `chat` or `infrastructure`. Change `chat` by hand in
the pull request that deploys a release of the chat. A release made before its workflow did this needs the line moved by
hand too.

Reverting the pull request that deployed a release then moves the docs back too. If the line was moved in another pull
request, a rollback needs it moved back by hand.

A changed line starts a new pod, and the old one serves until the new one is ready. `infrastructure` follows `main`,
so a merge here needs no change of a ref.

## When the pod is ready

**A pod is ready when it has fetched every source once**, and nginx answers. `publish.sh` marks the source as fetched as
its last step, and the readiness probe of the nginx container in `docs.yaml` wants the mark of every source. A release
without docs counts as fetched.

**A ref that does not exist therefore keeps the new pod unready, and the old pod goes on serving the old docs.** This
is intended, so that a mistyped ref takes no docs away. But no source gets its new ref until it is put right:

1. `kubectl -n docs get pods` shows the new pod as `Running` with `4/5` ready, beside the old one with `5/5`.
2. The log of each git-sync container in the new pod shows which source it is, see
   [Why a source is missing](#why-a-source-is-missing).
3. Correct the line in `docs-refs` with a pull request. That starts another new pod.

A pod that is ready stays so when a source cannot be fetched later. A pod that starts with no old one beside it, as
after an eviction, serves nothing until it has fetched every source.

## The disk

Everything the pod writes is on the node's own disk, which the databases use too. So every volume it writes to has a
`sizeLimit` in `docs.yaml`, far above what it holds. Kubernetes evicts a pod that exceeds a limit, and the Deployment
starts a new one with empty volumes.
`kubectl -n docs get pods` shows the old one as `Evicted`, and `kubectl -n docs describe pod <pod>` names the volume.

## Who reaches it

The Service `docs` answers inside the cluster alone, and there is no ingress. `network-policy.yaml` lets only
omegaweb-next's namespace reach the pod. A policy that selects a pod closes every port it does not name, so a new port
on the pod has to be added there.

## When docs are missing

| What is wrong | What a reader sees |
|---|---|
| The release has no `docs/users` or `docs/developers` | The source is not in that tab. The others are |
| A ref does not exist, or GitHub does not answer when a pod starts | The docs as they were, from the old pod. With no old pod, as when the server is down |
| GitHub does not answer later | The docs as they were |
| The server is down | The pages the app has kept, and an error for the rest |

The releases of the three services that `docs-refs` names now have neither folder. So only `infrastructure` is shown,
and the tab for users is empty, until a release has them.

Until the first fetch of a source succeeds, git-sync looks more often than it does after, see `git-sync-settings`. An
attempt may itself take up to two minutes, git-sync's own limit, when GitHub does not answer.

### Why a source is missing

The log of the source's container, `git-sync-<source>`, says it. Name the pod, since there are two while a new one is
not ready:

```bash
kubectl -n docs logs <pod> -c git-sync-mail
```

| The last lines have | What it means |
|---|---|
| `exechook succeeded`, with `mail is linked to` in its `stdout` | The folder is in the tree |
| `exechook succeeded`, with `mail is absent` in its `stdout` | The repository has no such folder at the ref |
| `error syncing repo, will retry` | The ref cannot be fetched. git's own message is in the same line |
| `hook failed` | `publish.sh` failed, and what it printed is in the same line. It is run again after three seconds, git-sync's own default |

`stdout` has one sentence for `users` and one for `developers`. A look that finds no new commit logs nothing.

## Looking at it

```bash
kubectl -n docs get pods
# Each source, and the commit it is at, which is the folder after .worktrees
kubectl -n docs exec deploy/docs -c nginx -- ls -l /usr/share/nginx/docs/users /usr/share/nginx/docs/developers
# The answer the app gets
kubectl -n docs exec deploy/docs -c nginx -- wget -qO- http://127.0.0.1/developers/
# The sources that have been fetched
kubectl -n docs exec deploy/docs -c nginx -- ls /checkouts/.synced
# What was asked for, and what nginx could not serve
kubectl -n docs logs deploy/docs -c nginx
```

## Adding a repository

1. Give the source a line in `docs-refs`. Its name is the folder's name in the address, so it is lower-case letters,
   digits and hyphens.
2. Copy a git-sync container in `docs.yaml`, with its `tmp-<source>` volume, and change the repository and every place
   the source is named.
3. Add the source to the readiness probe of the nginx container, or a pod is ready without it.
4. Add it to the table above.

The repository must be public. Its `docs/` follow omegaweb-next's
[Writing docs](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/writing-docs.md).
