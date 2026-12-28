# mail

[Stalwart](https://stalw.art) receives the mail for omega.ntnu.no, forwards each alias to the members
omegaweb-next lists behind it, and sends what the app sends. It keeps a mailbox per alias and one per user, see
[How a mailbox forwards](signing-in.md#how-a-mailbox-forwards).
The [Bulwark](https://bulwarkmail.org) webmail shows an alias's mailbox to those who
receive the alias's mail, signed in with their omegaweb-next account.

What that is in Kubernetes is `deploy/base` in
[mail-infrastructure](https://github.com/vevcom/mail-infrastructure), whose
[pages](https://github.com/vevcom/mail-infrastructure/blob/main/docs/developers/index.md) explain the mail server
itself. `clusters/prod/mail` is our installation of it, in the namespace `mail`.

- [Secrets](secrets.md): the one password, and where it is used.
- [The application](application.md): how omegaweb-next reaches the server and sends its mail.
- [Signing in and mailboxes](signing-in.md): the directory, the webmail's host, and who may open a mailbox.
- [DNS](dns.md): the records, NTNU's gateways and DKIM.

## When mail does not arrive

- Mail from outside comes in through NTNU's gateways, by the A record of the server: see
  [Inbound](dns.md#inbound).
- Mail to outside leaves through NTNU's relay: see [Outbound](dns.md#outbound).
- What omegaweb-next sends goes through a listener of its own, which only its namespace reaches: see
  [Who reaches the listener](application.md#who-reaches-the-listener). On a new server nothing answers there
  before [a restart](application.md#restart-stalwart-once).
- The aliases are kept in step only while the server has two domains, the webmail's host and the forwarding
  domain: see [How a mailbox forwards](signing-in.md#how-a-mailbox-forwards).

## The hosts

There are two: the webmail's, and Stalwart's, which is also its hostname and the name on its certificate, and has its admin
ui under `/admin`. The ingresses in `clusters/prod/mail/kustomization.yaml` name them. Both are in more places that must agree,
see [The webmail's host](signing-in.md#the-webmails-host) and mail-infrastructure's
[The server's public name](https://github.com/vevcom/mail-infrastructure/blob/main/docs/developers/installation.md#the-servers-public-name).

## The overlay

| File in `clusters/prod/mail` | What to think of |
|---|---|
| `kustomization.yaml` | The release, the webmail's settings, the hosts and certificates, and the step that applies `site.ndjson` |
| `site.ndjson` | The mail server's own settings for our installation, see [The plan](#the-plan) |
| `application-listener.yaml` | Who may reach Stalwart. A new port on it has to be added there, see [Who reaches the listener](application.md#who-reaches-the-listener) |

The other files are [the usual ones](../adding-a-service.md#the-usual-files-of-an-overlay).

## The plan

Stalwart keeps its settings in its own database, so they are applied by a job, `stalwart-provision`, on
every sync. It applies the base plan from mail-infrastructure first, then `site.ndjson`, and reloads the
settings. A change to the settings is a change to a plan.

**Deleting a line from a plan unsets nothing.** The lines of `site.ndjson` that hold settings are `upsert` and
`update`, which write what they name and leave the rest. So to undo a setting, write the value it should have,
or remove it on the server, in the admin ui.

`site.ndjson` holds the settings that are our installation's own. The comment at the top of `kustomization.yaml` names most of
them, and some lines say in a `description` or a `reason` what they are for. The `MtaStageRcpt` line has none of these: it
refuses mail from outside for the domain of the lists, see [How a mailbox forwards](signing-in.md#how-a-mailbox-forwards).

## The certificate

The certificate cert-manager issues for Stalwart's ingress is the one Stalwart serves on the mail ports too. The base mounts
the secret `stalwart-tls` as files, `site.ndjson` points at them, and a job in the base has Stalwart read them again from time
to time, so a renewed certificate is picked up, see mail-infrastructure's
[Renewal](https://github.com/vevcom/mail-infrastructure/blob/main/docs/developers/certificates.md#renewal).
