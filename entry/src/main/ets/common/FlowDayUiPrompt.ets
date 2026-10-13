import { UIContext } from '@kit.ArkUI';

/**
 * Toast：须绑定页面 UIContext（getPromptAction），避免使用已废弃的全局 promptAction.showToast。
 */
export class FlowDayUiPrompt {
  static showToast(ui: UIContext, message: ResourceStr | string, duration: number = 2000): void {
    try {
      ui.getPromptAction().showToast({
        message: message,
        duration: duration
      });
    } catch (_e) {
    }
  }
}
