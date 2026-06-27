import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateOfferDto } from './dto/create-offer.dto';
import { ContentStatus } from '@prisma/client';

@Injectable()
export class OffersService {
  constructor(private prisma: PrismaService) {}

  async findAll(query: { status?: string; categoryId?: string; search?: string; page?: number; limit?: number }) {
    const { status, categoryId, search } = query;
    const page = Number(query.page) || 1;
    const limit = Number(query.limit) || 20;
    const skip = (page - 1) * limit;

    const statusFilter = status === 'ALL'
      ? undefined
      : Object.values(ContentStatus).includes(status as ContentStatus)
        ? (status as ContentStatus)
        : ContentStatus.PUBLISHED;

    const where = {
      ...(statusFilter && { status: statusFilter }),
      ...(categoryId && { categoryId }),
      ...(search && {
        OR: [
          { title: { contains: search, mode: 'insensitive' as const } },
          { titleVi: { contains: search, mode: 'insensitive' as const } },
          { merchant: { contains: search, mode: 'insensitive' as const } },
        ],
      }),
    };

    const [data, total] = await Promise.all([
      this.prisma.offer.findMany({
        where,
        include: { category: true },
        orderBy: { createdAt: 'desc' },
        skip,
        take: limit,
      }),
      this.prisma.offer.count({ where }),
    ]);

    return { data, total, page, limit, totalPages: Math.ceil(total / limit) };
  }

  async findOne(id: string) {
    return this.prisma.offer.findUniqueOrThrow({
      where: { id },
      include: { category: true },
    });
  }

  async create(dto: CreateOfferDto) {
    return this.prisma.offer.create({
      data: {
        ...dto,
        validFrom: dto.validFrom ? new Date(dto.validFrom) : undefined,
        validTo: dto.validTo ? new Date(dto.validTo) : undefined,
        status: ContentStatus.PENDING,
      },
    });
  }

  async updateStatus(id: string, status: ContentStatus) {
    return this.prisma.offer.update({ where: { id }, data: { status } });
  }

  async remove(id: string) {
    return this.prisma.offer.delete({ where: { id } });
  }
}
