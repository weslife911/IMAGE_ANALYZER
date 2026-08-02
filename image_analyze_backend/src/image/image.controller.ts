import { Body, Controller, Get, Param, Post } from '@nestjs/common';
import { ImageService } from './image.service';
import { CreateImageDto } from './dto/create-image.dto';

@Controller('images')
export class ImageController {
  constructor(private readonly imageService: ImageService) { }

  @Post()
  async addImageUrl(@Body() imageDto: CreateImageDto) {
    return await this.imageService.addImageUrl(imageDto);
  }

  @Get()
  async getImageUrls() {
    return await this.imageService.getImageUrls();
  }

  @Get("/analyze")
  async extractObjectsFromAllImages() {
    return await this.imageService.extractObjectsFromAllImages();
  }

  @Get(':id/analyze')
  async analyzeSingleImage(@Param('id') id: string) {
    return await this.imageService.extractObjectsFromSingleAsset(Number(id));
  }

}
