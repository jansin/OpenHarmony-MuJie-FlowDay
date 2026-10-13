import {
  FLOW_DAY_GLASS_BLUR,
  FLOW_DAY_GLASS_BORDER,
  FLOW_DAY_GLASS_SHADOW,
  FLOW_DAY_GLASS_SURFACE
} from '../../common/FlowDayGlassStyle';
import {
  FLOW_DAY_MOTION_DURATION_NAV_MS,
  FLOW_DAY_MOTION_NAV_ICON_ACTIVE,
  FLOW_DAY_MOTION_NAV_ICON_IDLE
} from '../../common/FlowDayMotion';
import { FlowDayIndexTheme } from '../FlowDayIndexTheme';
import { curves } from '@kit.ArkUI';

/**
 * 底部导航：五个 Tab（时间线 / 任务 / 专注 / 复盘 / 设置）。
 * mainTabIndex 与主页 @State 双向绑定；选中态以主题色、字重与图标尺寸区分（无底部横条）。
 */

@Component
export struct FlowDayMainBottomNav {
  @Link mainTabIndex: number;
  @Prop themePrimary: ResourceColor = '#7467F7';
  @Prop glassMode: boolean = false;
  @Prop themeKey: string = 'forest';
  @Prop themeDark: boolean = false;
  onTabSelect: (index: number) => void = (_index: number) => {
  };

  private getNavBackground(): ResourceColor {
    if (this.glassMode) {
      return FLOW_DAY_GLASS_SURFACE;
    }
    return FlowDayIndexTheme.surface(this.themeKey, this.themeDark);
  }

  @Builder
  NavItem(tabIndex: number, icon: Resource, activeIcon: Resource, label: ResourceStr) {
    Column({ space: 2 }) {
      Image(this.mainTabIndex === tabIndex ? activeIcon : icon)
        .width(this.mainTabIndex === tabIndex ? FLOW_DAY_MOTION_NAV_ICON_ACTIVE : FLOW_DAY_MOTION_NAV_ICON_IDLE)
        .height(this.mainTabIndex === tabIndex ? FLOW_DAY_MOTION_NAV_ICON_ACTIVE : FLOW_DAY_MOTION_NAV_ICON_IDLE)
        .animation({ duration: FLOW_DAY_MOTION_DURATION_NAV_MS, curve: curves.cubicBezierCurve(0.25, 0.1, 0.25, 1) })
      Text(label)
        .fontSize(10)
        .fontWeight(this.mainTabIndex === tabIndex ? FontWeight.Medium : FontWeight.Regular)
        .maxLines(1)
        .fontColor(this.mainTabIndex === tabIndex ? this.themePrimary :
          FlowDayIndexTheme.chromeMuted(this.themeKey, this.themeDark))
        .animation({ duration: FLOW_DAY_MOTION_DURATION_NAV_MS, curve: curves.cubicBezierCurve(0.25, 0.1, 0.25, 1) })
    }
    .width('20%')
    .height(64)
    .justifyContent(FlexAlign.Center)
    .stateStyles({
      pressed: {
        .opacity(0.82)
          .scale({ x: 0.94, y: 0.94 })
      },
      normal: {
        .opacity(1)
          .scale({ x: 1, y: 1 })
      }
    })
    .onClick(() => {
      this.onTabSelect(tabIndex);
    })
  }

  build() {
    Row() {
      this.NavItem(0, $r('app.media.flowday_icon_home'), $r('app.media.flowday_icon_home_active'),
        $r('app.string.tab_timeline'))
      this.NavItem(1, $r('app.media.flowday_icon_tasks'), $r('app.media.flowday_icon_tasks_active'),
        $r('app.string.tab_tasks'))
      this.NavItem(2, $r('app.media.flowday_icon_focus'), $r('app.media.flowday_icon_focus_active'),
        $r('app.string.tab_focus'))
      this.NavItem(3, $r('app.media.flowday_icon_review'), $r('app.media.flowday_icon_review_active'),
        $r('app.string.tab_review'))
      this.NavItem(4, $r('app.media.flowday_icon_settings'), $r('app.media.flowday_icon_settings_active'),
        $r('app.string.tab_settings'))
    }
    .width('100%')
    .height(this.glassMode ? 85 : 72)
    .justifyContent(FlexAlign.SpaceEvenly)
    .alignItems(VerticalAlign.Center)
    .backgroundColor(this.getNavBackground())
    .borderWidth({ top: 1 })
    .borderColor({ top: this.glassMode ? FLOW_DAY_GLASS_BORDER : $r('app.color.border_subtle') })
    .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.glassMode ? {
      radius: 30,
      color: '#15000000',
      offsetY: -10
    } : {
      radius: 0,
      color: '#00000000',
      offsetY: 0
    })
  }
}
