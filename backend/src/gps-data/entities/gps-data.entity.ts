import { Entity, Column, PrimaryGeneratedColumn, CreateDateColumn } from 'typeorm';

@Entity('gps_data')
export class GpsData {
  @PrimaryGeneratedColumn()
  id: number;

  @Column('decimal', { precision: 10, scale: 8 })
  latitud: number;

  @Column('decimal', { precision: 11, scale: 8 })
  longitud: number;

  @Column('decimal', { precision: 5, scale: 2, nullable: true })
  velocidad: number;

  @Column('int', { nullable: true })
  nivelSenal: number;

  @Column({ type: 'timestamp', default: () => 'CURRENT_TIMESTAMP' })
  fecha: Date;

  @Column({ type: 'time', nullable: true })
  hora: string;

  @CreateDateColumn()
  fechaRegistro: Date;

  @Column({ type: 'varchar', length: 100, nullable: true })
  deviceId: string;
}

