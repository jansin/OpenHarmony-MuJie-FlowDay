import { FLOW_DAY_CARD_BORDER, FLOW_DAY_CARD_RADIUS } from '../../common/FlowDayCardStyle';

/**
 * 桌面卡片入口页：通过 LocalStorageProp 读取 FormAbility 写入的简报字段（状态、下一任务、专注时长等）。
 * 支持 2*2 紧凑布局和 2*4 展开布局。
 */

@Entry
@Component
struct FlowDayCard {
  @LocalStorageProp('cardStatus') cardStatus: string = '';
  @LocalStorageProp('cardNextTask') cardNextTask: string = '';
  @LocalStorageProp('cardFocusTime') cardFocusTime: string = '';
  @LocalStorageProp('cardCompletion') cardCompletion: string = '';
  @LocalStorageProp('cardOpenTasks') cardOpenTasks: string = '';
  @LocalStorageProp('cardDimension') cardDimension: string = '2*2';

  private isWideCard(): boolean {
    return this.cardDimension === '2*4';
  }

  build() {
    if (this.isWideCard()) {
      this.buildWideCard();
    } else {
      this.buildCompactCard();
    }
  }

  @Builder
  buildCompactCard() {
    Column({ space: 6 }) {
      Row() {
        Text($r('app.string.form_card_title'))
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .layoutWeight(1)
        Text(this.cardStatus.length > 0 ? this.cardStatus : '—')
          .fontSize(9)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.white'))
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(FLOW_DAY_CARD_RADIUS)
          .backgroundColor($r('app.color.primary'))
      }
      .width('100%')

      Text($r('app.string.next_task'))
        .fontSize(8)
        .fontColor($r('app.color.text_secondary'))
      Text(this.cardNextTask.length > 0 ? this.cardNextTask : '—')
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Row({ space: 8 }) {
        Column({ space: 1 }) {
          Text(this.cardFocusTime.length > 0 ? this.cardFocusTime : '--:--')
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.secondary'))
          Text($r('app.string.focus_time'))
            .fontSize(7)
            .fontColor($r('app.color.text_secondary'))
        }
        .layoutWeight(1)

        Column({ space: 1 }) {
          Text(this.cardCompletion.length > 0 ? this.cardCompletion : '0%')
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))
          Text($r('app.string.completion_rate'))
            .fontSize(7)
            .fontColor($r('app.color.text_secondary'))
        }
        .layoutWeight(1)
      }
      .width('100%')
      .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Start)
    .padding(8)
    .width('100%')
    .height('100%')
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .borderWidth(1)
    .borderColor(FLOW_DAY_CARD_BORDER)
    .backgroundColor($r('app.color.surface'))
  }

  @Builder
  buildWideCard() {
    Column({ space: 8 }) {
      Row() {
        Text($r('app.string.form_card_title'))
          .fontSize(11)
          .fontColor($r('app.color.text_secondary'))
          .layoutWeight(1)
        Text(this.cardStatus.length > 0 ? this.cardStatus : '—')
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.white'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(FLOW_DAY_CARD_RADIUS)
          .backgroundColor($r('app.color.primary'))
      }
      .width('100%')

      Text($r('app.string.next_task'))
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
      Text(this.cardNextTask.length > 0 ? this.cardNextTask : '—')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Row({ space: 12 }) {
        Column({ space: 2 }) {
          Text(this.cardFocusTime.length > 0 ? this.cardFocusTime : '--:--')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.secondary'))
          Text($r('app.string.focus_time'))
            .fontSize(9)
            .fontColor($r('app.color.text_secondary'))
        }
        .layoutWeight(1)

        Column({ space: 2 }) {
          Text(this.cardCompletion.length > 0 ? this.cardCompletion : '0%')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.primary'))
          Text($r('app.string.completion_rate'))
            .fontSize(9)
            .fontColor($r('app.color.text_secondary'))
        }
        .layoutWeight(1)

        Column({ space: 2 }) {
          Text(this.cardOpenTasks.length > 0 ? this.cardOpenTasks : '0')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.warning'))
          Text($r('app.string.open_tasks'))
            .fontSize(9)
            .fontColor($r('app.color.text_secondary'))
        }
        .layoutWeight(1)
      }
      .width('100%')
      .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Start)
    .padding(12)
    .width('100%')
    .height('100%')
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .borderWidth(1)
    .borderColor(FLOW_DAY_CARD_BORDER)
    .backgroundColor($r('app.color.surface'))
  }
}
