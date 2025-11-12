import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { GpsData } from './entities/gps-data.entity';
import { CreateGpsDataDto } from './dto/create-gps-data.dto';

@Injectable()
export class GpsDataService {
  constructor(
    @InjectRepository(GpsData)
    private gpsDataRepository: Repository<GpsData>,
  ) {}

  async create(createGpsDataDto: CreateGpsDataDto): Promise<GpsData> {
    const now = new Date();
    
    const gpsData = this.gpsDataRepository.create({
      ...createGpsDataDto,
      fecha: now,
      hora: now.toTimeString().split(' ')[0], // HH:MM:SS
    });

    return await this.gpsDataRepository.save(gpsData);
  }

  async findAll(limit: number = 100): Promise<GpsData[]> {
    return await this.gpsDataRepository.find({
      order: { fechaRegistro: 'DESC' },
      take: limit,
    });
  }

  async findOne(id: number): Promise<GpsData> {
    const gpsData = await this.gpsDataRepository.findOne({ where: { id } });
    
    if (!gpsData) {
      throw new NotFoundException(`Datos GPS con ID ${id} no encontrados`);
    }
    
    return gpsData;
  }

  async findByDevice(deviceId: string, limit: number = 100): Promise<GpsData[]> {
    return await this.gpsDataRepository.find({
      where: { deviceId },
      order: { fechaRegistro: 'DESC' },
      take: limit,
    });
  }

  async getStatistics() {
    const total = await this.gpsDataRepository.count();
    
    const avgSpeed = await this.gpsDataRepository
      .createQueryBuilder('gps')
      .select('AVG(gps.velocidad)', 'avgSpeed')
      .getRawOne();

    const avgSignal = await this.gpsDataRepository
      .createQueryBuilder('gps')
      .select('AVG(gps.nivelSenal)', 'avgSignal')
      .getRawOne();

    return {
      totalRegistros: total,
      velocidadPromedio: parseFloat(avgSpeed?.avgSpeed || '0').toFixed(2),
      senalPromedio: parseFloat(avgSignal?.avgSignal || '0').toFixed(2),
    };
  }
}

