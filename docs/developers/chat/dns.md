# DNS of the chat

```
chat.omega.ntnu.no.            A    <node ip>     # the client, and the server name
matrix.chat.omega.ntnu.no.     A    <node ip>     # Synapse
account.chat.omega.ntnu.no.    A    <node ip>     # MAS
```

cert-manager issues a certificate per host once its record points here, see
[Certificates](../platform.md#certificates).

The homeserver talks to no other homeserver, so it needs no SRV record and no port beside the web's, 80 and 443.
