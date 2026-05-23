Servicio de acortamiento de URLs

Descripción

Este proyecto implementa una arquitectura serverless en AWS para un servicio de acortamiento de URLs utilizando:

AWS Lambda
Amazon DynamoDB
API Gateway HTTP API
IAM
Terraform

La infraestructura se despliega automáticamente mediante Terraform.

Arquitectura

El sistema funciona de la siguiente manera:

El cliente envía una petición POST /shorten al API Gateway.
API Gateway redirige la solicitud a una función AWS Lambda.
La Lambda procesa la URL y almacena la información en DynamoDB.
Se devuelve una URL acortada como respuesta.
Recursos creados
DynamoDB

Se crea una tabla llamada:

UrlsTable

Clave principal:

id (String)

Modo de facturación:

PAY_PER_REQUEST
IAM

Se configura un rol IAM para la función Lambda con:

Permisos básicos de ejecución (AWSLambdaBasicExecutionRole)
Permisos de escritura en DynamoDB (dynamodb:PutItem)
AWS Lambda

Función creada:

modulo1-shorten-url

Configuración:

Runtime: nodejs20.x
Handler: index.handler
Timeout: 10 segundos

Variables de entorno:

Variable	Descripción
TABLE_NAME	Nombre de la tabla DynamoDB
DOMAIN	Dominio base del servicio
API Gateway

Se crea un HTTP API llamado:

shortener-api

Ruta disponible:

POST /shorten

CORS habilitado para:

Métodos: POST, OPTIONS
Headers: Content-Type
Despliegue
Requisitos
Terraform instalado
AWS CLI configurado
Credenciales válidas de AWS
Inicializar Terraform
terraform init
Validar configuración
terraform validate
Desplegar infraestructura
terraform apply
Uso

Después del despliegue, Terraform mostrará una URL similar a:

https://xxxxx.execute-api.us-east-1.amazonaws.com/shorten

Realizar una petición POST:

{
  "url": "https://youtube.com/..."
}

Ejemplo usando curl:

curl -X POST https://xxxxx.execute-api.us-east-1.amazonaws.com/shorten \
-H "Content-Type: application/json" \
-d '{"url":"https://youtube.com/..."}'
Archivo principal

El archivo Terraform incluye:

Provider AWS
Tabla DynamoDB
Rol y políticas IAM
Función Lambda
API Gateway
Permisos de invocación
Output del endpoint
Tecnologías utilizadas
Terraform
AWS Lambda
Amazon DynamoDB
API Gateway
IAM
Node.js 20.x