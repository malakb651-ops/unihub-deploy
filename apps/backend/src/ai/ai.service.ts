import {
  BadRequestException,
  Injectable,
  Logger,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import type { AiChatDto } from './dto/ai-chat.dto.js';

export interface UploadedAudioFile {
  buffer: Buffer;
  mimetype?: string;
  originalname?: string;
}

interface GroqResponse {
  choices?: Array<{
    message?: {
      content?: unknown;
    };
  }>;
}

interface GroqTranscriptionResponse {
  text?: unknown;
}

interface TranscriptionOptions {
  language?: string;
  prompt?: string;
}

@Injectable()
export class AiService {
  private readonly logger = new Logger(AiService.name);

  constructor(private readonly config: ConfigService) {}

  async chat(
    dto: AiChatDto,
    clientDisconnectSignal?: AbortSignal,
  ): Promise<{ reply: string }> {
    if (clientDisconnectSignal?.aborted) {
      return { reply: '' };
    }

    const messages = dto.messages;

    if (
      messages[0]?.role !== 'system' ||
      messages[messages.length - 1]?.role !== 'user'
    ) {
      throw new BadRequestException(
        'Messages must start with a system message and end with a user message.',
      );
    }

    const totalCharacters = messages.reduce(
      (total, message) => total + message.content.length,
      0,
    );

    if (totalCharacters > 24000) {
      throw new BadRequestException(
        'The conversation context is too large.',
      );
    }

    const apiKey = this.config.get<string>('GROQ_API_KEY');

    if (!apiKey) {
      this.logger.error('GROQ_API_KEY is not configured on the server.');
      throw new ServiceUnavailableException(
        'The AI service is not configured.',
      );
    }

    const model =
      this.config.get<string>('GROQ_MODEL') || 'openai/gpt-oss-20b';

    const upstreamAbortController = new AbortController();
    const abortUpstreamOnClientDisconnect = () =>
      upstreamAbortController.abort();
    clientDisconnectSignal?.addEventListener(
      'abort',
      abortUpstreamOnClientDisconnect,
      { once: true },
    );
    const timeout = setTimeout(() => upstreamAbortController.abort(), 20_000);

    try {
      const response = await fetch(
        'https://api.groq.com/openai/v1/chat/completions',
        {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${apiKey}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            model,
            temperature: 0.3,
            max_completion_tokens: 350,
            messages,
          }),
          signal: upstreamAbortController.signal,
        },
      );

      if (!response.ok) {
        this.logger.warn(`Groq returned HTTP ${response.status}.`);
        throw new ServiceUnavailableException(
          'The AI provider could not complete the request.',
        );
      }

      let result: GroqResponse;
      try {
        result = (await response.json()) as GroqResponse;
      } catch {
        if (clientDisconnectSignal?.aborted) {
          this.logger.debug('Client disconnected while reading the AI response.');
          return { reply: '' };
        }
        throw new ServiceUnavailableException(
          'The AI provider returned an invalid response.',
        );
      }

      const reply = result.choices?.[0]?.message?.content;
      if (typeof reply !== 'string' || !reply.trim()) {
        throw new ServiceUnavailableException(
          'The AI provider returned an empty response.',
        );
      }

      return { reply: reply.trim() };
    } catch (error) {
      if (clientDisconnectSignal?.aborted) {
        this.logger.debug('Client disconnected; upstream chat request aborted.');
        return { reply: '' };
      }
      if (error instanceof ServiceUnavailableException) {
        throw error;
      }

      this.logger.warn(
        `Groq connection failed: ${
          error instanceof Error ? error.name : 'Unknown error'
        }`,
      );
      throw new ServiceUnavailableException(
        'The AI provider is temporarily unavailable.',
      );
    } finally {
      clearTimeout(timeout);
      clientDisconnectSignal?.removeEventListener(
        'abort',
        abortUpstreamOnClientDisconnect,
      );
    }
  }

  async transcribe(
    file: UploadedAudioFile,
    options: TranscriptionOptions = {},
  ): Promise<{ text: string }> {
    const apiKey = this.config.get<string>('GROQ_API_KEY');

    if (!apiKey) {
      this.logger.error('GROQ_API_KEY is not configured on the server.');
      throw new ServiceUnavailableException(
        'The AI service is not configured.',
      );
    }

    const form = new FormData();

    form.append(
      'file',
      new Blob([new Uint8Array(file.buffer)], {
        type: file.mimetype || 'audio/wav',
      }),
      file.originalname || 'recording.wav',
    );

    form.append('model', 'whisper-large-v3');
    form.append('temperature', '0');

    if (options.language === 'ar' || options.language === 'en') {
      form.append('language', options.language);
    }

    if (options.prompt?.trim()) {
      form.append('prompt', options.prompt.trim().slice(0, 1000));
    }

    let response: Response;

    try {
      response = await fetch(
        'https://api.groq.com/openai/v1/audio/transcriptions',
        {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${apiKey}`,
          },
          body: form,
          signal: AbortSignal.timeout(30_000),
        },
      );
    } catch (error) {
      this.logger.warn(
        `Groq transcription connection failed: ${
          error instanceof Error ? error.name : 'Unknown error'
        }`,
      );

      throw new ServiceUnavailableException(
        'The transcription provider is temporarily unavailable.',
      );
    }

    if (!response.ok) {
      this.logger.warn(
        `Groq transcription returned HTTP ${response.status}.`,
      );

      throw new ServiceUnavailableException(
        'The transcription provider could not process the audio.',
      );
    }

    let result: GroqTranscriptionResponse;

    try {
      result = (await response.json()) as GroqTranscriptionResponse;
    } catch {
      throw new ServiceUnavailableException(
        'The transcription provider returned an invalid response.',
      );
    }

    if (typeof result.text !== 'string' || !result.text.trim()) {
      throw new ServiceUnavailableException(
        'No speech was detected in the audio.',
      );
    }

    return { text: result.text.trim() };
  }
}