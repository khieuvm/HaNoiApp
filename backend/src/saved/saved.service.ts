import { Injectable, ConflictException, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class SavedService {
  constructor(private prisma: PrismaService) {}

  // ── Events ────────────────────────────────────
  async getSavedEvents(userId: string) {
    const items = await this.prisma.savedEvent.findMany({
      where: { userId },
      include: { event: { include: { category: true } } },
      orderBy: { event: { startDate: 'asc' } },
    });
    return items.map((i) => i.event);
  }

  async saveEvent(userId: string, eventId: string) {
    try {
      await this.prisma.savedEvent.create({ data: { userId, eventId } });
      return { saved: true };
    } catch {
      throw new ConflictException('Already saved');
    }
  }

  async unsaveEvent(userId: string, eventId: string) {
    try {
      await this.prisma.savedEvent.delete({
        where: { userId_eventId: { userId, eventId } },
      });
      return { saved: false };
    } catch {
      throw new NotFoundException('Not found');
    }
  }

  async isEventSaved(userId: string, eventId: string) {
    const item = await this.prisma.savedEvent.findUnique({
      where: { userId_eventId: { userId, eventId } },
    });
    return { saved: !!item };
  }

  // ── Offers ────────────────────────────────────
  async getSavedOffers(userId: string) {
    const items = await this.prisma.savedOffer.findMany({
      where: { userId },
      include: { offer: { include: { category: true } } },
      orderBy: { offer: { validTo: 'asc' } },
    });
    return items.map((i) => i.offer);
  }

  async saveOffer(userId: string, offerId: string) {
    try {
      await this.prisma.savedOffer.create({ data: { userId, offerId } });
      return { saved: true };
    } catch {
      throw new ConflictException('Already saved');
    }
  }

  async unsaveOffer(userId: string, offerId: string) {
    try {
      await this.prisma.savedOffer.delete({
        where: { userId_offerId: { userId, offerId } },
      });
      return { saved: false };
    } catch {
      throw new NotFoundException('Not found');
    }
  }

  // ── Directory ─────────────────────────────────
  async getSavedDirectoryItems(userId: string) {
    const items = await this.prisma.savedDirectoryItem.findMany({
      where: { userId },
      include: { directoryItem: { include: { category: true } } },
      orderBy: { directoryItem: { name: 'asc' } },
    });
    return items.map((i) => i.directoryItem);
  }

  async saveDirectoryItem(userId: string, directoryItemId: string) {
    try {
      await this.prisma.savedDirectoryItem.create({
        data: { userId, directoryItemId },
      });
      return { saved: true };
    } catch {
      throw new ConflictException('Already saved');
    }
  }

  async unsaveDirectoryItem(userId: string, directoryItemId: string) {
    try {
      await this.prisma.savedDirectoryItem.delete({
        where: {
          userId_directoryItemId: { userId, directoryItemId },
        },
      });
      return { saved: false };
    } catch {
      throw new NotFoundException('Not found');
    }
  }
}
