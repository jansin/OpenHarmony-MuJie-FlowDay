import { pasteboard } from '@kit.BasicServicesKit';

export class FlowClipboard {
  static async copyPlainText(text: string): Promise<boolean> {
    if (text.length === 0) {
      return false;
    }
    try {
      const data = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text);
      await pasteboard.getSystemPasteboard().setData(data);
      return true;
    } catch (_e) {
      return false;
    }
  }

  static async readPlainText(): Promise<string | undefined> {
    try {
      const sys = pasteboard.getSystemPasteboard();
      const data = await sys.getData();
      if (data.hasMimeType(pasteboard.MIMETYPE_TEXT_PLAIN)) {
        const t = data.getPrimaryText();
        if (t !== undefined && t.length > 0) {
          return t;
        }
      }
      const fallback = data.getPrimaryText();
      if (fallback !== undefined && fallback.length > 0) {
        return fallback;
      }
      return undefined;
    } catch (_e) {
      return undefined;
    }
  }
}
