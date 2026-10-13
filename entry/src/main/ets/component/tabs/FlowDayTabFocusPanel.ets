import { FLOW_DAY_CARD_BORDER, FLOW_DAY_CARD_RADIUS } from '../../common/FlowDayCardStyle';
import {
  FLOW_DAY_MOTION_CHIP_SCALE_SELECTED,
  FLOW_DAY_MOTION_DURATION_CHIP_MS
} from '../../common/FlowDayMotion';
import { curves } from '@kit.ArkUI';
import {
  FLOW_DAY_GLASS_BLUR,
  FLOW_DAY_GLASS_BORDER,
  FLOW_DAY_GLASS_PAGE_BG,
  FLOW_DAY_GLASS_SHADOW,
  FLOW_DAY_GLASS_SURFACE,
  FLOW_DAY_GLASS_SURFACE_SOFT,
  FLOW_DAY_GLASS_TINT
} from '../../common/FlowDayGlassStyle';
import { FLOW_DAY_SCREEN_TITLE_PAD_H, FLOW_DAY_SCREEN_TITLE_PAD_TOP } from '../../common/FlowDayTitleBarTokens';
import { FlowDayFocusRingCanvas } from './FlowDayFocusRingCanvas';
import { FlowDayScreenTitleBar } from '../FlowDayAppTitleBar';

/**
 * 「专注」Tab：时长预设、环形倒计时画布、目标文案输入、重置与开始/暂停。
 * 计时器状态由 Index 维护；remainingSeconds 每秒更新驱动 ring 与文案。
 */

const FOCUS_PAGE_PAD_H: number = FLOW_DAY_SCREEN_TITLE_PAD_H;
const FOCUS_PAGE_PAD_TOP: number = FLOW_DAY_SCREEN_TITLE_PAD_TOP;
const FOCUS_PAGE_PAD_BOTTOM: number = 120;
/** 主操作区按钮高度（与重置并排） */
const FOCUS_ACTION_BTN_HEIGHT: number = 48;

@Component
export struct FlowDayTabFocusPanel {
  @Prop goalText: string = '';
  @Prop countdownLabel: string = '';
  @Prop focusRunning: boolean = false;
  @Prop focusMinutes: number = 25;
  @Prop remainingSeconds: number = 25 * 60;
  @Prop accentHex: string = '#7467F7';
  @Prop themePrimary: ResourceColor = '#7467F7';
  @Prop glassMode: boolean = false;
  onGoalChange: (v: string) => void = (_v: string) => {};
  onPresetMinutes: (minutes: number) => void = (_minutes: number) => {};
  onStartOrPause: () => void = () => {};
  onReset: () => void = () => {};

  private isStandardFocusPreset(): boolean {
    const m = this.focusMinutes;
    return m === 5 || m === 15 || m === 25 || m === 45 || m === 60;
  }

  @Builder
  PresetChip(minutes: number, label: ResourceStr) {
    Text(label)
      .fontSize(13)
      .fontWeight(this.focusMinutes === minutes ? FontWeight.Bold : FontWeight.Medium)
      .fontColor(this.focusMinutes === minutes ? $r('app.color.white') : $r('app.color.text_secondary'))
      .padding({
        left: 13,
        right: 13,
        top: 7,
        bottom: 7
      })
      .borderRadius(10)
      .backgroundColor(this.focusMinutes === minutes ? (this.glassMode ? FLOW_DAY_GLASS_TINT : this.themePrimary) :
        (this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface')))
      .borderWidth(1)
      .borderColor(this.focusMinutes === minutes ? this.themePrimary : (this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER))
      .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
      .opacity(this.focusRunning ? 0.48 : 1)
      .scale({
        x: this.focusMinutes === minutes ? FLOW_DAY_MOTION_CHIP_SCALE_SELECTED : 1,
        y: this.focusMinutes === minutes ? FLOW_DAY_MOTION_CHIP_SCALE_SELECTED : 1
      })
      .animation({ duration: FLOW_DAY_MOTION_DURATION_CHIP_MS, curve: curves.cubicBezierCurve(0.25, 0.1, 0.25, 1) })
      .onClick(() => {
        if (!this.focusRunning) {
          this.onPresetMinutes(minutes);
        }
      })
  }

  build() {
    // 顶栏固定在上，Scroll 内为预设 / 圆环 / 输入 / 操作按钮
    Column() {
      Column() {
        FlowDayScreenTitleBar({
          titleRes: $r('app.string.tab_focus')
        })
      }
      .width('100%')
      .padding({
        left: FOCUS_PAGE_PAD_H,
        right: FOCUS_PAGE_PAD_H,
        top: FOCUS_PAGE_PAD_TOP
      })

      Scroll() {
        Column({ space: 16 }) {
        Scroll() {
          Row({ space: 8 }) {
            this.PresetChip(5, $r('app.string.minute_5_short'))
            this.PresetChip(15, $r('app.string.minute_15_short'))
            this.PresetChip(25, $r('app.string.minute_25_short'))
            this.PresetChip(45, $r('app.string.minute_45_short'))
            this.PresetChip(60, $r('app.string.minute_60_short'))
          }
          .padding({ right: 2, left: 2 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')

        if (!this.isStandardFocusPreset() && !this.focusRunning) {
          Text(`${this.focusMinutes}${$r('app.string.focus_custom_minutes_suffix')}`)
            .fontSize(12)
            .fontColor($r('app.color.text_muted'))
            .width('100%')
        }

        // 单卡片：倒计时圆环 + 分隔线 + 目标与操作，与上方时长预设形成「一块会话面板」
        Column({ space: 0 }) {
          Stack({ alignContent: Alignment.Center }) {
            FlowDayFocusRingCanvas({
              sessionTotalSeconds: this.focusMinutes * 60,
              remainingSeconds: this.remainingSeconds,
              accentHex: this.accentHex
            })
            Column({ space: 6 }) {
              Text(this.countdownLabel)
                .fontSize(34)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
              Text($r('app.string.focus_ring_caption'))
                .fontSize(13)
                .fontColor($r('app.color.text_muted'))
            }
          }
          .width('100%')
          .padding({ top: 8, bottom: 10 })

          Column()
            .width('100%')
            .height(1)
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : $r('app.color.border_subtle'))

          Column({ space: 12 }) {
            Text($r('app.string.focus_immersive_title'))
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_muted'))
              .letterSpacing(0.3)
              .width('100%')

            TextInput({ text: this.goalText, placeholder: $r('app.string.focus_goal_placeholder_new') })
              .width('100%')
              .height(46)
              .fontSize(15)
              .fontColor($r('app.color.text_primary'))
              .padding({ left: 14, right: 14 })
              .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface'))
              .borderRadius(12)
              .borderWidth(1)
              .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
              .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
              .enabled(!this.focusRunning)
              .onChange((value: string) => {
                this.onGoalChange(value);
              })

            Row({ space: 10 }) {
              Button() {
                Text('↻')
                  .fontSize(20)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.themePrimary)
              }
              .type(ButtonType.Normal)
              .width(FOCUS_ACTION_BTN_HEIGHT)
              .height(FOCUS_ACTION_BTN_HEIGHT)
              .flexShrink(0)
              .borderRadius(12)
              .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : '#00000000')
              .borderWidth(1)
              .borderColor(this.themePrimary)
              .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
              .stateStyles({
                pressed: {
                  .opacity(0.86)
                    .scale({ x: 0.94, y: 0.94 })
                },
                normal: {
                  .opacity(1)
                    .scale({ x: 1, y: 1 })
                }
              })
              .onClick(() => {
                this.onReset();
              })

              Button(this.focusRunning ? $r('app.string.focus_pause_chip') : $r('app.string.focus_start_chip'))
                .type(ButtonType.Normal)
                .layoutWeight(1)
                .height(FOCUS_ACTION_BTN_HEIGHT)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.white'))
                .borderRadius(12)
                .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_TINT : this.themePrimary)
                .borderWidth(this.glassMode ? 1 : 0)
                .borderColor(FLOW_DAY_GLASS_BORDER)
                .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
                .stateStyles({
                  pressed: {
                    .opacity(0.9)
                      .scale({ x: 0.98, y: 0.98 })
                  },
                  normal: {
                    .opacity(1)
                      .scale({ x: 1, y: 1 })
                  }
                })
                .onClick(() => {
                  this.onStartOrPause();
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding({
            left: 16,
            right: 16,
            top: 14,
            bottom: 16
          })
        }
        .width('100%')
        .borderRadius(FLOW_DAY_CARD_RADIUS)
        .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
        .borderWidth(1)
        .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
        .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
        .shadow(this.glassMode ? {
          radius: 18,
          color: FLOW_DAY_GLASS_SHADOW,
          offsetX: 0,
          offsetY: 8
        } : {
          radius: 12,
          color: '#0D1B2A12',
          offsetX: 0,
          offsetY: 6
        })
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .padding({
          left: FOCUS_PAGE_PAD_H,
          right: FOCUS_PAGE_PAD_H,
          top: 22,
          bottom: FOCUS_PAGE_PAD_BOTTOM
        })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_PAGE_BG : $r('app.color.page_background_soft'))
  }
}
