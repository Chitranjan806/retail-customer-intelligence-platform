from pathlib import Path
from getpass import getpass

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa

secrets_dir = Path(__file__).resolve().parents[1] / "secrets"
secrets_dir.mkdir(exist_ok=True)

private_path = secrets_dir / "ci_rsa_key.p8"
public_path = secrets_dir / "ci_rsa_key.pub"

if private_path.exists() or public_path.exists():
    raise FileExistsError("CI key files already exist.")

passphrase = getpass("Enter CI private key passphrase: ")
confirmation = getpass("Confirm passphrase: ")

if not passphrase or passphrase != confirmation:
    raise ValueError("Invalid or mismatched passphrases.")

private_key = rsa.generate_private_key(
    public_exponent=65537,
    key_size=2048
)

private_path.write_bytes(
    private_key.private_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.BestAvailableEncryption(
            passphrase.encode()
        )
    )
)

public_path.write_bytes(
    private_key.public_key().public_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PublicFormat.SubjectPublicKeyInfo
    )
)

print("CI RSA key pair generated successfully.")