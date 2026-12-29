# Learning notes

## Serverless computing
You write code and the provider runs the servers: provisioning, patching and scaling. You pay mainly for use. Servers still exist; you just don't manage them.
Good for APIs, event processing and uneven traffic. Less suited to long-running jobs.

## AWS Lambda
- **Function:** your code. **Handler:** the entry point, `lambda_handler(event, context)`.
- **Trigger:** what invokes it (API Gateway, S3 upload, schedule).
- **event:** input data. **context:** details about the invocation.
- **Execution role:** IAM permissions the function has.
- **Limits:** up to 15 minutes per run; memory from 128 MB to 10,240 MB.
- **Cold start:** extra delay when a new execution environment is created.
- **Logs:** sent to CloudWatch.

## API Gateway
The public front door for your API. It receives HTTP requests and passes them to Lambda.
- **Route:** method plus path, e.g. `GET /hello`.
- **Integration:** the backend a route calls.
- **Stage:** a deployed version of the API.
- **CORS:** browser rule that must allow your website's origin to call the API.
- **HTTP API vs REST API:** HTTP API is simpler and cheaper; REST API has more features such as API keys and usage plans.
