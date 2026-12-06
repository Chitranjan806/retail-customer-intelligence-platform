"""Bulk load retail transactions into Snowflake."""

from time import perf_counter

from snowflake.connector.pandas_tools import write_pandas

from extract_data import extract_data
from prepare_data import prepare_data, calculate_file_hash
from extract_data import DATA_PATH
from snowflake_connection import get_connection


TARGET_TABLE = "RETAIL_TRANSACTIONS"
TEMP_TABLE = "RETAIL_TRANSACTIONS_LOAD"


def load_data():

    start_time = perf_counter()
    file_hash = calculate_file_hash(DATA_PATH)

    conn = get_connection()
    cursor = conn.cursor()

    try:
        # Check existing source records
        cursor.execute(
            f"""
            SELECT COUNT(*)
            FROM {TARGET_TABLE}
            WHERE SOURCE_FILE_HASH = %s
            """,
            (file_hash,)
        )

        existing_count = cursor.fetchone()[0]

        print(f"Previously loaded records: {existing_count:,}")

        # Extract and prepare source data
        df_raw = extract_data()
        df_prepared = prepare_data(df_raw)

        expected_count = len(df_prepared)

        if df_prepared["SOURCE_FILE_HASH"].iloc[0] != file_hash:
            raise ValueError("Source file hash changed.")

        # Create session-scoped loading table
        cursor.execute(
            f"""
            CREATE TEMPORARY TABLE {TEMP_TABLE}
            LIKE {TARGET_TABLE}
            """
        )

        # Bulk load into temporary table
        load_start = perf_counter()

        success, chunks, rows, output = write_pandas(
            conn=conn,
            df=df_prepared,
            table_name=TEMP_TABLE,
            chunk_size=100_000,
            compression="snappy",
            parallel=4,
            use_logical_type=True,
            on_error="ABORT_STATEMENT"
        )

        if not success or rows != expected_count:
            raise RuntimeError("Bulk loading validation failed.")

        cursor.execute(f"SELECT COUNT(*) FROM {TEMP_TABLE}")

        if cursor.fetchone()[0] != expected_count:
            raise RuntimeError("Temporary table count mismatch.")

        print(f"Temporary records loaded: {rows:,}")
        print(f"Chunks loaded: {chunks}")
        print(
            f"Bulk loading time: "
            f"{perf_counter() - load_start:.2f} seconds"
        )

        columns = ", ".join(df_prepared.columns)

        source_columns = ", ".join(
            f"s.{column}" for column in df_prepared.columns
        )

        # Insert only previously unseen source rows
        cursor.execute("BEGIN")

        cursor.execute(
            f"""
            MERGE INTO {TARGET_TABLE} t
            USING {TEMP_TABLE} s
                ON t.SOURCE_FILE_HASH = s.SOURCE_FILE_HASH
                AND t.SOURCE_SHEET = s.SOURCE_SHEET
                AND t.SOURCE_ROW_NUMBER = s.SOURCE_ROW_NUMBER

            WHEN NOT MATCHED THEN
                INSERT ({columns})
                VALUES ({source_columns})
            """
        )

        inserted_rows = cursor.fetchone()[0]

        # Reconcile permanent table before committing
        cursor.execute(
            f"""
            SELECT COUNT(*),
                   COUNT(DISTINCT SOURCE_SHEET, SOURCE_ROW_NUMBER)
            FROM {TARGET_TABLE}
            WHERE SOURCE_FILE_HASH = %s
            """,
            (file_hash,)
        )

        final_count, unique_count = cursor.fetchone()

        if final_count != expected_count or unique_count != expected_count:
            raise RuntimeError("Final reconciliation failed.")

        conn.commit()

        print("\nIngestion Summary")
        print("-" * 50)
        print(f"Expected records: {expected_count:,}")
        print(f"Previously loaded: {existing_count:,}")
        print(f"Newly inserted: {inserted_rows:,}")
        print(f"Final record count: {final_count:,}")
        print("Record reconciliation: PASSED")
        print("Source lineage uniqueness: PASSED")
        print(
            f"Total execution time: "
            f"{perf_counter() - start_time:.2f} seconds"
        )

    except Exception:
        conn.rollback()
        raise

    finally:
        cursor.close()
        conn.close()


if __name__ == "__main__":
    load_data()