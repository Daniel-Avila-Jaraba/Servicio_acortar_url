provider "aws" {
  region = "us-east-1"
}

# --- DYNAMODB ---
resource "aws_dynamodb_table" "urls_table" {
  name         = "UrlsTable"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}

# --- ROL Y PERMISOS PARA LA LAMBDA ---
resource "aws_iam_role" "lambda_role" {
  name = "modulo1_shortener_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Permiso específico para escribir en DynamoDB
resource "aws_iam_role_policy" "dynamodb_policy" {
  name = "dynamodb_write_policy"
  role = aws_iam_role.lambda_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "dynamodb:PutItem"
      ]
      Resource = aws_dynamodb_table.urls_table.arn
    }]
  })
}

# --- LAMBDA FUNCTION ---
resource "aws_lambda_function" "shortener_lambda" {
  function_name    = "modulo1-shorten-url"
  role             = aws_iam_role.lambda_role.arn
  handler          = "index.handler"
  runtime          = "nodejs20.x"
  filename         = "deploy.zip"
  source_code_hash = filebase64sha256("deploy.zip")
  timeout          = 10

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.urls_table.name
      DOMAIN     = "https://miweb.com"
    }
  }
}

# --- API GATEWAY ---
resource "aws_apigatewayv2_api" "api" {
  name          = "shortener-api"
  protocol_type = "HTTP"
  cors_configuration {
    allow_origins = ["*"] # En producción se pondría la URL exacta de CloudFront
    allow_methods = ["POST", "OPTIONS"]
    allow_headers = ["Content-Type"]
    max_age       = 300
  }
}

resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id           = aws_apigatewayv2_api.api.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.shortener_lambda.invoke_arn
}

# RUTA CORRECTA: POST /shorten
resource "aws_apigatewayv2_route" "route" {
  api_id    = aws_apigatewayv2_api.api.id
  route_key = "POST /shorten"
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.api.id
  name        = "$default"
  auto_deploy = true
}

resource "aws_lambda_permission" "api_gw" {
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.shortener_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.api.execution_arn}/*/*"
}

# --- URL DE SALIDA ---
output "api_endpoint" {
  value       = "${aws_apigatewayv2_api.api.api_endpoint}/shorten"
  description = "Pega esta URL en Postman (POST) con el body: { \"url\": \"https://youtube.com/...\" }"
}