import { Controller, Get } from '@nestjs/common';
import { DatabaseService } from './database.service';

@Controller()
export class AppController {
  constructor(private readonly database: DatabaseService) {}

  @Get()
  getStatus() {
    return {
      name: 'ZANORA',
      service: 'ZANORA API',
      status: 'online',
      version: '1.0.0',
      message: 'Welcome to ZANORA',
    };
  }

  @Get('health')
  async getHealth() {
    try {
      const database = await this.database.checkConnection();
      return {
        status: 'healthy',
        service: 'zanora-server',
        database,
        timestamp: new Date().toISOString(),
      };
    } catch (error) {
      return {
        status: 'degraded',
        service: 'zanora-server',
        database: {
          connected: false,
          error: error instanceof Error ? error.message : 'Database connection failed',
        },
        timestamp: new Date().toISOString(),
      };
    }
  }
}
