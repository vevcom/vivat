# mail

[Stalwart](https://stalw.art) receives the mail for omega.ntnu.no, forwards each alias to the members
omegaweb-next lists behind it, and sends what the app sends. It keeps a mailbox per alias and one per user, see
[How a mailbox forwards](signing-in.md#how-a-mailbox-forwards).
The [Bulwark](https://bulwarkmail.org) webmail at `mail.omega.ntnu.no` shows an alias's mailbox to those who
receive the alias's mail, signed in with their omegaweb-next account.

What that is in Kubernetes is `deploy/base` in
[mail-infrastructure](https://github.com/vevcom/mail-infrastructure), whose README explains the mail server
itself. `clusters/prod/mail` is our installation of it, in the namespace `mail`.

- [Secrets](secrets.md): the one password, and where it is used.
- [The application](application.md): how omegaweb-next reaches the server and sends its mail.
- [Signing in and mailboxes](signing-in.md): the directory, the webmail's host, and who may open a mailbox.
- [DNS](dns.md): the records, NTNU's gateways and DKIM.

## When mail does not arrive

- Mail from outside comes in through NTNU's gateways, by the A record of the server: see
  [Inbound](dns.md#inbound).
- Mail to outside leaves through NTNU's relay: see [Outbound](dns.md#outbound).
- What omegaweb-next sends goes through port 2525, which only its namespace reaches: see
  [Who reaches the listener](application.md#who-reaches-the-listener). On a new server nothing answers there
  before [a restart](application.md#restart-stalwart-once).
- The aliases are kept in step only while the server has two domains, the webmail's host and the forwarding
  domain: see [How a mailbox forwards](signing-in.md#how-a-mailbox-forwards).

## The hosts

| Host | What |
|---|---|
| `mail.omega.ntnu.no` | The webmail |
| `sanctus.omega.ntnu.no` | Stalwart: its hostname, its admin ui under `/admin`, and the name on its certificate |

## The overlay

| File in `clusters/prod/mail` | What it is for |
|---|---|
| `kustomization.yaml` | The release, the webmail's settings, the hosts and certificates, and the step that applies `site.ndjson` |
| `site.ndjson` | The mail server's own settings for our installation, see below |
| `application-listener.yaml` | Who may reach Stalwart: port 2525 is for omegaweb-next alone |
| `phase-secret.yaml` | Where the secret comes from in Phase |
| `redirect-https.yaml` | Sends HTTP to HTTPS |
| `namespace.yaml` | The namespace |

## The plan

Stalwart keeps its settings in its own database, so they are applied by a job, `stalwart-provision`, on
every sync. It applies the base plan from mail-infrastructure first, then `site.ndjson`, and reloads the
settings. A change to the settings is a change to a plan.

**Deleting a line from a plan unsets nothing.** The lines of `site.ndjson` that hold settings are `upsert` and
`update`, which write what they name and leave the rest. So to undo a setting, write the value it should have,
or remove it on the server, in the admin ui.

`site.ndjson` holds:

- the domain, and the hostname `sanctus.omega.ntnu.no`,
- the certificate, from the files cert-manager writes,
- NTNU's gateway as the relay for outbound mail,
- the webmail's host as the domain users are signed in by,
- the domain of the lists the aliases' mailboxes forward to, and the rule that refuses mail to it from outside,
- the directory that signs users in through omegaweb-next, see [Signing in and mailboxes](signing-in.md),
- the cluster's pod network, `10.42.0.0/16`, as an allowed address, since the ingress reaches Stalwart from it.

## The certificate

The certificate cert-manager issues for the ingress of `sanctus.omega.ntnu.no` is the one Stalwart serves on
the mail ports too. The base mounts the secret `stalwart-tls` as files, `site.ndjson` points at them, and a
weekly job in the base has Stalwart read them again, so a renewed certificate is picked up.
