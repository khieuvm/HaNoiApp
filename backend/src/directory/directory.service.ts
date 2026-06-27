import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateDirectoryItemDto } from './dto/create-directory-item.dto';
import { ContentStatus } from '@prisma/client';

@Injectable()
export class DirectoryService {
  constructor(private prisma: PrismaService) {}

  async findCategories() {
    const categories = await this.prisma.category.findMany({
      where: { parentId: null, children: { some: {} } },
      include: { children: { orderBy: { name: 'asc' } } },
      orderBy: { name: 'asc' },
    });
    return categories;
  }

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

    // If categoryId is a parent, include all its children
    // Supports comma-separated IDs for multi-select subcategories
    let categoryFilter: any = undefined;
    if (categoryId) {
      const ids = categoryId.split(',').map(id => id.trim()).filter(Boolean);
      if (ids.length > 1) {
        // Multiple subcategories selected
        categoryFilter = { categoryId: { in: ids } };
      } else {
        const singleId = ids[0];
        const cat = await this.prisma.category.findUnique({
          where: { id: singleId },
          include: { children: true },
        });
        if (cat && cat.children.length > 0) {
          categoryFilter = { categoryId: { in: [singleId, ...cat.children.map(c => c.id)] } };
        } else {
          categoryFilter = { categoryId: singleId };
        }
      }
    }

    const where = {
      ...(statusFilter && { status: statusFilter }),
      ...categoryFilter,
    };

    // Build unaccented search filter using raw SQL
    let searchIds: string[] | null = null;
    if (search) {
      const term = `%${search}%`;
      const results: any[] = await this.prisma.$queryRawUnsafe(
        `SELECT id FROM directory_items
         WHERE unaccent(COALESCE(name,'')) ILIKE unaccent($1)
            OR unaccent(COALESCE("nameVi",'')) ILIKE unaccent($1)
            OR unaccent(COALESCE(address,'')) ILIKE unaccent($1)`,
        term,
      );
      searchIds = results.map(r => r.id);
      if (searchIds.length === 0) {
        return { data: [], total: 0, page, limit, totalPages: 0 };
      }
    }

    const finalWhere = {
      ...where,
      ...(searchIds && { id: { in: searchIds } }),
    };

    const [data, total] = await Promise.all([
      this.prisma.directoryItem.findMany({
        where: finalWhere,
        include: { category: true },
        orderBy: { name: 'asc' },
        skip,
        take: limit,
      }),
      this.prisma.directoryItem.count({ where: finalWhere }),
    ]);

    return { data, total, page, limit, totalPages: Math.ceil(total / limit) };
  }

  async findFeatured(timeOfDay: string = 'day', limit = 6) {
    // Parent category slugs relevant for tourism
    // Daytime: food, sightseeing, shopping, tours
    // Night: bars, clubs, karaoke, night tours
    const nightSlugs = ['bar', 'club', 'karaoke', 'theater'];
    const daySlugs = [
      'coffee-shop', 'restaurant', 'street-food', 'bakery', 'bubble-tea',
      'museum', 'park', 'cinema', 'theater',
      'shopping-mall', 'market',
      'day-tour', 'cycling-tour', 'food-tour',
    ];
    const eveningSlugs = [
      'restaurant', 'bar', 'club', 'karaoke', 'theater', 'cinema',
      'coffee-shop', 'bubble-tea',
      'day-tour', 'food-tour',
    ];

    let slugs: string[];
    if (timeOfDay === 'night') {
      slugs = nightSlugs;
    } else if (timeOfDay === 'evening') {
      slugs = eveningSlugs;
    } else {
      slugs = daySlugs;
    }

    // Get matching subcategory IDs
    const cats = await this.prisma.category.findMany({
      where: { slug: { in: slugs } },
      select: { id: true },
    });
    const catIds = cats.map(c => c.id);
    if (catIds.length === 0) return [];

    // Get random published items from those categories
    const items = await this.prisma.directoryItem.findMany({
      where: {
        categoryId: { in: catIds },
        status: ContentStatus.PUBLISHED,
      },
      include: { category: true },
      orderBy: { rating: 'desc' },
    });

    // Shuffle and take limit
    for (let i = items.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [items[i], items[j]] = [items[j], items[i]];
    }
    return items.slice(0, limit);
  }

  async findOne(id: string) {
    return this.prisma.directoryItem.findUniqueOrThrow({
      where: { id },
      include: { category: true },
    });
  }

  async findSimilar(id: string, limit = 5) {
    const item = await this.prisma.directoryItem.findUniqueOrThrow({ where: { id } });
    if (!item.categoryId) return [];
    return this.prisma.directoryItem.findMany({
      where: {
        categoryId: item.categoryId,
        id: { not: id },
        status: ContentStatus.PUBLISHED,
      },
      include: { category: true },
      take: limit,
      orderBy: { rating: 'desc' },
    });
  }

  async create(dto: CreateDirectoryItemDto) {
    return this.prisma.directoryItem.create({
      data: { ...dto, status: ContentStatus.PENDING },
    });
  }

  async updateStatus(id: string, status: ContentStatus) {
    return this.prisma.directoryItem.update({ where: { id }, data: { status } });
  }

  async remove(id: string) {
    return this.prisma.directoryItem.delete({ where: { id } });
  }
}
