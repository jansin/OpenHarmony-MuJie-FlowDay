import { Context } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import {
  FlowDayBackupEnvelope,
  FlowDayRecord,
  FlowDaySnapshot,
  FlowDayStore,
  FlowHuaweiAccountPersisted,
  SNAPSHOT_KEY,
  STORE_NAME
} from './FlowTypes';
import { FlowLogic } from './FlowLogic';
import { FlowRdb } from './FlowRdb';

const HUAWEI_ACCOUNT_KEY = 'flowday_huawei_account_v1';

export class FlowStorage {
  private static parseStoreJson(snapshotText: string): FlowDayStore | undefined {
    if (snapshotText.length === 0) {
      return undefined;
    }
    try {
      const parsedStore = JSON.parse(snapshotText) as FlowDayStore;
      if (parsedStore.records !== undefined) {
        return parsedStore;
      }
      const parsed = JSON.parse(snapshotText) as FlowDaySnapshot;
      const todayKey = FlowLogic.getDateKey();
      return {
        selectedDateKey: todayKey,
        records: [{
          dateKey: todayKey,
          dateLabel: FlowLogic.getDateLabel(todayKey),
          snapshot: parsed as FlowDaySnapshot
        }]
      };
    } catch (_e) {
      return undefined;
    }
  }

  private static isValidDateKey(k: string | undefined): boolean {
    if (k === undefined || k.length < 10) {
      return false;
    }
    return /^\d{4}-\d{2}-\d{2}$/.test(k);
  }

  private static sanitizeSnapshot(s: FlowDaySnapshot | undefined, dateKey: string): FlowDaySnapshot {
    const base = FlowLogic.createRecord(dateKey, false).snapshot;
    if (s === undefined) {
      return base;
    }
    const tasks = s.tasks !== undefined ? s.tasks : [];
    const timeline = s.timeline !== undefined ? s.timeline : [];
    const snap: FlowDaySnapshot = {
      selectedDateKey: dateKey,
      currentStatus: s.currentStatus !== undefined && s.currentStatus.length > 0 ? s.currentStatus : base.currentStatus,
      focusMinutes: typeof s.focusMinutes === 'number' ? s.focusMinutes : base.focusMinutes,
      remainingSeconds: typeof s.remainingSeconds === 'number' ? s.remainingSeconds : base.remainingSeconds,
      currentFocus: s.currentFocus !== undefined ? s.currentFocus : base.currentFocus,
      manualTaskPriority: s.manualTaskPriority !== undefined ? s.manualTaskPriority : base.manualTaskPriority,
      taskFilter: s.taskFilter !== undefined ? s.taskFilter : base.taskFilter,
      taskSearchQuery: s.taskSearchQuery,
      timelineFilter: s.timelineFilter !== undefined ? s.timelineFilter : base.timelineFilter,
      generatedReview: s.generatedReview !== undefined ? s.generatedReview : base.generatedReview,
      exportSummary: s.exportSummary !== undefined ? s.exportSummary : base.exportSummary,
      quickCapture: s.quickCapture !== undefined ? s.quickCapture : base.quickCapture,
      manualTaskTitle: s.manualTaskTitle,
      reminderDraftTitle: s.reminderDraftTitle,
      reminderDraftTime: s.reminderDraftTime,
      timelineQuickExpanded: s.timelineQuickExpanded,
      tasks: tasks,
      timeline: timeline,
      reminders: s.reminders !== undefined ? s.reminders : []
    };
    return snap;
  }

  private static sanitizeStore(raw: FlowDayStore | undefined): FlowDayStore | undefined {
    if (raw === undefined || raw.records === undefined) {
      return undefined;
    }
    const list = raw.records;
    if (list.length === 0) {
      return undefined;
    }
    const outRecs: FlowDayRecord[] = [];
    for (let i = 0; i < list.length; i++) {
      const r = list[i];
      if (!FlowStorage.isValidDateKey(r.dateKey)) {
        continue;
      }
      outRecs.push({
        dateKey: r.dateKey,
        dateLabel: FlowLogic.getDateLabel(r.dateKey),
        snapshot: FlowStorage.sanitizeSnapshot(r.snapshot, r.dateKey)
      });
    }
    if (outRecs.length === 0) {
      return undefined;
    }
    const sorted = FlowLogic.sortFlowDayRecordsByDateDesc(outRecs);
    const sk = raw.selectedDateKey;
    let selected = sk;
    if (!FlowStorage.isValidDateKey(selected)) {
      selected = sorted[0].dateKey;
    } else {
      let ok = false;
      for (let j = 0; j < sorted.length; j++) {
        if (sorted[j].dateKey === selected) {
          ok = true;
          break;
        }
      }
      if (!ok) {
        selected = sorted[0].dateKey;
      }
    }
    const out: FlowDayStore = {
      selectedDateKey: selected,
      records: sorted,
      hasCompletedOnboarding: raw.hasCompletedOnboarding ?? true,
      customTemplates: raw.customTemplates ?? [],
      selectedThemeKey: raw.selectedThemeKey ?? 'forest',
      appearanceMode: raw.appearanceMode ?? 'system',
      aiSplitUrl: raw.aiSplitUrl ?? '',
      aiConfig: raw.aiConfig,
      customTemplateName: raw.customTemplateName ?? '',
      periodReportTitle: raw.periodReportTitle,
      periodReportText: raw.periodReportText
    };
    return out;
  }

  private static tryUnpackEnvelope(trimmed: string): FlowDayStore | undefined {
    try {
      const env = JSON.parse(trimmed) as FlowDayBackupEnvelope;
      if (env.flowdayBackup === 'v1' && env.store !== undefined && env.store.records !== undefined &&
        env.store.records.length > 0) {
        return env.store;
      }
    } catch (_e) {
    }
    return undefined;
  }

  /**
   * 解析剪贴板「完整备份」：支持信封 flowdayBackup v1 + 裸 FlowDayStore；校验日期键并补齐快照缺省字段。
   */
  static tryParseImportedBackup(text: string): FlowDayStore | undefined {
    const trimmed = text.trim();
    if (trimmed.length === 0) {
      return undefined;
    }
    let storeRaw: FlowDayStore | undefined = FlowStorage.tryUnpackEnvelope(trimmed);
    if (storeRaw === undefined) {
      try {
        const flat = JSON.parse(trimmed) as FlowDayStore;
        if (flat.records === undefined || flat.records.length === 0) {
          return undefined;
        }
        storeRaw = flat;
      } catch (_e) {
        return undefined;
      }
    }
    return FlowStorage.sanitizeStore(storeRaw);
  }

  /** 与 RDB 双写：Preferences 作为降级备份，便于异常环境下仍能读出最近快照 */
  private static async writePreferencesSnapshot(context: Context, payload: string): Promise<void> {
    try {
      const store = await preferences.getPreferences(context, STORE_NAME);
      await store.put(SNAPSHOT_KEY, payload);
      await store.flush();
    } catch (_e) {
    }
  }

  private static async loadFromPreferences(context: Context): Promise<FlowDayStore | undefined> {
    try {
      const store = await preferences.getPreferences(context, STORE_NAME);
      const snapshotText = await store.get(SNAPSHOT_KEY, '') as string;
      return FlowStorage.parseStoreJson(snapshotText);
    } catch (_e) {
      return undefined;
    }
  }

  private static async clearPreferencesSnapshot(context: Context): Promise<void> {
    try {
      const store = await preferences.getPreferences(context, STORE_NAME);
      await store.delete(SNAPSHOT_KEY);
      await store.flush();
    } catch (_e) {
      try {
        const store = await preferences.getPreferences(context, STORE_NAME);
        await store.put(SNAPSHOT_KEY, '');
        await store.flush();
      } catch (_e2) {
      }
    }
  }

  static async load(context: Context): Promise<FlowDayStore | undefined> {
    try {
      const rdb = await FlowRdb.open(context);
      const fromDb = await FlowRdb.readSnapshot(rdb);
      const fromDbStore = FlowStorage.parseStoreJson(fromDb ?? '');
      if (fromDbStore !== undefined) {
        await FlowRdb.syncDayRecords(rdb, fromDbStore.records);
        return fromDbStore;
      }
      const fromDays = await FlowRdb.readDayRecords(rdb);
      if (fromDays !== undefined && fromDays.length > 0) {
        const todayKey = FlowLogic.getDateKey();
        const rebuilt: FlowDayStore = {
          selectedDateKey: todayKey,
          records: fromDays,
          hasCompletedOnboarding: true,
          customTemplates: [],
          selectedThemeKey: 'forest',
          appearanceMode: 'system',
          customTemplateName: ''
        };
        await FlowRdb.writeSnapshot(rdb, JSON.stringify(rebuilt));
        await FlowRdb.syncDayRecords(rdb, rebuilt.records);
        return rebuilt;
      }
    } catch (_e) {
    }

    const fromPrefs = await FlowStorage.loadFromPreferences(context);
    if (fromPrefs !== undefined) {
      try {
        const rdb = await FlowRdb.open(context);
        await FlowRdb.writeSnapshot(rdb, JSON.stringify(fromPrefs));
        await FlowRdb.syncDayRecords(rdb, fromPrefs.records);
        await FlowStorage.clearPreferencesSnapshot(context);
      } catch (_e) {
      }
    }
    return fromPrefs;
  }

  static async save(context: Context, storeData: FlowDayStore): Promise<boolean> {
    const payload = JSON.stringify(storeData);
    const keepKeys: string[] = [];
    for (let i = 0; i < storeData.records.length; i++) {
      keepKeys.push(storeData.records[i].dateKey);
    }
    try {
      const rdb = await FlowRdb.open(context);
      await FlowRdb.writeSnapshot(rdb, payload);
      await FlowRdb.syncDayRecords(rdb, storeData.records);
      await FlowRdb.pruneDayRecordsExcept(rdb, keepKeys);
      await FlowStorage.writePreferencesSnapshot(context, payload);
      return true;
    } catch (_e) {
      try {
        await FlowStorage.writePreferencesSnapshot(context, payload);
        return true;
      } catch (_e2) {
        return false;
      }
    }
  }

  static async loadHuaweiAccount(context: Context): Promise<FlowHuaweiAccountPersisted | undefined> {
    try {
      const store = await preferences.getPreferences(context, STORE_NAME);
      const raw = await store.get(HUAWEI_ACCOUNT_KEY, '') as string;
      if (raw.length === 0) {
        return undefined;
      }
      const parsed = JSON.parse(raw) as FlowHuaweiAccountPersisted;
      if (parsed.nickName === undefined || parsed.unionID === undefined) {
        return undefined;
      }
      return parsed;
    } catch (_e) {
      return undefined;
    }
  }

  static async saveHuaweiAccount(context: Context, account: FlowHuaweiAccountPersisted): Promise<void> {
    try {
      const store = await preferences.getPreferences(context, STORE_NAME);
      await store.put(HUAWEI_ACCOUNT_KEY, JSON.stringify(account));
      await store.flush();
    } catch (_e) {
    }
  }

  static async clearHuaweiAccount(context: Context): Promise<void> {
    try {
      const store = await preferences.getPreferences(context, STORE_NAME);
      await store.delete(HUAWEI_ACCOUNT_KEY);
      await store.flush();
    } catch (_e) {
    }
  }
}
