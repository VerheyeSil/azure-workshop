"""A tiny web app that asks an AI model a question.

There is no API key anywhere. DefaultAzureCredential signs in as:
  - you (via `az login`) when you run it on your laptop
  - the web app's managed identity when it runs in Azure
"""

import os

from azure.identity import DefaultAzureCredential, get_bearer_token_provider
from dotenv import load_dotenv
from flask import Flask, request
from markupsafe import escape
from openai import OpenAI

load_dotenv()  # reads .env when running locally; does nothing in Azure

NAME = os.environ.get("GREETING_NAME", "stranger")
ENDPOINT = os.environ.get("OPENAI_ENDPOINT", "")
DEPLOYMENT = os.environ.get("MODEL_DEPLOYMENT", "")
SYSTEM_PROMPT = os.environ.get(
    "SYSTEM_PROMPT", "You are a helpful assistant. Answer in at most three sentences."
)

app = Flask(__name__)
_client = None


def get_client() -> OpenAI:
    """Create the model client once, signed in with Entra ID instead of a key."""
    global _client
    if _client is None:
        token_provider = get_bearer_token_provider(
            DefaultAzureCredential(), "https://cognitiveservices.azure.com/.default"
        )
        _client = OpenAI(base_url=ENDPOINT, api_key=token_provider)
    return _client


PAGE = """<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{name} on Azure</title>
  <style>
    body {{ font-family: system-ui, sans-serif; max-width: 640px; margin: 64px auto; padding: 0 20px; color: #16233a; }}
    h1 {{ font-size: 32px; }}
    form {{ display: flex; gap: 8px; margin: 24px 0; }}
    input {{ flex: 1; padding: 10px; font-size: 16px; border: 1px solid #b8c5d6; border-radius: 8px; }}
    button {{ padding: 10px 18px; font-size: 16px; background: #1c5bb8; color: white; border: 0; border-radius: 8px; }}
    .answer {{ background: #eef2f7; padding: 16px; border-radius: 8px; white-space: pre-wrap; }}
    .error {{ background: #fdecea; }}
  </style>
</head>
<body>
  <h1>Hello {name}, this runs on Azure!</h1>
  <form action="/ask">
    <input name="q" placeholder="Ask the model something" value="{question}" autofocus>
    <button>Ask</button>
  </form>
  {answer}
</body>
</html>"""


@app.route("/")
def home():
    return PAGE.format(name=escape(NAME), question="", answer="")


@app.route("/ask")
def ask():
    question = request.args.get("q", "").strip()
    if not question:
        return home()

    try:
        response = get_client().chat.completions.create(
            model=DEPLOYMENT,
            messages=[
                {"role": "system", "content": SYSTEM_PROMPT},
                {"role": "user", "content": question},
            ],
            max_completion_tokens=2000,  # includes the model's reasoning tokens
        )
        text = response.choices[0].message.content or "(empty answer)"
        answer = f'<div class="answer">{escape(text)}</div>'
    except Exception as exc:  # show the error on the page: handy while learning
        answer = f'<div class="answer error">Error: {escape(type(exc).__name__)}: {escape(str(exc))}</div>'

    return PAGE.format(name=escape(NAME), question=escape(question), answer=answer)


if __name__ == "__main__":
    app.run(debug=True, port=8000)
