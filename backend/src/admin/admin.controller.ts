import { Controller, Get, Patch, Delete, Param, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard, Roles } from '../auth/guards/roles.guard';
import { PrismaService } from '../prisma/prisma.service';
import { ContentStatus, Role } from '@prisma/client';

@ApiTags('admin')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('ADMIN')
@Controller('admin')
export class AdminController {
  constructor(private prisma: PrismaService) {}

  @Get('stats')
  async getStats() {
    const [
      totalUsers,
      totalEvents,
      pendingEvents,
      publishedEvents,
      totalOffers,
      pendingOffers,
      publishedOffers,
      totalDirectory,
      pendingDirectory,
      publishedDirectory,
      aiEvents,
      aiOffers,
      aiDirectory,
    ] = await Promise.all([
      this.prisma.user.count(),
      this.prisma.event.count(),
      this.prisma.event.count({ where: { status: ContentStatus.PENDING } }),
      this.prisma.event.count({ where: { status: ContentStatus.PUBLISHED } }),
      this.prisma.offer.count(),
      this.prisma.offer.count({ where: { status: ContentStatus.PENDING } }),
      this.prisma.offer.count({ where: { status: ContentStatus.PUBLISHED } }),
      this.prisma.directoryItem.count(),
      this.prisma.directoryItem.count({ where: { status: ContentStatus.PENDING } }),
      this.prisma.directoryItem.count({ where: { status: ContentStatus.PUBLISHED } }),
      this.prisma.event.count({ where: { source: 'ai-collector' } }),
      this.prisma.offer.count({ where: { source: 'ai-collector' } }),
      this.prisma.directoryItem.count({ where: { source: 'ai-collector' } }),
    ]);

    const totalPending = pendingEvents + pendingOffers + pendingDirectory;
    const totalAiCollected = aiEvents + aiOffers + aiDirectory;

    return {
      totalUsers,
      totalPending,
      totalAiCollected,
      events: { total: totalEvents, pending: pendingEvents, published: publishedEvents },
      offers: { total: totalOffers, pending: pendingOffers, published: publishedOffers },
      directory: { total: totalDirectory, pending: pendingDirectory, published: publishedDirectory },
    };
  }

  // ── Users management ──

  @Get('users')
  async getUsers(
    @Query('page') page = '1',
    @Query('limit') limit = '20',
    @Query('search') search?: string,
    @Query('role') role?: string,
  ) {
    const p = Math.max(1, parseInt(page));
    const l = Math.min(50, Math.max(1, parseInt(limit)));
    const skip = (p - 1) * l;

    const where: Record<string, unknown> = {};
    if (role && Object.values(Role).includes(role as Role)) {
      where.role = role;
    }
    if (search) {
      where.OR = [
        { name: { contains: search, mode: 'insensitive' } },
        { email: { contains: search, mode: 'insensitive' } },
      ];
    }

    const [data, total] = await Promise.all([
      this.prisma.user.findMany({
        where,
        select: { id: true, email: true, name: true, role: true, createdAt: true },
        orderBy: { createdAt: 'desc' },
        skip,
        take: l,
      }),
      this.prisma.user.count({ where }),
    ]);

    return { data, total, page: p, limit: l, totalPages: Math.ceil(total / l) };
  }

  @Patch('users/:id/role')
  async updateUserRole(
    @Param('id') id: string,
    @Body('role') role: string,
  ) {
    if (!Object.values(Role).includes(role as Role)) {
      throw new Error('Invalid role');
    }
    return this.prisma.user.update({
      where: { id },
      data: { role: role as Role },
      select: { id: true, email: true, name: true, role: true },
    });
  }

  @Delete('users/:id')
  async deleteUser(@Param('id') id: string) {
    await this.prisma.user.delete({ where: { id } });
    return { deleted: true };
  }
}
