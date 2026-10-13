import { common } from '@kit.AbilityKit';

/** 业务文案双语分支：与资源 locale 对齐，仅区分英文与其它（默认中文）。 */
export type FlowDayLang = 'zh' | 'en';

export function resolveFlowDayLang(context: common.UIAbilityContext | undefined): FlowDayLang {
  if (context === undefined) {
    return 'zh';
  }
  try {
    const cfg = context.resourceManager.getConfigurationSync();
    const localeRaw = cfg.locale as string | undefined;
    const locale = `${localeRaw ?? ''}`.toLowerCase();
    if (locale.startsWith('en')) {
      return 'en';
    }
  } catch (_e) {
  }
  return 'zh';
}
