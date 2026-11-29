import { timingSafeEqual } from 'node:crypto';

import {
  CanActivate,
  ExecutionContext,
  Injectable,
  ServiceUnavailableException,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import type { Request } from 'express';

@Injectable()
export class AiAccessTokenGuard implements CanActivate {
  constructor(private readonly config: ConfigService) {}

  canActivate(context: ExecutionContext): boolean {
    const expectedToken = this.config.get<string>('UNIHUB_ACCESS_TOKEN');

    if (!expectedToken) {
      throw new ServiceUnavailableException(
        'UniHub AI access is not configured.',
      );
    }

    const request = context.switchToHttp().getRequest<Request>();
    const authorization = request.headers.authorization ?? '';
    const match = authorization.match(/^Bearer ([^\s]+)$/i);

    if (!match) {
      throw new UnauthorizedException('A valid access token is required.');
    }

    const supplied = Buffer.from(match[1], 'utf8');
    const expected = Buffer.from(expectedToken, 'utf8');

    if (
      supplied.length !== expected.length ||
      !timingSafeEqual(supplied, expected)
    ) {
      throw new UnauthorizedException('Invalid access token.');
    }

    return true;
  }
}