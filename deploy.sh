#!/usr/bin/env bash
# Run in AWS CloudShell:  bash deploy.sh
set -euo pipefail
export AWS_DEFAULT_REGION=ap-south-1 AWS_PAGER=""
NAME=serverless-api
ROLE=serverless-api-role
mkdir -p ~/$NAME && cd ~/$NAME

cat > lambda_function.py <<'PY'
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
PY
zip -q -r function.zip lambda_function.py

echo "1/3 Creating role..."
if ! aws iam get-role --role-name $ROLE >/dev/null 2>&1; then
  aws iam create-role --role-name $ROLE --assume-role-policy-document \
    '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"lambda.amazonaws.com"},"Action":"sts:AssumeRole"}]}' >/dev/null
fi
aws iam attach-role-policy --role-name $ROLE \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
ROLE_ARN=$(aws iam get-role --role-name $ROLE --query Role.Arn --output text)
sleep 15

echo "2/3 Creating Lambda function..."
if aws lambda get-function --function-name $NAME >/dev/null 2>&1; then
  aws lambda update-function-code --function-name $NAME --zip-file fileb://function.zip >/dev/null
else
  aws lambda create-function --function-name $NAME --runtime python3.13 \
    --handler lambda_function.lambda_handler --role "$ROLE_ARN" \
    --zip-file fileb://function.zip >/dev/null
fi
aws lambda wait function-active-v2 --function-name $NAME
FN_ARN=$(aws lambda get-function --function-name $NAME --query Configuration.FunctionArn --output text)

echo "3/3 Creating API..."
API_ID=$(aws apigatewayv2 get-apis --query "Items[?Name=='$NAME-http'].ApiId | [0]" --output text)
if [ "$API_ID" = "None" ]; then
  API_ID=$(aws apigatewayv2 create-api --name $NAME-http --protocol-type HTTP \
    --cors-configuration '{"AllowOrigins":["*"],"AllowMethods":["GET","POST"],"AllowHeaders":["content-type"]}' \
    --query ApiId --output text)
  INT_ID=$(aws apigatewayv2 create-integration --api-id $API_ID --integration-type AWS_PROXY \
    --integration-uri "$FN_ARN" --payload-format-version 2.0 --query IntegrationId --output text)
  for ROUTE in "GET /hello" "POST /wordcount"; do
    aws apigatewayv2 create-route --api-id $API_ID --route-key "$ROUTE" --target integrations/$INT_ID >/dev/null
  done
  aws apigatewayv2 create-stage --api-id $API_ID --stage-name '$default' --auto-deploy \
    --default-route-settings ThrottlingRateLimit=5,ThrottlingBurstLimit=10 >/dev/null
  ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
  aws lambda add-permission --function-name $NAME --statement-id apigw-$API_ID \
    --action lambda:InvokeFunction --principal apigateway.amazonaws.com \
    --source-arn "arn:aws:execute-api:ap-south-1:$ACCOUNT:$API_ID/*/*" >/dev/null
fi

URL=https://$API_ID.execute-api.ap-south-1.amazonaws.com
sleep 5
echo "Test:"; curl -s "$URL/hello?name=Test"; echo
echo "YOUR INVOKE URL: $URL"
