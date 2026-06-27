import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { PrismaModule } from './prisma/prisma.module';
import { AuthModule } from './auth/auth.module';
import { EventsModule } from './events/events.module';
import { OffersModule } from './offers/offers.module';
import { DirectoryModule } from './directory/directory.module';
import { SavedModule } from './saved/saved.module';
import { AdminModule } from './admin/admin.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    PrismaModule,
    AuthModule,
    EventsModule,
    OffersModule,
    DirectoryModule,
    SavedModule,
    AdminModule,
  ],
})
export class AppModule {}
