import { common } from '@kit.AbilityKit';
import { formBindingData, formInfo, formProvider } from '@kit.FormKit';
import { flowFormBindingToRecord } from './FlowTypes';
import { FlowLogic } from './FlowLogic';
import { FlowStorage } from './FlowStorage';

const FORM_CONFIG_NAME: string = 'FlowDayStatusCard';

function buildFormBindingWithDimension(binding: Record<string, string>): Record<string, string> {
  const result: Record<string, string> = {
    'cardStatus': binding['cardStatus'] ?? '',
    'cardNextTask': binding['cardNextTask'] ?? '',
    'cardFocusTime': binding['cardFocusTime'] ?? '',
    'cardCompletion': binding['cardCompletion'] ?? '',
    'cardOpenTasks': binding['cardOpenTasks'] ?? ''
  };
  result['cardDimension'] = '2*2';
  return result;
}

/** 主进程在数据保存后刷新已添加到桌面的卡片实例（RunningFormInfo 含 formId） */
export class FlowFormSync {
  static refreshAllForms(context: common.UIAbilityContext): void {
    void FlowFormSync.refreshAsync(context);
  }

  private static async refreshAsync(context: common.UIAbilityContext): Promise<void> {
    try {
      const list: formInfo.RunningFormInfo[] = await formProvider.getPublishedRunningFormInfos();
      const store = await FlowStorage.load(context);
      const binding = store !== undefined ? FlowLogic.formBindingFromStore(store) : FlowLogic.defaultFormBinding();
      const bindingRecord = flowFormBindingToRecord(binding);
      const dataWithDimension = buildFormBindingWithDimension(bindingRecord);
      const data = formBindingData.createFormBindingData(dataWithDimension);
      for (let i = 0; i < list.length; i++) {
        const info: formInfo.RunningFormInfo = list[i];
        if (info.formName === FORM_CONFIG_NAME) {
          await formProvider.updateForm(info.formId, data);
        }
      }
    } catch (_e) {
    }
  }
}
