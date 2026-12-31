"""Prints new keys for the sign-in service as shell settings."""
import base64
import json
import secrets
import sys
import time

from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.asymmetric import ec, utils


def b64(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def number(n):
    return b64(n.to_bytes(32, "big"))


key = ec.generate_private_key(ec.SECP256R1())
private = key.private_numbers()
kid = secrets.token_hex(8)
jwk = {
    "kty": "EC", "kid": kid, "alg": "ES256", "use": "sig",
    "key_ops": ["sign", "verify"], "crv": "P-256",
    "x": number(private.public_numbers.x),
    "y": number(private.public_numbers.y),
    "d": number(private.private_value),
}

# Lets our server delete the sign-in of a deleted account.
now = int(time.time())
claims = {
    "role": "service_role", "aud": "authenticated", "iss": sys.argv[1],
    "iat": now, "exp": now + 10 * 365 * 24 * 3600,
}
head = {"alg": "ES256", "typ": "JWT", "kid": kid}
body = ".".join(b64(json.dumps(part).encode()) for part in (head, claims))
r, s = utils.decode_dss_signature(key.sign(body.encode(), ec.ECDSA(hashes.SHA256())))

print(f"JWT_KEYS='{json.dumps([jwk])}'")
signature = b64(r.to_bytes(32, "big") + s.to_bytes(32, "big"))
print(f"AUTH_ADMIN_KEY='{body}.{signature}'")
print(f"JWT_SECRET='{secrets.token_hex(32)}'")
print(f"AUTH_DB_PASSWORD='{secrets.token_hex(24)}'")
