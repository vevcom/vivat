# DNS of the chat

Each of the chat's three [hosts](hosts.md) has an A record that points at the node.

cert-manager issues a certificate per host once its record points here, see
[Certificates](../platform.md#certificates).

The homeserver talks to no other homeserver, so it needs no SRV record and no port beside the web's, 80 and 443.
