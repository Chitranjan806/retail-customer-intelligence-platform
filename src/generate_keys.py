"""Generate RSA key pair for Snowflake authentication."""

from pathlib import Path
from getpass import getpass

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa


PROJECT_ROOT = Path(__file__).resolve().parents[1]
SECRETS_DIR = PROJECT_ROOT / "secrets"
SECRETS_DIR.mkdir(exist_ok=True)

PRIVATE_KEY_PATH = SECRETS_DIR / "rsa_key.p8"
PUBLIC_KEY_PATH = SECRETS_DIR / "rsa_key.pub"

# Prevent accidental overwriting of existing keys
if PRIVATE_KEY_PATH.exists() or PUBLIC_KEY_PATH.exists():
    raise FileExistsError("RSA key files already exist.")

# Securely collect passphrase
passphrase = getpass("Enter private key passphrase: ")

if not passphrase:
    raise ValueError("Passphrase cannot be empty.")

if passphrase != getpass("Confirm passphrase: "):
    raise ValueError("Passphrases do not match.")

# Generate RSA private key
private_key = rsa.generate_private_key(
    public_exponent=65537,
    key_size=2048
)

# Save encrypted private key
PRIVATE_KEY_PATH.write_bytes(
    private_key.private_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.BestAvailableEncryption(
            passphrase.encode()
        )
    )
)

# Save public key
PUBLIC_KEY_PATH.write_bytes(
    private_key.public_key().public_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PublicFormat.SubjectPublicKeyInfo
    )
)

print("RSA key pair generated successfully!")
print(f"Private key: {PRIVATE_KEY_PATH}")
print(f"Public key: {PUBLIC_KEY_PATH}")