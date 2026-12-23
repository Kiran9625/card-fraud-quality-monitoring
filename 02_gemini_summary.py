# Run in Google Colab. Needs a Colab secret named GEMINI_API_KEY.
from google.colab import auth, userdata
auth.authenticate_user()

import re, time
from google import genai
from google.cloud import bigquery

bq = bigquery.Client(project="card-fraud-quality")
checks = bq.query("""
    SELECT check_id, description, failed_rows, total_rows, status
    FROM `card-fraud-quality.quality.check_results` ORDER BY check_id
""").to_dataframe().to_csv(index=False)

facts = checks + """
period: holdout
original rules: alerts 24975, precision 6.45%, recall 75.15%
final rule: alerts 6415, precision 23.18%, recall 69.32%
DQ07 investigation: offset is exactly 7 calendar years on all rows; 0 unexplained rows."""

prompt = f"""Write a summary under 150 words for a non-technical risk manager.
Use only the facts below. Do not calculate new numbers or guess causes.
Cover failed checks, the rule trade-off and one next action.

{facts}"""

ai = genai.Client(api_key=userdata.get("GEMINI_API_KEY"))
text = None
for model in ["gemini-3.8-flash", "gemini-3.5-flash-lite"]:
    for attempt in range(3):
        try:
            text = ai.models.generate_content(model=model, contents=prompt).text
            print("Model used:", model)
            break
        except Exception:
            print(model, "attempt", attempt + 1, "failed")
            time.sleep(20)
    if text:
        break

def numbers(s):
    return set(re.findall(r"\d+(?:\.\d+)?", s))

if text is None:
    print("Model is busy. Try again later.")
else:
    print(text)
    clean_text = re.sub(r"(?<=\d),(?=\d{3})", "", text)
    print("Numbers not found in the facts:", numbers(clean_text) - numbers(facts))
