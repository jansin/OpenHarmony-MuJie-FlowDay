import { http } from '@kit.NetworkKit';
import { AiSplitHttpResponse, AiSplitOutcome } from './FlowTypes';

/** 调用用户配置的 HTTP 接口拆分文本；失败时 `remoteFailed` 为 true，lines 为空，由上层回退本地规则 */
export class FlowRemoteAi {
  static async fetchSplitOutcome(url: string, text: string): Promise<AiSplitOutcome> {
    const failed = (): AiSplitOutcome => {
      const o: AiSplitOutcome = { lines: [], remoteFailed: true };
      return o;
    };
    if (url.length === 0 || text.length === 0) {
      const o: AiSplitOutcome = { lines: [], remoteFailed: false };
      return o;
    }
    let httpRequest: http.HttpRequest | undefined = undefined;
    try {
      httpRequest = http.createHttp();
      const resp = await httpRequest.request(url, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json' },
        extraData: JSON.stringify({ text: text }),
        connectTimeout: 8000,
        readTimeout: 20000
      });
      if (resp.responseCode !== 200) {
        return failed();
      }
      let parsed: AiSplitHttpResponse;
      try {
        parsed = JSON.parse(resp.result.toString()) as AiSplitHttpResponse;
      } catch (_e) {
        return failed();
      }
      if (parsed.lines === undefined) {
        return failed();
      }
      const out: string[] = [];
      const arr = parsed.lines;
      for (let i = 0; i < arr.length; i++) {
        const s = arr[i];
        if (typeof s === 'string') {
          const t = s.trim();
          if (t.length > 0) {
            out.push(t);
          }
        }
      }
      if (out.length === 0) {
        return failed();
      }
      const ok: AiSplitOutcome = { lines: out, remoteFailed: false };
      return ok;
    } catch (_e) {
      return failed();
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
