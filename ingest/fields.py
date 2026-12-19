"""Call Report fields pulled from the FDIC financials endpoint.

Names follow the FDIC BankFind definitions (api.fdic.gov/banks/docs/risview_properties.yaml).
Income-statement fields are year-to-date in the Call Report; the warehouse converts them to quarters.
"""

ID_FIELDS = ["CERT", "REPDTE", "NAME", "STALP", "BKCLASS", "REGAGNT", "SPECGRP", "CB"]

BALANCE_SHEET = [
    "ASSET",      # total assets
    "LNLSGR",     # gross loans and leases
    "LNLSNET",    # net loans and leases
    "LNATRES",    # allowance for credit losses on loans
    "DEP",        # total deposits
    "DEPUNINS",   # estimated uninsured deposits
    "EQTOT",      # total equity capital
    "INTAN",      # intangible assets
    "RBCT1J",     # tier 1 capital
    "RBC1AAJ",    # tier 1 leverage ratio (%), as reported
    "ERNAST",     # earning assets
    "ORE",        # other real estate owned
]

CREDIT_QUALITY = ["NCLNLS", "NALNLS", "P3LNLS", "P9LNLS"]

INCOME_YTD = ["NETINC", "NIM", "NONII", "NONIX", "EAMINTAN", "INTINC", "EINTEXP", "NTLNLS", "DRLNLS", "CRLNLS"]

LOAN_CATEGORIES = {
    "RECONS": "Construction and land development",
    "RENRES": "Nonfarm nonresidential real estate",
    "REMULT": "Multifamily real estate",
    "RERES": "1-4 family residential real estate",
    "REAG": "Farmland",
    "CI": "Commercial and industrial",
    "CON": "Consumer",
    "AG": "Agricultural production",
}

CATEGORY_FIELDS = (
    [f"LN{c}" for c in LOAN_CATEGORIES]
    + ["LNRENROW", "LNRENROT"]                      # owner-occupied and other nonfarm nonresidential
    + [f"{p}{c}" for p in ("P3", "P9", "NA", "NC", "NT") for c in LOAN_CATEGORIES]
)

# Ratios the FDIC publishes; used only to reconcile the warehouse's own calculations
FDIC_RATIOS = ["ROA", "NIMY", "EEFFR", "NTLNLSR", "NCLNLSR", "LNLSDEPR", "LNRESNCR", "LNATRESR",
               "ASSET5", "ERNAST5", "NETINCQ", "NTLNLSQ", "NIMQ"]

FINANCIAL_FIELDS = ID_FIELDS + BALANCE_SHEET + CREDIT_QUALITY + INCOME_YTD + CATEGORY_FIELDS + FDIC_RATIOS

FAILURE_FIELDS = ["CERT", "NAME", "FAILDATE", "FAILYR", "QBFASSET", "QBFDEP", "COST", "PSTALP",
                  "RESTYPE", "RESTYPE1", "CHCLASS1", "BIDNAME", "SAVR"]

INSTITUTION_FIELDS = ["CERT", "NAME", "STALP", "BKCLASS", "REGAGNT", "CHARTER", "ESTYMD", "INSDATE",
                      "ENDEFYMD", "ACTIVE", "CHANGEC1", "NEWCERT", "NAMEHCR", "FED_RSSD", "SPECGRPN"]

# Stored with decimals; every other numeric field is in thousands of dollars (whole numbers)
RATIO_FIELDS = ["RBC1AAJ", "ROA", "NIMY", "EEFFR", "NTLNLSR", "NCLNLSR", "LNLSDEPR", "LNRESNCR", "LNATRESR"]
