# Setup steps
Use one region throughout, e.g. Asia Pacific (Mumbai) ap-south-1.

## 1. Lambda function
1. AWS Console > Lambda > Create function > Author from scratch.
2. Name: `serverless-api`. Runtime: latest Python 3. Keep the default execution role. Create.
3. In the Code tab, replace everything in `lambda_function.py` with the file from this repo. Click Deploy.
4. Test tab > new event > paste `test-event.json` > Test. Expect statusCode 200.

## 2. API Gateway
1. API Gateway > Create API > HTTP API > Build.
2. Add integration: Lambda > `serverless-api`. API name: `serverless-api-http`.
3. Routes: `GET /hello` and `POST /wordcount`, both pointing to the function.
4. Keep the `$default` stage with auto-deploy on. Create.
5. Copy the Invoke URL.

## 3. CORS (needed for the website)
API > CORS > Configure:
- Access-Control-Allow-Origin: `*` (click Add)
- Access-Control-Allow-Methods: `GET`, `POST`
- Access-Control-Allow-Headers: `content-type` (click Add)
Save. After deploying the site you can replace `*` with `https://YOUR-USERNAME.github.io`.

Also set a low throttling limit on the `$default` stage (for example rate 5, burst 10), since the URL is public.

## 4. Test the API
Open `INVOKE_URL/hello?name=Test` in a browser, then (in AWS CloudShell or a Linux/Mac terminal):

    curl -X POST INVOKE_URL/wordcount -H "Content-Type: application/json" -d '{"text":"hello serverless world"}'

## 5. GitHub repo and live website
1. Put your Invoke URL into `API_URL` in `index.html`.
2. Create a public repo `aws-serverless-api` and upload all the files (Add file > Upload files).
3. Settings > Pages > Deploy from a branch > `main` / root > Save.
4. After a minute or two: `https://YOUR-USERNAME.github.io/aws-serverless-api/`

## 6. Screenshots to add
Lambda test success, API routes, the live site with a response. Hide your AWS account ID.

## After grading
Delete the API and the Lambda function (the live site stops working then). Check Billing for unexpected charges.
