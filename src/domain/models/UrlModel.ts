export interface UrlModel {
    id: string;          // El código corto (ej. 12345)
    longUrl: string;     // La URL original
    createdAt: string;
}

export interface IUrlRepository {
    save(url: UrlModel): Promise<void>;
}