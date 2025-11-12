import { IsNotEmpty, IsNumber, IsOptional, IsString, Min, Max } from 'class-validator';

export class CreateGpsDataDto {
  @IsNotEmpty({ message: 'La latitud es requerida' })
  @IsNumber({}, { message: 'La latitud debe ser un número' })
  @Min(-90, { message: 'La latitud debe estar entre -90 y 90' })
  @Max(90, { message: 'La latitud debe estar entre -90 y 90' })
  latitud: number;

  @IsNotEmpty({ message: 'La longitud es requerida' })
  @IsNumber({}, { message: 'La longitud debe ser un número' })
  @Min(-180, { message: 'La longitud debe estar entre -180 y 180' })
  @Max(180, { message: 'La longitud debe estar entre -180 y 180' })
  longitud: number;

  @IsOptional()
  @IsNumber({}, { message: 'La velocidad debe ser un número' })
  @Min(0, { message: 'La velocidad no puede ser negativa' })
  velocidad?: number;

  @IsOptional()
  @IsNumber({}, { message: 'El nivel de señal debe ser un número' })
  @Min(0, { message: 'El nivel de señal debe estar entre 0 y 100' })
  @Max(100, { message: 'El nivel de señal debe estar entre 0 y 100' })
  nivelSenal?: number;

  @IsOptional()
  @IsString({ message: 'El ID del dispositivo debe ser texto' })
  deviceId?: string;
}

