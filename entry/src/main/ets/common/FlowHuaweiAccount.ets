import { authentication, loginComponentManager } from '@kit.AccountKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { util } from '@kit.ArkTS';
import type { common } from '@kit.AbilityKit';
import { resolveFlowDayLang } from './FlowDayLang';
import { FlowHuaweiAccountPersisted } from './FlowTypes';

/** executeRequest 返回体的 profile 片段（用于本函数返回值类型） */
interface HuaweiAuthProfilePayload {
  nickName: string;
  avatarUri: string;
}

/** 从任意 object 按键读取 string，不使用 unknown/any */
function readStrFromObject(obj: object, key: string): string {
  const bag: Record<string, Object> = obj as Record<string, Object>;
  const v: Object = bag[key];
  return typeof v === 'string' ? v : '';
}

/** 仅用 Record 分层读取，避免对 authBundle 做「object → 自定义接口」断言 */
function parseProfileFromAuthBundle(authBundle: object): HuaweiAuthProfilePayload {
  const rootBag: Record<string, Object> = authBundle as Record<string, Object>;
  const dataVal: Object = rootBag['data'];
  if (typeof dataVal !== 'object' || dataVal === null) {
    return { nickName: '', avatarUri: '' };
  }
  const outer: Record<string, Object> = dataVal as Record<string, Object>;
  const innerVal: Object = outer['data'];
  if (typeof innerVal === 'object' && innerVal !== null) {
    const nn = readStrFromObject(innerVal as object, 'nickName');
    const au = readStrFromObject(innerVal as object, 'avatarUri');
    if (nn.length > 0 || au.length > 0) {
      return { nickName: nn, avatarUri: au };
    }
  }
  return {
    nickName: readStrFromObject(dataVal as object, 'nickName'),
    avatarUri: readStrFromObject(dataVal as object, 'avatarUri')
  };
}

/**
 * 在一键登录凭证回调之后，拉取头像、昵称等 profile（需已在 AGC 开通 Account Kit 与 client_id）。
 */
export async function fetchHuaweiAccountProfile(
  context: common.UIAbilityContext,
  credential: loginComponentManager.HuaweiIDCredential
): Promise<FlowHuaweiAccountPersisted> {
  const provider = new authentication.HuaweiIDProvider();
  const authRequest = provider.createAuthorizationWithHuaweiIDRequest();
  authRequest.scopes = ['profile'];
  authRequest.permissions = ['serviceauthcode'];
  authRequest.forceAuthorization = true;
  authRequest.state = util.generateRandomUUID();

  const authController = new authentication.AuthenticationController(context);
  const authBundle: object = await authController.executeRequest(authRequest);

  const profile = parseProfileFromAuthBundle(authBundle);
  let nickName = profile.nickName;
  let avatarUri = profile.avatarUri;

  const credObj: object = credential as object;
  const unionID = readStrFromObject(credObj, 'unionID');
  const openID = readStrFromObject(credObj, 'openID');

  const lang = resolveFlowDayLang(context);
  const defaultNick = lang === 'en' ? 'HUAWEI ID user' : '华为用户';

  return {
    nickName: nickName.length > 0 ? nickName : defaultNick,
    avatarUri,
    unionID,
    openID
  };
}

/** 供设置页「华为账号一键登录」按钮绑定，在回调中继续拉取资料并落盘。 */
export function createHuaweiLoginButtonController(
  context: common.UIAbilityContext,
  onFinished: (profile: FlowHuaweiAccountPersisted | null, errMsg?: string) => void
): loginComponentManager.LoginWithHuaweiIDButtonController {
  return new loginComponentManager.LoginWithHuaweiIDButtonController()
    .onClickLoginWithHuaweiIDButton(async (error: BusinessError, response: loginComponentManager.HuaweiIDCredential) => {
      if (error) {
        const lang = resolveFlowDayLang(context);
        const fallback = lang === 'en' ? 'Sign-in failed' : '登录失败';
        const msg = error.message.length > 0 ? error.message : fallback;
        onFinished(null, msg);
        return;
      }
      if (!response) {
        onFinished(null);
        return;
      }
      try {
        const profile = await fetchHuaweiAccountProfile(context, response);
        onFinished(profile);
      } catch (e) {
        const lang = resolveFlowDayLang(context);
        let msg = lang === 'en' ? 'Sign-in failed' : '登录失败';
        if (e instanceof Error) {
          msg = e.message.length > 0 ? e.message : msg;
        }
        onFinished(null, msg);
      }
    });
}
