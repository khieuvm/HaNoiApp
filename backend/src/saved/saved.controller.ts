import {
  Controller,
  Get,
  Post,
  Delete,
  Param,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { SavedService } from './saved.service';

@ApiTags('saved')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('saved')
export class SavedController {
  constructor(private savedService: SavedService) {}

  // ── Events ────────────────────────────────────
  @Get('events')
  getSavedEvents(@Req() req: any) {
    return this.savedService.getSavedEvents(req.user.id);
  }

  @Post('events/:eventId')
  saveEvent(@Req() req: any, @Param('eventId') eventId: string) {
    return this.savedService.saveEvent(req.user.id, eventId);
  }

  @Delete('events/:eventId')
  unsaveEvent(@Req() req: any, @Param('eventId') eventId: string) {
    return this.savedService.unsaveEvent(req.user.id, eventId);
  }

  @Get('events/:eventId/check')
  isEventSaved(@Req() req: any, @Param('eventId') eventId: string) {
    return this.savedService.isEventSaved(req.user.id, eventId);
  }

  // ── Offers ────────────────────────────────────
  @Get('offers')
  getSavedOffers(@Req() req: any) {
    return this.savedService.getSavedOffers(req.user.id);
  }

  @Post('offers/:offerId')
  saveOffer(@Req() req: any, @Param('offerId') offerId: string) {
    return this.savedService.saveOffer(req.user.id, offerId);
  }

  @Delete('offers/:offerId')
  unsaveOffer(@Req() req: any, @Param('offerId') offerId: string) {
    return this.savedService.unsaveOffer(req.user.id, offerId);
  }

  // ── Directory ─────────────────────────────────
  @Get('directory')
  getSavedDirectoryItems(@Req() req: any) {
    return this.savedService.getSavedDirectoryItems(req.user.id);
  }

  @Post('directory/:directoryItemId')
  saveDirectoryItem(
    @Req() req: any,
    @Param('directoryItemId') directoryItemId: string,
  ) {
    return this.savedService.saveDirectoryItem(req.user.id, directoryItemId);
  }

  @Delete('directory/:directoryItemId')
  unsaveDirectoryItem(
    @Req() req: any,
    @Param('directoryItemId') directoryItemId: string,
  ) {
    return this.savedService.unsaveDirectoryItem(
      req.user.id,
      directoryItemId,
    );
  }
}
