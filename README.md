# AWS Serverless API

A small serverless API built with AWS Lambda (Python) and Amazon API Gateway, with a web page to try it.

**Status:** code complete, AWS deployment pending (account access issue).

## Architecture
Browser (GitHub Pages) -> API Gateway (HTTP API) -> AWS Lambda -> CloudWatch Logs

## Endpoints
| Method | Path | Input | Returns |
|---|---|---|---|
| GET | `/hello?name=Sam` | optional `name` | greeting and UTC time |
| POST | `/wordcount` | `{"text": "..."}` | word and character counts |

## Files
- `lambda_function.py`: function code
- `index.html`: web page
- `test-event.json`: Lambda console test event
- `SETUP.md`: deployment steps
- `deploy.sh`: CloudShell deployment script (not yet run on AWS)
- `NOTES.md`: learning notes


The website currently runs in demo mode (simulated in the browser); AWS deployment is pending.
