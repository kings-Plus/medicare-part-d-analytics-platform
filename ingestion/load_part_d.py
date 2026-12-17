"""Chunked ingestion for CMS Medicare Part D provider-and-drug CSV.

Usage: python load_part_d.py --input part_d_2023.csv --year 2023 --out ./out
Writes cleaned Parquet parts + a row-count reconciliation log.
"""
import argparse
import logging
from pathlib import Path

import pandas as pd

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger(__name__)

# Map CMS source columns -> warehouse names. Confirm against the data dictionary
# for the year you download; CMS renames fields between releases.
COLUMN_MAP = {
    "Prscrbr_NPI": "prescriber_npi",
    "Prscrbr_Last_Org_Name": "prescriber_last_name",
    "Prscrbr_First_Name": "prescriber_first_name",
    "Prscrbr_Type": "prescriber_specialty",
    "Prscrbr_State_Abrvtn": "prescriber_state",
    "Brnd_Name": "brand_name",
    "Gnrc_Name": "generic_name",
    "Tot_Clms": "total_claims",
    "Tot_Benes": "total_beneficiaries",
    "Tot_Drug_Cst": "total_drug_cost",
}


def clean(chunk: pd.DataFrame, year: int) -> pd.DataFrame:
    chunk = chunk.rename(columns=COLUMN_MAP)
    keep = [c for c in COLUMN_MAP.values() if c in chunk.columns]
    chunk = chunk[keep].copy()
    chunk["data_year"] = year
    for col in ["total_claims", "total_beneficiaries"]:
        chunk[col] = pd.to_numeric(chunk[col], errors="coerce")
    chunk["total_drug_cost"] = pd.to_numeric(chunk["total_drug_cost"], errors="coerce")
    chunk["prescriber_state"] = chunk["prescriber_state"].str.upper().str.strip()
    return chunk


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--input", required=True)
    ap.add_argument("--year", required=True, type=int)
    ap.add_argument("--out", default="./out")
    ap.add_argument("--chunksize", type=int, default=200_000)
    args = ap.parse_args()

    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    total_in = total_out = 0
    for i, chunk in enumerate(pd.read_csv(args.input, chunksize=args.chunksize, low_memory=False)):
        total_in += len(chunk)
        cleaned = clean(chunk, args.year)
        rejected = cleaned["prescriber_npi"].isna().sum()
        cleaned = cleaned.dropna(subset=["prescriber_npi"])
        total_out += len(cleaned)
        cleaned.to_parquet(out / f"part_d_{args.year}_{i:04d}.parquet", index=False)
        log.info("chunk %d: in=%d rejected_no_npi=%d out=%d", i, len(chunk), rejected, len(cleaned))
    log.info("DONE year=%d rows_in=%d rows_out=%d", args.year, total_in, total_out)


if __name__ == "__main__":
    main()
