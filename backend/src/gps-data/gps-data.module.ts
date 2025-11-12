import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { GpsDataController } from './gps-data.controller';
import { GpsDataService } from './gps-data.service';
import { GpsData } from './entities/gps-data.entity';

@Module({
  imports: [TypeOrmModule.forFeature([GpsData])],
  controllers: [GpsDataController],
  providers: [GpsDataService],
})
export class GpsDataModule {}

