#!/usr/bin/env python3
"""Derive the Bat Sign Android signing key from a secret passphrase.

The same passphrase always yields the same RSA key and self-signed
certificate, so CI can sign every release with one stable identity
without storing a keystore anywhere. Usage:

    BATSIGN_ANDROID_SIGNING_PASSPHRASE=... derive_android_keystore.py out.p12 PASSWORD

Use a long random passphrase: anyone who knows it can sign updates.
"""
import datetime
import hashlib
import os
import sys

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.hazmat.primitives.serialization import pkcs12
from cryptography.x509.oid import NameOID

E = 65537
BITS = 3072


def stream(seed: bytes, label: bytes, index: int, size: int) -> bytes:
    return hashlib.shake_256(seed + label + index.to_bytes(8, "big")).digest(size)


def probable_prime(n: int, seed: bytes, label: bytes) -> bool:
    if n < 2:
        return False
    for p in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71):
        if n % p == 0:
            return n == p
    d, r = n - 1, 0
    while d % 2 == 0:
        d //= 2
        r += 1
    for i in range(64):
        a = 2 + int.from_bytes(stream(seed, label + b"/mr", i, 64), "big") % (n - 3)
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(r - 1):
            x = pow(x, 2, n)
            if x == n - 1:
                break
        else:
            return False
    return True


def prime(seed: bytes, label: bytes) -> int:
    half = BITS // 2
    for i in range(1_000_000):
        candidate = int.from_bytes(stream(seed, label, i, half // 8), "big")
        candidate |= (1 << (half - 1)) | (1 << (half - 2)) | 1
        if (candidate - 1) % E and probable_prime(candidate, seed, label + i.to_bytes(8, "big")):
            return candidate
    raise RuntimeError("no prime found")


def main() -> None:
    out, password = sys.argv[1], sys.argv[2].encode()
    passphrase = os.environ.get("BATSIGN_ANDROID_SIGNING_PASSPHRASE", "")
    if len(passphrase) < 20:
        sys.exit("BATSIGN_ANDROID_SIGNING_PASSPHRASE must be at least 20 characters")
    seed = hashlib.pbkdf2_hmac("sha256", passphrase.encode(), b"batsign-android-signing-v1", 600_000)
    p, q = prime(seed, b"p"), prime(seed, b"q")
    if p == q:
        sys.exit("derived equal primes")
    if p < q:
        p, q = q, p
    d = pow(E, -1, (p - 1) * (q - 1))
    key = rsa.RSAPrivateNumbers(p, q, d, d % (p - 1), d % (q - 1), pow(q, -1, p),
                                rsa.RSAPublicNumbers(E, p * q)).private_key()
    name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, "Bat Sign"),
                      x509.NameAttribute(NameOID.ORGANIZATION_NAME, "Bat Sign")])
    serial = int.from_bytes(hashlib.sha256(seed + b"serial").digest()[:16], "big") >> 1
    cert = (x509.CertificateBuilder()
            .subject_name(name).issuer_name(name)
            .public_key(key.public_key())
            .serial_number(serial)
            .not_valid_before(datetime.datetime(2026, 1, 1, tzinfo=datetime.timezone.utc))
            .not_valid_after(datetime.datetime(2076, 1, 1, tzinfo=datetime.timezone.utc))
            .sign(key, hashes.SHA256()))
    with open(out, "wb") as f:
        f.write(pkcs12.serialize_key_and_certificates(b"batsign", key, cert, None,
                                                      serialization.BestAvailableEncryption(password)))
    print("certificate SHA-256:", cert.fingerprint(hashes.SHA256()).hex(":").upper())


if __name__ == "__main__":
    main()
