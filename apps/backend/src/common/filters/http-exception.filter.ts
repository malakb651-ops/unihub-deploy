import {
  ArgumentsHost,
  Catch,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';

import type { ExceptionFilter } from '@nestjs/common';
import type { Request, Response } from 'express';

@Catch()
export class HttpExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger(HttpExceptionFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const context = host.switchToHttp();

    const response = context.getResponse<Response>();
    const request = context.getRequest<Request>();

    let statusCode = HttpStatus.INTERNAL_SERVER_ERROR;
    let code = 'INTERNAL_SERVER_ERROR';
    let message: string | string[] =
      'An unexpected error occurred.';

    let details: Record<string, unknown> | undefined;

    if (exception instanceof HttpException) {
      statusCode = exception.getStatus();

      const payload = exception.getResponse();

      if (typeof payload === 'string') {
        message = payload;
      } else if (typeof payload === 'object' && payload !== null) {
        const body = payload as Record<string, unknown>;
        const rawMessage = body.message;

        if (typeof rawMessage === 'string') {
          message = rawMessage;
        } else if (Array.isArray(rawMessage)) {
          const messages = rawMessage.filter(
            (item): item is string => typeof item === 'string',
          );

          if (messages.length > 0) {
            message = messages;
          }
        }

        // Preserve safe health-check information.
        if (
          typeof body.checks === 'object' &&
          body.checks !== null
        ) {
          details = { checks: body.checks };
        }
      }

      if (statusCode >= 500 && message === 'An unexpected error occurred.') {
        message = 'The server could not complete the request.';
      }

      switch (statusCode) {
        case HttpStatus.BAD_REQUEST:
          code = 'BAD_REQUEST';
          break;
        case HttpStatus.UNAUTHORIZED:
          code = 'UNAUTHORIZED';
          break;
        case HttpStatus.FORBIDDEN:
          code = 'FORBIDDEN';
          break;
        case HttpStatus.NOT_FOUND:
          code = 'NOT_FOUND';
          break;
        case HttpStatus.CONFLICT:
          code = 'CONFLICT';
          break;
        case HttpStatus.SERVICE_UNAVAILABLE:
          code = 'SERVICE_UNAVAILABLE';
          break;
        default:
          code =
            statusCode >= 500 ? 'INTERNAL_SERVER_ERROR' : 'HTTP_ERROR';
      }
    } else {
      this.logger.error(
        'Unhandled exception',
        exception instanceof Error
          ? exception.stack
          : String(exception),
      );
    }

    response.status(statusCode).json({
      status: statusCode >= 500 ? 'error' : 'fail',
      error: {
        code,
        message,
        ...(details ? { details } : {}),
      },
      timestamp: new Date().toISOString(),
      path: request.path,
      method: request.method,
    });
  }
}
