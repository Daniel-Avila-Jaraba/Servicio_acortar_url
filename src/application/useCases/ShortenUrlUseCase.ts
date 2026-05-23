import { nanoid } from 'nanoid';
import { IUrlRepository } from '../../domain/models/UrlModel';

export class ShortenUrlUseCase {
    constructor(private readonly urlRepository: IUrlRepository) {}

    async execute(longUrl: string): Promise<string> {
        // Generamos un ID corto de 6 caracteres
        const shortId = nanoid(6); 
        
        const newUrl = {
            id: shortId,
            longUrl: longUrl,
            createdAt: new Date().toISOString()
        };

        // Guardamos en DynamoDB
        await this.urlRepository.save(newUrl);

        // Construimos la URL acortada final
        const domain = process.env.DOMAIN || "https://miweb.com";
        return `${domain}/${shortId}`;
    }
}