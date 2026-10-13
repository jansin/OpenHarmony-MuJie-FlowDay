import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { FLOWDAY_EVENT_CONFIG_CHANGED } from '../common/FlowDayEvents';

const DOMAIN = 0x0000;
const HI_LOG_TAG = 'FlowDay';

const ROUTER_DETAIL_PARAM: string = 'routerDetail';

export default class EntryAbility extends UIAbility {
  private static routerDetail: string = '';

  static getRouterDetail(): string {
    return EntryAbility.routerDetail;
  }

  static clearRouterDetail(): void {
    EntryAbility.routerDetail = '';
  }

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, HI_LOG_TAG, 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    EntryAbility.mergeRouterDetailFromWant(want);
    hilog.info(DOMAIN, HI_LOG_TAG, '%{public}s', 'Ability onCreate');
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    EntryAbility.mergeRouterDetailFromWant(want);
  }

  private static mergeRouterDetailFromWant(want: Want): void {
    const routerDetail = want.parameters?.[ROUTER_DETAIL_PARAM] as string;
    if (routerDetail && routerDetail.length > 0) {
      EntryAbility.routerDetail = routerDetail;
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, HI_LOG_TAG, '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, HI_LOG_TAG, '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, HI_LOG_TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, HI_LOG_TAG, 'Succeeded in loading the content.');
      windowStage.getMainWindow().then((mainWindow: window.Window): void => {
        mainWindow.setWindowLayoutFullScreen(true).then((): void => {
          const barProps: window.SystemBarProperties = {
            statusBarColor: '#00000000',
            statusBarContentColor: '#FF000000',
            navigationBarColor: '#00000000',
            navigationBarContentColor: '#FF000000'
          };
          mainWindow.setWindowSystemBarProperties(barProps).catch((e: Error): void => {
            hilog.error(DOMAIN, HI_LOG_TAG, 'setWindowSystemBarProperties failed: %{public}s', JSON.stringify(e));
          });
        }).catch((e: Error): void => {
          hilog.error(DOMAIN, HI_LOG_TAG, 'setWindowLayoutFullScreen failed: %{public}s', JSON.stringify(e));
        });
      }).catch((e: Error): void => {
        hilog.error(DOMAIN, HI_LOG_TAG, 'getMainWindow failed: %{public}s', JSON.stringify(e));
      });
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, HI_LOG_TAG, '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, HI_LOG_TAG, '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, HI_LOG_TAG, '%{public}s', 'Ability onBackground');
  }

  onConfigurationUpdate(_newConfig: Configuration): void {
    try {
      this.context.eventHub.emit(FLOWDAY_EVENT_CONFIG_CHANGED);
    } catch (_e) {
    }
  }
}