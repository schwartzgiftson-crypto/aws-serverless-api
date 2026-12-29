import base64
import json
from datetime import datetime, timezone


def respond(status, body):
    return {
        "statusCode": status,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(body),
    }


def lambda_handler(event, context):
    """Handles GET /hello and POST /wordcount from an API Gateway HTTP API."""
    route = event.get("routeKey")

    if route == "GET /hello":
        params = event.get("queryStringParameters") or {}
        name = (params.get("name") or "").strip()[:50] or "World"
        return respond(200, {
            "message": f"Hello, {name}!",
            "time_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        })

    if route == "POST /wordcount":
        try:
            raw = event.get("body") or "{}"
            if event.get("isBase64Encoded"):
                raw = base64.b64decode(raw).decode("utf-8")
            text = json.loads(raw)["text"]
            if not isinstance(text, str):
                raise ValueError
        except (ValueError, KeyError, TypeError):
            return respond(400, {"error": 'Send JSON like {"text": "your words"}'})
        return respond(200, {"words": len(text.split()), "characters": len(text)})

    return respond(404, {"error": "Route not found"})
