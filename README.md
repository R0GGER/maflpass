# maflpass

A tiny Docker utility to generate secrets for [Mafl+](https://github.com/R0GGER/maflplus).  
No local Node.js install required - just Docker.

## Usage

### Generate a password hash

Creates a scrypt hash for the `NUXT_ADMIN_PASSWORD_HASH` environment variable.

```bash
docker run --rm -e generate=password_hash --pull=always ghcr.io/r0gger/maflpass 'your_password'
```

> **Note:** Always wrap your password in single quotes (`'...'`) to prevent the shell from interpreting special characters like `#`, `!`, `$`, or spaces.

Output:

```
3bcc3fbe08603c0a9d37926070eb9819:94be2359db8900382bf5441881...
```

### Generate a session password

Creates a random 32-byte hex string for the `NUXT_SESSION_PASSWORD` environment variable.

```bash
docker run --rm -e generate=session_password --pull=always ghcr.io/r0gger/maflpass
```

Output:

```
2952f1dad4058fa80e24fb92fb99523289d081ba7012c3929007706bbaa77f08
```

### Verify a password against a hash

Checks whether a password matches a previously generated hash.

```bash
docker run --rm -e generate=password_verify --pull=always ghcr.io/r0gger/maflpass 'your_password' 'salt:hash'
```

Output:

```
OK - Password matches hash
```

## Quick start with Mafl+

1. Generate both secrets:

```bash
docker run --rm -e generate=password_hash --pull=always ghcr.io/r0gger/maflpass 'your-password'
docker run --rm -e generate=session_password --pull=always ghcr.io/r0gger/maflpass
```

2. Paste the output into your `docker-compose.yml`:

```yaml
services:
  mafl:
    image: ghcr.io/r0gger/maflplus
    restart: unless-stopped
    ports:
      - '3000:3000'
    volumes:
      - ./mafl/:/app/data/
    environment:
      - NUXT_ADMIN_PASSWORD_HASH=<output from password_hash>
      - NUXT_SESSION_PASSWORD=<output from session_password>
```

For full Mafl+ configuration options, see the [Mafl+ documentation](https://github.com/R0GGER/maflplus).
