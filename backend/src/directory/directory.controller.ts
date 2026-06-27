import { Controller, Get, Post, Delete, Param, Body, Query, UseGuards, Patch } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { DirectoryService } from './directory.service';
import { CreateDirectoryItemDto } from './dto/create-directory-item.dto';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard, Roles } from '../auth/guards/roles.guard';
import { ContentStatus } from '@prisma/client';

@ApiTags('directory')
@Controller('directory')
export class DirectoryController {
  constructor(private directoryService: DirectoryService) {}

  @Get()
  findAll(
    @Query('status') status?: string,
    @Query('categoryId') categoryId?: string,
    @Query('search') search?: string,
    @Query('page') page?: number,
    @Query('limit') limit?: number,
  ) {
    return this.directoryService.findAll({ status, categoryId, search, page, limit });
  }

  @Get('categories')
  findCategories() {
    return this.directoryService.findCategories();
  }

  @Get('featured')
  findFeatured(
    @Query('timeOfDay') timeOfDay?: string,
    @Query('limit') limit?: number,
  ) {
    return this.directoryService.findFeatured(timeOfDay || 'day', limit ? +limit : 6);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.directoryService.findOne(id);
  }

  @Get(':id/similar')
  findSimilar(@Param('id') id: string, @Query('limit') limit?: number) {
    return this.directoryService.findSimilar(id, limit ? +limit : 5);
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Post()
  create(@Body() dto: CreateDirectoryItemDto) {
    return this.directoryService.create(dto);
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Patch(':id/status')
  updateStatus(@Param('id') id: string, @Body('status') status: ContentStatus) {
    return this.directoryService.updateStatus(id, status);
  }

  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.directoryService.remove(id);
  }
}
