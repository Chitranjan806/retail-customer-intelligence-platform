"""Reusable Snowflake connection using RSA key-pair authentication."""

import os
from pathlib import Path
from getpass import getpass

import snowflake.connector
from dotenv import load_dotenv
from cryptography.hazmat.primitives import serialization


PROJECT_ROOT = Path(__file__).resolve().parents[1]
load_dotenv(PROJECT_ROOT / ".env", override=True)


def load_private_key():
    """Load and decrypt the RSA private key."""

    key_path = PROJECT_ROOT / os.environ["SNOWFLAKE_PRIVATE_KEY_PATH"]

    if not key_path.is_file():
        raise FileNotFoundError("RSA private key not found.")

    passphrase = getpass("Enter private key passphrase: ")

    private_key = serialization.load_pem_private_key(
        key_path.read_bytes(),
        password=passphrase.encode()
    )

    return private_key.private_bytes(
        encoding=serialization.Encoding.DER,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption()
    )


def get_connection():
    """Establish a secure Snowflake connection."""

    config = {
        "account": os.getenv("SNOWFLAKE_ACCOUNT"),
        "user": os.getenv("SNOWFLAKE_USER"),
        "authenticator": os.getenv("SNOWFLAKE_AUTHENTICATOR"),
        "warehouse": os.getenv("SNOWFLAKE_WAREHOUSE"),
        "database": os.getenv("SNOWFLAKE_DATABASE"),
        "schema": os.getenv("SNOWFLAKE_SCHEMA"),
        "role": os.getenv("SNOWFLAKE_ROLE")
    }

    missing = [
        key for key, value in config.items()
        if not value
    ]

    if missing:
        raise ValueError(f"Missing Snowflake configuration: {missing}")

    conn = snowflake.connector.connect(
        **config,
        private_key=load_private_key(),
        enable_server_session_keep_alive_auto_detection=False,
        session_parameters={
            "QUERY_TAG": "retail_customer_intelligence"
        }
    )

    try:
        with conn.cursor() as cursor:
            cursor.execute("USE SECONDARY ROLES NONE")
    except Exception:
        conn.close()
        raise

    return conn


def test_connection():
    """Validate connectivity and session configuration."""

    with get_connection() as conn:
        with conn.cursor() as cursor:
            cursor.execute("""
                SELECT
                    CURRENT_ROLE(),
                    CURRENT_WAREHOUSE(),
                    CURRENT_DATABASE(),
                    CURRENT_SCHEMA()
            """)

            result = cursor.fetchone()

            print("Snowflake connection successful!")
            print(f"Role: {result[0]}")
            print(f"Warehouse: {result[1]}")
            print(f"Database: {result[2]}")
            print(f"Schema: {result[3]}")


if __name__ == "__main__":
    test_connection()