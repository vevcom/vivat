# Signing in and mailboxes

Stalwart authenticates against omegaweb-next, which is an OpenID Connect provider on
[the auth domain](../omegaweb/domains.md#the-auth-domain). `clusters/prod/mail/site.ndjson` defines the
directory and makes it the one authentication uses, and `bulwark-config` in
`clusters/prod/mail/kustomization.yaml` tells the webmail the same issuer. So the webmail signs you in with your
omegaweb-next account, and shows you the mailboxes of the aliases you receive mail on.

## The webmail's host

**The webmail's host is three things at once, and the places must agree:**

| What it is | Where |
|---|---|
| The domain users are signed in by, as in `<username>@<webmail host>` | `usernameDomain`, and the domain itself, in `clusters/prod/mail/site.ndjson` |
| The client omegaweb-next issues the webmail's tokens to | `acceptedAudiences` in `site.ndjson`, and `OAUTH_CLIENT_ID` in `clusters/prod/mail/kustomization.yaml` |
| The webmail's address | `EMAIL_WEBMAIL_URL` in `clusters/prod/omegaweb/kustomization.yaml`, from which omegaweb-next derives all of this, and the `bulwark` ingress in `clusters/prod/mail/kustomization.yaml` |

The domain of the lists below, `forward.<webmail host>`, follows from it too, and is in `site.ndjson` twice.

## Who may open a mailbox

The token you sign in with only says who you are. omegaweb-next's
[sync](https://github.com/vevcom/omegaweb-next/blob/main/docs/developers/architecture/mail-server-sync.md) makes your account a member of the
mailboxes of the aliases you receive mail on, and a change shows at its next run. So `site.ndjson` tells Stalwart to read no groups
from the token (`claimGroups` null). Owning an alias in omegaweb-next is administering it and gives no mailbox.

A member of a mailbox answers as that mailbox and as no one else: mail-infrastructure's base plan refuses a mail
from someone signed in whose From header is not the address it is sent as.

## How a mailbox forwards

A mailbox keeps the mail and sends a copy on:

- **An alias's** sends it to a list of those who receive the alias. The mailbox is a group
  at the alias's own address, and its list is on the forwarding domain, `forward.<webmail host>`, which has no DNS.
- **A user's own** sends it straight to their private email, through no list.

Forwarding can be turned off in omegaweb-next, by the user for their own address and by the owners for an alias.
The mailbox then only keeps the mail.

**`site.ndjson` has to add both the forwarding domain and the webmail's host to the server.** omegaweb-next looks
the two up and makes neither. While either is missing, its sync leaves every address as it is, an alias's and a
user's, and says in its log at each run which domain the server lacks. What it still does depends on which:

- **The forwarding domain is missing**: it takes people out of the mailboxes of aliases they no longer receive, and
  puts no one in any.
- **The webmail's host is missing**: it takes no one out either, since no account has a sign-in name to know its
  user by.

`site.ndjson` also has Stalwart refuse mail for the forwarding domain from anyone not signed in, so only the
copies the aliases' mailboxes send on reach those lists.

## Passwords

Once the directory is active, Stalwart sends every password login to it, and omegaweb-next has no passwords to
give. So:

- a mail client signs in with an app password made in the webmail,
- the recovery admin signs in with [its own](secrets.md),
- omegaweb-next sends without signing in, see [The application](application.md).
