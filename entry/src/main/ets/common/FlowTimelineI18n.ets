import { FlowDayLang } from './FlowDayLang';

/** 时间线条目文案（ArkTS 要求显式接口，禁止内联 { title, detail } 作返回类型） */
export interface FlowTimelineLine {
  title: string;
  detail: string;
}

/**
 * 时间线卡片标题/正文双语（按系统语言生成新纪录；历史中文纪录仍保留）。
 * 筛选匹配同时兼容中英文标题，避免英文环境下筛选失灵。
 */
export class FlowTimelineI18n {
  private static line(title: string, detail: string): FlowTimelineLine {
    const result: FlowTimelineLine = { title: title, detail: detail };
    return result;
  }

  static localizePriority(priority: string, lang: FlowDayLang): string {
    if (lang !== 'en') {
      return priority;
    }
    if (priority === '紧急') {
      return 'Urgent';
    }
    if (priority === '重要') {
      return 'Important';
    }
    if (priority === '普通') {
      return 'Normal';
    }
    return priority;
  }

  static displayContextStatus(status: string, lang: FlowDayLang): string {
    if (lang !== 'en') {
      return status;
    }
    switch (status) {
      case '专注中':
        return 'In focus';
      case '通勤中':
        return 'Commuting';
      case '会议中':
        return 'In meeting';
      case '学习中':
        return 'Studying';
      case '休息中':
        return 'Resting';
      default:
        return status;
    }
  }

  static archiveDone(count: number, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Archive', `Archived ${count} completed tasks.`);
    }
    return FlowTimelineI18n.line('任务归档', `已归档 ${count} 个完成任务。`);
  }

  static archiveToast(count: number, lang: FlowDayLang): string {
    return lang === 'en' ? `Archived ${count} completed tasks` : `已归档 ${count} 项已完成任务`;
  }

  static reminderCreated(remindAt: string, title: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Reminder set', `${remindAt} · ${title}`);
    }
    return FlowTimelineI18n.line('提醒创建', `${remindAt} 提醒：${title}`);
  }

  static reminderDone(reminderTitle: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Reminder done', `Dismissed: ${reminderTitle}`);
    }
    return FlowTimelineI18n.line('提醒完成', `已处理提醒：${reminderTitle}`);
  }

  static templateApplied(templateName: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Template',
        `"${templateName}" applied this context and added 1 action.`);
    }
    return FlowTimelineI18n.line('模板启动', `${templateName} 已接管当前状态，并添加 1 个行动。`);
  }

  static templateSaved(name: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Template saved', `Saved custom template: ${name}`);
    }
    return FlowTimelineI18n.line('模板保存', `已保存自定义模板：${name}`);
  }

  static templateRemoved(name: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Template removed', `Removed custom template: ${name}`);
    }
    return FlowTimelineI18n.line('模板删除', `已删除自定义模板：${name}`);
  }

  static periodReportTimeline(isWeekly: boolean, rangeLabel: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      const title = isWeekly ? 'Weekly report' : 'Monthly report';
      return FlowTimelineI18n.line(title, `Generated summary for ${rangeLabel}.`);
    }
    const zhTitle = isWeekly ? '周报生成' : '月报生成';
    return FlowTimelineI18n.line(zhTitle, `已生成 ${rangeLabel} 的阶段报告。`);
  }

  static contextSwitch(nextStatus: string, lang: FlowDayLang): FlowTimelineLine {
    const shown = FlowTimelineI18n.displayContextStatus(nextStatus, lang);
    if (lang === 'en') {
      return FlowTimelineI18n.line('Context', `Switched context to ${shown}.`);
    }
    return FlowTimelineI18n.line('情境切换', `当前状态已切换为 ${shown}。`);
  }

  static focusPaused(goal: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Focus paused', `Paused “${goal}”.`);
    }
    return FlowTimelineI18n.line('专注暂停', `暂停了「${goal}」。`);
  }

  static focusStarted(minutes: number, goal: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Focus started', `${minutes} min · ${goal}`);
    }
    return FlowTimelineI18n.line('专注开始', `${minutes} 分钟专注：${goal}`);
  }

  static focusCompleted(goal: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Focus completed', `Finished a session: ${goal}`);
    }
    return FlowTimelineI18n.line('专注完成', `完成一次专注：${goal}`);
  }

  static focusReset(minutes: number, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Focus reset', `Reset to ${minutes} minutes.`);
    }
    return FlowTimelineI18n.line('专注重置', `重置为 ${minutes} 分钟专注。`);
  }

  static focusOutcome(title: string, body: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Focus outcome', `${title}: ${body}`);
    }
    return FlowTimelineI18n.line('专注成果', `${title}：${body}`);
  }

  static focusOutcomeDefaultNote(lang: FlowDayLang): string {
    return lang === 'en' ? 'Focus session finished (no extra notes).' : '已完成一段专注，未补充成果说明。';
  }

  static aiSourceRemote(lang: FlowDayLang): string {
    return lang === 'en' ? 'Remote split' : '远程拆分';
  }

  static aiSourceLocal(lang: FlowDayLang): string {
    return lang === 'en' ? 'On-device tidy-up' : '本地整理';
  }

  static aiTidy(sourceRemote: boolean, count: number, lang: FlowDayLang): FlowTimelineLine {
    const src = sourceRemote ? FlowTimelineI18n.aiSourceRemote(lang) : FlowTimelineI18n.aiSourceLocal(lang);
    if (lang === 'en') {
      return FlowTimelineI18n.line('AI tidy-up', `${src}: split into ${count} next steps.`);
    }
    return FlowTimelineI18n.line('AI 整理', `${src}：已拆成 ${count} 个下一步行动。`);
  }

  static taskDone(taskTitle: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Task done', `Completed: ${taskTitle}`);
    }
    return FlowTimelineI18n.line('任务完成', `完成了：${taskTitle}`);
  }

  static taskPriorityChanged(lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Priority', 'Task priority updated.');
    }
    return FlowTimelineI18n.line('任务调整', '已调整任务优先级。');
  }

  static taskEdited(title: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Task updated', `Updated: ${title}`);
    }
    return FlowTimelineI18n.line('任务编辑', `已更新：${title}`);
  }

  static taskDeleted(title: string, lang: FlowDayLang): FlowTimelineLine {
    if (lang === 'en') {
      return FlowTimelineI18n.line('Task deleted', `Removed: ${title}`);
    }
    return FlowTimelineI18n.line('任务删除', `已删除：${title}`);
  }

  static taskAdded(priorityZh: string, title: string, lang: FlowDayLang): FlowTimelineLine {
    const pl = FlowTimelineI18n.localizePriority(priorityZh, lang);
    if (lang === 'en') {
      return FlowTimelineI18n.line('New task', `Added (${pl}): ${title}`);
    }
    return FlowTimelineI18n.line('新增任务', `新增 ${priorityZh} 任务：${title}`);
  }

  static defaultStoredPeriodTitle(lang: FlowDayLang): string {
    return lang === 'en' ? 'FlowDay weekly report' : 'FlowDay 周报';
  }

  static defaultStoredPeriodBody(lang: FlowDayLang): string {
    if (lang === 'en') {
      return 'Generate a weekly or monthly report to summarize completion, focus notes, and open actions from saved days.';
    }
    return '点击生成周报或月报后，这里会汇总已保存日期里的任务完成率、专注成果和遗留行动。';
  }

  static describeBackupStoreEmpty(lang: FlowDayLang): string {
    return lang === 'en' ? 'No day records yet' : '暂无日记录';
  }

  static describeBackupStoreLine(dayCount: number, minKey: string, maxKey: string, approxKb: number,
    lang: FlowDayLang): string {
    if (lang === 'en') {
      return `${dayCount} days · ${minKey}–${maxKey} · ~${approxKb} KB`;
    }
    return `共 ${dayCount} 天 · ${minKey}～${maxKey} · 约 ${approxKb} KB`;
  }

  static matchesFocusTimeline(title: string): boolean {
    if (title.indexOf('专注') >= 0) {
      return true;
    }
    const enMarkers = ['Focus paused', 'Focus started', 'Focus completed', 'Focus reset', 'Focus outcome'];
    for (let i = 0; i < enMarkers.length; i++) {
      if (title.indexOf(enMarkers[i]) >= 0) {
        return true;
      }
    }
    return false;
  }

  static matchesFocusCompletedOrOutcome(title: string): boolean {
    return title.indexOf('专注完成') >= 0 || title.indexOf('专注成果') >= 0 ||
      title.indexOf('Focus completed') >= 0 || title.indexOf('Focus outcome') >= 0;
  }

  static matchesTaskTimeline(title: string): boolean {
    if (title.indexOf('任务') >= 0 || title.indexOf('整理') >= 0 || title.indexOf('新增') >= 0 || title.indexOf('AI') >= 0) {
      return true;
    }
    const enMarkers =
      ['Archive', 'Task done', 'Task updated', 'Task deleted', 'New task', 'Priority', 'AI tidy-up', 'Reminder'];
    for (let i = 0; i < enMarkers.length; i++) {
      if (title.indexOf(enMarkers[i]) >= 0) {
        return true;
      }
    }
    return false;
  }

  static matchesStatusTimeline(title: string): boolean {
    if (title.indexOf('情境') >= 0 || title.indexOf('模板') >= 0) {
      return true;
    }
    return title.indexOf('Context') >= 0 || title.indexOf('Template') >= 0;
  }

  static matchesReviewTimeline(title: string): boolean {
    if (title.indexOf('复盘') >= 0) {
      return true;
    }
    return title.indexOf('Weekly report') >= 0 || title.indexOf('Monthly report') >= 0;
  }
}
