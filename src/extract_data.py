"""Extract and validate source retail transaction data."""

from pathlib import Path
from time import perf_counter

import pandas as pd


PROJECT_ROOT = Path(__file__).resolve().parents[1]
DATA_PATH = PROJECT_ROOT / "data" / "raw" / "online_retail_II.xlsx"

EXPECTED_COLUMNS = [
    "Invoice",
    "StockCode",
    "Description",
    "Quantity",
    "InvoiceDate",
    "Price",
    "Customer ID",
    "Country"
]


def extract_data(file_path=DATA_PATH):
    """Extract all worksheets and preserve source lineage."""

    file_path = Path(file_path)

    if not file_path.is_file():
        raise FileNotFoundError(f"Source file not found: {file_path}")

    start_time = perf_counter()
    dataframes = []

    with pd.ExcelFile(file_path, engine="openpyxl") as workbook:
        for sheet in workbook.sheet_names:

            df = pd.read_excel(
                workbook,
                sheet_name=sheet,
                dtype={
                    "Invoice": "string",
                    "StockCode": "string",
                    "Customer ID": "string"
                }
            )

            # Validate source schema
            if set(df.columns) != set(EXPECTED_COLUMNS):
                raise ValueError(f"Unexpected schema in worksheet: {sheet}")

            # Preserve source lineage
            df["SOURCE_FILE"] = file_path.name
            df["SOURCE_SHEET"] = sheet
            df["SOURCE_ROW_NUMBER"] = range(2, len(df) + 2)

            dataframes.append(df)

            print(f"{sheet}: {len(df):,} records extracted")

    if not dataframes:
        raise ValueError("No worksheets available for extraction.")

    df_raw = pd.concat(dataframes, ignore_index=True)

    print("\nExtraction Summary")
    print("-" * 40)
    print(f"Total records: {len(df_raw):,}")
    print(f"Total columns: {df_raw.shape[1]}")
    print(f"Execution time: {perf_counter() - start_time:.2f} seconds")

    return df_raw


if __name__ == "__main__":
    df = extract_data()