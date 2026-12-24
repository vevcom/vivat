# DNS of the mail

```
mail.omega.ntnu.no.       A    <node ip>     # the webmail
sanctus.omega.ntnu.no.    A    <node ip>     # the server's name, which the gateways deliver to
```

## Inbound

Mail for omega.ntnu.no is received by NTNU's gateways (`mx.ntnu.no`), which filter spam and check SPF, then hand
it to the mail host by name: `sanctus.omega.ntnu.no`, so wherever its A record points. **That name is Stalwart's own
too**: its hostname, its admin ui and the name on its certificate.

The gateways deliver from `129.241.56.0/23`, which is what the security group allows port 25 from.

## Outbound

Outbound mail leaves through `mailgw.ntnu.no`, the relay in `clusters/prod/mail/site.ndjson`. It relays for NTNU's
network by source address, so the domain's SPF stays as it is.

## DKIM and DMARC

Stalwart signs the mail it sends with DKIM and makes the keys itself. **Publish the two `_domainkey` TXT records it
prints in the domain's zone file.** `stalwart-cli get Domain <id>` shows them under `dnsZoneFile`, and the admin ui
under the domain's DNS records.

`_dmarc.omega.ntnu.no` already exists, at `p=none`.
