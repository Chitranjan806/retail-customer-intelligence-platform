"""Prepare retail transactions for Snowflake ingestion."""

import hashlib
from uuid import uuid4
from datetime import datetime, timezone
from decimal import Decimal
from pathlib import Path

import pandas as pd

from extract_data import extract_data, DATA_PATH


COLUMN_MAPPING = {
    "Invoice": "INVOICE",
    "StockCode": "STOCK_CODE",
    "Description": "DESCRIPTION",
    "Quantity": "QUANTITY",
    "InvoiceDate": "INVOICE_DATE",
    "Price": "UNIT_PRICE",
    "Customer ID": "CUSTOMER_ID",
    "Country": "COUNTRY"
}

REQUIRED_COLUMNS = [
    "INVOICE",
    "STOCK_CODE",
    "QUANTITY",
    "INVOICE_DATE",
    "UNIT_PRICE",
    "COUNTRY"
]


def calculate_file_hash(file_path):
    """Generate a SHA-256 fingerprint of the source file."""

    sha256 = hashlib.sha256()

    with open(file_path, "rb") as file:
        for chunk in iter(lambda: file.read(1024 * 1024), b""):
            sha256.update(chunk)

    return sha256.hexdigest()


def prepare_data(df, file_path=DATA_PATH):
    """Standardise schema and append ingestion metadata."""

    df_prepared = df.rename(columns=COLUMN_MAPPING).copy()
    
    # Standardise textual columns while preserving null values
    string_columns = [
        "INVOICE",
        "STOCK_CODE",
        "DESCRIPTION",
        "CUSTOMER_ID",
        "COUNTRY",
        "SOURCE_FILE",
        "SOURCE_SHEET"
    ]

    for column in string_columns:
        df_prepared[column] = (
            df_prepared[column].astype("string")
        )

    # Validate required columns
    for column in REQUIRED_COLUMNS:
        if df_prepared[column].isna().any():
            raise ValueError(f"Missing values in {column}")

    # Standardise data types
    df_prepared["QUANTITY"] = pd.to_numeric(
        df_prepared["QUANTITY"], errors="raise"
    )

    if (df_prepared["QUANTITY"] % 1 != 0).any():
        raise ValueError("Non-integer quantities detected.")

    df_prepared["QUANTITY"] = (
        df_prepared["QUANTITY"].astype("int64")
    )

    df_prepared["INVOICE_DATE"] = pd.to_datetime(
        df_prepared["INVOICE_DATE"], errors="raise"
    )

    # Validate monetary precision without silently rounding
    precision = Decimal("0.000001")

    def validate_price(value):
        price = Decimal(str(value))

        if price != price.quantize(precision):
            raise ValueError(f"Price exceeds supported precision: {value}")

        if abs(price) >= Decimal("1000000000000"):
            raise ValueError("Price exceeds Snowflake column capacity.")

        return price.quantize(precision)

    df_prepared["UNIT_PRICE"] = (
        df_prepared["UNIT_PRICE"].map(validate_price)
    )

    # Append ingestion metadata
    df_prepared["SOURCE_FILE_HASH"] = calculate_file_hash(file_path)
    df_prepared["BATCH_ID"] = str(uuid4())

    df_prepared["INGESTED_AT"] = (
        datetime.now(timezone.utc).replace(tzinfo=None)
    )

    # Validate record preservation
    assert len(df_prepared) == len(df), "Record count mismatch!"

    # Validate source row uniqueness
    lineage_columns = [
        "SOURCE_FILE_HASH",
        "SOURCE_SHEET",
        "SOURCE_ROW_NUMBER"
    ]

    if df_prepared.duplicated(subset=lineage_columns).any():
        raise ValueError("Duplicate source row identifiers detected.")

    return df_prepared


if __name__ == "__main__":

    df_raw = extract_data()
    df_prepared = prepare_data(df_raw)

    print("\nData Preparation Summary")
    print("-" * 50)
    print(f"Total records: {len(df_prepared):,}")
    print(f"Total columns: {df_prepared.shape[1]}")
    print(f"File hash: {df_prepared['SOURCE_FILE_HASH'].iloc[0]}")
    print(f"Batch ID: {df_prepared['BATCH_ID'].iloc[0]}")
    print(f"Ingestion timestamp (UTC): {df_prepared['INGESTED_AT'].iloc[0]}")
    print("Record preservation: PASSED")
    print("Source lineage uniqueness: PASSED")

    print("\nPrepared Data Types")
    print(df_prepared.dtypes)

    # Validate decimal representation
    print("\nPre-load Validation")
    print("-" * 50)

    print(
        "Price Python type:",
        type(df_prepared["UNIT_PRICE"].iloc[0]).__name__
    )

    # Validate Parquet compatibility
    import pyarrow as pa

    # Diagnose PyArrow compatibility by column
    print("\nColumn-level Arrow Validation")

    for column in df_prepared.columns:
        try:
            arrow_array = pa.array(
                df_prepared[column],
                from_pandas=True
            )

            print(f"{column}: PASSED ({arrow_array.type})")

        except Exception as error:
            print(f"{column}: FAILED ({error})")

    arrow_schema = pa.Schema.from_pandas(
        df_prepared,
        preserve_index=False
    )

    print("Price Arrow type:", arrow_schema.field("UNIT_PRICE").type)
    print("Total records:", len(df_prepared))
    print("Total columns:", len(arrow_schema))
    print("Arrow schema inference: PASSED")