import { UIContext } from '@kit.ArkUI';
import { FlowDayUiPrompt } from '../common/FlowDayUiPrompt';
import { FlowClipboard } from '../common/FlowClipboard';

export class FlowDayIndexClipboard {
  static copyText(ui: UIContext, text: string): void {
    void FlowClipboard.copyPlainText(text).then((ok: boolean) => {
      FlowDayUiPrompt.showToast(ui, ok ? $r('app.string.clipboard_ok') : $r('app.string.clipboard_fail'), 2000);
    });
  }

  static copyNonEmptyText(ui: UIContext, text: string, emptyMessage: ResourceStr): void {
    if (text.length === 0) {
      FlowDayUiPrompt.showToast(ui, emptyMessage, 2000);
      return;
    }
    FlowDayIndexClipboard.copyText(ui, text);
  }
}
