import { common, ConfigurationConstant } from '@kit.AbilityKit';
import { display } from '@kit.ArkUI';
import {
  FlowDayBackupEnvelope,
  FlowDayRecord,
  FlowDaySnapshot,
  FlowDayStore,
  FlowFormBinding,
  FlowHistoryStats,
  FlowPeriodReport,
  FlowReminder,
  FlowTopPriorityStat,
  FlowTask,
  INITIAL_TASKS,
  INITIAL_TIMELINE,
  ServiceCardData,
  TimelineItem
} from './FlowTypes';
import { FlowDayLang } from './FlowDayLang';
import { FlowTimelineI18n } from './FlowTimelineI18n';

export class FlowLogic {
  static getDateKey(offsetDays: number = 0): string {
    const date = new Date();
    date.setDate(date.getDate() + offsetDays);
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  static getDateLabel(dateKey: string): string {
    const todayKey = FlowLogic.getDateKey(0);
    const tomorrowKey = FlowLogic.getDateKey(1);
    if (dateKey === todayKey) {
      return '今日';
    }
    if (dateKey === tomorrowKey) {
      return '明日';
    }
    return dateKey;
  }

  /** 时间线首页标题：今天 · 5月8日 周五 */
  static getTimelineHeaderLine(dateKey: string): string {
    const parts = dateKey.split('-');
    if (parts.length !== 3) {
      return FlowLogic.getDateLabel(dateKey);
    }
    const year = Number(parts[0]);
    const month = Number(parts[1]);
    const day = Number(parts[2]);
    const date = new Date(year, month - 1, day);
    const weekdays: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    const weekday = weekdays[date.getDay()];
    const todayKey = FlowLogic.getDateKey(0);
    const tomorrowKey = FlowLogic.getDateKey(1);
    let prefix = FlowLogic.getDateLabel(dateKey);
    if (dateKey === todayKey) {
      prefix = '今天';
    } else if (dateKey === tomorrowKey) {
      prefix = '明天';
    }
    return `${prefix} · ${month}月${day}日 ${weekday}`;
  }

  /** 首页抬头副标题：2026年5月9日 星期六（随所选日期变化） */
  static getFullCalendarDateLine(dateKey: string): string {
    const parts = dateKey.split('-');
    if (parts.length !== 3) {
      return FlowLogic.getDateLabel(dateKey);
    }
    const year = Number(parts[0]);
    const month = Number(parts[1]);
    const day = Number(parts[2]);
    const date = new Date(year, month - 1, day);
    const weekdays: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    const weekday = weekdays[date.getDay()];
    return `${year}年${month}月${day}日 ${weekday}`;
  }

  /** 首页主标题：周一 · 5月9日 */
  static getHomeHeroDateHeading(dateKey: string): string {
    const parts = dateKey.split('-');
    if (parts.length !== 3) {
      return FlowLogic.getDateLabel(dateKey);
    }
    const year = Number(parts[0]);
    const month = Number(parts[1]);
    const day = Number(parts[2]);
    const date = new Date(year, month - 1, day);
    const weekdays: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    const weekday = weekdays[date.getDay()];
    return `${weekday} · ${month}月${day}日`;
  }

  /** 首页顶栏居中日期：周五，9（仅星期与日） */
  static getHomeHeaderCenterLabel(dateKey: string): string {
    const parts = dateKey.split('-');
    if (parts.length !== 3) {
      return FlowLogic.getDateLabel(dateKey);
    }
    const year = Number(parts[0]);
    const month = Number(parts[1]);
    const day = Number(parts[2]);
    const date = new Date(year, month - 1, day);
    const weekdays: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    const weekday = weekdays[date.getDay()];
    return `${weekday}，${day}`;
  }

  static addDaysToDateKey(dateKey: string, deltaDays: number): string {
    const parts = dateKey.split('-');
    if (parts.length !== 3) {
      return dateKey;
    }
    const y = Number(parts[0]);
    const m = Number(parts[1]);
    const d = Number(parts[2]);
    const dt = new Date(y, m - 1, d + deltaDays);
    const yy = dt.getFullYear();
    const mm = (dt.getMonth() + 1).toString().padStart(2, '0');
    const dd = dt.getDate().toString().padStart(2, '0');
    return `${yy}-${mm}-${dd}`;
  }

  /**
   * 从今天（或所选日期）向前连续回溯：仅统计「有待办且当日完成率 100%」的归档日。
   * 某日无记录或任务为空则 streak 中止。
   */
  static computePerfectDayStreak(records: FlowDayRecord[], endDateKey: string): number {
    let streak = 0;
    for (let i = 0; i < 366; i++) {
      const key = FlowLogic.addDaysToDateKey(endDateKey, -i);
      const rec = records.find((r: FlowDayRecord): boolean => {
        return r.dateKey === key;
      });
      if (rec === undefined) {
        break;
      }
      const tasks = rec.snapshot.tasks ?? [];
      if (tasks.length === 0) {
        break;
      }
      if (FlowLogic.getCompletionRate(tasks) < 100) {
        break;
      }
      streak++;
    }
    return streak;
  }

  /** endDateKey 起向前 n 天（含）的完成率，顺序为 [最早, …, 最晚=endDateKey] */
  static getDailyCompletionRatesNDays(records: FlowDayRecord[], nDays: number, endDateKey: string): number[] {
    const result: number[] = [];
    for (let i = nDays - 1; i >= 0; i--) {
      const key = FlowLogic.addDaysToDateKey(endDateKey, -i);
      const rec = records.find((r: FlowDayRecord): boolean => r.dateKey === key);
      if (rec === undefined) {
        result.push(0);
        continue;
      }
      result.push(FlowLogic.getCompletionRate(rec.snapshot.tasks ?? []));
    }
    return result;
  }

  /** 近 windowDays 天：仅统计「有任务」的日期的完成率平均 */
  static getAverageCompletionRateLastNDays(records: FlowDayRecord[], windowDays: number, endDateKey: string): number {
    let sum = 0;
    let cnt = 0;
    for (let i = 0; i < windowDays; i++) {
      const key = FlowLogic.addDaysToDateKey(endDateKey, -i);
      const rec = records.find((r: FlowDayRecord): boolean => r.dateKey === key);
      if (rec === undefined) {
        continue;
      }
      const tasks = rec.snapshot.tasks ?? [];
      if (tasks.length === 0) {
        continue;
      }
      sum += FlowLogic.getCompletionRate(tasks);
      cnt++;
    }
    return cnt > 0 ? Math.round(sum / cnt) : 0;
  }

  /** 近 windowDays 天：时间线中存在「专注」关键词的日期，使用当日快照中的 focusMinutes 求平均 */
  static getAverageFocusMinutesLastNDays(records: FlowDayRecord[], windowDays: number, endDateKey: string): number {
    let sum = 0;
    let cnt = 0;
    for (let i = 0; i < windowDays; i++) {
      const key = FlowLogic.addDaysToDateKey(endDateKey, -i);
      const rec = records.find((r: FlowDayRecord): boolean => r.dateKey === key);
      if (rec === undefined) {
        continue;
      }
      const tl = rec.snapshot.timeline ?? [];
      let focusMarks = 0;
      for (let j = 0; j < tl.length; j++) {
        if (FlowTimelineI18n.matchesFocusTimeline(tl[j].title)) {
          focusMarks++;
        }
      }
      if (focusMarks === 0) {
        continue;
      }
      sum += rec.snapshot.focusMinutes;
      cnt++;
    }
    return cnt > 0 ? Math.round(sum / cnt) : 0;
  }

  /** 近 windowDays 天内任务条目的优先级出现次数最多者 */
  static getTopPriorityLastNDays(records: FlowDayRecord[], windowDays: number,
    endDateKey: string): FlowTopPriorityStat {
    const counts: Record<string, number> = {};
    for (let i = 0; i < windowDays; i++) {
      const key = FlowLogic.addDaysToDateKey(endDateKey, -i);
      const rec = records.find((r: FlowDayRecord): boolean => r.dateKey === key);
      if (rec === undefined) {
        continue;
      }
      const tasks = rec.snapshot.tasks ?? [];
      for (let j = 0; j < tasks.length; j++) {
        const p = tasks[j].priority.length > 0 ? tasks[j].priority : '—';
        counts[p] = (counts[p] ?? 0) + 1;
      }
    }
    let bestLabel = '—';
    let bestCount = 0;
    const keys = Object.keys(counts);
    for (let k = 0; k < keys.length; k++) {
      const lbl = keys[k];
      const c = counts[lbl];
      if (c !== undefined && c > bestCount) {
        bestCount = c;
        bestLabel = lbl;
      }
    }
    return { label: bestLabel, count: bestCount };
  }

  /** 近 windowDays 天：专注次数（时间线中存在「专注」关键词的日期计数） */
  static getFocusSessionCountLastNDays(records: FlowDayRecord[], windowDays: number, endDateKey: string): number {
    let count = 0;
    for (let i = 0; i < windowDays; i++) {
      const key = FlowLogic.addDaysToDateKey(endDateKey, -i);
      const rec = records.find((r: FlowDayRecord): boolean => r.dateKey === key);
      if (rec === undefined) {
        continue;
      }
      const tl = rec.snapshot.timeline ?? [];
      for (let j = 0; j < tl.length; j++) {
        if (FlowTimelineI18n.matchesFocusTimeline(tl[j].title)) {
          count++;
          break;
        }
      }
    }
    return count;
  }

  /** 近 windowDays 天：每天的专注分钟数数组 */
  static getDailyFocusMinutesNDays(records: FlowDayRecord[], windowDays: number, endDateKey: string): number[] {
    const result: number[] = [];
    for (let i = 0; i < windowDays; i++) {
      const key = FlowLogic.addDaysToDateKey(endDateKey, -i);
      const rec = records.find((r: FlowDayRecord): boolean => r.dateKey === key);
      if (rec === undefined) {
        result.push(0);
        continue;
      }
      const tl = rec.snapshot.timeline ?? [];
      let hasFocus = false;
      for (let j = 0; j < tl.length; j++) {
        if (FlowTimelineI18n.matchesFocusTimeline(tl[j].title)) {
          hasFocus = true;
          break;
        }
      }
      result.push(hasFocus ? rec.snapshot.focusMinutes : 0);
    }
    return result;
  }

  /** 近 windowDays 天：统计星期几完成率最高，返回 0=周日，6=周六 */
  static getBestWeekdayForCompletion(records: FlowDayRecord[], windowDays: number, endDateKey: string): number {
    const weekdayCounts: number[] = [0, 0, 0, 0, 0, 0, 0];
    const weekdayTotals: number[] = [0, 0, 0, 0, 0, 0, 0];
    for (let i = 0; i < windowDays; i++) {
      const key = FlowLogic.addDaysToDateKey(endDateKey, -i);
      const rec = records.find((r: FlowDayRecord): boolean => r.dateKey === key);
      if (rec === undefined) {
        continue;
      }
      const parts = key.split('-');
      if (parts.length !== 3) {
        continue;
      }
      const y = Number(parts[0]);
      const m = Number(parts[1]);
      const d = Number(parts[2]);
      const dt = new Date(y, m - 1, d);
      const wd = dt.getDay();
      const tasks = rec.snapshot.tasks ?? [];
      const total = tasks.length;
      const done = tasks.filter((t) => t.done).length;
      if (total > 0) {
        weekdayCounts[wd] += done;
        weekdayTotals[wd] += total;
      }
    }
    let bestWeekday = 0;
    let bestRate = 0;
    for (let w = 0; w < 7; w++) {
      if (weekdayTotals[w] === 0) {
        continue;
      }
      const rate = weekdayCounts[w] / weekdayTotals[w];
      if (rate > bestRate) {
        bestRate = rate;
        bestWeekday = w;
      }
    }
    return bestWeekday;
  }

  /** dateKey 对应的星期简称：一、二…日 */
  static getWeekdayShortZh(dateKey: string): string {
    const parts = dateKey.split('-');
    if (parts.length !== 3) {
      return '';
    }
    const y = Number(parts[0]);
    const m = Number(parts[1]);
    const d = Number(parts[2]);
    const dt = new Date(y, m - 1, d);
    const letters: string[] = ['日', '一', '二', '三', '四', '五', '六'];
    return letters[dt.getDay()];
  }

  /** 提醒时间形如 9:05、16:30，24 小时制 */
  static isValidReminderTime(raw: string): boolean {
    const t = raw.trim();
    const matched = /^(\d{1,2}):(\d{2})$/.exec(t);
    if (matched === null) {
      return false;
    }
    const hour = Number(matched[1]);
    const minute = Number(matched[2]);
    return hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59;
  }

  /** 规范为 HH:mm，便于比较与排序 */
  static normalizeReminderTimeLabel(raw: string): string {
    const t = raw.trim();
    const matched = /^(\d{1,2}):(\d{2})$/.exec(t);
    if (matched === null) {
      return t;
    }
    const hour = Number(matched[1]);
    const minute = Number(matched[2]);
    return `${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`;
  }

  static timeLabelToMinutes(hhmm: string): number {
    const n = FlowLogic.normalizeReminderTimeLabel(hhmm);
    const matched = /^(\d{2}):(\d{2})$/.exec(n);
    if (matched === null) {
      return -1;
    }
    return Number(matched[1]) * 60 + Number(matched[2]);
  }

  /** 与 getCurrentTimeLabel 格式一致时：a 早于或等于 b 则 <=0 */
  static compareTimeLabels(a: string, b: string): number {
    const am = FlowLogic.timeLabelToMinutes(a);
    const bm = FlowLogic.timeLabelToMinutes(b);
    if (am >= 0 && bm >= 0) {
      return am - bm;
    }
    return FlowLogic.normalizeReminderTimeLabel(a).localeCompare(FlowLogic.normalizeReminderTimeLabel(b));
  }

  /**
   * anchorDateKey：该条提醒所属日（无 dateKey 的旧数据时用当前所选日期兜底）。
   * todayKey：自然日「今天」的 yyyy-MM-dd；nowTimeLabel：当前 HH:mm。
   */
  static getReminderScheduleKind(reminder: FlowReminder, anchorDateKey: string, todayKey: string,
    nowTimeLabel: string): string {
    if (reminder.done) {
      return 'done';
    }
    const dk = reminder.dateKey !== undefined && reminder.dateKey.length > 0 ? reminder.dateKey : anchorDateKey;
    if (dk < todayKey) {
      return 'expired';
    }
    if (dk > todayKey) {
      return 'future';
    }
    if (FlowLogic.compareTimeLabels(reminder.remindAt, nowTimeLabel) <= 0) {
      return 'due';
    }
    return 'waiting';
  }

  /** 时间线副文案：当前所选日下最近一条未完成提醒 */
  static getNextReminderPlainLine(reminders: FlowReminder[], scopeDateKey: string, todayKey: string): string {
    const open = reminders.filter((r: FlowReminder) => {
      if (r.done) {
        return false;
      }
      const dk = r.dateKey !== undefined && r.dateKey.length > 0 ? r.dateKey : scopeDateKey;
      return dk === scopeDateKey;
    });
    if (open.length === 0) {
      return '';
    }
    const sorted = FlowLogic.sortRemindersByTime(open);
    const r = sorted[0];
    const dayLabel = scopeDateKey === todayKey ? '今日' : FlowLogic.getDateLabel(scopeDateKey);
    return `${dayLabel} ${r.remindAt} · ${r.title}`;
  }

  /** yyyy-MM-dd + HH:mm 是否早于当前时刻约 1 分钟内视为「已过点」不再下发系统提醒 */
  static isReminderDateTimeInPast(dateKey: string, remindAt: string): boolean {
    const parts = dateKey.split('-');
    if (parts.length !== 3) {
      return false;
    }
    const y = Number(parts[0]);
    const m = Number(parts[1]);
    const d = Number(parts[2]);
    const t = FlowLogic.normalizeReminderTimeLabel(remindAt);
    const hm = /^(\d{2}):(\d{2})$/.exec(t);
    if (hm === null) {
      return false;
    }
    const hour = Number(hm[1]);
    const minute = Number(hm[2]);
    const target = new Date(y, m - 1, d, hour, minute, 0, 0);
    return target.getTime() < Date.now() - 60 * 1000;
  }

  static formatTopOpenTasksBrief(tasks: FlowTask[]): string {
    const open: string[] = tasks
      .filter((task: FlowTask) => !task.done)
      .map((task: FlowTask) => `${task.priority}：${task.title}`)
      .slice(0, 3);
    if (open.length === 0) {
      return '暂无未完成任务';
    }
    return open.join('；');
  }

  /** 随当日数据自动生成的复盘摘要（用于导出与快照） */
  static buildLocalDailyReviewBrief(
    doneCount: number,
    taskCount: number,
    completionRate: number,
    currentStatus: string,
    timeline: TimelineItem[],
    nextTaskTitle: string
  ): string {
    const latestTitle = timeline.length > 0 ? timeline[0].title : '暂无';
    return `今日完成 ${doneCount} / ${taskCount} 项，完成率 ${completionRate}%。当前状态「${currentStatus}」，最近时间线「${latestTitle}」。建议下一步：${nextTaskTitle}`;
  }

  static buildLocalExportSummaryBrief(
    currentStatus: string,
    doneCount: number,
    taskCount: number,
    completionRate: number,
    nextTaskTitle: string,
    topOpenLine: string,
    reviewBrief: string
  ): string {
    return `FlowDay 今日摘要\n状态：${currentStatus}\n完成：${doneCount}/${taskCount}（${completionRate}%）\n下一步：${nextTaskTitle}\n待办前三项：${topOpenLine}\n日间简述：${reviewBrief}`;
  }

  static createSnapshot(dateKey: string, withSeedData: boolean = false): FlowDaySnapshot {
    const tasksSeed: FlowTask[] = withSeedData ? INITIAL_TASKS.map((task: FlowTask): FlowTask => {
      return {
        id: task.id,
        title: task.title,
        time: task.time,
        status: task.status,
        priority: task.priority,
        done: task.done
      };
    }) : [];
    const timelineSeed: TimelineItem[] = withSeedData ? INITIAL_TIMELINE.map((item: TimelineItem): TimelineItem => {
      return { time: item.time, title: item.title, detail: item.detail, accent: item.accent };
    }) : [];
    const initialStatus = '专注中';
    const doneSeed = FlowLogic.getDoneCount(tasksSeed);
    const countSeed = tasksSeed.length;
    const rateSeed = FlowLogic.getCompletionRate(tasksSeed);
    const nextSeed = FlowLogic.getNextTask(tasksSeed);
    const reviewSeed =
      FlowLogic.buildLocalDailyReviewBrief(doneSeed, countSeed, rateSeed, initialStatus, timelineSeed, nextSeed);
    const exportSeed = FlowLogic.buildLocalExportSummaryBrief(
      initialStatus,
      doneSeed,
      countSeed,
      rateSeed,
      nextSeed,
      FlowLogic.formatTopOpenTasksBrief(tasksSeed),
      reviewSeed
    );
    return {
      selectedDateKey: dateKey,
      currentStatus: initialStatus,
      focusMinutes: 25,
      remainingSeconds: 25 * 60,
      currentFocus: withSeedData ? '完成 FlowDay MVP 首页' : '选择第一件事',
      manualTaskPriority: '重要',
      taskFilter: '全部',
      taskSearchQuery: '',
      timelineFilter: '全部',
      generatedReview: reviewSeed,
      exportSummary: exportSeed,
      quickCapture: withSeedData ? '明天交报告，下午联系客户，晚上复习英语' : '',
      manualTaskTitle: '',
      reminderDraftTitle: '',
      reminderDraftTime: '',
      timelineQuickExpanded: false,
      tasks: tasksSeed,
      timeline: timelineSeed,
      reminders: []
    };
  }

  static createRecord(dateKey: string, withSeedData: boolean = false): FlowDayRecord {
    return {
      dateKey: dateKey,
      dateLabel: FlowLogic.getDateLabel(dateKey),
      snapshot: FlowLogic.createSnapshot(dateKey, withSeedData)
    };
  }

  /** 日记录按 dateKey 降序（新日期在前），便于展示与合并 */
  static sortFlowDayRecordsByDateDesc(records: FlowDayRecord[]): FlowDayRecord[] {
    const copy = records.slice();
    copy.sort((a: FlowDayRecord, b: FlowDayRecord): number => {
      return b.dateKey.localeCompare(a.dateKey);
    });
    return copy;
  }

  /** 数据与备份页摘要、导入确认弹层副文案 */
  static describeBackupStore(store: FlowDayStore, lang: FlowDayLang = 'zh'): string {
    const list = store.records ?? [];
    if (list.length === 0) {
      return FlowTimelineI18n.describeBackupStoreEmpty(lang);
    }
    let minKey = list[0].dateKey;
    let maxKey = list[0].dateKey;
    for (let i = 1; i < list.length; i++) {
      const k = list[i].dateKey;
      if (k < minKey) {
        minKey = k;
      }
      if (k > maxKey) {
        maxKey = k;
      }
    }
    const approxKb = Math.max(1, Math.round(JSON.stringify(store).length / 1024));
    return FlowTimelineI18n.describeBackupStoreLine(list.length, minKey, maxKey, approxKb, lang);
  }

  /** 导出剪贴板用信封（仍兼容仅解析裸 store 的旧备份） */
  static buildBackupEnvelope(store: FlowDayStore, appVersionName: string): FlowDayBackupEnvelope {
    const env: FlowDayBackupEnvelope = {
      flowdayBackup: 'v1',
      schemaVersion: 1,
      exportedAt: new Date().toISOString(),
      appVersionName: appVersionName,
      store: store
    };
    return env;
  }

  static getDoneCount(tasks: FlowTask[]): number {
    return tasks.filter((task: FlowTask) => task.done).length;
  }

  static getOpenCount(tasks: FlowTask[]): number {
    return tasks.length - FlowLogic.getDoneCount(tasks);
  }

  static getCompletionRate(tasks: FlowTask[]): number {
    if (tasks.length === 0) {
      return 0;
    }
    return Math.round((FlowLogic.getDoneCount(tasks) / tasks.length) * 100);
  }

  static getNextTask(tasks: FlowTask[]): string {
    const nextTask = tasks.find((task: FlowTask) => !task.done && task.priority === '紧急') ||
      tasks.find((task: FlowTask) => !task.done && task.priority === '重要') ||
      tasks.find((task: FlowTask) => !task.done);
    return nextTask ? nextTask.title : '今天任务已清空，进入复盘';
  }

  /** 与 getNextTask 同序的「下一条未完成」任务实体，用于提醒关联 linkedTaskId */
  static getNextOpenTask(tasks: FlowTask[]): FlowTask | undefined {
    return tasks.find((task: FlowTask) => !task.done && task.priority === '紧急') ||
      tasks.find((task: FlowTask) => !task.done && task.priority === '重要') ||
      tasks.find((task: FlowTask) => !task.done);
  }

  static getFilteredTasks(tasks: FlowTask[], filter: string, searchQuery: string = ''): FlowTask[] {
    const normalizedQuery = searchQuery.trim().toLowerCase();
    const matchedTasks = normalizedQuery.length === 0 ? tasks : tasks.filter((task: FlowTask) => {
      return task.title.toLowerCase().includes(normalizedQuery) ||
        task.time.toLowerCase().includes(normalizedQuery) ||
        task.status.toLowerCase().includes(normalizedQuery) ||
        task.priority.toLowerCase().includes(normalizedQuery);
    });
    if (filter === '待办') {
      return matchedTasks.filter((task: FlowTask) => !task.done);
    }
    if (filter === '已完成') {
      return matchedTasks.filter((task: FlowTask) => task.done);
    }
    if (filter === '高优先') {
      return matchedTasks.filter((task: FlowTask) => !task.done && (task.priority === '紧急' || task.priority === '重要'));
    }
    return matchedTasks;
  }

  static buildHistoryStats(records: FlowDayRecord[], lang: FlowDayLang = 'zh'): FlowHistoryStats {
    if (records.length === 0) {
      return {
        dayCount: 0,
        taskCount: 0,
        doneCount: 0,
        averageCompletionRate: 0,
        bestDayLabel: lang === 'en' ? 'None' : '暂无',
        bestCompletionRate: 0
      };
    }

    let taskCount = 0;
    let doneCount = 0;
    let totalCompletionRate = 0;
    let bestDayLabel = records[0].dateLabel;
    let bestCompletionRate = -1;

    records.forEach((record: FlowDayRecord) => {
      const tasks = record.snapshot.tasks ?? [];
      const completionRate = FlowLogic.getCompletionRate(tasks);
      taskCount += tasks.length;
      doneCount += FlowLogic.getDoneCount(tasks);
      totalCompletionRate += completionRate;
      if (completionRate > bestCompletionRate) {
        bestCompletionRate = completionRate;
        bestDayLabel = record.dateLabel;
      }
    });

    return {
      dayCount: records.length,
      taskCount: taskCount,
      doneCount: doneCount,
      averageCompletionRate: Math.round(totalCompletionRate / records.length),
      bestDayLabel: bestDayLabel,
      bestCompletionRate: Math.max(bestCompletionRate, 0)
    };
  }

  static buildPeriodReport(records: FlowDayRecord[], days: number, lang: FlowDayLang = 'zh'): FlowPeriodReport {
    const sortedRecords = records
      .slice()
      .sort((left: FlowDayRecord, right: FlowDayRecord) => right.dateKey.localeCompare(left.dateKey))
      .slice(0, days);
    const stats = FlowLogic.buildHistoryStats(sortedRecords, lang);
    const focusCount = sortedRecords.reduce((count: number, record: FlowDayRecord) => {
      const focusItems = (record.snapshot.timeline ?? []).filter((item: TimelineItem) => {
        return FlowTimelineI18n.matchesFocusCompletedOrOutcome(item.title);
      });
      return count + focusItems.length;
    }, 0);
    const nextActions = sortedRecords
      .flatMap((record: FlowDayRecord): FlowTask[] => record.snapshot.tasks ?? [])
      .filter((task: FlowTask) => !task.done)
      .slice(0, 3)
      .map((task: FlowTask) => {
        const pl = FlowTimelineI18n.localizePriority(task.priority || '普通', lang);
        return lang === 'en' ? `${pl}: ${task.title}` : `${task.priority}：${task.title}`;
      });
    const rangeLabel = sortedRecords.length > 0 ? `${sortedRecords[sortedRecords.length - 1].dateLabel} - ${sortedRecords[0].dateLabel}` :
      (lang === 'en' ? 'No records' : '暂无记录');
    const title = lang === 'en' ? (days <= 7 ? 'FlowDay weekly report' : 'FlowDay monthly report') :
      (days <= 7 ? 'FlowDay 周报' : 'FlowDay 月报');
    const summary = sortedRecords.length === 0
      ? (lang === 'en' ? 'No saved days to summarize yet.' : '还没有可汇总的日期记录。')
      : (lang === 'en'
        ? `${rangeLabel}: ${stats.dayCount} days, completed ${stats.doneCount}/${stats.taskCount}, avg ${stats.averageCompletionRate}%, ${focusCount} focus checkpoints.`
        : `${rangeLabel} 共记录 ${stats.dayCount} 天，完成 ${stats.doneCount}/${stats.taskCount} 项，平均完成率 ${stats.averageCompletionRate}%，记录 ${focusCount} 次专注成果。`);

    const priorityBreakdown = sortedRecords
      .flatMap((record: FlowDayRecord): FlowTask[] => record.snapshot.tasks ?? [])
      .reduce((acc: Record<string, number>, task: FlowTask) => {
        const p = task.priority || '普通';
        acc[p] = (acc[p] || 0) + 1;
        return acc;
      }, {} as Record<string, number>);
    const priorityLines: string[] = [];
    const pKeys = Object.keys(priorityBreakdown);
    for (let i = 0; i < pKeys.length; i++) {
      const pk = FlowTimelineI18n.localizePriority(pKeys[i], lang);
      if (lang === 'en') {
        priorityLines.push(`${pk} ${priorityBreakdown[pKeys[i]]} tasks`);
      } else {
        priorityLines.push(`${pKeys[i]} ${priorityBreakdown[pKeys[i]]}项`);
      }
    }

    const noActions = lang === 'en'
      ? ['No open tasks — a good moment to pick one priority.']
      : ['暂无遗留任务，适合安排新的重点目标。'];

    return {
      title: title,
      rangeLabel: rangeLabel,
      summary: summary,
      doneCount: stats.doneCount,
      taskCount: stats.taskCount,
      completionRate: stats.averageCompletionRate,
      focusCount: focusCount,
      nextActions: nextActions.length > 0 ? nextActions : noActions,
      priorityBreakdown: priorityLines.length > 0 ? (lang === 'en' ? priorityLines.join(', ') : priorityLines.join('，')) : ''
    };
  }

  /** 周报 / 月报展示与复制用的纯文本 */
  static formatPeriodReportText(report: FlowPeriodReport, lang: FlowDayLang = 'zh'): string {
    const lines: string[] = [];
    if (lang === 'en') {
      lines.push(`📊 ${report.title}`);
      lines.push(`📅 Range: ${report.rangeLabel}`);
      lines.push('');
      lines.push('📈 Overview:');
      lines.push(`   • Tasks done ${report.doneCount}/${report.taskCount}`);
      lines.push(`   • Average completion ${report.completionRate}%`);
      lines.push(`   • Focus checkpoints ${report.focusCount}`);
      if (report.priorityBreakdown.length > 0) {
        lines.push(`   • Priority mix: ${report.priorityBreakdown}`);
      }
      if (report.completionRate >= 80) {
        lines.push('   💪 Strong week — keep it up!');
      } else if (report.completionRate >= 50) {
        lines.push('   🔥 Room to improve — stay consistent.');
      } else {
        lines.push('   💡 Tighten priorities and focus on fewer core tasks.');
      }
      lines.push('');
      lines.push('📋 Open actions:');
      for (let i = 0; i < report.nextActions.length; i++) {
        lines.push(`   ${i + 1}. ${report.nextActions[i]}`);
      }
      lines.push('');
      lines.push('--- Generated by FlowDay');
      return lines.join('\n');
    }
    lines.push(`📊 ${report.title}`);
    lines.push(`📅 范围：${report.rangeLabel}`);
    lines.push('');
    lines.push('📈 整体表现：');
    lines.push(`   • 完成任务 ${report.doneCount}/${report.taskCount}`);
    lines.push(`   • 平均完成率 ${report.completionRate}%`);
    lines.push(`   • 专注节点 ${report.focusCount} 次`);
    if (report.priorityBreakdown.length > 0) {
      lines.push(`   • 优先级分布：${report.priorityBreakdown}`);
    }
    if (report.completionRate >= 80) {
      lines.push('   💪 表现优秀！保持势头！');
    } else if (report.completionRate >= 50) {
      lines.push('   🔥 还有提升空间，继续加油！');
    } else {
      lines.push('   💡 建议调整任务优先级，聚焦核心目标。');
    }
    lines.push('');
    lines.push('📋 遗留行动：');
    for (let i = 0; i < report.nextActions.length; i++) {
      lines.push(`   ${i + 1}. ${report.nextActions[i]}`);
    }
    lines.push('');
    lines.push('--- Generated by FlowDay');
    return lines.join('\n');
  }

  /** 当前筛选后的时间线，便于导出记录 */
  static formatTimelineClipboardLines(items: TimelineItem[]): string {
    if (items.length === 0) {
      return '';
    }
    const lines: string[] = [];
    for (let i = 0; i < items.length; i++) {
      const it = items[i];
      lines.push(`${it.time} · ${it.title} · ${it.detail}`);
    }
    return lines.join('\n');
  }

  /** 当前筛选后的任务列表，便于粘贴到笔记或其它 App */
  static formatTasksClipboardLines(tasks: FlowTask[]): string {
    if (tasks.length === 0) {
      return '';
    }
    const lines: string[] = [];
    for (let i = 0; i < tasks.length; i++) {
      const t = tasks[i];
      const mark = t.done ? '✓' : '□';
      lines.push(`${mark} ${t.priority} · ${t.time} · ${t.title}`);
    }
    return lines.join('\n');
  }

  static getFilteredTimeline(timeline: TimelineItem[], filter: string): TimelineItem[] {
    if (filter === '任务') {
      return timeline.filter((item: TimelineItem) => FlowTimelineI18n.matchesTaskTimeline(item.title));
    }
    if (filter === '专注') {
      return timeline.filter((item: TimelineItem) => FlowTimelineI18n.matchesFocusTimeline(item.title));
    }
    if (filter === '状态') {
      return timeline.filter((item: TimelineItem) => FlowTimelineI18n.matchesStatusTimeline(item.title));
    }
    if (filter === '复盘') {
      return timeline.filter((item: TimelineItem) => FlowTimelineI18n.matchesReviewTimeline(item.title));
    }
    return timeline;
  }

  static getCurrentTimeLabel(): string {
    const now = new Date();
    const hour = now.getHours().toString().padStart(2, '0');
    const minute = now.getMinutes().toString().padStart(2, '0');
    return `${hour}:${minute}`;
  }

  static formatRemainingTime(remainingSeconds: number): string {
    const minutes = Math.floor(remainingSeconds / 60).toString().padStart(2, '0');
    const seconds = (remainingSeconds % 60).toString().padStart(2, '0');
    return `${minutes}:${seconds}`;
  }

  static parseCapturedTasks(input: string): string[] {
    return input
      .split(/[，,。；;、\n]/)
      .map((item: string) => item.trim())
      .filter((item: string) => item.length > 0);
  }

  /** 远程拆分仅允许 HTTPS，避免明文传输碎片内容 */
  static isSecureRemoteSplitUrl(url: string): boolean {
    const t = url.trim();
    if (t.length < 9) {
      return false;
    }
    return t.toLowerCase().startsWith('https://');
  }

  static sortRemindersByTime(reminders: FlowReminder[]): FlowReminder[] {
    const copy = reminders.slice();
    copy.sort((a: FlowReminder, b: FlowReminder) => {
      const byTime = FlowLogic.compareTimeLabels(a.remindAt, b.remindAt);
      if (byTime !== 0) {
        return byTime;
      }
      return a.title.localeCompare(b.title);
    });
    return copy;
  }

  /** 可读「当日快照」纯文本，便于复制备份（时间线仅末尾若干条） */
  static formatDaySnapshotExportText(dateKey: string, snapshot: FlowDaySnapshot, timelineTail: number = 40): string {
    const label = FlowLogic.getDateLabel(dateKey);
    const lines: string[] = [];
    lines.push(`FlowDay 当日快照 · ${dateKey}（${label}）`);
    lines.push('');
    lines.push(`状态：${snapshot.currentStatus}`);
    lines.push(`专注目标：${snapshot.currentFocus}`);
    lines.push(`专注设定：${snapshot.focusMinutes} 分钟 · 剩余 ${FlowLogic.formatRemainingTime(snapshot.remainingSeconds)}`);
    lines.push('');
    lines.push('任务：');
    const tasks = snapshot.tasks ?? [];
    if (tasks.length === 0) {
      lines.push('（无）');
    } else {
      tasks.forEach((t: FlowTask, i: number) => {
        const state = t.done ? '已完成' : '待办';
        lines.push(`${i + 1}. [${state}] ${t.title} · ${t.time} · ${t.priority}`);
      });
    }
    lines.push('');
    lines.push('提醒：');
    const rems = FlowLogic.sortRemindersByTime(snapshot.reminders ?? []);
    if (rems.length === 0) {
      lines.push('（无）');
    } else {
      rems.forEach((r: FlowReminder, i: number) => {
        const state = r.done ? '已完成' : '待响';
        lines.push(`${i + 1}. [${state}] ${r.remindAt} ${r.title}`);
      });
    }
    lines.push('');
    lines.push(`时间线（最近 ${timelineTail} 条）：`);
    const tl = snapshot.timeline ?? [];
    const tail = tl.length <= timelineTail ? tl : tl.slice(tl.length - timelineTail);
    if (tail.length === 0) {
      lines.push('（无）');
    } else {
      tail.forEach((item: TimelineItem) => {
        lines.push(`[${item.time}] ${item.title} — ${item.detail}`);
      });
    }
    lines.push('');
    lines.push('复盘：');
    lines.push(snapshot.generatedReview ?? '');
    lines.push('');
    lines.push('摘要：');
    lines.push(snapshot.exportSummary ?? '');
    return lines.join('\n');
  }

  static buildServiceCardData(status: string, remainingSeconds: number, tasks: FlowTask[]): ServiceCardData {
    return {
      status: status,
      nextTask: FlowLogic.getNextTask(tasks),
      focusTime: FlowLogic.formatRemainingTime(remainingSeconds),
      completionRate: FlowLogic.getCompletionRate(tasks),
      openCount: FlowLogic.getOpenCount(tasks)
    };
  }

  /** 桌面卡片绑定默认值（onAddForm 同步返回前） */
  static defaultFormBinding(): FlowFormBinding {
    const binding: FlowFormBinding = {
      cardStatus: '专注中',
      cardNextTask: '打开 FlowDay 查看今日任务',
      cardFocusTime: '45:00',
      cardCompletion: '0%',
      cardOpenTasks: '0'
    };
    return binding;
  }

  /** 从当前仓库生成卡片绑定（与 ServiceCardData 字段对齐） */
  static formBindingFromStore(store: FlowDayStore): FlowFormBinding {
    const todayKey = FlowLogic.getDateKey();
    const dateKey = store.selectedDateKey ?? todayKey;
    const rec = store.records.find((r: FlowDayRecord) => r.dateKey === dateKey) ??
      store.records.find((r: FlowDayRecord) => r.dateKey === todayKey) ??
      store.records[0];
    if (!rec) {
      return FlowLogic.defaultFormBinding();
    }
    const s = rec.snapshot;
    const card = FlowLogic.buildServiceCardData(s.currentStatus, s.remainingSeconds, s.tasks);
    const binding: FlowFormBinding = {
      cardStatus: card.status,
      cardNextTask: card.nextTask,
      cardFocusTime: card.focusTime,
      cardCompletion: `${card.completionRate}%`,
      cardOpenTasks: `${card.openCount}`
    };
    return binding;
  }

  static applyAppearanceMode(context: common.UIAbilityContext, mode: string): void {
    try {
      const appCtx = context.getApplicationContext();
      if (mode === 'light') {
        appCtx.setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT);
      } else if (mode === 'dark') {
        appCtx.setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
      } else {
        appCtx.setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
      }
    } catch (_e) {
    }
  }

  static isEffectiveDarkUi(context: common.UIAbilityContext, appearanceMode: string): boolean {
    if (appearanceMode === 'dark') {
      return true;
    }
    if (appearanceMode === 'light') {
      return false;
    }
    try {
      const cfg = context.resourceManager.getConfigurationSync();
      return Number(cfg.colorMode) === Number(ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
    } catch (_e) {
      return false;
    }
  }

  static isCompactWidth(): boolean {
    try {
      const d = display.getDefaultDisplaySync();
      return px2vp(d.width) < 360;
    } catch (_e) {
      return false;
    }
  }

  /** 宽屏平板：时间线 + 任务双栏 */
  static isWideTabletLayout(): boolean {
    try {
      const d = display.getDefaultDisplaySync();
      return px2vp(d.width) >= 640;
    } catch (_e) {
      return false;
    }
  }

  static formatDuration(minutes: number): string {
    if (minutes < 60) {
      return `${minutes}分钟`;
    }
    const hours = Math.floor(minutes / 60);
    const mins = minutes % 60;
    if (mins === 0) {
      return `${hours}小时`;
    }
    return `${hours}小时${mins}分钟`;
  }

  static parseTimeToMinutes(timeStr: string): number {
    const parts = timeStr.split(':');
    if (parts.length !== 2) {
      return -1;
    }
    const hour = Number(parts[0]);
    const minute = Number(parts[1]);
    if (Number.isNaN(hour) || Number.isNaN(minute)) {
      return -1;
    }
    return hour * 60 + minute;
  }

  static getTimeOfDayGreeting(): string {
    const hour = new Date().getHours();
    if (hour < 6) {
      return '夜深了';
    }
    if (hour < 12) {
      return '早上好';
    }
    if (hour < 14) {
      return '中午好';
    }
    if (hour < 18) {
      return '下午好';
    }
    if (hour < 22) {
      return '晚上好';
    }
    return '夜深了';
  }

  }
