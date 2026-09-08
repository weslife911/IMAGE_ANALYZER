import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { ImageModule } from './image/image.module';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Image } from './image/entities/image.entity';
import { BullModule } from '@nestjs/bullmq';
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
      entities: [Image],
      synchronize: true
    })
  }), BullModule.forRootAsync({
    imports: [ConfigModule],
    inject: [ConfigService],
    useFactory: (configService: ConfigService) => ({
      connection: {
        host: configService.get<string>("REDIS_HOST"),
        port: configService.get<number>("REDIS_PORT")
      },
      defaultJobOptions: {
        attempts: 3,
        removeOnComplete: 1000,
        removeOnFail: 3000,
        backoff: 2000
      }
    })
  }), ImageModule],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule { }
