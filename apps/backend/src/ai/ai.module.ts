import { Module } from '@nestjs/common';

import { AiController } from './ai.controller.js';
import { AiAccessTokenGuard } from './guards/ai-access-token.guard.js';
import { AiService } from './ai.service.js';
import { AiRateLimitGuard } from './guards/ai-rate-limit.guard.js';

@Module({
  controllers: [AiController],
  providers: [AiService, AiRateLimitGuard, AiAccessTokenGuard],
})
export class AiModule {}