import {
  CanActivate,
  ExecutionContext,
  HttpException,
  HttpStatus,
  Injectable,
} from '@nestjs/common';

import type { Request } from 'express';

@Injectable()
export class AiRateLimitGuard implements CanActivate {
  private readonly requests = new Map<string, number[]>();

  private readonly windowMs = 60_000;
  private readonly maxRequests = 30;

  canActivate(context: ExecutionContext): boolean {
    const request = context.switchToHttp().getRequest<Request>();
    const clientIp = request.ip || request.socket.remoteAddress || 'unknown';

    const now = Date.now();
    const cutoff = now - this.windowMs;

    const recentRequests = (
      this.requests.get(clientIp) ?? []
    ).filter((timestamp) => timestamp > cutoff);

    if (recentRequests.length >= this.maxRequests) {
      throw new HttpException(
        'Too many AI requests. Please try again later.',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    recentRequests.push(now);
    this.requests.set(clientIp, recentRequests);

    // Remove stale entries to prevent unbounded memory growth.
    if (this.requests.size > 1000) {
      for (const [ip, timestamps] of this.requests.entries()) {
        if (!timestamps.some((timestamp) => timestamp > cutoff)) {
          this.requests.delete(ip);
        }
      }
    }

    return true;
  }
}