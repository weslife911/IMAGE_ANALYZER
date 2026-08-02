import { Injectable } from '@nestjs/common';
import { CreateImageDto } from './dto/create-image.dto';
import { InjectRepository } from '@nestjs/typeorm';
import { Image } from './entities/image.entity';
import { Repository } from 'typeorm';
import { GoogleGenAI } from '@google/genai';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class ImageService {

    constructor(
        @InjectRepository(Image)
        private imageRepository: Repository<Image>,
        private readonly configService: ConfigService
    ) { }

    async addImageUrl(imageDto: CreateImageDto) {
        const image = this.imageRepository.create(imageDto);
        const savedImage = await this.imageRepository.save(image);
        return {
            success: true,
            message: "Image added successfully"
        }
    }

    async getImageUrls() {
        const images = await this.imageRepository.find();
        return {
            success: true,
            images
        }
    }

    async extractObjectsFromAllImages() {
        const imagesFromDb = await this.imageRepository.find();

        const ai = new GoogleGenAI({ apiKey: this.configService.get<string>("GEMINI_API_KEY") });

        const contents = [
            `You are an advanced computer vision asset analyzer. Analyze all ${imagesFromDb.length} provided media items sequentially.`,
            `For each item, list every single visible object, item, or entity present. Note that some might be images and one might be a video asset.`,
            `Return your response as a structured JSON object where keys correspond to the asset ID (e.g., "id_1", "id_2", etc.), and values are arrays containing the identified objects/entities with brief descriptive tags.`,
        ];

        for (const img of imagesFromDb) {
            contents.push(`--- Asset ID: ${img.id} ---`);

            const url = img.imageUrl;

            if (url.endsWith('.mp4')) {
                contents.push({
                    fileData: {
                        fileUri: url,
                        mimeType: 'video/mp4',
                    },
                } as any);
            } else {
                contents.push(url);
            }
        }

        const response = await ai.models.generateContent({
            model: 'gemini-3.6-flash',
            contents: contents,
            config: {
                responseMimeType: 'application/json',
            },
        });

        return JSON.parse(response.text || '{}');
    }

    async extractObjectsFromSingleAsset(id: number) {
        const img = await this.imageRepository.findOne({ where: { id } });
        if (!img) {
            throw new Error(`Asset with ID ${id} not found`);
        }

        const ai = new GoogleGenAI({ apiKey: this.configService.get<string>("GEMINI_API_KEY") });

        const url = img.imageUrl;
        const mediaPart = url.endsWith('.mp4')
            ? { fileData: { fileUri: url, mimeType: 'video/mp4' } }
            : url;

        const response = await ai.models.generateContent({
            model: 'gemini-3.6-flash',
            contents: [
                `Analyze this single media asset. List every single visible object, item, or entity present.`,
                `Return your response as a structured JSON object containing an array under the key "objects".`,
                mediaPart,
            ],
            config: {
                responseMimeType: 'application/json',
            },
        });

        return JSON.parse(response.text || '{}');
    }

}
