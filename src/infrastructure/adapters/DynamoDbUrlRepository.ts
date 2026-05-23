import { DynamoDBClient } from "@aws-sdk/client-dynamodb";
import { DynamoDBDocumentClient, PutCommand } from "@aws-sdk/lib-dynamodb";
import { IUrlRepository, UrlModel } from "../../domain/models/UrlModel";

export class DynamoDbUrlRepository implements IUrlRepository {
    private docClient: DynamoDBDocumentClient;
    private tableName: string;

    constructor() {
        const client = new DynamoDBClient({ region: process.env.AWS_REGION || "us-east-1" });
        this.docClient = DynamoDBDocumentClient.from(client);
        this.tableName = process.env.TABLE_NAME || "UrlsTable";
    }

    async save(url: UrlModel): Promise<void> {
        const command = new PutCommand({
            TableName: this.tableName,
            Item: url
        });
        await this.docClient.send(command);
    }
}