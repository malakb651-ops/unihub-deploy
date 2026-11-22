import { Injectable, StreamableFile } from '@nestjs/common';
import type {
  CallHandler,
  ExecutionContext,
  NestInterceptor,
} from '@nestjs/common';

import { Reflector } from '@nestjs/core';
import type { Request } from 'express';
import { map } from 'rxjs';
import type { Observable } from 'rxjs';

import { SKIP_RESPONSE_TRANSFORM_KEY } from '../decorators/skip-response-transform.decorator.js';

@Injectable()
export class TransformResponseInterceptor implements NestInterceptor {
  constructor(private readonly reflector: Reflector) {}

  intercept(
    context: ExecutionContext,
    next: CallHandler,
  ): Observable<unknown> {
    const request = context.switchToHttp().getRequest<Request>();

    const isHealthCheck =
      request.path === '/health' ||
      request.path.startsWith('/health/');

    const shouldSkipTransform =
      this.reflector.getAllAndOverride<boolean>(
        SKIP_RESPONSE_TRANSFORM_KEY,
        [context.getHandler(), context.getClass()],
      ) ?? false;

    return next.handle().pipe(
      map((data: unknown) => {
        if (
          isHealthCheck ||
          shouldSkipTransform ||
          data instanceof StreamableFile
        ) {
          return data;
        }

        return {
          status: 'success',
          data,
          timestamp: new Date().toISOString(),
        };
      }),
    );
  }
}
