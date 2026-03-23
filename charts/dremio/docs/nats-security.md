# NATS Security: mTLS, TLS Encryption, and Token Authentication

This guide describes how to enable mutual TLS (mTLS), TLS encryption, and token
authentication for NATS connections in a Dremio Helm deployment. All features are
disabled by default, so existing deployments are unaffected.

## Overview

Securing NATS involves two sides:

| Side | What it does | Configured via |
|------|-------------|----------------|
| **Server** | NATS pods accept only TLS connections, optionally require client certs (mTLS) | Upstream NATS Helm chart values (`nats.config.nats.*`) |
| **Client** | Dremio pods (coordinator, master, catalog-services) connect over TLS and present a client certificate | Dremio chart values (`nats.client.*`) |

Both sides must be configured together for a working secure setup.

## Prerequisites

1. A TLS certificate and key for the NATS server (can be issued by cert-manager
   or a corporate CA).
2. The CA certificate that signed the NATS server certificate.
3. A client TLS certificate and key for Dremio pods (for mTLS, signed by the
   same CA or a CA the NATS server trusts). Any standard PEM key format is
   supported (PKCS#1, PKCS#8, EC).
4. (Optional) A shared authentication token for defense-in-depth.

Create the Kubernetes Secrets before installing the chart:

```bash
# NATS server TLS certificate (used by the NATS server pods)
kubectl create secret tls nats-server-tls \
  --cert=server.crt \
  --key=server.key

# CA certificate (used by Dremio client pods to verify the NATS server)
kubectl create secret generic nats-ca-cert \
  --from-file=ca.crt=ca.pem

# Client TLS certificate for mTLS (used by Dremio pods to authenticate to NATS)
kubectl create secret tls nats-client-tls \
  --cert=client.crt \
  --key=client-key.pem

# (Optional) Authentication token
kubectl create secret generic nats-auth-token \
  --from-literal=token=<your-secret-token>
```

## Configuration

### mTLS (recommended for BSI C5 PSS-05 compliance)

This is the recommended configuration for production. The NATS server verifies
client certificates (`--tlsverify`), providing mutual authentication.

```yaml
nats:
  # --- Client side (Dremio pods) ---
  client:
    tls:
      enabled: true
      caSecret: "nats-ca-cert"         # CA to verify the NATS server
      clientSecret: "nats-client-tls"  # Client cert+key for mTLS

  # --- Server side (upstream NATS chart) ---
  config:
    nats:
      tls:
        enabled: true
        secret:
          name: nats-server-tls
        cert: tls.crt
        key: tls.key
        ca: ca.crt
        verify: true                   # require client certificates
```

### mTLS + token authentication (defense-in-depth)

```yaml
nats:
  client:
    tls:
      enabled: true
      caSecret: "nats-ca-cert"
      clientSecret: "nats-client-tls"
    auth:
      tokenSecret: "nats-auth-token"

  config:
    nats:
      tls:
        enabled: true
        secret:
          name: nats-server-tls
        cert: tls.crt
        key: tls.key
        ca: ca.crt
        verify: true
      authorization:
        token: "<your-secret-token>"
```

### TLS only (server verification, no client cert)

```yaml
nats:
  client:
    tls:
      enabled: true
      caSecret: "nats-ca-cert"
  config:
    nats:
      tls:
        enabled: true
        secret:
          name: nats-server-tls
        cert: tls.crt
        key: tls.key
        ca: ca.crt
```

### Token auth only (no TLS)

```yaml
nats:
  client:
    auth:
      tokenSecret: "nats-auth-token"
  config:
    nats:
      authorization:
        token: "<your-secret-token>"
```

## Values reference

| Value | Type | Default | Description |
|-------|------|---------|-------------|
| `nats.client.tls.enabled` | bool | `false` | Enable TLS for Dremio-to-NATS connections |
| `nats.client.tls.caSecret` | string | `""` | K8s Secret containing the CA certificate |
| `nats.client.tls.caSecretKey` | string | `"ca.crt"` | Key within the CA Secret |
| `nats.client.tls.clientSecret` | string | `""` | K8s TLS Secret with client cert and key (for mTLS) |
| `nats.client.tls.clientSecretCertKey` | string | `"tls.crt"` | Key within the client Secret for the certificate |
| `nats.client.tls.clientSecretKeyKey` | string | `"tls.key"` | Key within the client Secret for the private key |
| `nats.client.auth.tokenSecret` | string | `""` | K8s Secret containing the auth token |
| `nats.client.auth.tokenSecretKey` | string | `"token"` | Key within the token Secret |

## How it works

When `nats.client.tls.enabled` is `true`:

- The CA certificate Secret is mounted at `/opt/dremio/nats-tls/ca.crt`.
- The Java client switches the connection URL scheme from `nats://` to `tls://`.

When `nats.client.tls.clientSecret` is also set (mTLS):

- The client TLS Secret is mounted at `/opt/dremio/nats-client-tls/` with
  `tls.crt` and `tls.key`.
- The Java client presents the certificate during the TLS handshake.
- The NATS server (with `verify: true`) validates the client certificate
  against its configured CA.

When `nats.client.auth.tokenSecret` is set:

- The token is injected as the environment variable `services.nats.auth.token`
  (sourced from the K8s Secret via `secretKeyRef`). It is **not** passed as a
  `-D` system property to avoid exposure in process listings.

All features are independent and can be combined.

## Verifying the setup

After deploying, check the coordinator logs for:

```
NATS security: TLS is ENABLED
NATS security: mTLS (client certificate) is ENABLED
NATS TLS: loaded CA certificate from PEM file=/opt/dremio/nats-tls/ca.crt
NATS mTLS: loaded client certificate from=/opt/dremio/nats-client-tls/tls.crt
```

If TLS, mTLS, or auth is misconfigured, the pod will fail to connect to NATS
with a clear error message (BSI C5 "fail loudly" requirement).

## Troubleshooting

| Symptom | Likely cause |
|---------|-------------|
| `Failed to load NATS CA certificate from PEM file` | `caSecret` or `caSecretKey` is wrong, or the Secret doesn't exist |
| `Failed to load NATS client certificate for mTLS` | `clientSecret` doesn't exist or contains invalid PEM |
| `Unsupported PEM object in NATS client key file` | Key file is not a recognized PEM private key format |
| `bad_certificate` or `SSLHandshakeException` | mTLS: NATS server doesn't trust the client CA, or `--tlsverify` not set |
| `Problem when connecting to NATS` with auth enabled | Token mismatch between client and server |
| Connection timeout on `tls://` | Server-side TLS not enabled, or CA doesn't match the server certificate |
| Pod stuck in `ContainerCreating` | A referenced Secret doesn't exist in the namespace |
