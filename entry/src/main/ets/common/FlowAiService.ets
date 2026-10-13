import { http } from '@kit.NetworkKit';
import { AiConfig, AiProviderOption, AI_PROVIDERS, AiSplitOutcome } from './FlowTypes';

const SPLIT_SYSTEM_PROMPT = '你是一个任务整理助手。请将用户输入的碎片事项拆分成独立的行动项，每行一个。不要添加编号或额外说明。';
const SPLIT_USER_PROMPT_TEMPLATE = '请拆分以下事项：\n';

interface ChatMessage {
  role: string;
  content: string;
}

interface ChatRequestBody {
  model: string;
  messages: ChatMessage[];
  temperature: number;
  max_tokens?: number;
}

interface ChatResponseChoice {
  message: ChatMessage;
}

interface ChatResponse {
  choices: ChatResponseChoice[];
}

export class FlowAiService {
  private static getProviderInfo(type: string): AiProviderOption | undefined {
    for (let i = 0; i < AI_PROVIDERS.length; i++) {
      if (AI_PROVIDERS[i].type === type) {
        return AI_PROVIDERS[i];
      }
    }
    return undefined;
  }

  static isValidConfig(config: AiConfig): boolean {
    return config.apiKey.length > 0 && config.baseUrl.length > 0;
  }

  static buildFullUrl(config: AiConfig): string {
    const base = config.baseUrl.endsWith('/') ? config.baseUrl.slice(0, -1) : config.baseUrl;
    return `${base}/chat/completions`;
  }

  static buildHeaders(config: AiConfig): Record<string, string> {
    const headers: Record<string, string> = {
      'Content-Type': 'application/json'
    };
    headers['Authorization'] = `Bearer ${config.apiKey}`;
    return headers;
  }

  static buildSplitRequest(config: AiConfig, text: string): ChatRequestBody {
    const userContent = SPLIT_USER_PROMPT_TEMPLATE + text;
    const body: ChatRequestBody = {
      model: config.model,
      messages: [
        { role: 'system', content: SPLIT_SYSTEM_PROMPT },
        { role: 'user', content: userContent }
      ],
      temperature: 0.3
    };
    return body;
  }

  static buildReviewRequest(config: AiConfig, tasksSummary: string): ChatRequestBody {
    const userContent = '今日任务完成情况：\n' + tasksSummary + '\n\n请生成复盘总结。';
    const body: ChatRequestBody = {
      model: config.model,
      messages: [
        { role: 'system', content: '你是一个每日复盘助手。请根据用户提供的任务完成情况，生成简洁的复盘总结，包括完成项、未完成项和明日建议。' },
        { role: 'user', content: userContent }
      ],
      temperature: 0.7,
      max_tokens: 500
    };
    return body;
  }

  static parseSplitResponse(resp: string): string[] {
    try {
      const parsed = JSON.parse(resp) as ChatResponse;
      if (parsed.choices && parsed.choices.length > 0) {
        const msg = parsed.choices[0].message;
        if (msg && msg.content) {
          const lines = msg.content.split('\n');
          const result: string[] = [];
          for (let i = 0; i < lines.length; i++) {
            const trimmed = lines[i].trim();
            if (trimmed.length > 0) {
              result.push(trimmed);
            }
          }
          return result;
        }
      }
      return [];
    } catch (_e) {
      return [];
    }
  }

  static parseReviewResponse(resp: string): string {
    try {
      const parsed = JSON.parse(resp) as ChatResponse;
      if (parsed.choices && parsed.choices.length > 0) {
        const msg = parsed.choices[0].message;
        if (msg && msg.content) {
          return msg.content;
        }
      }
      return '';
    } catch (_e) {
      return '';
    }
  }

  static async splitTasks(config: AiConfig, text: string): Promise<AiSplitOutcome> {
    if (!FlowAiService.isValidConfig(config) || text.length === 0) {
      return { lines: [], remoteFailed: false };
    }
    let httpRequest: http.HttpRequest | undefined = undefined;
    try {
      httpRequest = http.createHttp();
      const url = FlowAiService.buildFullUrl(config);
      const headers = FlowAiService.buildHeaders(config);
      const body = FlowAiService.buildSplitRequest(config, text);
      const resp = await httpRequest.request(url, {
        method: http.RequestMethod.POST,
        header: headers,
        extraData: JSON.stringify(body),
        connectTimeout: 15000,
        readTimeout: 30000
      });
      if (resp.responseCode !== 200 && resp.responseCode !== 201) {
        return { lines: [], remoteFailed: true };
      }
      const lines = FlowAiService.parseSplitResponse(resp.result.toString());
      if (lines.length === 0) {
        return { lines: [], remoteFailed: true };
      }
      return { lines: lines, remoteFailed: false };
    } catch (_e) {
      return { lines: [], remoteFailed: true };
    } finally {
      if (httpRequest !== undefined) {
        try {
          httpRequest.destroy();
        } catch (_e2) {
        }
      }
    }
  }

  static async generateReview(config: AiConfig, tasksSummary: string): Promise<string> {
    if (!FlowAiService.isValidConfig(config) || tasksSummary.length === 0) {
      return '';
    }
    let httpRequest: http.HttpRequest | undefined = undefined;
    try {
      httpRequest = http.createHttp();
      const url = FlowAiService.buildFullUrl(config);
      const headers = FlowAiService.buildHeaders(config);
      const body = FlowAiService.buildReviewRequest(config, tasksSummary);
      const resp = await httpRequest.request(url, {
        method: http.RequestMethod.POST,
        header: headers,
        extraData: JSON.stringify(body),
        connectTimeout: 15000,
        readTimeout: 30000
      });
      if (resp.responseCode !== 200 && resp.responseCode !== 201) {
        return '';
      }
      return FlowAiService.parseReviewResponse(resp.result.toString());
    } catch (_e) {
      return '';
    } finally {
      if (httpRequest !== undefined) {
        try {
          httpRequest.destroy();
        } catch (_e2) {
        }
      }
    }
  }
}