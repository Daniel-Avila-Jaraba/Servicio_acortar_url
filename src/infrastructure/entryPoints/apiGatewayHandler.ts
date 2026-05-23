import { APIGatewayProxyEvent, APIGatewayProxyResult } from 'aws-lambda';
import { DynamoDbUrlRepository } from '../adapters/DynamoDbUrlRepository';
import { ShortenUrlUseCase } from '../../application/useCases/ShortenUrlUseCase';

const repository = new DynamoDbUrlRepository();
const useCase = new ShortenUrlUseCase(repository);

export const handler = async (event: APIGatewayProxyEvent): Promise<APIGatewayProxyResult> => {
    try {
        if (!event.body) {
            return { statusCode: 400, body: JSON.stringify({ error: "Body es requerido" }) };
        }

        const body = typeof event.body === 'string' ? JSON.parse(event.body) : event.body;
        
        if (!body.url) {
            return { statusCode: 400, body: JSON.stringify({ error: "El campo 'url' es requerido" }) };
        }

        const shortUrl = await useCase.execute(body.url);

        return {
            statusCode: 201,
            headers: {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*',
                'Access-Control-Allow-Methods': 'POST, OPTIONS'
            },
            body: JSON.stringify({
                originalUrl: body.url,
                shortUrl: shortUrl
            })
        };
    } catch (error) {
        console.error("Error acortando URL:", error);
        return {
            statusCode: 500,
            body: JSON.stringify({ error: "Error interno del servidor" })
        };
    }
};