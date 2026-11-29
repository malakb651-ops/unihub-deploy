import {
  BadRequestException,
  Body,
  Controller,
  HttpCode,
  HttpStatus,
  Post,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';

import { AiService, type UploadedAudioFile } from './ai.service.js';
import { AiChatDto } from './dto/ai-chat.dto.js';
import { AiRateLimitGuard } from './guards/ai-rate-limit.guard.js';
import { AiAccessTokenGuard } from './guards/ai-access-token.guard.js';

@Controller('ai')
export class AiController {
  constructor(private readonly aiService: AiService) {}

  @Post('chat')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AiAccessTokenGuard, AiRateLimitGuard)
  chat(@Body() dto: AiChatDto): Promise<{ reply: string }> {
    return this.aiService.chat(dto);
  }

  @Post('transcribe')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AiAccessTokenGuard, AiRateLimitGuard)
  @UseInterceptors(
    FileInterceptor('file', {
      limits: {
        fileSize: 10 * 1024 * 1024,
      },
    }),
  )
  transcribe(
    @UploadedFile() file: UploadedAudioFile,
    @Body() body: Record<string, string>,
  ): Promise<{ text: string }> {
    if (!file) {
      throw new BadRequestException('Audio file is required.');
    }

    return this.aiService.transcribe(file, {
      language: body.language,
      prompt: body.prompt,
    });
  }
}