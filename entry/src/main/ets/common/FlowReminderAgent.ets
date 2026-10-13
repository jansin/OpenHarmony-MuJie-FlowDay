import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { reminderAgentManager } from '@kit.BackgroundTasksKit';
import { notificationManager } from '@kit.NotificationKit';
import { FlowLogic } from './FlowLogic';
import { FlowReminder } from './FlowTypes';

/**
 * 系统代理提醒：到点由系统下发通知；与 FlowReminder 的 agentReminderId 对应以便取消。
 * 需通知权限 + PUBLISH_AGENT_REMINDER；失败时不影响本地列表写入。
 */

export class FlowReminderAgent {
  static notificationIdFromReminder(reminderId: number): number {
    const m = Math.abs(reminderId % 2000000000);
    return m === 0 ? 1 : m;
  }

  static async requestNotificationEnabled(context: common.UIAbilityContext): Promise<boolean> {
    try {
      await notificationManager.requestEnableNotification(context);
      return true;
    } catch (_e) {
      return false;
    }
  }

  static async cancelAgentReminder(agentId: number | undefined): Promise<void> {
    if (agentId === undefined || agentId <= 0) {
      return;
    }
    try {
      await reminderAgentManager.cancelReminder(agentId);
    } catch (e) {
      const err = e as BusinessError;
      if (err.code !== 1700003) {
        void err;
      }
    }
  }

  static cancelIfNeeded(reminder: FlowReminder | undefined): void {
    if (reminder === undefined) {
      return;
    }
    void FlowReminderAgent.cancelAgentReminder(reminder.agentReminderId);
  }

  private static buildOpenAppWantAgent(bundleName: string): reminderAgentManager.WantAgent {
    // 与 EntryAbility 中 routerDetail 参数名一致；须为字面量属性名（ArkTS 不支持计算属性键）
    const wa: reminderAgentManager.WantAgent = {
      pkgName: bundleName,
      abilityName: 'EntryAbility',
      parameters: {
        routerDetail: 'open_reminders'
      }
    };
    return wa;
  }

  /**
   * 在指定日历日 + 时刻发布一次性日历提醒；返回系统 reminderId。
   * 已过期或参数非法时返回 undefined。
   */
  static async publishCalendarOnce(context: common.UIAbilityContext, reminder: FlowReminder,
    dateKey: string): Promise<number | undefined> {
    if (FlowLogic.isReminderDateTimeInPast(dateKey, reminder.remindAt)) {
      return undefined;
    }
    const parts = dateKey.split('-');
    if (parts.length !== 3) {
      return undefined;
    }
    const year = Number(parts[0]);
    const month = Number(parts[1]);
    const day = Number(parts[2]);
    if (Number.isNaN(year) || Number.isNaN(month) || Number.isNaN(day)) {
      return undefined;
    }
    const t = FlowLogic.normalizeReminderTimeLabel(reminder.remindAt);
    const hm = /^(\d{2}):(\d{2})$/.exec(t);
    if (hm === null) {
      return undefined;
    }
    const hour = Number(hm[1]);
    const minute = Number(hm[2]);
    const bundleName = context.abilityInfo.bundleName;
    const req: reminderAgentManager.ReminderRequestCalendar = {
      reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR,
      dateTime: {
        year: year,
        month: month,
        day: day,
        hour: hour,
        minute: minute,
        second: 0
      },
      title: 'FlowDay',
      content: reminder.title,
      notificationId: FlowReminderAgent.notificationIdFromReminder(reminder.id),
      ringDuration: 5,
      wantAgent: FlowReminderAgent.buildOpenAppWantAgent(bundleName)
    };
    try {
      const ok = await FlowReminderAgent.requestNotificationEnabled(context);
      if (!ok) {
        return undefined;
      }
      const rid: number = await reminderAgentManager.publishReminder(req);
      return rid;
    } catch (_e) {
      return undefined;
    }
  }
}
