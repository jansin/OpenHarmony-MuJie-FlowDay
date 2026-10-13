import { FLOW_TASK_MANUAL_PLACEHOLDER, FlowDayRecord, FlowTask } from '../../common/FlowTypes';

/** 与各 Tab 展示相关的纯数据筛选（无 UI、无存储副作用） */
export class FlowDayTabSelectors {
  static sortedTasksForTimeline(tasks: FlowTask[]): FlowTask[] {
    const copy: FlowTask[] = [...tasks];
    copy.sort((a: FlowTask, b: FlowTask): number => {
      if (a.done !== b.done) {
        return a.done ? 1 : -1;
      }
      const aTime = a.time === FLOW_TASK_MANUAL_PLACEHOLDER ? 'zzz' : a.time;
      const bTime = b.time === FLOW_TASK_MANUAL_PLACEHOLDER ? 'zzz' : b.time;
      return aTime.localeCompare(bTime);
    });
    return copy;
  }

  static sortedTasksByPriority(tasks: FlowTask[]): FlowTask[] {
    const priorityOrder: Record<string, number> = { '重要': 0, '普通': 1, '低': 2 };
    const copy: FlowTask[] = [...tasks];
    copy.sort((a: FlowTask, b: FlowTask): number => {
      if (a.done !== b.done) {
        return a.done ? 1 : -1;
      }
      const aPri = priorityOrder[a.priority] ?? 99;
      const bPri = priorityOrder[b.priority] ?? 99;
      return aPri - bPri;
    });
    return copy;
  }

  static firstOpenTaskId(tasks: FlowTask[]): number {
    const t: FlowTask | undefined = tasks.find((x: FlowTask) => !x.done);
    return t !== undefined ? t.id : -1;
  }

  static doneTasksOnly(tasks: FlowTask[]): FlowTask[] {
    return tasks.filter((t: FlowTask) => t.done);
  }

  static openTasksOnly(tasks: FlowTask[]): FlowTask[] {
    return tasks.filter((t: FlowTask) => !t.done);
  }

  /** 复盘页日期切换：取最近一条历史记录的 dateKey，若无则空 */
  static firstHistoryDateKey(records: FlowDayRecord[]): string {
    return records.length > 0 ? records[0].dateKey : '';
  }
}
