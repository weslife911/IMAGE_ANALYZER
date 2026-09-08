import { Injectable } from '@nestjs/common';
import { CreateImageDto } from './dto/create-image.dto';
import { InjectRepository } from '@nestjs/typeorm';
import { Image } from './entities/image.entity';
import { Repository } from 'typeorm';
import { GoogleGenAI } from '@google/genai';
import { ConfigService } from '@nestjs/config';
import { InjectQueue } from '@nestjs/bullmq';
import { Queue } from 'bullmq';
import { BULL_IMAGE } from 'src/constants';

@Injectable()
export class ImageService {

    constructor(
        @InjectRepository(Image)
        private imageRepository: Repository<Image>,
        private readonly configService: ConfigService,
        @InjectQueue(BULL_IMAGE)
        private readonly imageQueue: Queue
    ) { }

    async addImageUrl(imageDto: CreateImageDto) {
        const image = this.imageRepository.create(imageDto);
        await this.imageRepository.save(image);
        return {
            success: true,
            message: "Image added successfully"
        };
    }

    async getImageUrls() {
        const images = await this.imageRepository.find();
        return {
            success: true,
            images
        };
    }

    async extractObjectsFromAllImages() {
        const imagesFromDb = await this.imageRepository.find();

        const jobs = imagesFromDb.map((image) => ({
            name: "extract-single",
            data: {
                id: image.id
            }
        }));

        await this.imageQueue.addBulk(jobs);

        return {
            success: true,
            message: `Queued ${imagesFromDb.length} images for sequential background processing.`,
        };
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