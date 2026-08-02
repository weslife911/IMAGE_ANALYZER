import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { ImageModule } from './image/image.module';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Image } from './image/entities/image.entity';
import "pg";

@Module({
  imports: [ImageModule, ConfigModule.forRoot({
    isGlobal: true
  }), TypeOrmModule.forRootAsync({
    imports: [ConfigModule],
    inject: [ConfigService],
    useFactory: (configService: ConfigService) => ({
      type: "postgres",
      url: configService.get<string>("DB_URL"),
      entities: [Image]
    })
  })],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule { }
