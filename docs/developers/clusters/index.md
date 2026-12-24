# Clusters

There are two clusters in `clusters/`, and each directory is the whole of what its cluster runs, see
[The root application](../how-it-fits-together.md#the-root-application).

| Directory | What it is | What it runs |
|---|---|---|
| `clusters/prod` | The production cluster, k3s | The operators, the cluster-wide resources, omegaweb, mail, chat and the docs server |
| `clusters/local` | A k3d cluster on a workstation | The operators and omegaweb |

- [Setting up the production cluster](production.md): from an empty machine, with the secrets that are made by hand.
- [Trying it locally](local.md): a branch of omegaweb-next, deployed by Argo CD on your own machine.
