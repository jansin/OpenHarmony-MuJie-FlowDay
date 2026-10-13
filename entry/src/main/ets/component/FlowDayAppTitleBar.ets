import {
  FLOW_DAY_TITLE_BAR_HEIGHT,
  FLOW_DAY_TITLE_COLOR,
  FLOW_DAY_TITLE_FONT_SIZE,
  FLOW_DAY_TITLE_SIDE_SLOT
} from '../common/FlowDayTitleBarTokens';

/**
 * 通用顶栏：支持仅标题 / 返回+标题 / 完整左右槽位。
 * 标题优先展示 titleStr（非空），否则展示 titleRes。
 */
@Component
struct FlowDayAppTitleBarBackButton {
  backBorderColor: ResourceColor = '#E6ECFA';
  onTap: () => void = () => {};

  build() {
    Column() {
      Image($r('app.media.flowday_icon_chevron_back'))
        .width(22)
        .height(22)
        .objectFit(ImageFit.Contain)
    }
    .width(44)
    .height(44)
    .justifyContent(FlexAlign.Center)
    .borderRadius(22)
    .backgroundColor($r('app.color.surface'))
    .borderWidth(1)
    .borderColor(this.backBorderColor)
    .stateStyles({
      pressed: {
        .opacity(0.88)
          .scale({ x: 0.94, y: 0.94 })
      },
      normal: {
        .opacity(1)
          .scale({ x: 1, y: 1 })
      }
    })
    .onClick((): void => {
      this.onTap();
    })
  }
}

@Component
struct FlowDayAppTitleBarGridIcon {
  iconColor: ResourceColor = $r('app.color.text_primary');
  onTap: () => void = () => {};

  build() {
    Column({ space: 4 }) {
      Row({ space: 4 }) {
        Column()
          .width(5)
          .height(5)
          .borderRadius(2)
          .backgroundColor(this.iconColor)
        Column()
          .width(5)
          .height(5)
          .borderRadius(2)
          .backgroundColor(this.iconColor)
      }
      Row({ space: 4 }) {
        Column()
          .width(5)
          .height(5)
          .borderRadius(2)
          .backgroundColor(this.iconColor)
        Column()
          .width(5)
          .height(5)
          .borderRadius(2)
          .backgroundColor(this.iconColor)
      }
    }
    .padding(10)
    .stateStyles({
      pressed: {
        .opacity(0.82)
          .scale({ x: 0.92, y: 0.92 })
      },
      normal: {
        .opacity(1)
          .scale({ x: 1, y: 1 })
      }
    })
    .onClick((): void => {
      this.onTap();
    })
  }
}

@Component
export struct FlowDayAppTitleBar {
  /** 非空时优先展示（如今日「周五，9」） */
  @Prop titleStr: string = '';
  /** titleStr 为空时使用 */
  @Prop titleRes: ResourceStr = $r('app.string.tab_timeline');
  @Prop showBackButton: boolean = false;
  @Prop showLeadingGrid: boolean = false;
  @Prop showTrailingBell: boolean = false;
  @Prop leadingIconColor: ResourceColor = $r('app.color.text_primary');
  @Prop titleFontSize: number = FLOW_DAY_TITLE_FONT_SIZE;
  @Prop sideSlotWidth: number = FLOW_DAY_TITLE_SIDE_SLOT;
  @Prop titleColor: ResourceColor = FLOW_DAY_TITLE_COLOR;
  @Prop titleFontWeight: FontWeight = FontWeight.Bold;
  onBackTap: () => void = () => {};
  onLeadingTap: () => void = () => {};
  onTrailingTap: () => void = () => {};

  @Builder
  titleBlock() {
    if (this.titleStr.length > 0) {
      Text(this.titleStr)
        .fontSize(this.titleFontSize)
        .fontWeight(this.titleFontWeight)
        .fontColor(this.titleColor)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
    } else {
      Text(this.titleRes)
        .fontSize(this.titleFontSize)
        .fontWeight(this.titleFontWeight)
        .fontColor(this.titleColor)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
    }
  }

  build() {
    if (!this.showBackButton && !this.showLeadingGrid && !this.showTrailingBell) {
      Row() {
        Column() {
          this.titleBlock()
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .height(FLOW_DAY_TITLE_BAR_HEIGHT)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
    } else {
      Row() {
        if (this.showBackButton) {
          Column() {
            FlowDayAppTitleBarBackButton({
              onTap: (): void => {
                this.onBackTap();
              }
            })
          }
          .width(this.sideSlotWidth)
          .height(FLOW_DAY_TITLE_BAR_HEIGHT)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else if (this.showLeadingGrid) {
          Column() {
            FlowDayAppTitleBarGridIcon({
              iconColor: this.leadingIconColor,
              onTap: (): void => {
                this.onLeadingTap();
              }
            })
          }
          .width(this.sideSlotWidth)
          .height(FLOW_DAY_TITLE_BAR_HEIGHT)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          Blank()
            .width(this.sideSlotWidth)
            .height(FLOW_DAY_TITLE_BAR_HEIGHT)
        }

        Column() {
          this.titleBlock()
        }
        .layoutWeight(1)
        .padding({ left: 6, right: 6 })
        .justifyContent(FlexAlign.Center)

        if (this.showTrailingBell) {
          Column() {
            Image($r('app.media.flowday_icon_bell'))
              .width(22)
              .height(22)
              .opacity(0.88)
          }
          .width(this.sideSlotWidth)
          .height(FLOW_DAY_TITLE_BAR_HEIGHT)
          .justifyContent(FlexAlign.Center)
          .stateStyles({
            pressed: {
              .opacity(0.75)
                .scale({ x: 0.92, y: 0.92 })
            },
            normal: {
              .opacity(1)
                .scale({ x: 1, y: 1 })
            }
          })
          .onClick((): void => {
            this.onTrailingTap();
          })
        } else {
          Blank()
            .width(this.sideSlotWidth)
            .height(FLOW_DAY_TITLE_BAR_HEIGHT)
        }
      }
      .width('100%')
      .height(FLOW_DAY_TITLE_BAR_HEIGHT)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
    }
  }
}

/**
 * 应用内页面统一顶栏：
 * - 无返回：仅居中标题（不显示网格、铃铛）。
 * - 有返回：左侧返回 + 居中标题；可选二级页铃铛（showTrailingBellWhenDetail）。
 */
@Component
export struct FlowDayScreenTitleBar {
  @Prop titleStr: string = '';
  @Prop titleRes: ResourceStr = $r('app.string.tab_timeline');
  @Prop showBackButton: boolean = false;
  /** 仅当需要在一级页展示外观入口时使用（默认关闭） */
  @Prop showLeadingGrid: boolean = false;
  /** 仅当需要在一级页展示提醒铃铛时使用（默认关闭） */
  @Prop showTrailingBell: boolean = false;
  @Prop showTrailingBellWhenDetail: boolean = false;

  onBackTap: () => void = () => {};
  onLeadingTap: () => void = () => {};
  onTrailingTap: () => void = () => {};

  build() {
    FlowDayAppTitleBar({
      titleStr: this.titleStr,
      titleRes: this.titleRes,
      showBackButton: this.showBackButton,
      showLeadingGrid: this.showBackButton ? false : this.showLeadingGrid,
      showTrailingBell: this.showBackButton ? this.showTrailingBellWhenDetail : this.showTrailingBell,
      leadingIconColor: FLOW_DAY_TITLE_COLOR,
      titleFontSize: FLOW_DAY_TITLE_FONT_SIZE,
      titleColor: FLOW_DAY_TITLE_COLOR,
      sideSlotWidth: FLOW_DAY_TITLE_SIDE_SLOT,
      onBackTap: (): void => {
        this.onBackTap();
      },
      onLeadingTap: (): void => {
        this.onLeadingTap();
      },
      onTrailingTap: (): void => {
        this.onTrailingTap();
      }
    })
  }
}
