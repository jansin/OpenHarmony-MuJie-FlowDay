import { FlowLogic } from '../common/FlowLogic';
import {
  FLOW_TASK_MANUAL_PLACEHOLDER,
  FLOW_TEMPLATES,
  FlowDayRecord,
  FlowDaySnapshot,
  FlowDayStore,
  FlowReminder,
  FlowTask,
  FlowTemplate,
  TimelineItem,
  AiConfig,
  AiProviderType
} from '../common/FlowTypes';

export interface FlowDaySnapshotDraft {
  selectedDateKey: string;
  currentStatus: string;
  focusMinutes: number;
  remainingSeconds: number;
  currentFocus: string;
  manualTaskPriority: string;
  taskFilter: string;
  taskSearchQuery: string;
  timelineFilter: string;
  generatedReview: string;
  exportSummary: string;
  quickCapture: string;
  manualTaskTitle: string;
  reminderTitle: string;
  reminderTime: string;
  timelineQuickExpanded: boolean;
  tasks: FlowTask[];
  timeline: TimelineItem[];
  reminders: FlowReminder[];
}

export interface FlowDayStoreDraft {
  selectedDateKey: string;
  records: FlowDayRecord[];
  hasCompletedOnboarding: boolean;
  customTemplates: FlowTemplate[];
  selectedThemeKey: string;
  appearanceMode: string;
  aiSplitUrl: string;
  aiProvider: string;
  aiApiKey: string;
  aiBaseUrl: string;
  aiModel: string;
  customTemplateName: string;
  periodReportTitle: string;
  periodReportText: string;
}

export interface FlowDayLoadedStoreDraft {
  records: FlowDayRecord[];
  selectedDateKey: string;
  hasCompletedOnboarding: boolean;
  customTemplates: FlowTemplate[];
  selectedThemeKey: string;
  appearanceMode: string;
  aiSplitUrl: string;
  aiProvider: string;
  aiApiKey: string;
  aiBaseUrl: string;
  aiModel: string;
  customTemplateName: string;
  currentSnapshot?: FlowDaySnapshot;
}

export interface FlowDayTaskMutationResult {
  tasks: FlowTask[];
  targetTask?: FlowTask;
}

export interface FlowDayReminderMutationResult {
  reminders: FlowReminder[];
  targetReminder?: FlowReminder;
}

export class FlowDayIndexLogic {
  static buildSnapshot(draft: FlowDaySnapshotDraft): FlowDaySnapshot {
    return {
      selectedDateKey: draft.selectedDateKey,
      currentStatus: draft.currentStatus,
      focusMinutes: draft.focusMinutes,
      remainingSeconds: draft.remainingSeconds,
      currentFocus: draft.currentFocus,
      manualTaskPriority: draft.manualTaskPriority,
      taskFilter: draft.taskFilter,
      taskSearchQuery: draft.taskSearchQuery,
      timelineFilter: draft.timelineFilter,
      generatedReview: draft.generatedReview,
      exportSummary: draft.exportSummary,
      quickCapture: draft.quickCapture,
      manualTaskTitle: draft.manualTaskTitle,
      reminderDraftTitle: draft.reminderTitle,
      reminderDraftTime: draft.reminderTime,
      timelineQuickExpanded: draft.timelineQuickExpanded,
      tasks: draft.tasks,
      timeline: draft.timeline,
      reminders: draft.reminders
    };
  }

  static buildStore(draft: FlowDayStoreDraft): FlowDayStore {
    return {
      selectedDateKey: draft.selectedDateKey,
      records: draft.records,
      hasCompletedOnboarding: draft.hasCompletedOnboarding,
      customTemplates: draft.customTemplates,
      selectedThemeKey: draft.selectedThemeKey,
      appearanceMode: draft.appearanceMode,
      aiSplitUrl: draft.aiSplitUrl,
      aiConfig: {
        provider: draft.aiProvider as AiProviderType,
        apiKey: draft.aiApiKey,
        baseUrl: draft.aiBaseUrl,
        model: draft.aiModel
      } as AiConfig,
      customTemplateName: draft.customTemplateName,
      periodReportTitle: draft.periodReportTitle,
      periodReportText: draft.periodReportText
    };
  }

  static upsertRecord(records: FlowDayRecord[], selectedDateKey: string, snapshot: FlowDaySnapshot): FlowDayRecord[] {
    const record: FlowDayRecord = {
      dateKey: selectedDateKey,
      dateLabel: FlowLogic.getDateLabel(selectedDateKey),
      snapshot: snapshot
    };
    const exists = records.some((item: FlowDayRecord) => item.dateKey === selectedDateKey);
    if (exists) {
      return records.map((item: FlowDayRecord) => item.dateKey === selectedDateKey ? record : item);
    }
    return [record, ...records];
  }

  static getOrCreateRecord(records: FlowDayRecord[], dateKey: string): FlowDayRecord {
    return records.find((item: FlowDayRecord) => item.dateKey === dateKey) || FlowLogic.createRecord(dateKey, false);
  }

  static hasRecord(records: FlowDayRecord[], dateKey: string): boolean {
    return records.some((item: FlowDayRecord) => item.dateKey === dateKey);
  }

  static normalizeLoadedStore(store: FlowDayStore): FlowDayLoadedStoreDraft {
    const todayKey = FlowLogic.getDateKey();
    const tomorrowKey = FlowLogic.getDateKey(1);
    const records = store.records ?? [];
    const withToday = records.some((item: FlowDayRecord) => item.dateKey === todayKey) ?
      records :
      [FlowLogic.createRecord(todayKey, false), ...records];
    const withTomorrow = withToday.some((item: FlowDayRecord) => item.dateKey === tomorrowKey) ?
      withToday :
      [...withToday, FlowLogic.createRecord(tomorrowKey, false)];
    const selectedDateKey = store.selectedDateKey ?? todayKey;
    const currentRecord = withTomorrow.find((item: FlowDayRecord) => item.dateKey === selectedDateKey) ||
      withTomorrow.find((item: FlowDayRecord) => item.dateKey === todayKey);
    const hasCompletedOnboarding = store.hasCompletedOnboarding ?? false;

    return {
      records: withTomorrow,
      selectedDateKey: selectedDateKey,
      hasCompletedOnboarding: hasCompletedOnboarding,
      customTemplates: store.customTemplates ?? [],
      selectedThemeKey: store.selectedThemeKey ?? 'forest',
      appearanceMode: store.appearanceMode ?? 'system',
      aiSplitUrl: store.aiSplitUrl ?? '',
      aiProvider: store.aiConfig?.provider ?? 'custom',
      aiApiKey: store.aiConfig?.apiKey ?? '',
      aiBaseUrl: store.aiConfig?.baseUrl ?? '',
      aiModel: store.aiConfig?.model ?? '',
      customTemplateName: store.customTemplateName ?? '',
      currentSnapshot: currentRecord === undefined ? undefined : currentRecord.snapshot
    };
  }

  /** 同 dateKey 以导入侧覆盖本地，其余保留；结果按日期降序 */
  static mergeDayRecordLists(localRecords: FlowDayRecord[], importedRecords: FlowDayRecord[]): FlowDayRecord[] {
    const result: FlowDayRecord[] = localRecords.slice();
    for (let i = 0; i < importedRecords.length; i++) {
      const ir = importedRecords[i];
      if (ir.dateKey === undefined || ir.dateKey.length === 0) {
        continue;
      }
      let replaced = false;
      for (let j = 0; j < result.length; j++) {
        if (result[j].dateKey === ir.dateKey) {
          result[j] = ir;
          replaced = true;
          break;
        }
      }
      if (!replaced) {
        result.push(ir);
      }
    }
    return FlowLogic.sortFlowDayRecordsByDateDesc(result);
  }

  /** 按名称去重追加，保留本地同名模板 */
  static mergeTemplateLists(local: FlowTemplate[], remote: FlowTemplate[]): FlowTemplate[] {
    const out: FlowTemplate[] = local.slice();
    const names: string[] = [];
    for (let i = 0; i < local.length; i++) {
      names.push(local[i].name);
    }
    for (let j = 0; j < remote.length; j++) {
      const t = remote[j];
      if (names.indexOf(t.name) >= 0) {
        continue;
      }
      names.push(t.name);
      out.push(t);
    }
    return out;
  }

  /**
   * 合并导入：日记录按日期键与导入合并（同日以备份为准）；主题 / 外观 / AI / 报告等保留本机。
   */
  static mergeImportedStore(local: FlowDayStore, imported: FlowDayStore): FlowDayStore {
    const mergedRecords = FlowDayIndexLogic.mergeDayRecordLists(local.records ?? [], imported.records ?? []);
    const sk = local.selectedDateKey;
    let selectedDateKey = sk;
    let foundSel = false;
    for (let i = 0; i < mergedRecords.length; i++) {
      if (mergedRecords[i].dateKey === sk) {
        foundSel = true;
        break;
      }
    }
    if (!foundSel && mergedRecords.length > 0) {
      selectedDateKey = mergedRecords[0].dateKey;
    }
    const out: FlowDayStore = {
      selectedDateKey: selectedDateKey,
      records: mergedRecords,
      hasCompletedOnboarding: local.hasCompletedOnboarding ?? true,
      customTemplates: FlowDayIndexLogic.mergeTemplateLists(local.customTemplates ?? [], imported.customTemplates ?? []),
      selectedThemeKey: local.selectedThemeKey ?? 'forest',
      appearanceMode: local.appearanceMode ?? 'system',
      aiSplitUrl: local.aiSplitUrl ?? '',
      aiConfig: local.aiConfig,
      customTemplateName: local.customTemplateName ?? '',
      periodReportTitle: local.periodReportTitle,
      periodReportText: local.periodReportText
    };
    return out;
  }

  static getDoneCount(tasks: FlowTask[]): number {
    return FlowLogic.getDoneCount(tasks);
  }

  static getOpenCount(tasks: FlowTask[]): number {
    return FlowLogic.getOpenCount(tasks);
  }

  static getCompletionRate(tasks: FlowTask[]): number {
    return FlowLogic.getCompletionRate(tasks);
  }

  static getNextTask(tasks: FlowTask[]): string {
    return FlowLogic.getNextTask(tasks);
  }

  static getStatusHint(currentStatus: string, nextTask: string): string {
    if (currentStatus === '专注中') {
      return `保持降噪，当前只推进：${nextTask}`;
    }
    if (currentStatus === '通勤中') {
      return `适合听摘要或处理轻任务，下一步：${nextTask}`;
    }
    if (currentStatus === '会议中') {
      return `保留会议提醒，会后优先整理：${nextTask}`;
    }
    if (currentStatus === '学习中') {
      return `按一个知识块推进，下一步：${nextTask}`;
    }
    return `先恢复精力，稍后回到：${nextTask}`;
  }

  static getReviewText(tasks: FlowTask[]): string {
    if (tasks.length === 0) {
      return '今天还没有任务，适合先写下 1 个最小行动。';
    }
    const openCount = FlowDayIndexLogic.getOpenCount(tasks);
    if (openCount === 0) {
      return '今日任务已完成，可以进入复盘并安排明天的第一件事。';
    }
    const completionRate = FlowDayIndexLogic.getCompletionRate(tasks);
    if (completionRate >= 60) {
      return `完成率 ${completionRate}%，剩余 ${openCount} 项。建议只保留一个收尾任务。`;
    }
    return `完成率 ${completionRate}%，剩余 ${openCount} 项。建议把「${FlowDayIndexLogic.getNextTask(tasks)}」放到下一段专注。`;
  }

  static getFilteredTasks(tasks: FlowTask[], filter: string, searchQuery: string): FlowTask[] {
    return FlowLogic.getFilteredTasks(tasks, filter, searchQuery);
  }

  static getFilteredTimeline(timeline: TimelineItem[], filter: string): TimelineItem[] {
    return FlowLogic.getFilteredTimeline(timeline, filter);
  }

  static archiveDoneTasks(tasks: FlowTask[]): FlowTask[] {
    return tasks.filter((task: FlowTask) => !task.done);
  }

  static getSortedReminders(reminders: FlowReminder[]): FlowReminder[] {
    return FlowLogic.sortRemindersByTime(reminders);
  }

  static getOpenReminderCount(reminders: FlowReminder[]): number {
    return reminders.filter((reminder: FlowReminder) => !reminder.done).length;
  }

  /** 无 dateKey 的旧数据用 anchorWhenMissingDateKey 作为所属日参与调度判断 */
  static getReminderScheduleKindFor(reminder: FlowReminder, anchorWhenMissingDateKey: string, todayKey: string,
    nowTimeLabel: string): string {
    const anchor = reminder.dateKey !== undefined && reminder.dateKey.length > 0 ? reminder.dateKey :
      anchorWhenMissingDateKey;
    return FlowLogic.getReminderScheduleKind(reminder, anchor, todayKey, nowTimeLabel);
  }

  static isReminderDue(reminder: FlowReminder, anchorWhenMissingDateKey: string, todayKey: string,
    currentTimeLabel: string): boolean {
    return FlowDayIndexLogic.getReminderScheduleKindFor(reminder, anchorWhenMissingDateKey, todayKey,
      currentTimeLabel) === 'due';
  }

  static getDueReminderCount(reminders: FlowReminder[], anchorWhenMissingDateKey: string, todayKey: string,
    currentTimeLabel: string): number {
    return reminders.filter((reminder: FlowReminder) => {
      return FlowDayIndexLogic.isReminderDue(reminder, anchorWhenMissingDateKey, todayKey, currentTimeLabel);
    }).length;
  }

  static getDeviceAction(
    device: string,
    focusRunning: boolean,
    remainingLabel: string,
    openCount: number,
    completionRate: number,
    currentStatus: string
  ): string {
    if (device === '手表') {
      return focusRunning ? `继续 ${remainingLabel} 专注` : '开始专注或休息';
    }
    if (device === '平板') {
      return `展开任务看板，${openCount} 项待处理`;
    }
    if (device === '智慧屏') {
      return `晚间复盘：完成率 ${completionRate}%`;
    }
    return `快速记录：${currentStatus}`;
  }

  static buildReminder(titleDraft: string, timeDraft: string, fallbackTitle: string, fallbackTime: string,
    dateKey: string, linkedTaskId?: number): FlowReminder {
    const title = titleDraft.trim().length > 0 ? titleDraft.trim() : fallbackTitle;
    const atRaw = timeDraft.trim().length > 0 ? timeDraft.trim() : fallbackTime;
    const remindAt = FlowLogic.normalizeReminderTimeLabel(atRaw);
    const r: FlowReminder = {
      id: Date.now(),
      title: title,
      remindAt: remindAt,
      done: false,
      dateKey: dateKey,
      createdAt: Date.now()
    };
    if (linkedTaskId !== undefined && linkedTaskId >= 0) {
      r.linkedTaskId = linkedTaskId;
    }
    return r;
  }

  static completeReminder(reminders: FlowReminder[], targetId: number): FlowDayReminderMutationResult {
    const targetReminder = reminders.find((reminder: FlowReminder) => reminder.id === targetId);
    return {
      reminders: reminders.map((reminder: FlowReminder) => {
        if (reminder.id !== targetId) {
          return reminder;
        }
        const doneOne: FlowReminder = {
          id: reminder.id,
          title: reminder.title,
          remindAt: reminder.remindAt,
          done: true,
          dateKey: reminder.dateKey,
          repeatType: reminder.repeatType,
          linkedTaskId: reminder.linkedTaskId,
          createdAt: reminder.createdAt
        };
        return doneOne;
      }),
      targetReminder: targetReminder
    };
  }

  static deleteReminder(reminders: FlowReminder[], targetId: number): FlowReminder[] {
    return reminders.filter((reminder: FlowReminder) => reminder.id !== targetId);
  }

  static buildTemplateTask(template: FlowTemplate): FlowTask {
    return {
      id: Date.now(),
      title: template.taskTitle,
      time: template.name,
      status: template.status,
      priority: template.priority,
      done: false
    };
  }

  static buildCustomTemplate(name: string, status: string, focusMinutes: number, taskTitle: string, priority: string): FlowTemplate {
    return {
      name: name,
      status: status,
      focusMinutes: focusMinutes,
      taskTitle: taskTitle,
      priority: priority,
      accent: '#5B5B55'
    };
  }

  static buildCapturedTasks(capturedTasks: string[], currentStatus: string): FlowTask[] {
    const baseId = Date.now();
    return capturedTasks.map((title: string, index: number): FlowTask => {
      return {
        id: baseId + index,
        title: title,
        time: index === 0 ? '下一步' : `行动 ${index + 1}`,
        status: currentStatus,
        priority: index === 0 ? '重要' : '普通',
        done: false
      };
    });
  }

  static toggleTask(tasks: FlowTask[], targetId: number): FlowDayTaskMutationResult {
    const targetTask = tasks.find((task: FlowTask) => task.id === targetId);
    return {
      tasks: tasks.map((task: FlowTask) => {
        if (task.id === targetId) {
          return {
            id: task.id,
            title: task.title,
            time: task.time,
            status: task.status,
            priority: task.priority,
            done: !task.done
          };
        }
        return task;
      }),
      targetTask: targetTask
    };
  }

  static cycleTaskPriority(tasks: FlowTask[], targetId: number): FlowTask[] {
    return tasks.map((task: FlowTask) => {
      if (task.id !== targetId) {
        return task;
      }
      const nextPriority = task.priority === '紧急' ? '重要' : task.priority === '重要' ? '普通' : '紧急';
      return {
        id: task.id,
        title: task.title,
        time: task.time,
        status: task.status,
        priority: nextPriority,
        done: task.done
      };
    });
  }

  static updateTask(tasks: FlowTask[], targetId: number, title: string, time: string, priority: string): FlowTask[] {
    return tasks.map((task: FlowTask) => {
      if (task.id !== targetId) {
        return task;
      }
      return {
        id: task.id,
        title: title,
        time: time,
        status: task.status,
        priority: priority,
        done: task.done
      };
    });
  }

  static getTask(tasks: FlowTask[], targetId: number): FlowTask | undefined {
    return tasks.find((task: FlowTask) => task.id === targetId);
  }

  static deleteTask(tasks: FlowTask[], targetId: number): FlowDayTaskMutationResult {
    return {
      tasks: tasks.filter((task: FlowTask) => task.id !== targetId),
      targetTask: FlowDayIndexLogic.getTask(tasks, targetId)
    };
  }

  static buildManualTask(title: string, status: string, priority: string): FlowTask {
    return {
      id: Date.now(),
      title: title,
      time: FLOW_TASK_MANUAL_PLACEHOLDER,
      status: status,
      priority: priority,
      done: false
    };
  }

  static upsertCustomTemplate(customTemplates: FlowTemplate[], template: FlowTemplate): FlowTemplate[] {
    return [template, ...customTemplates.filter((item: FlowTemplate) => item.name !== template.name)];
  }

  static deleteCustomTemplate(customTemplates: FlowTemplate[], template: FlowTemplate): FlowTemplate[] {
    return customTemplates.filter((item: FlowTemplate) => {
      return item.name !== template.name || item.taskTitle !== template.taskTitle;
    });
  }

  static buildOpenTasksSummary(tasks: FlowTask[]): string {
    const openTasks = tasks
      .filter((task: FlowTask) => !task.done)
      .map((task: FlowTask) => `${task.priority}：${task.title}`)
      .slice(0, 3)
      .join('；');
    return openTasks.length > 0 ? openTasks : '暂无未完成任务';
  }

  static getAllTemplates(customTemplates: FlowTemplate[]): FlowTemplate[] {
    return [...FLOW_TEMPLATES, ...customTemplates];
  }

  static isCustomTemplate(customTemplates: FlowTemplate[], template: FlowTemplate): boolean {
    return customTemplates.some((item: FlowTemplate) => {
      return item.name === template.name && item.taskTitle === template.taskTitle;
    });
  }

  static getHistoryRecords(records: FlowDayRecord[]): FlowDayRecord[] {
    const todayKey = FlowLogic.getDateKey();
    const tomorrowKey = FlowLogic.getDateKey(1);
    return records.filter((item: FlowDayRecord) => {
      return item.dateKey !== todayKey && item.dateKey !== tomorrowKey;
    }).slice(0, 3);
  }

}
