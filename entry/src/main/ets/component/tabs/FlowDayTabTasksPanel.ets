import {
  FLOW_DAY_CARD_BORDER,
  FLOW_DAY_CARD_RADIUS,
  FLOW_DAY_TAB_FAB_ICON,
  FLOW_DAY_TAB_FAB_RADIUS,
  FLOW_DAY_TAB_FAB_SIZE
} from '../../common/FlowDayCardStyle';
import {
  FLOW_DAY_MOTION_CHIP_SCALE_SELECTED,
  FLOW_DAY_MOTION_DURATION_CHIP_MS,
  FLOW_DAY_MOTION_DURATION_MICRO_MS,
  FLOW_DAY_MOTION_TASK_CARD_DONE_SCALE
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
import { FlowDayTabSelectors } from './FlowDayTabSelectors';
import { FlowTask, flowTaskHasDisplayPriority, flowTaskHasDisplayTime } from '../../common/FlowTypes';
import { FLOW_DAY_SCREEN_TITLE_PAD_H, FLOW_DAY_SCREEN_TITLE_PAD_TOP } from '../../common/FlowDayTitleBarTokens';
import { FlowDayScreenTitleBar } from '../FlowDayAppTitleBar';

/**
 * 「任务」Tab：搜索栏、筛选 Chip、当日任务列表（FlowDayFlatTaskCard）与新建 FAB。
 * displayTasks / taskFilter / taskSearchQuery 由 Index 计算或持有后传入。
 */

const PAGE_PAD_H: number = FLOW_DAY_SCREEN_TITLE_PAD_H;
const PAGE_PAD_TOP: number = FLOW_DAY_SCREEN_TITLE_PAD_TOP;
const PAGE_PAD_BOTTOM: number = 120;

@Component
struct FlowDayTaskFilterChip {
  @Prop label: ResourceStr = '';
  @Prop selected: boolean = false;
  @Prop themePrimary: ResourceColor = '#7467F7';
  @Prop glassMode: boolean = false;
  onTap: () => void = () => {};

  build() {
    Text(this.label)
      .fontSize(13)
      .fontWeight(this.selected ? FontWeight.Bold : FontWeight.Regular)
      .fontColor(this.selected ? $r('app.color.white') : $r('app.color.text_secondary'))
      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
      .borderRadius(FLOW_DAY_CARD_RADIUS)
      .borderWidth(1)
      .borderColor(this.selected ? this.themePrimary : (this.glassMode ? FLOW_DAY_GLASS_BORDER : $r('app.color.border_subtle')))
      .backgroundColor(this.selected ? (this.glassMode ? FLOW_DAY_GLASS_TINT : this.themePrimary) :
        (this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface')))
      .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
      .scale({
        x: this.selected ? FLOW_DAY_MOTION_CHIP_SCALE_SELECTED : 1,
        y: this.selected ? FLOW_DAY_MOTION_CHIP_SCALE_SELECTED : 1
      })
      .animation({ duration: FLOW_DAY_MOTION_DURATION_CHIP_MS, curve: curves.cubicBezierCurve(0.25, 0.1, 0.25, 1) })
      .onClick(() => {
        this.onTap();
      })
  }
}

@Component
struct FlowDayFlatTaskCard {
  task: FlowTask = {
    id: 0,
    title: '',
    time: '',
    status: '',
    priority: '',
    done: false
  };
  accentIndex: number = 0;
  themePrimary: ResourceColor = $r('app.color.primary');
  glassMode: boolean = false;
  onToggle: (id: number) => void = (_id: number) => {};
  onEdit: (id: number) => void = (_id: number) => {};
  onCyclePriority: (id: number) => void = (_id: number) => {};
  onDelete: (id: number) => void = (_id: number) => {};

  private accentColor(): string {
    const palette: string[] = ['#7467F7', '#9A90FF', '#C9C5FF'];
    return palette[this.accentIndex % 3];
  }

  private emitToggle(): void {
    this.onToggle(this.task.id);
  }

  build() {
    Column({ space: 0 }) {
      Row() {
        Column()
          .width(this.task.done ? 3 : 4)
          .height(42)
          .borderRadius(2)
          .backgroundColor(this.accentColor())
          .animation({ duration: FLOW_DAY_MOTION_DURATION_MICRO_MS, curve: curves.cubicBezierCurve(0.25, 0.1, 0.25, 1) })

        Row({ space: 12 }) {
          Image($r('app.media.flowday_icon_clipboard'))
            .width(20)
            .height(20)

          Column({ space: 6 }) {
            Text(this.task.title)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.task.done ? $r('app.color.text_muted') : $r('app.color.text_primary'))
              .decoration({
                type: this.task.done ? TextDecorationType.LineThrough : TextDecorationType.None
              })
              .maxLines(2)
              .lineHeight(21)
              .width('100%')

            Row({ space: 6 }) {
              if (!flowTaskHasDisplayTime(this.task.time)) {
                Text($r('app.string.task_time_not_set'))
                  .fontSize(12)
                  .fontColor($r('app.color.text_muted'))
              } else {
                Text(this.task.time)
                  .fontSize(12)
                  .fontColor($r('app.color.text_muted'))
              }
              if (flowTaskHasDisplayPriority(this.task.priority)) {
                Text('·')
                  .fontSize(12)
                  .fontColor($r('app.color.text_muted'))
                Text(this.task.priority)
                  .fontSize(11)
                  .fontColor($r('app.color.text_secondary'))
                  .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                  .borderRadius(FLOW_DAY_CARD_RADIUS)
                  .backgroundColor($r('app.color.tag_bg'))
              }
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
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
        .constraintSize({ minHeight: 66 })
        .layoutWeight(1)
        .alignItems(VerticalAlign.Center)
        .padding({ left: 12, right: 14, top: 12, bottom: 10 })
        .onClick(() => {
          this.emitToggle();
        })
      }
      .width('100%')

      Column()
        .width('100%')
        .height(1)
        .backgroundColor($r('app.color.border_subtle'))

      Row() {
        Blank()
          .width(20)
        Row({ space: 8 }) {
          Text($r('app.string.edit_task'))
            .fontSize(12)
            .fontColor(this.themePrimary)
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .borderRadius(FLOW_DAY_CARD_RADIUS)
            .backgroundColor($r('app.color.surface_muted'))
            .onClick(() => {
              this.onEdit(this.task.id);
            })
          Text('·')
            .fontSize(14)
            .fontColor($r('app.color.text_muted'))
            .padding({ top: 6 })
          Text($r('app.string.change_priority'))
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .borderRadius(FLOW_DAY_CARD_RADIUS)
            .backgroundColor($r('app.color.surface_muted'))
            .onClick(() => {
              this.onCyclePriority(this.task.id);
            })
          Text('·')
            .fontSize(14)
            .fontColor($r('app.color.text_muted'))
            .padding({ top: 6 })
          Text($r('app.string.delete_task'))
            .fontSize(12)
            .fontColor($r('app.color.danger_text'))
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .borderRadius(FLOW_DAY_CARD_RADIUS)
            .backgroundColor($r('app.color.danger_bg'))
            .onClick(() => {
              this.onDelete(this.task.id);
            })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.End)
        .padding({ right: 10, top: 2, bottom: 8 })
      }
      .width('100%')
    }
    .width('100%')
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
    .clip(true)
  }
}

@Component
export struct FlowDayTabTasksPanel {
  @Prop taskSearchQuery: string = '';
  @Prop taskFilter: string = '';
  @Prop displayTasks: FlowTask[] = [];
  @Prop scopeDateLabel: string = '';
  /** 当前日期是否完全没有任何任务（与筛选结果无关） */
  @Prop tasksEmpty: boolean = true;
  @Prop themePrimary: ResourceColor = '#7467F7';
  @Prop glassMode: boolean = false;
  onOpenAddTask: () => void = () => {};
  onTaskSearchQueryChange: (v: string) => void = (_v: string) => {};
  onTaskFilterChange: (v: string) => void = (_v: string) => {};
  onToggleTask: (id: number) => void = (_id: number) => {};
  onEditTask: (id: number) => void = (_id: number) => {};
  onCycleTaskPriority: (id: number) => void = (_id: number) => {};
  onRequestDeleteTask: (id: number) => void = (_id: number) => {};
  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        // 顶栏 + 搜索 / 筛选 + 列表区域（底部 padding 避让底栏）
        Column() {
          FlowDayScreenTitleBar({
            titleRes: $r('app.string.tasks_page_title')
          })
        }
        .width('100%')
        .padding({
          left: PAGE_PAD_H,
          right: PAGE_PAD_H,
          top: PAGE_PAD_TOP
        })

        Scroll() {
          Column({ space: 18 }) {
          Column({ space: 6 }) {
            Row({ space: 4 }) {
              Text(`${this.scopeDateLabel}`)
                .fontSize(13)
                .fontColor($r('app.color.text_muted'))
              Text(' · ')
                .fontSize(13)
                .fontColor($r('app.color.text_muted'))
              Text(`${this.displayTasks.length}`)
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.themePrimary)
              Text($r('app.string.tasks_showing_suffix'))
                .fontSize(13)
                .fontColor($r('app.color.text_muted'))
            }
            .width('100%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          Column({ space: 10 }) {
            Row({ space: 10 }) {
              Image($r('app.media.flowday_icon_search'))
                .width(18)
                .height(18)
                .opacity(0.55)

              TextInput({ text: this.taskSearchQuery, placeholder: $r('app.string.tasks_search_placeholder_new') })
                .layoutWeight(1)
                .height(34)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .backgroundColor($r('app.color.transparent'))
                .borderWidth(0)
                .padding({ left: 0, right: 0, top: 0, bottom: 0 })
                .onChange((value: string) => {
                  this.onTaskSearchQueryChange(value);
                })
            }
            .width('100%')
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .borderRadius(FLOW_DAY_CARD_RADIUS)
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted'))
            .borderWidth(1)
            .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
            .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
            .alignItems(VerticalAlign.Center)

            Scroll() {
              Row({ space: 8 }) {
                FlowDayTaskFilterChip({
                  label: $r('app.string.filter_all'),
                  selected: this.taskFilter === '全部',
                  themePrimary: this.themePrimary,
                  glassMode: this.glassMode,
                  onTap: (): void => {
                    this.onTaskFilterChange('全部');
                  }
                })
                FlowDayTaskFilterChip({
                  label: $r('app.string.filter_todo'),
                  selected: this.taskFilter === '待办',
                  themePrimary: this.themePrimary,
                  glassMode: this.glassMode,
                  onTap: (): void => {
                    this.onTaskFilterChange('待办');
                  }
                })
                FlowDayTaskFilterChip({
                  label: $r('app.string.filter_high'),
                  selected: this.taskFilter === '高优先',
                  themePrimary: this.themePrimary,
                  glassMode: this.glassMode,
                  onTap: (): void => {
                    this.onTaskFilterChange('高优先');
                  }
                })
                FlowDayTaskFilterChip({
                  label: $r('app.string.filter_done'),
                  selected: this.taskFilter === '已完成',
                  themePrimary: this.themePrimary,
                  glassMode: this.glassMode,
                  onTap: (): void => {
                    this.onTaskFilterChange('已完成');
                  }
                })
              }
              .padding({ top: 2, bottom: 2 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          Text($r('app.string.home_today_tasks'))
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')

          if (this.displayTasks.length === 0) {
            Column({ space: 12 }) {
              if (this.tasksEmpty) {
                Text($r('app.string.home_today_tasks_empty_title'))
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text($r('app.string.home_today_tasks_empty_hint'))
                  .fontSize(13)
                  .fontColor($r('app.color.text_muted'))
                  .lineHeight(20)
                Button($r('app.string.add_task_dialog_title'))
                  .height(40)
                  .width(140)
                  .borderRadius(20)
                  .backgroundColor(this.themePrimary)
                  .fontColor($r('app.color.white'))
                  .fontSize(14)
                  .margin({ top: 8 })
                  .onClick(() => {
                    this.onOpenAddTask();
                  })
              } else {
                Text($r('app.string.no_matching_tasks_title'))
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text($r('app.string.no_matching_tasks_detail'))
                  .fontSize(13)
                  .fontColor($r('app.color.text_muted'))
                  .lineHeight(20)
              }
            }
            .width('100%')
            .padding(20)
            .alignItems(HorizontalAlign.Center)
            .borderRadius(FLOW_DAY_CARD_RADIUS)
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
            .borderWidth(1)
            .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
            .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
          } else {
            Column({ space: 10 }) {
              ForEach(FlowDayTabSelectors.sortedTasksForTimeline(this.displayTasks),
                (task: FlowTask, idx: number) => {
                  FlowDayFlatTaskCard({
                    task: task,
                    accentIndex: idx,
                    themePrimary: this.themePrimary,
                    glassMode: this.glassMode,
                    onToggle: (id: number): void => {
                      this.onToggleTask(id);
                    },
                    onEdit: (id: number): void => {
                      this.onEditTask(id);
                    },
                    onCyclePriority: (id: number): void => {
                      this.onCycleTaskPriority(id);
                    },
                    onDelete: (id: number): void => {
                      this.onRequestDeleteTask(id);
                    }
                  })
                }, (task: FlowTask) => `task-panel-${task.id}-${task.done ? 1 : 0}-${task.priority}-${task.time}-${task.title}`)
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
            top: 22,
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
