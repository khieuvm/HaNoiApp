import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateEventDto } from './dto/create-event.dto';
import { ContentStatus } from '@prisma/client';

@Injectable()
export class EventsService {
  constructor(private prisma: PrismaService) {}

  async findAll(query: {
    status?: string;
    categoryId?: string;
    search?: string;
    date?: string;
    page?: number;
    limit?: number;
  }) {
    const { status, categoryId, search, date } = query;
    const page = Number(query.page) || 1;
    const limit = Number(query.limit) || 20;
    const skip = (page - 1) * limit;

    const statusFilter = status === 'ALL'
      ? undefined
      : Object.values(ContentStatus).includes(status as ContentStatus)
        ? (status as ContentStatus)
        : ContentStatus.PUBLISHED;

    // Date filter: find events that span the given date
    let dateFilter: any = undefined;
    if (date) {
      const dayStart = new Date(date + 'T00:00:00.000Z');
      const dayEnd = new Date(date + 'T23:59:59.999Z');
      dateFilter = {
        startDate: { lte: dayEnd },
        OR: [
          { endDate: { gte: dayStart } },
          { endDate: null, startDate: { gte: dayStart } },
        ],
      };
    }

    const where = {
      ...(statusFilter && { status: statusFilter }),
      ...(categoryId && { categoryId }),
      ...dateFilter,
      ...(search && {
        OR: [
          { title: { contains: search, mode: 'insensitive' as const } },
          { titleVi: { contains: search, mode: 'insensitive' as const } },
          { location: { contains: search, mode: 'insensitive' as const } },
        ],
      }),
    };

    const [data, total] = await Promise.all([
      this.prisma.event.findMany({
        where,
        include: { category: true },
        orderBy: { startDate: 'asc' },
        skip,
        take: limit,
      }),
      this.prisma.event.count({ where }),
    ]);

    return { data, total, page, limit, totalPages: Math.ceil(total / limit) };
  }

  async findOne(id: string) {
    return this.prisma.event.findUniqueOrThrow({
      where: { id },
      include: { category: true },
    });
  }

  async create(dto: CreateEventDto) {
    return this.prisma.event.create({
      data: {
        ...dto,
        startDate: new Date(dto.startDate),
        endDate: dto.endDate ? new Date(dto.endDate) : undefined,
        status: ContentStatus.PENDING,
      },
    });
  }

  async updateStatus(id: string, status: ContentStatus) {
    return this.prisma.event.update({ where: { id }, data: { status } });
  }

  async remove(id: string) {
    return this.prisma.event.delete({ where: { id } });
  }
}
