import { FLOW_DAY_CARD_BORDER, FLOW_DAY_CARD_RADIUS } from '../../common/FlowDayCardStyle';
import {
  FLOW_DAY_GLASS_BLUR,
  FLOW_DAY_GLASS_BORDER,
  FLOW_DAY_GLASS_PAGE_BG,
  FLOW_DAY_GLASS_SHADOW,
  FLOW_DAY_GLASS_SURFACE
} from '../../common/FlowDayGlassStyle';
import { FLOW_DAY_SCREEN_TITLE_PAD_H, FLOW_DAY_SCREEN_TITLE_PAD_TOP } from '../../common/FlowDayTitleBarTokens';
import { FlowDayRecord, FlowTopPriorityStat } from '../../common/FlowTypes';
import { FlowLogic } from '../../common/FlowLogic';
import { FlowDayScreenTitleBar } from '../FlowDayAppTitleBar';
import { FlowDayPercentRingCanvas } from './FlowDayPercentRingCanvas';

/**
 * 「复盘」Tab：今日与周期维度的统计卡片、周完成率柱状图、环形完成度与优先级摘要等。
 * mergedRecords / doneCount 由 Index 汇总传入；内部用 FlowLogic 做 streak、七日率等计算。
 */

interface FlowReviewWeekSlot {
  dateKey: string;
  rate: number;
}

@Component
struct FlowDayReviewMiniStatCard {
  icon: Resource = $r('app.media.flowday_icon_tasks');
  value: string = '';
  label: ResourceStr = '';
  glassMode: boolean = false;

  build() {
    Column({ space: 0 }) {
      Column() {
        Image(this.icon)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
      }
      .width('100%')
      .height(22)
      .justifyContent(FlexAlign.Center)

      Text(this.value)
        .fontSize(19)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ top: 8 })

      Column() {
        Text(this.label)
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_muted'))
          .textAlign(TextAlign.Center)
          .maxLines(2)
          .lineHeight(15)
          .width('100%')
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
      .constraintSize({ minHeight: 32 })
      .padding({ top: 4 })
    }
    .width('100%')
    .height(112)
    .padding({ left: 4, right: 4, top: 10, bottom: 10 })
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Center)
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .borderWidth(1)
    .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.glassMode ? {
      radius: 14,
      color: FLOW_DAY_GLASS_SHADOW,
      offsetX: 0,
      offsetY: 7
    } : {
      radius: 0,
      color: '#00000000',
      offsetX: 0,
      offsetY: 0
    })
  }
}

@Component
struct FlowDayWeekBarColumn {
  slot: FlowReviewWeekSlot = { dateKey: '', rate: 0 };
  weekMax: number = 1;
  themePrimary: ResourceColor = '#7467F7';

  private barHeight(): number {
    const denom = Math.max(this.weekMax, 1);
    const raw = Math.round((this.slot.rate / denom) * 68);
    if (this.slot.rate <= 0) {
      return 8;
    }
    return Math.max(12, Math.min(raw, 68));
  }

  private isToday(): boolean {
    return this.slot.dateKey === FlowLogic.getDateKey();
  }

  build() {
    Column({ space: 8 }) {
      Blank()
        .layoutWeight(1)
      Column()
        .width(9)
        .height(this.barHeight())
        .borderRadius(5)
        .backgroundColor(this.isToday() ? this.themePrimary : $r('app.color.timeline_line'))
      if (this.isToday()) {
        Text($r('app.string.review_chart_today_short'))
          .fontSize(10)
          .fontColor(this.themePrimary)
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
      } else {
        Text(FlowLogic.getWeekdayShortZh(this.slot.dateKey))
          .fontSize(10)
          .fontColor($r('app.color.text_muted'))
          .maxLines(1)
      }
    }
    .width('100%')
    .height(96)
    .layoutWeight(1)
  }
}

@Component
export struct FlowDayTabReviewPanel {
  @Prop mergedRecords: FlowDayRecord[] = [];
  @Prop doneCount: number = 0;
  @Prop themePrimary: ResourceColor = '#7467F7';
  @Prop accentHex: string = '#7467F7';
  @Prop glassMode: boolean = false;
  private todayKeyCached(): string {
    return FlowLogic.getDateKey();
  }

  private streakValue(): number {
    return FlowLogic.computePerfectDayStreak(this.mergedRecords, this.todayKeyCached());
  }

  private weekSlots(): FlowReviewWeekSlot[] {
    const tk = this.todayKeyCached();
    const rates = FlowLogic.getDailyCompletionRatesNDays(this.mergedRecords, 7, tk);
    const slots: FlowReviewWeekSlot[] = [];
    for (let s = 0; s < 7; s++) {
      slots.push({
        dateKey: FlowLogic.addDaysToDateKey(tk, -(7 - 1 - s)),
        rate: rates[s]
      });
    }
    return slots;
  }

  private weekMaxRate(): number {
    const slots = this.weekSlots();
    let m = 1;
    for (let i = 0; i < slots.length; i++) {
      if (slots[i].rate > m) {
        m = slots[i].rate;
      }
    }
    return m;
  }

  private avgFocus7(): number {
    return FlowLogic.getAverageFocusMinutesLastNDays(this.mergedRecords, 7, this.todayKeyCached());
  }

  private focusCount7(): number {
    return FlowLogic.getFocusSessionCountLastNDays(this.mergedRecords, 7, this.todayKeyCached());
  }

  private bestWeekday(): number {
    return FlowLogic.getBestWeekdayForCompletion(this.mergedRecords, 30, this.todayKeyCached());
  }

  private bestWeekdayLabel(): string {
    const weekdays: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    return weekdays[this.bestWeekday()];
  }

  private rate30Avg(): number {
    return FlowLogic.getAverageCompletionRateLastNDays(this.mergedRecords, 30, this.todayKeyCached());
  }

  private rate30Rounded(): number {
    return Math.min(100, Math.max(0, Math.round(this.rate30Avg())));
  }

  private topPrioritySnap(): FlowTopPriorityStat {
    return FlowLogic.getTopPriorityLastNDays(this.mergedRecords, 30, this.todayKeyCached());
  }

  @Builder
  priorityBlock(tp: FlowTopPriorityStat) {
    Column({ space: 12 }) {
      Text($r('app.string.review_top_priority_title'))
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))

      Row({ space: 14 }) {
        Column() {
          Image($r('app.media.flowday_icon_tasks'))
            .width(22)
            .height(22)
        }
        .width(40)
        .height(40)
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)
        .backgroundColor($r('app.color.surface_blue'))

        Column({ space: 6 }) {
          Text(tp.label.length > 0 ? tp.label : '—')
          .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text($r('app.string.review_top_priority_sub'))
            .fontSize(13)
            .fontColor($r('app.color.text_muted'))
          if (tp.count > 0) {
            Row({ space: 4 }) {
              Text(`${tp.count}`)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.themePrimary)
              Text($r('app.string.review_top_priority_entries_unit'))
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.themePrimary)
            }
            .margin({ top: 4 })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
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
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .borderWidth(1)
    .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column() {
      // 顶栏 + 滚动仪表盘（迷你指标卡 → 周图 → 环形与优先级块）
      Column() {
        FlowDayScreenTitleBar({
          titleRes: $r('app.string.review_page_title')
        })
      }
      .width('100%')
      .padding({
        left: FLOW_DAY_SCREEN_TITLE_PAD_H,
        right: FLOW_DAY_SCREEN_TITLE_PAD_H,
        top: FLOW_DAY_SCREEN_TITLE_PAD_TOP
      })

      Scroll() {
        Column({ space: 14 }) {
        Text($r('app.string.review_page_subtitle'))
          .fontSize(13)
          .fontColor($r('app.color.text_muted'))
          .width('100%')

        Row({ space: 8 }) {
          FlowDayReviewMiniStatCard({
            icon: $r('app.media.flowday_icon_flame'),
            value: `${this.streakValue()}`,
            label: $r('app.string.review_dashboard_streak'),
            glassMode: this.glassMode
          })
            .layoutWeight(1)

          FlowDayReviewMiniStatCard({
            icon: $r('app.media.flowday_icon_tasks'),
            value: `${this.doneCount}`,
            label: $r('app.string.review_dashboard_done_today'),
            glassMode: this.glassMode
          })
            .layoutWeight(1)

          FlowDayReviewMiniStatCard({
            icon: $r('app.media.flowday_icon_focus'),
            value: this.avgFocus7() > 0 ? `${this.avgFocus7()}′` : '—',
            label: $r('app.string.review_dashboard_avg_focus'),
            glassMode: this.glassMode
          })
            .layoutWeight(1)

          FlowDayReviewMiniStatCard({
            icon: $r('app.media.flowday_icon_focus'),
            value: `${this.focusCount7()}`,
            label: $r('app.string.focus_runs_label'),
            glassMode: this.glassMode
          })
            .layoutWeight(1)

          FlowDayReviewMiniStatCard({
            icon: $r('app.media.flowday_icon_calendar'),
            value: this.bestWeekdayLabel(),
            label: $r('app.string.review_dashboard_best_day'),
            glassMode: this.glassMode
          })
            .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        Column({ space: 12 }) {
          Text($r('app.string.review_chart_this_week'))
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))

          Row() {
            ForEach(this.weekSlots(), (slot: FlowReviewWeekSlot) => {
              FlowDayWeekBarColumn({
                slot: slot,
                weekMax: this.weekMaxRate(),
                themePrimary: this.themePrimary
              })
            }, (slot: FlowReviewWeekSlot) => `rw-${slot.dateKey}`)
          }
          .width('100%')
          .alignItems(VerticalAlign.Bottom)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 14 })
        .borderRadius(FLOW_DAY_CARD_RADIUS)
        .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
        .borderWidth(1)
        .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
        .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
        .alignItems(HorizontalAlign.Start)

        Column({ space: 12 }) {
          Text($r('app.string.review_30day_card_title'))
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))

          Row({ space: 14 }) {
            Stack({ alignContent: Alignment.Center }) {
              FlowDayPercentRingCanvas({
                percent: this.rate30Rounded(),
                accentHex: this.accentHex,
                trackHex: '#EEF0FF',
                ringSize: 92,
                strokeWidth: 8
              })
              Text(`${this.rate30Rounded()}%`)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.themePrimary)
            }
            .width(92)
            .height(92)

            Column({ space: 8 }) {
              Text($r('app.string.review_30day_card_subtitle'))
                .fontSize(13)
                .fontColor($r('app.color.text_muted'))
                .lineHeight(20)
                .width('100%')
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)
            .justifyContent(FlexAlign.Center)
          }
          .width('100%')
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 14 })
        .borderRadius(FLOW_DAY_CARD_RADIUS)
        .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
        .borderWidth(1)
        .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
        .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
        .alignItems(HorizontalAlign.Start)

        this.priorityBlock(this.topPrioritySnap())
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .padding({
          left: 20,
          right: 20,
          top: 14,
          bottom: 32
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
