import {
  FLOW_DAY_CARD_BORDER,
  FLOW_DAY_CARD_RADIUS,
  FLOW_DAY_TAB_FAB_ICON,
  FLOW_DAY_TAB_FAB_RADIUS,
  FLOW_DAY_TAB_FAB_SIZE
} from '../../common/FlowDayCardStyle';
import {
  FLOW_DAY_GLASS_BLUR,
  FLOW_DAY_GLASS_BORDER,
  FLOW_DAY_GLASS_PAGE_BG,
  FLOW_DAY_GLASS_SHADOW,
  FLOW_DAY_GLASS_SURFACE,
  FLOW_DAY_GLASS_SURFACE_SOFT,
  FLOW_DAY_GLASS_TINT
} from '../../common/FlowDayGlassStyle';
import { FlowLogic } from '../../common/FlowLogic';
import { FlowTask, flowTaskHasDisplayTime } from '../../common/FlowTypes';
import { FLOW_DAY_SCREEN_TITLE_PAD_H, FLOW_DAY_SCREEN_TITLE_PAD_TOP } from '../../common/FlowDayTitleBarTokens';
import { FlowDayScreenTitleBar } from '../FlowDayAppTitleBar';
import { FlowDayTabSelectors } from './FlowDayTabSelectors';
import {
  FLOW_DAY_MOTION_DURATION_MICRO_MS,
  FLOW_DAY_MOTION_TASK_CARD_DONE_SCALE
} from '../../common/FlowDayMotion';
import { curves } from '@kit.ArkUI';

/**
 * 「时间线」Tab：顶栏 + 可滚动首页内容（横向打卡卡、今日进度、任务列表等）+ 右下角新建任务 FAB。
 * 数据与回调均由 Index 注入；本组件只负责布局与展示。
 */

const PAGE_PAD_H: number = FLOW_DAY_SCREEN_TITLE_PAD_H;
const PAGE_PAD_TOP: number = FLOW_DAY_SCREEN_TITLE_PAD_TOP;
const PAGE_PAD_BOTTOM: number = 124;
/** 首页横向「今日打卡 / 连胜」卡片宽度与高度（略加宽便于展示文案） */
const HOME_TOP_CARD_WIDTH: number = 280;
const HOME_TOP_CARD_HEIGHT: number = 133;

/** 参考图「进行中」列表：分类 + 标题 + 时间 + 右侧勾选 */
@Component
struct FlowDayReferenceHomeTaskCard {
  task: FlowTask = {
    id: 0,
    title: '',
    time: '',
    status: '',
    priority: '',
    done: false
  };
  themePrimary: ResourceColor = $r('app.color.primary');
  glassMode: boolean = false;
  onToggle: (id: number) => void = (_id: number) => {};

  build() {
    Row({ space: 12 }) {
      Column({ space: 4 }) {
        if (this.task.priority.length > 0) {
          Text(this.task.priority)
            .fontSize(12)
            .fontColor('#98A1B3')
            .fontWeight(FontWeight.Regular)
            .width('100%')
        } else if (this.task.status.length > 0) {
          Text(this.task.status)
            .fontSize(12)
            .fontColor('#98A1B3')
            .fontWeight(FontWeight.Regular)
            .width('100%')
        } else {
          Text($r('app.string.home_task_category_default'))
            .fontSize(12)
            .fontColor('#98A1B3')
            .fontWeight(FontWeight.Regular)
            .width('100%')
        }

        Text(this.task.title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.task.done ? $r('app.color.text_muted') : '#10295A')
          .decoration({
            type: this.task.done ? TextDecorationType.LineThrough : TextDecorationType.None
          })
          .maxLines(2)
          .lineHeight(19)
          .width('100%')

        if (!flowTaskHasDisplayTime(this.task.time)) {
          Text($r('app.string.task_time_not_set'))
            .fontSize(12)
            .fontColor('#98A1B3')
            .width('100%')
        } else {
          Text(this.task.time)
            .fontSize(12)
            .fontColor('#98A1B3')
            .width('100%')
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Column() {
        if (this.task.done) {
          Column() {
            Image($r('app.media.flowday_icon_check'))
              .width(16)
              .height(16)
          }
          .width(28)
          .height(28)
          .borderRadius(FLOW_DAY_CARD_RADIUS)
          .justifyContent(FlexAlign.Center)
          .backgroundColor($r('app.color.task_checkbox_done_bg'))
        } else {
          Column()
            .width(26)
            .height(26)
            .borderRadius(13)
            .borderWidth(2)
            .borderColor($r('app.color.timeline_pending'))
        }
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding({
      left: 12,
      right: 12,
      top: 10,
      bottom: 10
    })
    .constraintSize({ minHeight: 70 })
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .borderWidth(1)
    .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.glassMode ? {
      radius: 16,
      color: FLOW_DAY_GLASS_SHADOW,
      offsetX: 0,
      offsetY: 8
    } : {
      radius: 0,
      color: '#00000000',
      offsetX: 0,
      offsetY: 0
    })
    .scale({
      x: this.task.done ? FLOW_DAY_MOTION_TASK_CARD_DONE_SCALE : 1,
      y: this.task.done ? FLOW_DAY_MOTION_TASK_CARD_DONE_SCALE : 1
    })
    .animation({ duration: FLOW_DAY_MOTION_DURATION_MICRO_MS, curve: curves.cubicBezierCurve(0.25, 0.1, 0.25, 1) })
    .stateStyles({
      pressed: {
        .opacity(0.9)
      },
      normal: {
        .opacity(1)
      }
    })
    .onClick(() => {
      this.onToggle(this.task.id);
    })
  }
}

@Component
export struct FlowDayTabTimelinePanel {
  @Prop selectedDateKey: string = '';
  @Prop tasks: FlowTask[] = [];
  /** 当前所选日下最近一条未完成提醒的简述；空则不展示 */
  @Prop nextReminderLine: string = '';
  @Prop themePrimary: ResourceColor = $r('app.color.primary');
  @Prop glassMode: boolean = false;
  @Prop streakCount: number = 0;
  onOpenAddTask: () => void = () => {};
  onToggleTask: (id: number) => void = (_id: number) => {};
  /** 「进行中 ›」跳转任务 Tab */
  onOpenTasksTab: () => void = () => {};

  private todayDoneCount(): number {
    return FlowLogic.getDoneCount(this.tasks);
  }

  private todayProgressPercent(): number {
    if (this.tasks.length === 0) {
      return 0;
    }
    return Math.round((this.todayDoneCount() / this.tasks.length) * 100);
  }

  /** 「进行中」区块只展示未完成项；已完成应从列表消失（可在「任务」Tab 查看） */
  private openTasksSortedForHome(): FlowTask[] {
    return FlowDayTabSelectors.sortedTasksForTimeline(FlowDayTabSelectors.openTasksOnly(this.tasks));
  }

  build() {
    // Stack：底层为页面主体，顶层为 FAB（贴右下角）
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        // 顶栏（标题随选中日期变化）
        Column() {
          FlowDayScreenTitleBar({
            titleStr: FlowLogic.getHomeHeaderCenterLabel(this.selectedDateKey),
            titleRes: $r('app.string.tab_timeline')
          })
        }
        .width('100%')
        .padding({
          left: PAGE_PAD_H,
          right: PAGE_PAD_H,
          top: PAGE_PAD_TOP
        })

        Scroll() {
          Column({ space: 0 }) {
            Column({ space: 14 }) {
              Text($r('app.string.home_headline_habits'))
                .fontSize(26)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .width('100%')
                .lineHeight(34)
                .margin({ top: 0, bottom: 18 })
            }
            .width('100%')

            if (this.nextReminderLine.length > 0) {
              Column({ space: 6 }) {
                Text($r('app.string.home_next_reminder_title'))
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_muted'))
                  .width('100%')
                Text(this.nextReminderLine)
                  .fontSize(14)
                  .fontColor($r('app.color.text_primary'))
                  .width('100%')
                  .lineHeight(20)
              }
              .width('100%')
              .margin({ bottom: 14 })
            }

            Scroll() {
            Row({ space: 16 }) {
              Column({ space: 6 }) {
                Text($r('app.string.home_feature_card_title'))
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.white'))
                  .width('100%')
                  .maxLines(1)
                Text($r('app.string.home_feature_card_subtitle'))
                  .fontSize(12)
                  .fontColor('#DDD9FF')
                  .width('100%')
                  .lineHeight(16)
                  .maxLines(1)

                Blank()
                  .layoutWeight(1)
                  .width('100%')

                Row() {
                  Row({ space: 0 }) {
                    Image($r('app.media.flowday_avatar_blue'))
                      .width(26)
                      .height(26)
                      .borderRadius(13)
                      .borderWidth(2)
                      .borderColor($r('app.color.white'))
                      .margin({ right: -10 })
                    Image($r('app.media.flowday_avatar_red'))
                      .width(26)
                      .height(26)
                      .borderRadius(13)
                      .borderWidth(2)
                      .borderColor($r('app.color.white'))
                      .margin({ right: -10 })
                    Image($r('app.media.flowday_avatar_brown'))
                      .width(26)
                      .height(26)
                      .borderRadius(13)
                      .borderWidth(2)
                      .borderColor($r('app.color.white'))
                  }
                  .layoutWeight(1)

                  Column({ space: 6 }) {
                    Row({ space: 6 }) {
                      Text($r('app.string.home_feature_progress_label'))
                        .fontSize(11)
                        .fontColor('#E8FFFFFF')
                      Text(`${this.todayDoneCount()}/${this.tasks.length === 0 ? 0 : this.tasks.length}`)
                        .fontSize(14)
                        .fontWeight(FontWeight.Bold)
                        .fontColor($r('app.color.white'))
                    }
                    .width('100%')
                    .justifyContent(FlexAlign.End)

                    Stack({ alignContent: Alignment.Start }) {
                      Row()
                        .width('100%')
                        .height(6)
                        .borderRadius(3)
                        .backgroundColor('#33FFFFFF')
                      if (this.todayProgressPercent() > 0) {
                        Row()
                          .width(`${this.todayProgressPercent()}%`)
                          .height(6)
                          .borderRadius(3)
                          .backgroundColor($r('app.color.white'))
                      }
                    }
                    .width(78)
                    .height(6)
                    .clip(true)
                  }
                  .alignItems(HorizontalAlign.End)
                }
                .width('100%')
                .alignItems(VerticalAlign.Bottom)
              }
              .width(HOME_TOP_CARD_WIDTH)
              .constraintSize({ minHeight: HOME_TOP_CARD_HEIGHT, maxHeight: HOME_TOP_CARD_HEIGHT })
              .padding({
                left: 20,
                right: 18,
                top: 16,
                bottom: 14
              })
              .borderRadius(FLOW_DAY_CARD_RADIUS)
              .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_TINT : this.themePrimary)
              .borderWidth(1)
              .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : this.themePrimary)
              .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
              .shadow(this.glassMode ? {
                radius: 22,
                color: FLOW_DAY_GLASS_SHADOW,
                offsetX: 0,
                offsetY: 10
              } : {
                radius: 0,
                color: '#00000000',
                offsetX: 0,
                offsetY: 0
              })
              .justifyContent(FlexAlign.Start)

              // 连胜卡：左文案 + 右侧「火焰 + 天数」胶囊，避免大片留白
              Row({ space: 14 }) {
                Column({ space: 6 }) {
                  Text($r('app.string.home_streak_secondary_title'))
                    .fontSize(17)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.text_primary'))
                    .width('100%')
                  Text($r('app.string.home_streak_secondary_sub'))
                    .fontSize(12)
                    .fontColor($r('app.color.text_muted'))
                    .width('100%')
                    .lineHeight(18)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Start)

                Row({ space: 8 }) {
                  Image($r('app.media.flowday_icon_flame'))
                    .width(26)
                    .height(26)
                  Text(`${this.streakCount}`)
                    .fontSize(30)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.themePrimary)
                }
                .padding({
                  left: 14,
                  right: 16,
                  top: 11,
                  bottom: 11
                })
                .borderRadius(18)
                .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface_purple'))
                .borderWidth(1)
                .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
                .alignItems(VerticalAlign.Center)
              }
              .width(HOME_TOP_CARD_WIDTH)
              .constraintSize({ minHeight: HOME_TOP_CARD_HEIGHT, maxHeight: HOME_TOP_CARD_HEIGHT })
              .padding({
                left: 18,
                right: 16,
                top: 14,
                bottom: 14
              })
              .borderRadius(FLOW_DAY_CARD_RADIUS)
              .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface'))
              .borderWidth(1)
              .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
              .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
              .justifyContent(FlexAlign.Center)
              .alignItems(VerticalAlign.Center)
            }
            .padding({
              left: PAGE_PAD_H,
              right: PAGE_PAD_H
            })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .margin({
            left: -PAGE_PAD_H,
            right: -PAGE_PAD_H
          })

          Row() {
            Text($r('app.string.home_section_in_progress'))
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Blank()
            Text('›')
              .fontSize(24)
              .fontColor(this.themePrimary)
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .padding({ top: 26, bottom: 6 })
          .onClick((): void => {
            this.onOpenTasksTab();
          })

          if (this.tasks.length === 0) {
            Column({ space: 16 }) {
              Text($r('app.string.home_today_tasks_empty_title'))
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .width('100%')
              Text($r('app.string.home_today_tasks_empty_hint'))
                .fontSize(13)
                .fontColor($r('app.color.text_muted'))
                .lineHeight(22)
                .width('100%')
              Button($r('app.string.add_task_dialog_title'))
                .height(40)
                .width(140)
                .borderRadius(20)
                .backgroundColor(this.themePrimary)
                .fontColor($r('app.color.white'))
                .fontSize(14)
                .onClick(() => {
                  this.onOpenAddTask();
                })
            }
            .width('100%')
            .padding(24)
            .borderRadius(FLOW_DAY_CARD_RADIUS)
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
            .borderWidth(1)
            .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
            .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
            .alignItems(HorizontalAlign.Center)
          } else if (this.openTasksSortedForHome().length === 0) {
            Column({ space: 12 }) {
              Text($r('app.string.home_in_progress_all_done_title'))
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .width('100%')
              Text($r('app.string.home_in_progress_all_done_hint'))
                .fontSize(13)
                .fontColor($r('app.color.text_muted'))
                .lineHeight(22)
                .width('100%')
            }
            .width('100%')
            .padding(24)
            .borderRadius(FLOW_DAY_CARD_RADIUS)
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
            .borderWidth(1)
            .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
            .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
          } else {
            Column({ space: 14 }) {
              ForEach(this.openTasksSortedForHome(), (task: FlowTask, idx: number) => {
                FlowDayReferenceHomeTaskCard({
                  task: task,
                  themePrimary: this.themePrimary,
                  glassMode: this.glassMode,
                  onToggle: (id: number): void => {
                    this.onToggleTask(id);
                  }
                })
              }, (task: FlowTask) => `home-task-${task.id}-${task.done ? 1 : 0}-${task.priority}-${task.time}-${task.title}`)
            }
            .width('100%')
          }
          }
          .width('100%')
          .constraintSize({ minHeight: '100%' })
          .justifyContent(FlexAlign.Start)
          .alignItems(HorizontalAlign.Start)
          .padding({
            left: PAGE_PAD_H,
            right: PAGE_PAD_H,
            top: 16,
            bottom: PAGE_PAD_BOTTOM
          })
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')

      Column() {
        Image($r('app.media.flowday_icon_plus'))
          .width(FLOW_DAY_TAB_FAB_ICON)
          .height(FLOW_DAY_TAB_FAB_ICON)
      }
      .width(FLOW_DAY_TAB_FAB_SIZE)
      .height(FLOW_DAY_TAB_FAB_SIZE)
      .borderRadius(FLOW_DAY_TAB_FAB_RADIUS)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_TINT : this.themePrimary)
      .borderWidth(this.glassMode ? 1 : 0)
      .borderColor(FLOW_DAY_GLASS_BORDER)
      .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
      .margin({ right: 22, bottom: 22 })
      .stateStyles({
        pressed: {
          .scale({ x: 0.92, y: 0.92 })
            .opacity(0.9)
        },
        normal: {
          .scale({ x: 1, y: 1 })
            .opacity(1)
        }
      })
      .onClick((): void => {
        this.onOpenAddTask();
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_PAGE_BG : $r('app.color.page_background_soft'))
  }
}
