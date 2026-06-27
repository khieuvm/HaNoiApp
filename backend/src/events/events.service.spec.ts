import { Test, TestingModule } from '@nestjs/testing';
import { EventsService } from './events.service';
import { PrismaService } from '../prisma/prisma.service';
import { ContentStatus } from '@prisma/client';

const mockPrisma = {
  event: {
    findMany: jest.fn(),
    findUniqueOrThrow: jest.fn(),
    count: jest.fn(),
    create: jest.fn(),
    update: jest.fn(),
    delete: jest.fn(),
  },
};

describe('EventsService', () => {
  let service: EventsService;

  beforeEach(async () => {
    jest.clearAllMocks();

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        EventsService,
        { provide: PrismaService, useValue: mockPrisma },
      ],
    }).compile();

    service = module.get<EventsService>(EventsService);
    (service as any).prisma = mockPrisma;
  });

  describe('findAll', () => {
    it('should return paginated events', async () => {
      const mockEvents = [
        { id: '1', title: 'Event 1', status: 'PUBLISHED' },
        { id: '2', title: 'Event 2', status: 'PUBLISHED' },
      ];
      mockPrisma.event.findMany.mockResolvedValue(mockEvents);
      mockPrisma.event.count.mockResolvedValue(2);

      const result = await service.findAll({ page: 1, limit: 20 });

      expect(result.data).toHaveLength(2);
      expect(result.total).toBe(2);
      expect(result.page).toBe(1);
      expect(result.totalPages).toBe(1);
    });

    it('should filter by categoryId', async () => {
      mockPrisma.event.findMany.mockResolvedValue([]);
      mockPrisma.event.count.mockResolvedValue(0);

      await service.findAll({ categoryId: 'cat-1', page: 1, limit: 10 });

      expect(mockPrisma.event.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: expect.objectContaining({ categoryId: 'cat-1' }),
        }),
      );
    });

    it('should calculate correct pagination', async () => {
      mockPrisma.event.findMany.mockResolvedValue([]);
      mockPrisma.event.count.mockResolvedValue(45);

      const result = await service.findAll({ page: 2, limit: 20 });

      expect(result.totalPages).toBe(3);
      expect(mockPrisma.event.findMany).toHaveBeenCalledWith(
        expect.objectContaining({ skip: 20, take: 20 }),
      );
    });

    it('should filter by status when provided', async () => {
      mockPrisma.event.findMany.mockResolvedValue([]);
      mockPrisma.event.count.mockResolvedValue(0);

      await service.findAll({ status: 'PENDING', page: 1, limit: 20 });

      expect(mockPrisma.event.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: expect.objectContaining({ status: 'PENDING' }),
        }),
      );
    });

    it('should return all statuses when status is ALL', async () => {
      mockPrisma.event.findMany.mockResolvedValue([]);
      mockPrisma.event.count.mockResolvedValue(0);

      await service.findAll({ status: 'ALL', page: 1, limit: 20 });

      expect(mockPrisma.event.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: expect.not.objectContaining({ status: expect.anything() }),
        }),
      );
    });

    it('should default to PUBLISHED when no status', async () => {
      mockPrisma.event.findMany.mockResolvedValue([]);
      mockPrisma.event.count.mockResolvedValue(0);

      await service.findAll({ page: 1, limit: 20 });

      expect(mockPrisma.event.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: expect.objectContaining({ status: 'PUBLISHED' }),
        }),
      );
    });
  });

  describe('findOne', () => {
    it('should return single event with category', async () => {
      const mockEvent = {
        id: '1',
        title: 'Event',
        category: { id: 'c1', name: 'Music' },
      };
      mockPrisma.event.findUniqueOrThrow.mockResolvedValue(mockEvent);

      const result = await service.findOne('1');

      expect(result.id).toBe('1');
      expect(result.category.name).toBe('Music');
    });
  });

  describe('create', () => {
    it('should create event with PENDING status', async () => {
      const dto = {
        title: 'New Event',
        startDate: '2025-07-01T10:00:00Z',
        price: 'Free',
      };
      mockPrisma.event.create.mockResolvedValue({ id: '1', ...dto, status: 'PENDING' });

      const result = await service.create(dto as any);

      expect(result.status).toBe('PENDING');
      expect(mockPrisma.event.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({ status: ContentStatus.PENDING }),
        }),
      );
    });
  });

  describe('updateStatus', () => {
    it('should update event status', async () => {
      mockPrisma.event.update.mockResolvedValue({
        id: '1',
        status: 'PUBLISHED',
      });

      const result = await service.updateStatus('1', ContentStatus.PUBLISHED);

      expect(result.status).toBe('PUBLISHED');
      expect(mockPrisma.event.update).toHaveBeenCalledWith({
        where: { id: '1' },
        data: { status: ContentStatus.PUBLISHED },
      });
    });
  });

  describe('remove', () => {
    it('should delete an event', async () => {
      mockPrisma.event.delete.mockResolvedValue({ id: '1' });

      await service.remove('1');

      expect(mockPrisma.event.delete).toHaveBeenCalledWith({
        where: { id: '1' },
      });
    });
  });
});
