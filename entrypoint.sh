#!/bin/sh
set -e

case "$generate" in
  password_hash)
    if [ -z "$1" ]; then
      echo "Error: Please provide a password as argument."
      echo "Usage: docker run --rm -e generate=password_hash ghcr.io/r0gger/maflpass '<your_password>'"
      exit 1
    fi
    node -e "
      const c = require('crypto');
      const s = c.randomBytes(16);
      c.scrypt(process.argv[1], s, 64, (_, k) =>
        console.log(s.toString('hex') + ':' + k.toString('hex'))
      );
    " "$1"
    ;;
  session_password)
    node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
    ;;
  password_verify)
    if [ -z "$1" ] || [ -z "$2" ]; then
      echo "Error: Please provide a password and hash as arguments."
      echo "Usage: docker run --rm -e generate=password_verify ghcr.io/r0gger/maflpass '<password>' '<salt:hash>'"
      exit 1
    fi
    node -e "
      const c = require('crypto');
      const pwd = process.argv[1];
      const stored = process.argv[2];
      const parts = stored.split(':');
      if (parts.length !== 2) { console.log('Invalid hash format. Expected salt:hash'); process.exit(1); }
      const [sh, hh] = parts;
      const salt = Buffer.from(sh, 'hex');
      const expected = Buffer.from(hh, 'hex');
      c.scrypt(pwd, salt, 64, (e, k) => {
        if (e) { console.error('Error:', e.message); process.exit(1); }
        const match = k.length === expected.length && c.timingSafeEqual(k, expected);
        console.log(match ? 'OK - Password matches hash' : 'FAIL - Password does not match hash');
        process.exit(match ? 0 : 1);
      });
    " "$1" "$2"
    ;;
  *)
    echo "maflpass - Generate secrets for Mafl"
    echo ""
    echo "Usage:"
    echo "  Generate a password hash:"
    echo "    docker run --rm -e generate=password_hash ghcr.io/r0gger/maflpass '<your_password>'"
    echo ""
    echo "  Generate a session password:"
    echo "    docker run --rm -e generate=session_password ghcr.io/r0gger/maflpass"
    echo ""
    echo "  Verify a password against a hash:"
    echo "    docker run --rm -e generate=password_verify ghcr.io/r0gger/maflpass '<password>' '<salt:hash>'"
    echo ""
    echo "Environment variable 'generate' must be set to one of:"
    echo "  password_hash      - Hash a password for NUXT_ADMIN_PASSWORD_HASH"
    echo "  session_password   - Generate a random key for NUXT_SESSION_PASSWORD"
    echo "  password_verify    - Verify a password against a hash"
    exit 1
    ;;
esac
