import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';

/**
 * 在用户配置了远程拆分 URL 并即将发起请求前，拉起系统授权（与 module.json5 中 INTERNET 声明配合）。
 */
export class FlowNetPermission {
  static async ensureInternet(context: common.UIAbilityContext): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const permissionList: Permissions[] = ['ohos.permission.INTERNET'];
      const data = await atManager.requestPermissionsFromUser(context, permissionList);
      const results = data.authResults;
      if (results === undefined || results.length === 0) {
        return false;
      }
      const granted = abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
      for (let i = 0; i < results.length; i++) {
        if (results[i] !== granted) {
          return false;
        }
      }
      return true;
    } catch (_e) {
      return false;
    }
  }
}
