import { Controller, Get, Post, Body, Param, Query } from '@nestjs/common';
import { GpsDataService } from './gps-data.service';
import { CreateGpsDataDto } from './dto/create-gps-data.dto';

@Controller('gps-data')
export class GpsDataController {
  constructor(private readonly gpsDataService: GpsDataService) {}

  @Post()
  async create(@Body() createGpsDataDto: CreateGpsDataDto) {
    const data = await this.gpsDataService.create(createGpsDataDto);
    return {
      success: true,
      message: 'Datos GPS registrados exitosamente',
      data,
    };
  }

  @Get()
  async findAll(@Query('limit') limit?: string) {
    const limitNum = limit ? parseInt(limit) : 100;
    const data = await this.gpsDataService.findAll(limitNum);
    return {
      success: true,
      count: data.length,
      data,
    };
  }

  @Get('statistics')
  async getStatistics() {
    const stats = await this.gpsDataService.getStatistics();
    return {
      success: true,
      data: stats,
    };
  }

  @Get('device/:deviceId')
  async findByDevice(
    @Param('deviceId') deviceId: string,
    @Query('limit') limit?: string,
  ) {
    const limitNum = limit ? parseInt(limit) : 100;
    const data = await this.gpsDataService.findByDevice(deviceId, limitNum);
    return {
      success: true,
      count: data.length,
      data,
    };
  }

  @Get(':id')
  async findOne(@Param('id') id: string) {
    const data = await this.gpsDataService.findOne(+id);
    return {
      success: true,
      data,
    };
  }
}

