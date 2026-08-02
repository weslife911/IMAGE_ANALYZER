import { Injectable } from '@nestjs/common';
import { CreateImageDto } from './dto/create-image.dto';
import { InjectRepository } from '@nestjs/typeorm';
import { Image } from './entities/image.entity';
import { Repository } from 'typeorm';

@Injectable()
export class ImageService {

    constructor(
        @InjectRepository(Image)
        private imageRepository: Repository<Image>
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
}
