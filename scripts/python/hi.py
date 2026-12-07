from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[2]   # project root
df = pd.read_csv(ROOT / "data" / "processed" / "panel_final_pli.csv")

# Wrap the columns in a list: ['country_code', 'year']
country_income_counts = df.groupby('country_code')['incomeLevel'].value_counts().unstack(fill_value=0)
n_countries = df.drop_duplicates("country_code")["incomeLevel"].value_counts()
print(n_countries)
print(country_income_counts)