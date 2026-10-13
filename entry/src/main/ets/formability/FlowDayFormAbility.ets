import { Want } from '@kit.AbilityKit';
import { formBindingData, FormExtensionAbility, formProvider } from '@kit.FormKit';
import { flowFormBindingToRecord, FlowFormBinding } from '../common/FlowTypes';
import { FlowLogic } from '../common/FlowLogic';
import { FlowStorage } from '../common/FlowStorage';

/**
 * 桌面卡片 Form Extension：从 FlowStorage 读取最新 Store，组装绑定数据并刷新对应卡片。
 * 支持 2*2 和 2*4 两种尺寸，并在卡片数据中传递尺寸信息供 UI 适配。
 */

const FORM_ID_PARAM: string = 'ohos.extra.param.key.form_identity';
const FORM_DIMENSION_PARAM: string = 'ohos.extra.param.key.form_dimension';

function buildBindingWithDimension(want: Want, baseBinding: FlowFormBinding): Record<string, string> {
  const record = flowFormBindingToRecord(baseBinding);
  const dimension = (want.parameters?.[FORM_DIMENSION_PARAM] as string) ?? '2*2';
  record['cardDimension'] = dimension;
  return record;
}

export default class FlowDayFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    const formId = (want.parameters?.[FORM_ID_PARAM] as string) ?? '';
    const baseBinding = FlowLogic.defaultFormBinding();
    const recordWithDimension = buildBindingWithDimension(want, baseBinding);
    void this.pushBindingToForm(formId);
    return formBindingData.createFormBindingData(recordWithDimension);
  }

  onUpdateForm(formId: string, wantParams?: Record<string, Object>): void {
    const want: Want = {
      parameters: wantParams
    };
    void this.pushBindingToFormWithDimension(formId, want);
  }

  onRemoveForm(_formId: string): void {
  }

  private async pushBindingToForm(formId: string): Promise<void> {
    if (formId.length === 0) {
      return;
    }
    try {
      const store = await FlowStorage.load(this.context);
      const binding = store !== undefined ? FlowLogic.formBindingFromStore(store) : FlowLogic.defaultFormBinding();
      const record = flowFormBindingToRecord(binding);
      record['cardDimension'] = '2*2';
      await formProvider.updateForm(formId, formBindingData.createFormBindingData(record));
    } catch (_e) {
    }
  }

  private async pushBindingToFormWithDimension(formId: string, want: Want): Promise<void> {
    if (formId.length === 0) {
      return;
    }
    try {
      const store = await FlowStorage.load(this.context);
      const binding = store !== undefined ? FlowLogic.formBindingFromStore(store) : FlowLogic.defaultFormBinding();
      const recordWithDimension = buildBindingWithDimension(want, binding);
      await formProvider.updateForm(formId, formBindingData.createFormBindingData(recordWithDimension));
    } catch (_e) {
    }
  }
}
