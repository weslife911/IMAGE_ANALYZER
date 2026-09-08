import { Module } from '@nestjs/common';
import { ImageService } from './image.service';
import { ImageController } from './image.controller';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Image } from './entities/image.entity';
import { BullModule } from '@nestjs/bullmq';
import { BULL_IMAGE } from 'src/constants';
import { ImageProcessor } from './image.processor';

@Module({
  imports: [TypeOrmModule.forFeature([Image]), BullModule.registerQueue({
    name: BULL_IMAGE
  })],
  controllers: [ImageController],
  providers: [ImageService, ImageProcessor],

})
export class ImageModule { }
