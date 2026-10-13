import { common } from '@kit.AbilityKit';
import EntryAbility from '../entryability/EntryAbility';
import { LoginWithHuaweiIDButton, loginComponentManager } from '@kit.AccountKit';
import { curves, window } from '@kit.ArkUI';
import { FLOW_DAY_CARD_BORDER, FLOW_DAY_CARD_RADIUS } from '../common/FlowDayCardStyle';
import {
  FLOW_DAY_MOTION_CENTER_SHEET_SCALE_FROM,
  FLOW_DAY_MOTION_DURATION_MODAL_MS,
  FLOW_DAY_MOTION_MODAL_TRANSLATE_Y,
  FLOW_DAY_MOTION_TAB_ENTER_FROM_OPACITY,
  FLOW_DAY_MOTION_TAB_ENTER_MS,
  FLOW_DAY_MOTION_TAB_ENTER_TRANSLATE_Y,
  FLOW_DAY_UI_MOTION_ENABLED
} from '../common/FlowDayMotion';
import {
  FLOW_DAY_GLASS_BLUR,
  FLOW_DAY_GLASS_BORDER,
  FLOW_DAY_GLASS_PAGE_BG,
  FLOW_DAY_GLASS_SHADOW,
  FLOW_DAY_GLASS_SURFACE,
  FLOW_DAY_GLASS_SURFACE_SOFT,
  FLOW_DAY_GLASS_TINT
} from '../common/FlowDayGlassStyle';
import { FLOW_DAY_SCREEN_TITLE_PAD_H, FLOW_DAY_SCREEN_TITLE_PAD_TOP } from '../common/FlowDayTitleBarTokens';
import { FlowClipboard } from '../common/FlowClipboard';
import { FlowFormSync } from '../common/FlowFormSync';
import { FLOWDAY_EVENT_CONFIG_CHANGED } from '../common/FlowDayEvents';
import { FlowDayLang, resolveFlowDayLang } from '../common/FlowDayLang';
import { FlowLogic } from '../common/FlowLogic';
import { FlowTimelineI18n } from '../common/FlowTimelineI18n';
import { FlowDayUiPrompt } from '../common/FlowDayUiPrompt';
import { FlowNetPermission } from '../common/FlowNetPermission';
import { FlowRemoteAi } from '../common/FlowRemoteAi';
import { FlowAiService } from '../common/FlowAiService';
import { createHuaweiLoginButtonController } from '../common/FlowHuaweiAccount';
import { FlowReminderAgent } from '../common/FlowReminderAgent';
import { FlowStorage } from '../common/FlowStorage';
import { FlowDayIndexClipboard } from '../component/FlowDayIndexClipboard';
import {
  FlowDayIndexLogic,
  FlowDayLoadedStoreDraft,
  FlowDaySnapshotDraft,
  FlowDayStoreDraft,
  FlowDayReminderMutationResult,
  FlowDayTaskMutationResult
} from '../component/FlowDayIndexLogic';
import { FlowDayIndexTheme } from '../component/FlowDayIndexTheme';
import { FlowDayMainBottomNav } from '../component/tabs/FlowDayMainBottomNav';
import { FlowDayTabFocusPanel } from '../component/tabs/FlowDayTabFocusPanel';
import { FlowDayTabReviewPanel } from '../component/tabs/FlowDayTabReviewPanel';
import { FlowDayTabSelectors } from '../component/tabs/FlowDayTabSelectors';
import { FlowDayTabSettingsPanel } from '../component/tabs/FlowDayTabSettingsPanel';
import { FlowDayTabTasksPanel } from '../component/tabs/FlowDayTabTasksPanel';
import { FlowDayScreenTitleBar } from '../component/FlowDayAppTitleBar';
import { FlowDayTabTimelinePanel } from '../component/tabs/FlowDayTabTimelinePanel';
import {
  FLOW_TASK_MANUAL_PLACEHOLDER,
  FlowHuaweiAccountPersisted,
  FlowDayRecord,
  FlowDaySnapshot,
  FlowDayStore,
  FlowReminder,
  FlowTask,
  FlowTemplate,
  INITIAL_TASKS,
  INITIAL_TIMELINE,
  TimelineItem
} from '../common/FlowTypes';

/**
 * FlowDay 主入口页。
 *
 * 职责概览：
 * - 持有全局状态（当日记录、任务、时间线、专注计时、提醒、主题与持久化草稿等）。
 * - 通过底部 Tab 切换五个面板：时间线、任务、专注、复盘/我的、设置。
 * - 任务编辑、删除确认、专注成果、清空数据与华为账号登录等以遮罩层形式叠在主内容上。
 * - 生命周期内注册窗口尺寸监听、沉浸式状态栏，并在适当时机调用 saveState 写入本地存储。
 */

@Entry
@Component
struct Index {
  @State selectedDateKey: string = FlowLogic.getDateKey();
  @State records: FlowDayRecord[] = [
    FlowLogic.createRecord(FlowLogic.getDateKey(), true),
    FlowLogic.createRecord(FlowLogic.getDateKey(1), false)
  ];
  @State currentStatus: string = '专注中';
  @State focusMinutes: number = 25;
  @State remainingSeconds: number = 25 * 60;
  @State focusRunning: boolean = false;
  @State currentFocus: string = '完成 FlowDay MVP 首页';
  @State manualTaskTitle: string = '';
  @State manualTaskTime: string = '';
  @State manualTaskDateKey: string = '';
  @State manualTaskPriority: string = '重要';
  @State taskFilter: string = '全部';
  @State taskSearchQuery: string = '';
  @State timelineFilter: string = '全部';
  @State generatedReview: string = '';
  @State exportSummary: string = '';
  @State quickCapture: string = '明天交报告，下午联系客户，晚上复习英语';
  @State tasks: FlowTask[] = INITIAL_TASKS;
  @State timeline: TimelineItem[] = INITIAL_TIMELINE;
  @State reminders: FlowReminder[] = [];
  /** 任务编辑页：-1 表示新建，≥0 为正在编辑的任务 id */
  @State taskEditorTargetId: number = -1;
  @State showTaskEditor: boolean = false;
  @State pendingDeleteTaskId: number = -1;
  @State showFocusResultDialog: boolean = false;
  @State showClearDataDialog: boolean = false;
  @State showImportBackupDialog: boolean = false;
  @State importBackupSummaryLine: string = '';
  @State focusResultTitle: string = '';
  @State focusResultNote: string = '';
  @State periodReportTitle: string = 'FlowDay 周报';
  @State periodReportText: string = '点击生成周报或月报后，这里会汇总已保存日期里的任务完成率、专注成果和遗留行动。';
  @State customTemplates: FlowTemplate[] = [];
  @State customTemplateName: string = '';
  @State reminderTitle: string = '';
  @State reminderTime: string = '';
  @State selectedThemeKey: string = 'forest';
  @State appearanceMode: string = 'system';
  @State aiSplitUrl: string = '';
  @State aiProvider: string = 'custom';
  @State aiApiKey: string = '';
  @State aiBaseUrl: string = '';
  @State aiModel: string = '';
  @State compactLayout: boolean = false;
  @State tabletLayout: boolean = false;
  @State mainTabIndex: number = 0;
  /** 主内容区 Tab 切换落地动效（与 mainTabIndex 同步后立即弹回全不透明） */
  @State private tabSceneOpacity: number = 1;
  @State private tabSceneTranslateY: number = 0;
  /** 设置 Tab 内子页：hub / theme / templates / reminders / data / about */
  @State settingsRoute: string = 'hub';
  @State huaweiAccount: FlowHuaweiAccountPersisted = {
    nickName: '',
    avatarUri: '',
    unionID: '',
    openID: ''
  };
  @State showHuaweiLoginOverlay: boolean = false;
  /** 与 AppScope/app.json5 versionName 保持一致 */
  private readonly flowDayVersionName: string = '1.0.0';
  /** 系统语言：用于新增时间线/周报等文案；@State 以便配置变更（如切换语言）后界面即时刷新 */
  @State flowDayLang: FlowDayLang = 'zh';
  /** 剪贴板导入待确认的已解析库（弹层关闭后清空） */
  private importPendingStore: FlowDayStore | undefined = undefined;
  private focusTimerId: number = -1;
  private remoteAiSaveTimer: number = -1;
  private draftPersistTimer: number = -1;
  private globalSaveDebounceTimer: number = -1;
  private layoutWindow: window.Window | undefined = undefined;
  private huaweiLoginButtonController: loginComponentManager.LoginWithHuaweiIDButtonController | undefined = undefined;
  private onWindowSizeChanged = (): void => {
    this.compactLayout = FlowLogic.isCompactWidth();
    this.tabletLayout = FlowLogic.isWideTabletLayout();
  };
  /** EntryAbility.onConfigurationUpdate：语言等系统配置变化时刷新 flowDayLang */
  private readonly flowDayConfigListener = (): void => {
    this.refreshFlowDayLang();
  };

  onPageShow(): void {
    this.refreshFlowDayLang();
    this.compactLayout = FlowLogic.isCompactWidth();
    this.tabletLayout = FlowLogic.isWideTabletLayout();
    this.applyImmersiveSystemBarStyle();
    const routerDetail = EntryAbility.getRouterDetail();
    if (routerDetail && routerDetail.length > 0) {
      if (routerDetail === 'open_focus') {
        this.switchMainTabInstant(2);
      } else if (routerDetail === 'open_tasks') {
        this.switchMainTabInstant(1);
      } else if (routerDetail === 'open_timeline') {
        this.switchMainTabInstant(0);
      } else if (routerDetail === 'open_reminders') {
        this.switchMainTabInstant(4);
        this.settingsRoute = 'reminders';
      }
      EntryAbility.clearRouterDetail();
    }
  }

  aboutToAppear(): void {
    this.refreshFlowDayLang();
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      ctx.eventHub.off(FLOWDAY_EVENT_CONFIG_CHANGED, this.flowDayConfigListener);
      ctx.eventHub.on(FLOWDAY_EVENT_CONFIG_CHANGED, this.flowDayConfigListener);
    } catch (_e) {
    }
    this.compactLayout = FlowLogic.isCompactWidth();
    this.tabletLayout = FlowLogic.isWideTabletLayout();
    this.initHuaweiLoginButtonController();
    this.loadState();
    this.registerWindowLayoutListener();
    this.applyImmersiveSystemBarStyle();
  }

  private initHuaweiLoginButtonController(): void {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.huaweiLoginButtonController = createHuaweiLoginButtonController(ctx,
        (profile: FlowHuaweiAccountPersisted | null, errMsg?: string): void => {
          this.showHuaweiLoginOverlay = false;
          if (profile !== null) {
            this.huaweiAccount = profile;
            void FlowStorage.saveHuaweiAccount(ctx, profile);
            this.toastRes($r('app.string.account_bind_success'));
          } else if (errMsg !== undefined && errMsg.length > 0) {
            this.toastPlain(errMsg);
          }
        });
    } catch (_e) {
      this.toastRes($r('app.string.account_kit_init_failed'));
    }
  }

  private refreshFlowDayLang(): void {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.flowDayLang = resolveFlowDayLang(ctx);
    } catch (_e) {
      this.flowDayLang = 'zh';
    }
  }

  private openHuaweiAccountLoginOverlay(): void {
    if (this.huaweiAccount.unionID.length > 0) {
      return;
    }
    this.showHuaweiLoginOverlay = true;
  }

  private async logoutHuaweiAccount(): Promise<void> {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      await FlowStorage.clearHuaweiAccount(ctx);
      this.huaweiAccount = {
        nickName: '',
        avatarUri: '',
        unionID: '',
        openID: ''
      };
      this.toastRes($r('app.string.account_logout_ok'));
    } catch (_e) {
      this.toastRes($r('app.string.account_logout_failed'));
    }
  }

  aboutToDisappear(): void {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      ctx.eventHub.off(FLOWDAY_EVENT_CONFIG_CHANGED, this.flowDayConfigListener);
    } catch (_e) {
    }
    this.unregisterWindowLayoutListener();
    if (this.remoteAiSaveTimer >= 0) {
      clearTimeout(this.remoteAiSaveTimer);
      this.remoteAiSaveTimer = -1;
    }
    if (this.draftPersistTimer >= 0) {
      clearTimeout(this.draftPersistTimer);
      this.draftPersistTimer = -1;
    }
    if (this.globalSaveDebounceTimer >= 0) {
      clearTimeout(this.globalSaveDebounceTimer);
      this.globalSaveDebounceTimer = -1;
    }
    this.stopFocusTimer();
    this.saveState();
  }

  private scheduleRemoteAiSettingsPersist(): void {
    if (this.remoteAiSaveTimer >= 0) {
      clearTimeout(this.remoteAiSaveTimer);
      this.remoteAiSaveTimer = -1;
    }
    this.remoteAiSaveTimer = setTimeout((): void => {
      this.remoteAiSaveTimer = -1;
      void this.saveState();
    }, 650) as number;
  }

  /** 碎片输入、手动添加标题、提醒草稿等防抖落盘 */
  private scheduleDraftPersist(): void {
    if (this.draftPersistTimer >= 0) {
      clearTimeout(this.draftPersistTimer);
      this.draftPersistTimer = -1;
    }
    this.draftPersistTimer = setTimeout((): void => {
      this.draftPersistTimer = -1;
      void this.saveState();
    }, 700) as number;
  }

  /** 全局保存防抖：用于快速操作（如完成任务、切换状态等）的批量保存，避免频繁写入 */
  private scheduleSaveDebounced(): void {
    if (this.globalSaveDebounceTimer >= 0) {
      clearTimeout(this.globalSaveDebounceTimer);
      this.globalSaveDebounceTimer = -1;
    }
    this.globalSaveDebounceTimer = setTimeout((): void => {
      this.globalSaveDebounceTimer = -1;
      void this.saveState();
    }, 500) as number;
  }

  private registerWindowLayoutListener(): void {
    try {
      const host = this.getUIContext().getHostContext() as common.UIAbilityContext;
      window.getLastWindow(host).then((w: window.Window) => {
        this.layoutWindow = w;
        w.on('windowSizeChange', this.onWindowSizeChanged);
      }).catch((): void => {
      });
    } catch (_e) {
    }
  }

  private toastPlain(text: string, duration: number = 2000): void {
    FlowDayUiPrompt.showToast(this.getUIContext(), text, duration);
  }

  private toastRes(message: ResourceStr, duration: number = 2000): void {
    FlowDayUiPrompt.showToast(this.getUIContext(), message, duration);
  }

  private unregisterWindowLayoutListener(): void {
    if (this.layoutWindow !== undefined) {
      try {
        this.layoutWindow.off('windowSizeChange', this.onWindowSizeChanged);
      } catch (_e) {
      }
      this.layoutWindow = undefined;
    }
  }

  /** 与全屏布局配合：透明系统栏 + 随明暗主题切换状态栏/导航栏图标颜色 */
  private applyImmersiveSystemBarStyle(): void {
    try {
      const host = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const dark = FlowLogic.isEffectiveDarkUi(host, this.appearanceMode);
      const content = dark ? '#FFFFFFFF' : '#FF000000';
      window.getLastWindow(host).then((w: window.Window): void => {
        const barProps: window.SystemBarProperties = {
          statusBarColor: '#00000000',
          statusBarContentColor: content,
          navigationBarColor: '#00000000',
          navigationBarContentColor: content
        };
        w.setWindowSystemBarProperties(barProps).catch((): void => {
        });
      }).catch((): void => {
      });
    } catch (_e) {
    }
  }

  private copyPeriodReportToClipboard(): void {
    FlowDayIndexClipboard.copyText(this.getUIContext(), this.periodReportText);
  }

  private copyFilteredTimelineToClipboard(): void {
    const text = FlowLogic.formatTimelineClipboardLines(this.getFilteredTimeline());
    FlowDayIndexClipboard.copyNonEmptyText(this.getUIContext(), text, $r('app.string.copy_timeline_empty'));
  }

  private copyFilteredTasksToClipboard(): void {
    const text = FlowLogic.formatTasksClipboardLines(this.getFilteredTasks());
    FlowDayIndexClipboard.copyNonEmptyText(this.getUIContext(), text, $r('app.string.copy_task_list_empty'));
  }

  private copyDaySnapshotExport(): void {
    const text = FlowLogic.formatDaySnapshotExportText(this.selectedDateKey, this.buildSnapshot());
    FlowDayIndexClipboard.copyText(this.getUIContext(), text);
  }

  private buildFlowDayStoreFromState(): FlowDayStore {
    const records = this.upsertCurrentRecord();
    const draft: FlowDayStoreDraft = {
      selectedDateKey: this.selectedDateKey,
      records: records,
      hasCompletedOnboarding: true,
      customTemplates: this.customTemplates,
      selectedThemeKey: this.selectedThemeKey,
      appearanceMode: this.appearanceMode,
      aiSplitUrl: this.aiSplitUrl,
      aiProvider: this.aiProvider,
      aiApiKey: this.aiApiKey,
      aiBaseUrl: this.aiBaseUrl,
      aiModel: this.aiModel,
      customTemplateName: this.customTemplateName,
      periodReportTitle: this.periodReportTitle,
      periodReportText: this.periodReportText
    };
    return FlowDayIndexLogic.buildStore(draft);
  }

  private copyFullStoreBackup(): void {
    const storeData: FlowDayStore = this.buildFlowDayStoreFromState();
    const envelope = FlowLogic.buildBackupEnvelope(storeData, this.flowDayVersionName);
    const text = JSON.stringify(envelope);
    FlowDayIndexClipboard.copyText(this.getUIContext(), text);
  }

  private getSortedReminders(): FlowReminder[] {
    return FlowDayIndexLogic.getSortedReminders(this.reminders);
  }

  private buildSnapshot(): FlowDaySnapshot {
    const draft: FlowDaySnapshotDraft = {
      selectedDateKey: this.selectedDateKey,
      currentStatus: this.currentStatus,
      focusMinutes: this.focusMinutes,
      remainingSeconds: this.remainingSeconds,
      currentFocus: this.currentFocus,
      manualTaskPriority: this.manualTaskPriority,
      taskFilter: this.taskFilter,
      taskSearchQuery: this.taskSearchQuery,
      timelineFilter: this.timelineFilter,
      generatedReview: this.generatedReview,
      exportSummary: this.exportSummary,
      quickCapture: this.quickCapture,
      manualTaskTitle: this.manualTaskTitle,
      reminderTitle: this.reminderTitle,
      reminderTime: this.reminderTime,
      timelineQuickExpanded: false,
      tasks: this.tasks,
      timeline: this.timeline,
      reminders: this.reminders
    };
    return FlowDayIndexLogic.buildSnapshot(draft);
  }

  /** 根据当前页状态刷新「复盘摘要 / 今日摘要」纯文本（用于快照与导出） */
  private refreshLocalBriefTexts(): void {
    this.generatedReview = FlowLogic.buildLocalDailyReviewBrief(
      this.getDoneCount(),
      this.tasks.length,
      this.getCompletionRate(),
      this.currentStatus,
      this.timeline,
      this.getNextTask()
    );
    this.exportSummary = FlowLogic.buildLocalExportSummaryBrief(
      this.currentStatus,
      this.getDoneCount(),
      this.tasks.length,
      this.getCompletionRate(),
      this.getNextTask(),
      FlowLogic.formatTopOpenTasksBrief(this.tasks),
      this.generatedReview
    );
  }

  private applySnapshot(snapshot: FlowDaySnapshot): void {
    this.selectedDateKey = snapshot.selectedDateKey ?? this.selectedDateKey;
    this.currentStatus = snapshot.currentStatus;
    this.focusMinutes = snapshot.focusMinutes;
    this.remainingSeconds = snapshot.remainingSeconds;
    this.focusRunning = false;
    this.currentFocus = snapshot.currentFocus;
    this.manualTaskPriority = snapshot.manualTaskPriority ?? '重要';
    this.taskFilter = snapshot.taskFilter ?? '全部';
    this.taskSearchQuery = snapshot.taskSearchQuery ?? '';
    this.timelineFilter = snapshot.timelineFilter ?? '全部';
    this.quickCapture = snapshot.quickCapture ?? '';
    this.manualTaskTitle = snapshot.manualTaskTitle ?? '';
    this.reminderTitle = snapshot.reminderDraftTitle ?? '';
    this.reminderTime = snapshot.reminderDraftTime ?? '';
    this.tasks = snapshot.tasks ?? [];
    this.timeline = snapshot.timeline ?? [];
    this.reminders = snapshot.reminders ?? [];
    this.refreshLocalBriefTexts();
  }

  private upsertCurrentRecord(): FlowDayRecord[] {
    return FlowDayIndexLogic.upsertRecord(this.records, this.selectedDateKey, this.buildSnapshot());
  }

  private getSelectedRecordLabel(): string {
    return FlowLogic.getDateLabel(this.selectedDateKey);
  }

  private isDarkChrome(): boolean {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      return FlowLogic.isEffectiveDarkUi(ctx, this.appearanceMode);
    } catch (_e) {
      return false;
    }
  }

  private getThemePrimary(): ResourceColor {
    return FlowDayIndexTheme.primary(this.selectedThemeKey, this.isDarkChrome());
  }

  private getThemePrimaryHex(): string {
    const c: ResourceColor = FlowDayIndexTheme.primary(this.selectedThemeKey, this.isDarkChrome());
    if (typeof c === 'string') {
      return c;
    }
    return '#7467F7';
  }

  private getThemeSecondary(): ResourceColor {
    return FlowDayIndexTheme.secondary(this.selectedThemeKey, this.isDarkChrome());
  }

  private getThemeWarning(): ResourceColor {
    return FlowDayIndexTheme.warning(this.selectedThemeKey, this.isDarkChrome());
  }

  private getThemePurple(): ResourceColor {
    return FlowDayIndexTheme.purple(this.selectedThemeKey, this.isDarkChrome());
  }

  private getThemeSelectedSurface(): ResourceColor {
    return FlowDayIndexTheme.selectedSurface(this.selectedThemeKey, this.isDarkChrome());
  }

  private getThemeSwatch(themeKey: string): ResourceColor {
    return FlowDayIndexTheme.swatch(themeKey, this.isDarkChrome());
  }

  private getThemeLabel(key: string): string {
    return FlowDayIndexTheme.label(key);
  }

  private isLiquidGlassTheme(): boolean {
    return this.selectedThemeKey === 'liquidGlass';
  }

  private setTheme(key: string): void {
    this.selectedThemeKey = key;
    this.saveState();
  }

  private setAppearanceMode(mode: string): void {
    this.appearanceMode = mode;
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      FlowLogic.applyAppearanceMode(ctx, mode);
    } catch (_e) {
    }
    this.applyImmersiveSystemBarStyle();
    this.saveState();
  }

  private switchDate(dateKey: string): void {
    this.records = this.upsertCurrentRecord();
    const targetRecord = FlowDayIndexLogic.getOrCreateRecord(this.records, dateKey);
    if (!FlowDayIndexLogic.hasRecord(this.records, dateKey)) {
      this.records = [targetRecord, ...this.records];
    }
    this.selectedDateKey = dateKey;
    this.applySnapshot(targetRecord.snapshot);
    this.selectedDateKey = dateKey;
    this.saveState();
  }

  private getHistoryRecords(): FlowDayRecord[] {
    return FlowDayIndexLogic.getHistoryRecords(this.records);
  }

  private applyLoadedStore(store: FlowDayStore, context: common.UIAbilityContext): void {
    if (store.periodReportTitle !== undefined && store.periodReportTitle.length > 0) {
      this.periodReportTitle = store.periodReportTitle;
    } else {
      this.periodReportTitle = FlowTimelineI18n.defaultStoredPeriodTitle(this.flowDayLang);
    }
    if (store.periodReportText !== undefined && store.periodReportText.length > 0) {
      this.periodReportText = store.periodReportText;
    } else {
      this.periodReportText = FlowTimelineI18n.defaultStoredPeriodBody(this.flowDayLang);
    }
    const loaded: FlowDayLoadedStoreDraft = FlowDayIndexLogic.normalizeLoadedStore(store);
    this.records = loaded.records;
    this.selectedDateKey = loaded.selectedDateKey;
    this.customTemplates = loaded.customTemplates;
    this.selectedThemeKey = loaded.selectedThemeKey;
    this.appearanceMode = loaded.appearanceMode;
    this.aiSplitUrl = loaded.aiSplitUrl;
    this.aiProvider = loaded.aiProvider;
    this.aiApiKey = loaded.aiApiKey;
    this.aiBaseUrl = loaded.aiBaseUrl;
    this.aiModel = loaded.aiModel;
    this.customTemplateName = loaded.customTemplateName;
    FlowLogic.applyAppearanceMode(context, this.appearanceMode);
    if (loaded.currentSnapshot !== undefined) {
      this.applySnapshot(loaded.currentSnapshot);
    }
    this.applyImmersiveSystemBarStyle();
  }

  private async loadState(): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const huaweiLoaded = await FlowStorage.loadHuaweiAccount(context);
      if (huaweiLoaded !== undefined) {
        this.huaweiAccount = huaweiLoaded;
      }
      const store = await FlowStorage.load(context);
      if (!store) {
        const rec = FlowDayIndexLogic.getOrCreateRecord(this.records, this.selectedDateKey);
        this.applySnapshot(rec.snapshot);
        return;
      }
      this.applyLoadedStore(store, context);
    } catch (_err) {
      this.toastRes($r('app.string.toast_load_failed'));
    }
  }

  private cancelImportBackup(): void {
    this.showImportBackupDialog = false;
    this.importPendingStore = undefined;
    this.importBackupSummaryLine = '';
  }

  private async confirmImportBackupReplace(): Promise<void> {
    const pending = this.importPendingStore;
    this.cancelImportBackup();
    if (pending === undefined) {
      return;
    }
    try {
      this.cancelAllAgentReminders();
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.applyLoadedStore(pending, context);
      await this.saveState();
      this.toastRes($r('app.string.import_backup_ok'), 2600);
    } catch (_e) {
      this.toastRes($r('app.string.import_backup_fail'), 2800);
    }
  }

  private async confirmImportBackupMerge(): Promise<void> {
    const pending = this.importPendingStore;
    this.cancelImportBackup();
    if (pending === undefined) {
      return;
    }
    try {
      const local = this.buildFlowDayStoreFromState();
      const merged = FlowDayIndexLogic.mergeImportedStore(local, pending);
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.applyLoadedStore(merged, context);
      await this.saveState();
      this.toastRes($r('app.string.import_backup_ok_merge'), 2800);
    } catch (_e) {
      this.toastRes($r('app.string.import_backup_fail'), 2800);
    }
  }

  private async importStoreFromClipboard(): Promise<void> {
    try {
      const text = await FlowClipboard.readPlainText();
      if (text === undefined || text.trim().length === 0) {
        this.toastRes($r('app.string.import_backup_clipboard_empty'), 2400);
        return;
      }
      const store = FlowStorage.tryParseImportedBackup(text);
      if (store === undefined) {
        this.toastRes($r('app.string.import_backup_invalid'), 3200);
        return;
      }
      this.importPendingStore = store;
      this.refreshFlowDayLang();
      this.importBackupSummaryLine = FlowLogic.describeBackupStore(store, this.flowDayLang);
      this.showImportBackupDialog = true;
    } catch (_e) {
      this.toastRes($r('app.string.import_backup_fail'), 2800);
    }
  }

  private async saveState(): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.refreshLocalBriefTexts();
      this.records = this.upsertCurrentRecord();
      const draft: FlowDayStoreDraft = {
        selectedDateKey: this.selectedDateKey,
        records: this.records,
        hasCompletedOnboarding: true,
        customTemplates: this.customTemplates,
        selectedThemeKey: this.selectedThemeKey,
        appearanceMode: this.appearanceMode,
        aiSplitUrl: this.aiSplitUrl,
        aiProvider: this.aiProvider,
        aiApiKey: this.aiApiKey,
        aiBaseUrl: this.aiBaseUrl,
        aiModel: this.aiModel,
        customTemplateName: this.customTemplateName,
        periodReportTitle: this.periodReportTitle,
        periodReportText: this.periodReportText
      };
      const storeData: FlowDayStore = FlowDayIndexLogic.buildStore(draft);
      const saved = await FlowStorage.save(context, storeData);
      if (!saved) {
        this.toastRes($r('app.string.toast_save_failed'));
      } else {
        FlowFormSync.refreshAllForms(context);
      }
    } catch (_err) {
      this.toastRes($r('app.string.toast_save_failed'));
    }
  }

  private getDoneCount(): number {
    return FlowDayIndexLogic.getDoneCount(this.tasks);
  }

  private getOpenCount(): number {
    return FlowDayIndexLogic.getOpenCount(this.tasks);
  }

  private getCompletionRate(): number {
    return FlowDayIndexLogic.getCompletionRate(this.tasks);
  }

  private getNextTask(): string {
    return FlowDayIndexLogic.getNextTask(this.tasks);
  }

  private getStatusHint(): string {
    return FlowDayIndexLogic.getStatusHint(this.currentStatus, this.getNextTask());
  }

  private getReviewText(): string {
    return FlowDayIndexLogic.getReviewText(this.tasks);
  }

  private getFilteredTasks(): FlowTask[] {
    return FlowDayIndexLogic.getFilteredTasks(this.tasks, this.taskFilter, this.taskSearchQuery);
  }

  private getFilteredTimeline(): TimelineItem[] {
    return FlowDayIndexLogic.getFilteredTimeline(this.timeline, this.timelineFilter);
  }

  private setTaskFilter(filter: string): void {
    this.taskFilter = filter;
    this.saveState();
  }

  private setTaskSearchQuery(query: string): void {
    this.taskSearchQuery = query;
    this.saveState();
  }

  private setTimelineFilter(filter: string): void {
    this.timelineFilter = filter;
    this.saveState();
  }

  private clearDoneTasks(): void {
    const removedCount = this.getDoneCount();
    if (removedCount === 0) {
      this.toastRes($r('app.string.toast_no_done_to_archive'));
      return;
    }
    this.tasks = FlowDayIndexLogic.archiveDoneTasks(this.tasks);
    const arch = FlowTimelineI18n.archiveDone(removedCount, this.flowDayLang);
    this.appendTimeline(arch.title, arch.detail, this.getThemePurple());
    this.toastPlain(FlowTimelineI18n.archiveToast(removedCount, this.flowDayLang));
  }

  private getOpenReminderCount(): number {
    return FlowDayIndexLogic.getOpenReminderCount(this.reminders);
  }

  private getDueReminderCount(): number {
    const todayKey = FlowLogic.getDateKey();
    return FlowDayIndexLogic.getDueReminderCount(this.reminders, todayKey, todayKey, this.getCurrentTimeLabel());
  }

  private getNextReminderPlainLineForHome(): string {
    return FlowLogic.getNextReminderPlainLine(this.reminders, this.selectedDateKey, FlowLogic.getDateKey());
  }

  private cancelAllAgentReminders(): void {
    for (let i = 0; i < this.reminders.length; i++) {
      FlowReminderAgent.cancelIfNeeded(this.reminders[i]);
    }
  }

  private addReminder(): void {
    const timeDraft = this.reminderTime.trim();
    if (timeDraft.length > 0 && !FlowLogic.isValidReminderTime(timeDraft)) {
      this.toastRes($r('app.string.reminder_time_invalid'));
      return;
    }
    const nextOpen = FlowLogic.getNextOpenTask(this.tasks);
    const linkedId = nextOpen !== undefined ? nextOpen.id : undefined;
    const reminder = FlowDayIndexLogic.buildReminder(
      this.reminderTitle,
      this.reminderTime,
      this.getNextTask(),
      this.getCurrentTimeLabel(),
      this.selectedDateKey,
      linkedId
    );
    this.reminders = [reminder, ...this.reminders];
    this.reminderTitle = '';
    this.reminderTime = '';
    const rc = FlowTimelineI18n.reminderCreated(reminder.remindAt, reminder.title, this.flowDayLang);
    this.appendTimeline(rc.title, rc.detail, this.getThemeWarning());
    this.toastRes($r('app.string.toast_reminder_added'));
    const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
    const dateKey = reminder.dateKey !== undefined && reminder.dateKey.length > 0 ? reminder.dateKey :
      this.selectedDateKey;
    void FlowReminderAgent.publishCalendarOnce(ctx, reminder, dateKey).then((rid: number | undefined) => {
      if (rid === undefined) {
        return;
      }
      this.reminders = this.reminders.map((x: FlowReminder) => {
        if (x.id !== reminder.id) {
          return x;
        }
        const u: FlowReminder = {
          id: x.id,
          title: x.title,
          remindAt: x.remindAt,
          done: x.done,
          dateKey: x.dateKey,
          repeatType: x.repeatType,
          linkedTaskId: x.linkedTaskId,
          createdAt: x.createdAt,
          agentReminderId: rid
        };
        return u;
      });
      this.scheduleSaveDebounced();
    });
  }

  private completeReminder(targetId: number): void {
    const target = this.reminders.find((r: FlowReminder) => r.id === targetId);
    FlowReminderAgent.cancelIfNeeded(target);
    const result: FlowDayReminderMutationResult = FlowDayIndexLogic.completeReminder(this.reminders, targetId);
    this.reminders = result.reminders;
    if (result.targetReminder !== undefined) {
      const rd = FlowTimelineI18n.reminderDone(result.targetReminder.title, this.flowDayLang);
      this.appendTimeline(rd.title, rd.detail, this.getThemePrimary());
    }
    this.scheduleSaveDebounced();
  }

  private deleteReminder(targetId: number): void {
    const target = this.reminders.find((r: FlowReminder) => r.id === targetId);
    FlowReminderAgent.cancelIfNeeded(target);
    this.reminders = FlowDayIndexLogic.deleteReminder(this.reminders, targetId);
    this.scheduleSaveDebounced();
  }

  private getDeviceAction(device: string): string {
    return FlowDayIndexLogic.getDeviceAction(
      device,
      this.focusRunning,
      this.formatRemainingTime(),
      this.getOpenCount(),
      this.getCompletionRate(),
      this.currentStatus
    );
  }

  private applyTemplate(template: FlowTemplate): void {
    this.focusRunning = false;
    this.stopFocusTimer();
    this.currentStatus = template.status;
    this.focusMinutes = template.focusMinutes;
    this.remainingSeconds = template.focusMinutes * 60;
    this.currentFocus = template.taskTitle;

    const task: FlowTask = FlowDayIndexLogic.buildTemplateTask(template);
    this.tasks = [task, ...this.tasks];
    const ta = FlowTimelineI18n.templateApplied(template.name, this.flowDayLang);
    this.appendTimeline(ta.title, ta.detail, template.accent);
  }

  private getAllTemplates(): FlowTemplate[] {
    return FlowDayIndexLogic.getAllTemplates(this.customTemplates);
  }

  private isCustomTemplate(template: FlowTemplate): boolean {
    return FlowDayIndexLogic.isCustomTemplate(this.customTemplates, template);
  }

  private saveCustomTemplate(): void {
    const name = this.customTemplateName.trim();
    const taskTitle = this.currentFocus.trim();
    if (name.length === 0 || taskTitle.length === 0) {
      return;
    }
    const template: FlowTemplate = FlowDayIndexLogic.buildCustomTemplate(
      name,
      this.currentStatus,
      this.focusMinutes,
      taskTitle,
      this.manualTaskPriority
    );
    this.customTemplates = FlowDayIndexLogic.upsertCustomTemplate(this.customTemplates, template);
    this.customTemplateName = '';
    const ts = FlowTimelineI18n.templateSaved(name, this.flowDayLang);
    this.appendTimeline(ts.title, ts.detail, this.getThemePurple());
  }

  private deleteCustomTemplate(template: FlowTemplate): void {
    this.customTemplates = FlowDayIndexLogic.deleteCustomTemplate(this.customTemplates, template);
    const tx = FlowTimelineI18n.templateRemoved(template.name, this.flowDayLang);
    this.appendTimeline(tx.title, tx.detail, this.getThemeWarning());
  }

  private generatePeriodReport(days: number): void {
    const report = FlowLogic.buildPeriodReport(this.upsertCurrentRecord(), days, this.flowDayLang);
    this.periodReportTitle = report.title;
    this.periodReportText = FlowLogic.formatPeriodReportText(report, this.flowDayLang);
    const pr = FlowTimelineI18n.periodReportTimeline(days <= 7, report.rangeLabel, this.flowDayLang);
    this.appendTimeline(pr.title, pr.detail, this.getThemePurple());
    this.toastRes($r('app.string.toast_period_report_updated'));
  }

  private resetToday(): void {
    this.cancelAllAgentReminders();
    this.focusRunning = false;
    this.stopFocusTimer();
    this.applySnapshot(FlowLogic.createSnapshot(this.selectedDateKey, false));
    this.selectedDateKey = this.buildSnapshot().selectedDateKey;
    this.saveState();
    this.toastRes($r('app.string.toast_reset_today_done'));
  }

  private requestClearAllData(): void {
    this.showClearDataDialog = true;
  }

  private cancelClearAllData(): void {
    this.showClearDataDialog = false;
  }

  private confirmClearAllData(): void {
    this.refreshFlowDayLang();
    this.showClearDataDialog = false;
    this.cancelAllAgentReminders();
    this.focusRunning = false;
    this.stopFocusTimer();
    const todayKey = FlowLogic.getDateKey();
    const tomorrowKey = FlowLogic.getDateKey(1);
    this.records = [
      FlowLogic.createRecord(todayKey, false),
      FlowLogic.createRecord(tomorrowKey, false)
    ];
    this.selectedDateKey = todayKey;
    this.applySnapshot(this.records[0].snapshot);
    this.customTemplates = [];
    this.customTemplateName = '';
    this.reminderTitle = '';
    this.reminderTime = '';
    this.selectedThemeKey = 'forest';
    this.appearanceMode = 'system';
    this.aiSplitUrl = '';
    this.switchMainTabInstant(0);
    this.showTaskEditor = false;
    this.taskEditorTargetId = -1;
    this.periodReportTitle = FlowTimelineI18n.defaultStoredPeriodTitle(this.flowDayLang);
    this.periodReportText = FlowTimelineI18n.defaultStoredPeriodBody(this.flowDayLang);
    this.saveState();
    this.toastRes($r('app.string.toast_clear_all_done'));
  }

  private getCurrentTimeLabel(): string {
    return FlowLogic.getCurrentTimeLabel();
  }

  private formatRemainingTime(): string {
    return FlowLogic.formatRemainingTime(this.remainingSeconds);
  }

  private appendTimeline(title: string, detail: string, accent: ResourceColor): void {
    const item: TimelineItem = {
      time: this.getCurrentTimeLabel(),
      title: title,
      detail: detail,
      accent: accent
    };
    this.timeline = [item, ...this.timeline];
    this.saveState();
  }

  private setStatus(nextStatus: string): void {
    if (this.currentStatus === nextStatus) {
      return;
    }
    this.currentStatus = nextStatus;
    const sw = FlowTimelineI18n.contextSwitch(nextStatus, this.flowDayLang);
    this.appendTimeline(sw.title, sw.detail, this.getThemePrimary());
  }

  private setFocusPreset(minutes: number): void {
    if (this.focusRunning) {
      return;
    }
    this.focusMinutes = minutes;
    this.remainingSeconds = minutes * 60;
    this.saveState();
  }

  private stopFocusTimer(): void {
    if (this.focusTimerId >= 0) {
      clearInterval(this.focusTimerId);
      this.focusTimerId = -1;
    }
  }

  private startFocus(): void {
    if (this.focusRunning) {
      this.focusRunning = false;
      this.stopFocusTimer();
      const fp = FlowTimelineI18n.focusPaused(this.currentFocus, this.flowDayLang);
      this.appendTimeline(fp.title, fp.detail, this.getThemeWarning());
      return;
    }

    if (this.currentFocus.trim().length === 0) {
      this.toastRes($r('app.string.focus_goal_required'));
      return;
    }

    if (this.remainingSeconds <= 0) {
      this.remainingSeconds = this.focusMinutes * 60;
    }
    this.currentStatus = '专注中';
    this.focusRunning = true;
    const fs = FlowTimelineI18n.focusStarted(this.focusMinutes, this.currentFocus, this.flowDayLang);
    this.appendTimeline(fs.title, fs.detail, this.getThemeSecondary());
    this.stopFocusTimer();
    this.focusTimerId = setInterval(() => {
      if (this.remainingSeconds <= 1) {
        this.remainingSeconds = 0;
        this.focusRunning = false;
        this.stopFocusTimer();
        const fc = FlowTimelineI18n.focusCompleted(this.currentFocus, this.flowDayLang);
        this.appendTimeline(fc.title, fc.detail, this.getThemePrimary());
        this.openFocusResultDialog(this.currentFocus);
        return;
      }
      this.remainingSeconds -= 1;
    }, 1000) as number;
  }

  private resetFocus(): void {
    this.focusRunning = false;
    this.stopFocusTimer();
    this.remainingSeconds = this.focusMinutes * 60;
    const fr = FlowTimelineI18n.focusReset(this.focusMinutes, this.flowDayLang);
    this.appendTimeline(fr.title, fr.detail, this.getThemePurple());
  }

  private openFocusResultDialog(title: string): void {
    this.focusResultTitle = title;
    this.focusResultNote = '';
    this.showFocusResultDialog = true;
    this.saveState();
  }

  private cancelFocusResult(): void {
    this.showFocusResultDialog = false;
    this.focusResultTitle = '';
    this.focusResultNote = '';
  }

  private saveFocusResult(): void {
    const note = this.focusResultNote.trim();
    const resultText = note.length > 0 ? note : FlowTimelineI18n.focusOutcomeDefaultNote(this.flowDayLang);
    const fo = FlowTimelineI18n.focusOutcome(this.focusResultTitle, resultText, this.flowDayLang);
    this.appendTimeline(fo.title, fo.detail, this.getThemePrimary());
    this.cancelFocusResult();
  }

  private async addCapturedTask(): Promise<void> {
    const raw = this.quickCapture.trim();
    if (raw.length === 0) {
      return;
    }
    let capturedTasks: string[] = [];
    let usedRemote = false;
    let remoteFailed = false;
    let permissionDenied = false;
    let insecureUrl = false;
    const url = this.aiSplitUrl.trim();
    if (url.length > 0) {
      if (!FlowLogic.isSecureRemoteSplitUrl(url)) {
        insecureUrl = true;
        this.toastRes($r('app.string.ai_split_url_https_only'), 2800);
      } else {
        const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
        const netOk = await FlowNetPermission.ensureInternet(ctx);
        if (!netOk) {
          permissionDenied = true;
        } else {
          const outcome = await FlowRemoteAi.fetchSplitOutcome(url, raw);
          remoteFailed = outcome.remoteFailed;
          if (outcome.lines.length > 0) {
            capturedTasks = outcome.lines;
            usedRemote = true;
          }
        }
      }
    }
    if (!usedRemote) {
      capturedTasks = FlowLogic.parseCapturedTasks(raw);
    }
    if (capturedTasks.length === 0) {
      this.toastRes($r('app.string.ai_split_nothing_extracted'), 2400);
      return;
    }
    if (url.length > 0 && !usedRemote) {
      if (permissionDenied) {
        this.toastRes($r('app.string.ai_split_permission_denied'), 2800);
      } else if (!insecureUrl && remoteFailed) {
        this.toastRes($r('app.string.ai_split_remote_failed'), 2800);
      }
    }

    const newTasks: FlowTask[] = FlowDayIndexLogic.buildCapturedTasks(capturedTasks, this.currentStatus);
    this.tasks = [...newTasks, ...this.tasks];
    const ai = FlowTimelineI18n.aiTidy(usedRemote, newTasks.length, this.flowDayLang);
    this.appendTimeline(ai.title, ai.detail, this.getThemePrimary());
    this.quickCapture = '';
    this.showTaskEditor = false;
    this.taskEditorTargetId = -1;
    this.saveState();
    this.toastRes($r('app.string.toast_tasks_added_batch'), 2000);
  }

  private toggleTask(targetId: number): void {
    const result: FlowDayTaskMutationResult = FlowDayIndexLogic.toggleTask(this.tasks, targetId);
    this.tasks = result.tasks;
    if (result.targetTask !== undefined && !result.targetTask.done) {
      const td = FlowTimelineI18n.taskDone(result.targetTask.title, this.flowDayLang);
      this.appendTimeline(td.title, td.detail, this.getThemePrimary());
      this.scheduleSaveDebounced();
    } else {
      this.scheduleSaveDebounced();
    }
  }

  private cycleTaskPriority(targetId: number): void {
    this.tasks = FlowDayIndexLogic.cycleTaskPriority(this.tasks, targetId);
    const tp = FlowTimelineI18n.taskPriorityChanged(this.flowDayLang);
    this.appendTimeline(tp.title, tp.detail, this.getThemeWarning());
    this.scheduleSaveDebounced();
  }

  private startEditTask(targetId: number): void {
    const targetTask = FlowDayIndexLogic.getTask(this.tasks, targetId);
    if (!targetTask) {
      return;
    }
    this.taskEditorTargetId = targetTask.id;
    this.manualTaskTitle = targetTask.title;
    this.manualTaskTime = targetTask.time === FLOW_TASK_MANUAL_PLACEHOLDER ? '' : targetTask.time;
    this.manualTaskPriority = targetTask.priority;
    this.manualTaskDateKey = this.selectedDateKey;
    this.showTaskEditor = true;
  }

  private cancelTaskEditor(): void {
    this.showTaskEditor = false;
    this.taskEditorTargetId = -1;
  }

  private commitTaskEditor(): void {
    if (this.taskEditorTargetId >= 0) {
      const title = this.manualTaskTitle.trim();
      if (title.length === 0) {
        return;
      }
      const time = this.manualTaskTime.trim().length > 0 ? this.manualTaskTime.trim() : FLOW_TASK_MANUAL_PLACEHOLDER;
      this.tasks = FlowDayIndexLogic.updateTask(this.tasks, this.taskEditorTargetId, title, time, this.manualTaskPriority);
      const te = FlowTimelineI18n.taskEdited(title, this.flowDayLang);
      this.appendTimeline(te.title, te.detail, this.getThemeSecondary());
      this.cancelTaskEditor();
      this.saveState();
      return;
    }
    this.addManualTask();
  }

  private requestDeleteTask(targetId: number): void {
    this.pendingDeleteTaskId = targetId;
  }

  private cancelDeleteTask(): void {
    this.pendingDeleteTaskId = -1;
  }

  private getPendingDeleteTask(): FlowTask | undefined {
    return FlowDayIndexLogic.getTask(this.tasks, this.pendingDeleteTaskId);
  }

  private getPendingDeleteTaskTitle(): string {
    const task = this.getPendingDeleteTask();
    return task ? task.title : '';
  }

  private confirmDeleteTask(): void {
    const targetId = this.pendingDeleteTaskId;
    this.pendingDeleteTaskId = -1;
    this.deleteTask(targetId);
  }

  private deleteTask(targetId: number): void {
    const result: FlowDayTaskMutationResult = FlowDayIndexLogic.deleteTask(this.tasks, targetId);
    this.tasks = result.tasks;
    if (result.targetTask !== undefined) {
      const tdel = FlowTimelineI18n.taskDeleted(result.targetTask.title, this.flowDayLang);
      this.appendTimeline(tdel.title, tdel.detail, this.getThemePurple());
    }
    this.scheduleSaveDebounced();
  }

  private addManualTask(): void {
    const title = this.manualTaskTitle.trim();
    if (title.length === 0) {
      this.toastRes($r('app.string.toast_manual_task_title_required'));
      return;
    }
    const targetDateKey = this.manualTaskDateKey.length > 0 ? this.manualTaskDateKey : this.selectedDateKey;
    const taskTime = this.manualTaskTime.trim().length > 0 ? this.manualTaskTime.trim() : FLOW_TASK_MANUAL_PLACEHOLDER;
    const taskPriority = this.manualTaskPriority;
    if (targetDateKey !== this.selectedDateKey) {
      this.switchDate(targetDateKey);
    }
    const task: FlowTask = FlowDayIndexLogic.buildManualTask(title, this.currentStatus, taskPriority);
    task.time = taskTime;
    this.tasks = [task, ...this.tasks];
    const na = FlowTimelineI18n.taskAdded(taskPriority, title, this.flowDayLang);
    this.appendTimeline(na.title, na.detail, this.getThemeSecondary());
    this.manualTaskTitle = '';
    this.manualTaskTime = '';
    this.manualTaskDateKey = this.selectedDateKey;
    this.showTaskEditor = false;
    this.taskEditorTargetId = -1;
    this.saveState();
    this.toastRes($r('app.string.toast_task_added_one'), 1800);
  }

  private setManualTaskPriority(priority: string): void {
    this.manualTaskPriority = priority;
    this.saveState();
  }

  private openAddTaskDialog(): void {
    this.taskEditorTargetId = -1;
    this.manualTaskDateKey = this.selectedDateKey;
    this.manualTaskTitle = '';
    this.manualTaskTime = '';
    this.manualTaskPriority = '重要';
    this.showTaskEditor = true;
  }

  private getManualTaskDateLabel(): string {
    const key = this.manualTaskDateKey.length > 0 ? this.manualTaskDateKey : this.selectedDateKey;
    return FlowLogic.getDateLabel(key);
  }

  private setManualTaskDate(key: string): void {
    this.manualTaskDateKey = key;
  }

  private padTimePart(value: number): string {
    return value < 10 ? `0${value}` : `${value}`;
  }

  private getManualTaskTimeDate(): Date {
    const selected = new Date();
    const parts = this.manualTaskTime.split(':');
    if (parts.length >= 2) {
      const hour = Number(parts[0]);
      const minute = Number(parts[1]);
      if (!Number.isNaN(hour) && !Number.isNaN(minute)) {
        selected.setHours(Math.max(0, Math.min(23, hour)));
        selected.setMinutes(Math.max(0, Math.min(59, minute)));
      }
    }
    selected.setSeconds(0);
    selected.setMilliseconds(0);
    return selected;
  }

  private setManualTaskTimeFromPicker(hour: number, minute: number): void {
    this.manualTaskTime = `${this.padTimePart(hour)}:${this.padTimePart(minute)}`;
  }

  @Builder
  ManualPriorityButton(value: string, label: ResourceStr) {
    Button(label)
      .height(44)
      .layoutWeight(1)
      .borderRadius(12)
      .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface'))
      .fontColor(this.manualTaskPriority === value ? '#06265E' : '#8B93A3')
      .fontSize(14)
      .fontWeight(this.manualTaskPriority === value ? FontWeight.Bold : FontWeight.Medium)
      .borderWidth(1)
      .borderColor(this.manualTaskPriority === value ? this.getThemePrimary() :
        (this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BORDER : '#E5EBFA'))
      .backdropBlur(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BLUR : 0)
      .onClick(() => {
        this.setManualTaskPriority(value);
      })
  }

  @Builder
  ManualDateButton(dateKey: string, label: ResourceStr) {
    Button(label)
      .height(46)
      .layoutWeight(1)
      .borderRadius(FLOW_DAY_CARD_RADIUS)
      .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface'))
      .fontColor(this.manualTaskDateKey === dateKey ? '#06265E' : '#8B93A3')
      .fontSize(14)
      .fontWeight(this.manualTaskDateKey === dateKey ? FontWeight.Bold : FontWeight.Medium)
      .borderWidth(1)
      .borderColor(this.manualTaskDateKey === dateKey ? this.getThemePrimary() :
        (this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BORDER : '#E5EBFA'))
      .backdropBlur(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BLUR : 0)
      .onClick((): void => {
        this.setManualTaskDate(dateKey);
      })
  }

  @Builder
  FocusResultDialog() {
    Column({ space: 14 }) {
      Text($r('app.string.focus_result_title'))
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text(this.focusResultTitle)
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(20)
        .width('100%')

      TextArea({ text: this.focusResultNote, placeholder: $r('app.string.focus_result_placeholder') })
        .height(112)
        .fontSize(15)
        .padding(16)
        .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted'))
        .borderRadius(FLOW_DAY_CARD_RADIUS)
        .borderWidth(1)
        .borderColor(FLOW_DAY_CARD_BORDER)
        .onChange((value: string) => {
          this.focusResultNote = value;
        })

      Row({ space: 8 }) {
        Button($r('app.string.skip'))
          .height(42)
          .layoutWeight(1)
          .borderRadius(21)
        .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.button_muted'))
          .fontColor($r('app.color.text_primary'))
          .onClick(() => {
            this.cancelFocusResult();
          })
        Button($r('app.string.save_result'))
          .height(42)
          .layoutWeight(1)
          .borderRadius(21)
          .backgroundColor(this.getThemePrimary())
          .onClick(() => {
            this.saveFocusResult();
          })
      }
      .width('100%')
    }
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 22, right: 22, top: 22, bottom: 24 })
    .width('92%')
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .borderWidth(1)
    .borderColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .backdropBlur(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.isLiquidGlassTheme() ? {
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
  }

  @Builder
  DeleteTaskDialog(taskTitle: string) {
    Column({ space: 12 }) {
      Text($r('app.string.delete_task_title'))
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text(taskTitle)
        .fontSize(15)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(22)
        .width('100%')
      Row({ space: 8 }) {
        Button($r('app.string.cancel'))
          .height(42)
          .layoutWeight(1)
          .borderRadius(21)
          .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.button_muted'))
          .fontColor($r('app.color.text_primary'))
          .onClick(() => {
            this.cancelDeleteTask();
          })
        Button($r('app.string.confirm_delete'))
          .height(42)
          .layoutWeight(1)
          .borderRadius(21)
          .backgroundColor($r('app.color.danger_bg'))
          .fontColor($r('app.color.danger_text'))
          .onClick(() => {
            this.confirmDeleteTask();
          })
      }
      .width('100%')
    }
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 22, right: 22, top: 22, bottom: 24 })
    .width('92%')
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .borderWidth(1)
    .borderColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .backdropBlur(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.isLiquidGlassTheme() ? {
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
  }

  @Builder
  ClearDataDialog() {
    Column({ space: 12 }) {
      Text($r('app.string.clear_data_confirm_title'))
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text($r('app.string.clear_data_confirm_detail'))
        .fontSize(15)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(22)
        .width('100%')
      Row({ space: 8 }) {
        Button($r('app.string.cancel'))
          .height(42)
          .layoutWeight(1)
          .borderRadius(21)
          .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.button_muted'))
          .fontColor($r('app.color.text_primary'))
          .onClick(() => {
            this.cancelClearAllData();
          })
        Button($r('app.string.clear_data_confirm_action'))
          .height(42)
          .layoutWeight(1)
          .borderRadius(21)
          .backgroundColor($r('app.color.danger_bg'))
          .fontColor($r('app.color.danger_text'))
          .onClick(() => {
            this.confirmClearAllData();
          })
      }
      .width('100%')
    }
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 22, right: 22, top: 22, bottom: 24 })
    .width('92%')
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .borderWidth(1)
    .borderColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .backdropBlur(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.isLiquidGlassTheme() ? {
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
  }

  @Builder
  ImportBackupDialog() {
    Column({ space: 12 }) {
      Text($r('app.string.import_backup_dialog_title'))
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text(this.importBackupSummaryLine)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(22)
        .width('100%')
      Text($r('app.string.import_backup_merge_hint'))
        .fontSize(13)
        .fontColor($r('app.color.text_muted'))
        .lineHeight(20)
        .width('100%')
      Text($r('app.string.import_backup_replace_hint'))
        .fontSize(13)
        .fontColor($r('app.color.text_muted'))
        .lineHeight(20)
        .width('100%')
      Row({ space: 8 }) {
        Button($r('app.string.import_backup_merge_action'))
          .height(42)
          .layoutWeight(1)
          .borderRadius(21)
          .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.secondary'))
          .fontColor($r('app.color.white'))
          .onClick((): void => {
            void this.confirmImportBackupMerge();
          })
        Button($r('app.string.import_backup_replace_action'))
          .height(42)
          .layoutWeight(1)
          .borderRadius(21)
          .backgroundColor($r('app.color.danger_bg'))
          .fontColor($r('app.color.danger_text'))
          .onClick((): void => {
            void this.confirmImportBackupReplace();
          })
      }
      .width('100%')
      Button($r('app.string.cancel'))
        .height(42)
        .width('100%')
        .borderRadius(21)
        .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.button_muted'))
        .fontColor($r('app.color.text_primary'))
        .onClick((): void => {
          this.cancelImportBackup();
        })
    }
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 22, right: 22, top: 22, bottom: 24 })
    .width('92%')
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .borderWidth(1)
    .borderColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .backdropBlur(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.isLiquidGlassTheme() ? {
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
  }

  /** 新建与编辑任务共用全屏表单 */
  @Builder
  TaskEditorSheet() {
    Column() {
      Column() {
        if (this.taskEditorTargetId >= 0) {
          FlowDayScreenTitleBar({
            showBackButton: true,
            titleRes: $r('app.string.edit_task_title'),
            onBackTap: (): void => {
              this.cancelTaskEditor();
            }
          })
        } else {
          FlowDayScreenTitleBar({
            showBackButton: true,
            titleRes: $r('app.string.add_task_dialog_title'),
            onBackTap: (): void => {
              this.cancelTaskEditor();
            }
          })
        }
      }
      .width('100%')
      .padding({
        left: FLOW_DAY_SCREEN_TITLE_PAD_H,
        right: FLOW_DAY_SCREEN_TITLE_PAD_H,
        top: FLOW_DAY_SCREEN_TITLE_PAD_TOP
      })

      Column({ space: 18 }) {
      Column({ space: 8 }) {
        Text($r('app.string.task_editor_field_title'))
          .fontSize(15)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
        TextInput({ text: this.manualTaskTitle, placeholder: $r('app.string.manual_task_placeholder') })
          .height(62)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .padding({ left: 20, right: 20 })
          .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
          .borderRadius(FLOW_DAY_CARD_RADIUS)
          .borderWidth(1)
          .borderColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
          .backdropBlur(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BLUR : 0)
          .onChange((value: string) => {
            this.manualTaskTitle = value;
          })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      if (this.taskEditorTargetId < 0) {
        Column({ space: 8 }) {
          Text($r('app.string.task_editor_field_date'))
            .fontSize(15)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
          Row({ space: 10 }) {
            this.ManualDateButton(FlowLogic.getDateKey(), $r('app.string.date_today'))
            this.ManualDateButton(FlowLogic.getDateKey(1), $r('app.string.date_tomorrow'))
            if (this.selectedDateKey !== FlowLogic.getDateKey() && this.selectedDateKey !== FlowLogic.getDateKey(1)) {
              this.ManualDateButton(this.selectedDateKey, this.getSelectedRecordLabel())
            }
          }
          .width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }

      Column({ space: 8 }) {
        Text($r('app.string.task_editor_field_time'))
          .fontSize(15)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
        Column({ space: 2 }) {
          Text(this.manualTaskTime.length > 0 ? this.manualTaskTime : '--:--')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .textAlign(TextAlign.Center)
          TimePicker({ selected: this.getManualTaskTimeDate() })
            .useMilitaryTime(true)
            .height(78)
            .width('100%')
            .onChange((value: TimePickerResult) => {
              this.setManualTaskTimeFromPicker(value.hour, value.minute);
            })
        }
        .width('100%')
        .height(116)
        .padding({ left: 14, right: 14, top: 8, bottom: 8 })
        .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
        .borderRadius(FLOW_DAY_CARD_RADIUS)
        .borderWidth(1)
        .borderColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
        .backdropBlur(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BLUR : 0)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      Column({ space: 8 }) {
        Text($r('app.string.task_editor_field_priority'))
          .fontSize(15)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
        Row({ space: 10 }) {
          this.ManualPriorityButton('紧急', $r('app.string.priority_urgent'))
          this.ManualPriorityButton('重要', $r('app.string.priority_important'))
          this.ManualPriorityButton('普通', $r('app.string.priority_normal'))
        }
        .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      if (this.taskEditorTargetId >= 0) {
        Button($r('app.string.delete_task'))
          .height(48)
          .width('68%')
          .alignSelf(ItemAlign.Center)
          .margin({ top: 12 })
          .borderRadius(FLOW_DAY_CARD_RADIUS)
          .backgroundColor($r('app.color.danger_bg'))
          .fontColor($r('app.color.danger_text'))
          .fontSize(16)
          .onClick(() => {
            this.requestDeleteTask(this.taskEditorTargetId);
          })
      }

      Blank()
        .layoutWeight(1)

      Button($r('app.string.save_task'))
        .height(56)
        .width('68%')
        .alignSelf(ItemAlign.Center)
        .borderRadius(FLOW_DAY_CARD_RADIUS)
        .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_TINT : this.getThemePrimary())
        .borderWidth(this.isLiquidGlassTheme() ? 1 : 0)
        .borderColor(FLOW_DAY_GLASS_BORDER)
        .backdropBlur(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BLUR : 0)
        .fontColor($r('app.color.white'))
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .enabled(this.manualTaskTitle.trim().length > 0)
        .onClick(() => {
          this.commitTaskEditor();
        })
      }
      .width('100%')
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({
        left: FLOW_DAY_SCREEN_TITLE_PAD_H,
        right: FLOW_DAY_SCREEN_TITLE_PAD_H,
        bottom: 28
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_PAGE_BG : $r('app.color.surface'))
  }

  @Builder
  HuaweiLoginOverlay() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.52)')
        .transition(this.modalScrimTransition())
        .onClick((): void => {
          this.showHuaweiLoginOverlay = false;
        })

      Column({ space: 18 }) {
        Text($r('app.string.account_login_sheet_title'))
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')

        if (this.huaweiLoginButtonController !== undefined) {
          LoginWithHuaweiIDButton({
            params: {
              style: loginComponentManager.Style.BUTTON_RED,
              borderRadius: 22,
              loginType: loginComponentManager.LoginType.ID,
              supportDarkMode: true,
              verifyPhoneNumber: true
            },
            controller: this.huaweiLoginButtonController
          })
            .width('100%')
        }

        Button($r('app.string.account_login_sheet_close'))
          .type(ButtonType.Normal)
          .height(44)
          .width('100%')
          .borderRadius(12)
          .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.button_muted'))
          .fontColor($r('app.color.text_primary'))
          .stateStyles({
            pressed: {
              .opacity(0.88)
                .scale({ x: 0.98, y: 0.98 })
            },
            normal: {
              .opacity(1)
                .scale({ x: 1, y: 1 })
            }
          })
          .onClick((): void => {
            this.showHuaweiLoginOverlay = false;
          })
      }
      .width('86%')
      .padding(22)
      .borderRadius(FLOW_DAY_CARD_RADIUS)
      .backgroundColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
      .borderWidth(1)
      .borderColor(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
      .backdropBlur(this.isLiquidGlassTheme() ? FLOW_DAY_GLASS_BLUR : 0)
      .transition(this.huaweiLoginCardTransition())
    }
    .width('100%')
    .height('100%')
  }

  private modalScrimTransition() {
    return TransitionEffect.OPACITY.animation({
      duration: FLOW_DAY_MOTION_DURATION_MODAL_MS,
      curve: curves.cubicBezierCurve(0, 0, 0.58, 1)
    });
  }

  private modalSheetTransition() {
    return TransitionEffect.translate({ y: FLOW_DAY_MOTION_MODAL_TRANSLATE_Y })
      .combine(TransitionEffect.OPACITY)
      .animation({
        duration: FLOW_DAY_MOTION_DURATION_MODAL_MS,
        curve: curves.cubicBezierCurve(0.25, 0.1, 0.25, 1)
      });
  }

  private huaweiLoginCardTransition() {
    return TransitionEffect.scale({ x: FLOW_DAY_MOTION_CENTER_SHEET_SCALE_FROM, y: FLOW_DAY_MOTION_CENTER_SHEET_SCALE_FROM })
      .combine(TransitionEffect.OPACITY)
      .animation({
        duration: FLOW_DAY_MOTION_DURATION_MODAL_MS,
        curve: curves.cubicBezierCurve(0.25, 0.1, 0.25, 1)
      });
  }

  @Builder
  ModalOverlay() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
      }
        .width('100%')
        .height('100%')
        .backgroundColor($r('app.color.overlay_scrim'))
        .transition(this.modalScrimTransition())
        .onClick(() => {
          this.cancelImportBackup();
          this.cancelTaskEditor();
          this.cancelDeleteTask();
          this.cancelFocusResult();
          this.cancelClearAllData();
        })
      if (this.showTaskEditor) {
        Column() {
          this.TaskEditorSheet()
        }
        .width('100%')
        .height('100%')
        .transition(this.modalSheetTransition())
      } else if (this.getPendingDeleteTask() !== undefined) {
        Column() {
          this.DeleteTaskDialog(this.getPendingDeleteTaskTitle())
        }
        .margin({ bottom: 18 })
        .transition(this.modalSheetTransition())
      } else if (this.showImportBackupDialog) {
        Column() {
          this.ImportBackupDialog()
        }
        .margin({ bottom: 18 })
        .transition(this.modalSheetTransition())
      } else if (this.showClearDataDialog) {
        Column() {
          this.ClearDataDialog()
        }
        .margin({ bottom: 18 })
        .transition(this.modalSheetTransition())
      } else if (this.showFocusResultDialog) {
        Column() {
          this.FocusResultDialog()
        }
        .margin({ bottom: 18 })
        .transition(this.modalSheetTransition())
      }
    }
    .width('100%')
    .height('100%')
  }

  private switchMainTab(index: number): void {
    if (index < 0 || index > 4) {
      return;
    }
    if (this.mainTabIndex === index) {
      return;
    }
    if (index !== 4) {
      this.settingsRoute = 'hub';
    }
    this.mainTabIndex = index;
    void this.saveState();
    if (!FLOW_DAY_UI_MOTION_ENABLED) {
      this.tabSceneOpacity = 1;
      this.tabSceneTranslateY = 0;
      return;
    }
    this.tabSceneOpacity = FLOW_DAY_MOTION_TAB_ENTER_FROM_OPACITY;
    this.tabSceneTranslateY = FLOW_DAY_MOTION_TAB_ENTER_TRANSLATE_Y;
    this.getUIContext().animateTo({
      duration: FLOW_DAY_MOTION_TAB_ENTER_MS,
      curve: curves.cubicBezierCurve(0.25, 0.1, 0.25, 1)
    }, (): void => {
      this.tabSceneOpacity = 1;
      this.tabSceneTranslateY = 0;
    });
  }

  /** 无动效切换 Tab（路由深链、清空数据、设置内快捷跳转等） */
  private switchMainTabInstant(index: number): void {
    if (index < 0 || index > 4) {
      return;
    }
    if (this.mainTabIndex === index) {
      this.tabSceneOpacity = 1;
      this.tabSceneTranslateY = 0;
      return;
    }
    if (index !== 4) {
      this.settingsRoute = 'hub';
    }
    this.mainTabIndex = index;
    this.tabSceneOpacity = 1;
    this.tabSceneTranslateY = 0;
    void this.saveState();
  }

  build() {
    Stack() {
      Column() {
        // 主内容区：按 mainTabIndex 挂载对应 Tab 面板（底栏在外层 Column 下方）
        Stack({ alignContent: Alignment.TopStart }) {
          if (this.mainTabIndex === 0 && this.tabletLayout) {
            Row({ space: 12 }) {
              Column() {
                FlowDayTabTimelinePanel({
                  selectedDateKey: this.selectedDateKey,
                  tasks: this.tasks,
                  nextReminderLine: this.getNextReminderPlainLineForHome(),
                  themePrimary: this.getThemePrimary(),
                  glassMode: this.isLiquidGlassTheme(),
                  streakCount: FlowLogic.computePerfectDayStreak(this.upsertCurrentRecord(), this.selectedDateKey),
                  onOpenAddTask: (): void => {
                    this.openAddTaskDialog();
                  },
                  onToggleTask: (id: number): void => {
                    this.toggleTask(id);
                  },
                  onOpenTasksTab: (): void => {
                    this.switchMainTab(1);
                  }
                })
              }
              .layoutWeight(1)
              .height('100%')

              Column() {
                FlowDayTabTasksPanel({
                  taskSearchQuery: this.taskSearchQuery,
                  taskFilter: '全部',
                  displayTasks: this.tasks,
                  scopeDateLabel: FlowLogic.getDateLabel(this.selectedDateKey),
                  tasksEmpty: this.tasks.length === 0,
                  themePrimary: this.getThemePrimary(),
                  glassMode: this.isLiquidGlassTheme(),
                  onOpenAddTask: (): void => {
                    this.openAddTaskDialog();
                  },
                  onTaskSearchQueryChange: (_v: string): void => {
                  },
                  onTaskFilterChange: (_v: string): void => {
                  },
                  onToggleTask: (id: number): void => {
                    this.toggleTask(id);
                  },
                  onEditTask: (id: number): void => {
                    this.startEditTask(id);
                  },
                  onCycleTaskPriority: (id: number): void => {
                    this.cycleTaskPriority(id);
                  },
                  onRequestDeleteTask: (id: number): void => {
                    this.requestDeleteTask(id);
                  }
                })
              }
              .layoutWeight(1)
              .height('100%')
            }
            .width('100%')
            .height('100%')
            .padding({ left: 18, right: 18 })
          } else if (this.mainTabIndex === 0) {
            FlowDayTabTimelinePanel({
              selectedDateKey: this.selectedDateKey,
              tasks: this.tasks,
              nextReminderLine: this.getNextReminderPlainLineForHome(),
              themePrimary: this.getThemePrimary(),
              glassMode: this.isLiquidGlassTheme(),
              streakCount: FlowLogic.computePerfectDayStreak(this.upsertCurrentRecord(), this.selectedDateKey),
              onOpenAddTask: (): void => {
                this.openAddTaskDialog();
              },
              onToggleTask: (id: number): void => {
                this.toggleTask(id);
              },
              onOpenTasksTab: (): void => {
                this.switchMainTab(1);
              }
            })
              .width('100%')
              .height('100%')
          } else if (this.mainTabIndex === 1) {
            FlowDayTabTasksPanel({
              taskSearchQuery: this.taskSearchQuery,
              taskFilter: this.taskFilter,
              displayTasks: this.getFilteredTasks(),
              scopeDateLabel: FlowLogic.getDateLabel(this.selectedDateKey),
              tasksEmpty: this.tasks.length === 0,
              themePrimary: this.getThemePrimary(),
              glassMode: this.isLiquidGlassTheme(),
              onOpenAddTask: (): void => {
                this.openAddTaskDialog();
              },
              onTaskSearchQueryChange: (v: string): void => {
                this.setTaskSearchQuery(v);
              },
              onTaskFilterChange: (v: string): void => {
                this.setTaskFilter(v);
              },
              onToggleTask: (id: number): void => {
                this.toggleTask(id);
              },
              onEditTask: (id: number): void => {
                this.startEditTask(id);
              },
              onCycleTaskPriority: (id: number): void => {
                this.cycleTaskPriority(id);
              },
              onRequestDeleteTask: (id: number): void => {
                this.requestDeleteTask(id);
              }
            })
              .width('100%')
              .height('100%')
          } else if (this.mainTabIndex === 2) {
            FlowDayTabFocusPanel({
              goalText: this.currentFocus,
              countdownLabel: this.formatRemainingTime(),
              focusRunning: this.focusRunning,
              focusMinutes: this.focusMinutes,
              remainingSeconds: this.remainingSeconds,
              accentHex: this.getThemePrimaryHex(),
              themePrimary: this.getThemePrimary(),
              glassMode: this.isLiquidGlassTheme(),
              onGoalChange: (v: string): void => {
                this.currentFocus = v;
                void this.saveState();
              },
              onPresetMinutes: (m: number): void => {
                this.setFocusPreset(m);
              },
              onStartOrPause: (): void => {
                this.startFocus();
              },
              onReset: (): void => {
                this.resetFocus();
              }
            })
              .width('100%')
              .height('100%')
          } else if (this.mainTabIndex === 3) {
            FlowDayTabReviewPanel({
              mergedRecords: this.upsertCurrentRecord(),
              doneCount: this.getDoneCount(),
              themePrimary: this.getThemePrimary(),
              accentHex: this.getThemePrimaryHex(),
              glassMode: this.isLiquidGlassTheme()
            })
              .width('100%')
              .height('100%')
          } else {
            FlowDayTabSettingsPanel({
              compactLayout: this.compactLayout,
              settingsRoute: this.settingsRoute,
              phoneActionDetail: this.getDeviceAction('手机'),
              watchActionDetail: this.getDeviceAction('手表'),
              tabletActionDetail: this.getDeviceAction('平板'),
              screenActionDetail: this.getDeviceAction('智慧屏'),
              sortedReminders: this.getSortedReminders(),
              reminderTitle: this.reminderTitle,
              reminderTime: this.reminderTime,
              openReminderCount: this.getOpenReminderCount(),
              dueReminderCount: this.getDueReminderCount(),
              dataBackupSummaryPrimary: FlowLogic.describeBackupStore(this.buildFlowDayStoreFromState(),
                this.flowDayLang),
              profileOnGoingCount: this.getOpenCount(),
              profileCompleteCount: this.getDoneCount(),
              themePrimary: this.getThemePrimary(),
              themeSecondary: this.getThemeSecondary(),
              themeWarning: this.getThemeWarning(),
              themePurple: this.getThemePurple(),
              customTemplateName: this.customTemplateName,
              templates: this.getAllTemplates(),
              selectedThemeKey: this.selectedThemeKey,
              appearanceMode: this.appearanceMode,
              swatchForest: this.getThemeSwatch('forest'),
              swatchOcean: this.getThemeSwatch('ocean'),
              swatchSunrise: this.getThemeSwatch('sunrise'),
              swatchDroplet: this.getThemeSwatch('droplet'),
              swatchGlass: this.getThemeSwatch('liquidGlass'),
              selectedSurface: this.getThemeSelectedSurface(),
              forestLabel: this.getThemeLabel('forest'),
              oceanLabel: this.getThemeLabel('ocean'),
              sunriseLabel: this.getThemeLabel('sunrise'),
              dropletLabel: this.getThemeLabel('droplet'),
              glassLabel: this.getThemeLabel('liquidGlass'),
              aiSplitUrl: this.aiSplitUrl,
              aiProvider: this.aiProvider,
              aiApiKey: this.aiApiKey,
              aiBaseUrl: this.aiBaseUrl,
              aiModel: this.aiModel,
              glassMode: this.isLiquidGlassTheme(),
              flowDayVersionName: this.flowDayVersionName,
              onSettingsRouteChange: (route: string): void => {
                this.settingsRoute = route;
              },
              reminderScheduleKind: (r: FlowReminder): string => {
                const todayKey = FlowLogic.getDateKey();
                return FlowDayIndexLogic.getReminderScheduleKindFor(r, todayKey, todayKey, this.getCurrentTimeLabel());
              },
              reminderDateCaption: (r: FlowReminder): string => {
                const dk = r.dateKey !== undefined && r.dateKey.length > 0 ? r.dateKey : FlowLogic.getDateKey();
                return FlowLogic.getDateLabel(dk);
              },
              templateIsCustom: (t: FlowTemplate): boolean => {
                return this.isCustomTemplate(t);
              },
              onReminderTitleChange: (v: string): void => {
                this.reminderTitle = v;
                this.scheduleDraftPersist();
              },
              onReminderTimeChange: (v: string): void => {
                this.reminderTime = v;
                this.scheduleDraftPersist();
              },
              onAddReminder: (): void => {
                this.addReminder();
              },
              onCompleteReminder: (id: number): void => {
                this.completeReminder(id);
              },
              onDeleteReminder: (id: number): void => {
                this.deleteReminder(id);
              },
              onCustomTemplateNameChange: (v: string): void => {
                this.customTemplateName = v;
                this.scheduleDraftPersist();
              },
              onSaveCustomTemplate: (): void => {
                this.saveCustomTemplate();
              },
              onApplyTemplate: (t: FlowTemplate): void => {
                this.applyTemplate(t);
              },
              onDeleteTemplate: (t: FlowTemplate): void => {
                this.deleteCustomTemplate(t);
              },
              onCopyDaySnapshot: (): void => {
                this.copyDaySnapshotExport();
              },
              onCopyFullBackup: (): void => {
                this.copyFullStoreBackup();
              },
              onImportBackup: (): void => {
                void this.importStoreFromClipboard();
              },
              onClearAllData: (): void => {
                this.requestClearAllData();
              },
              onQuickAddTask: (): void => {
                this.switchMainTabInstant(1);
                this.showTaskEditor = true;
                this.taskEditorTargetId = -1;
              },
              onQuickStartFocus: (): void => {
                this.startFocus();
              },
              onQuickViewReport: (): void => {
                this.generatePeriodReport(7);
                this.switchMainTabInstant(3);
              },
              onQuickExport: (): void => {
                this.copyDaySnapshotExport();
              },
              onGenerateWeekReport: (): void => {
                this.generatePeriodReport(7);
              },
              onGenerateMonthReport: (): void => {
                this.generatePeriodReport(30);
              },
              onCopyPeriodReport: (): void => {
                this.copyPeriodReportToClipboard();
              },
              onArchiveDoneTasks: (): void => {
                this.clearDoneTasks();
              },
              onThemeSelect: (k: string): void => {
                this.setTheme(k);
              },
              onAppearanceSelect: (m: string): void => {
                this.setAppearanceMode(m);
              },
              onAiSplitUrlChange: (v: string): void => {
                this.aiSplitUrl = v;
                this.scheduleRemoteAiSettingsPersist();
              },
              onAiProviderChange: (v: string): void => {
                this.aiProvider = v;
                this.scheduleRemoteAiSettingsPersist();
              },
              onAiApiKeyChange: (v: string): void => {
                this.aiApiKey = v;
                this.scheduleRemoteAiSettingsPersist();
              },
              onAiBaseUrlChange: (v: string): void => {
                this.aiBaseUrl = v;
                this.scheduleRemoteAiSettingsPersist();
              },
              onAiModelChange: (v: string): void => {
                this.aiModel = v;
                this.scheduleRemoteAiSettingsPersist();
              },
              huaweiAccountLinked: this.huaweiAccount.unionID.length > 0,
              huaweiAccountNickname: this.huaweiAccount.nickName,
              huaweiAccountAvatarUri: this.huaweiAccount.avatarUri,
              onHuaweiAccountCardTap: (): void => {
                this.openHuaweiAccountLoginOverlay();
              },
              onHuaweiAccountLogout: (): void => {
                void this.logoutHuaweiAccount();
              }
            })
              .width('100%')
              .height('100%')
          }
        }
        .layoutWeight(1)
        .width('100%')
        .opacity(this.tabSceneOpacity)
        .translate({ y: this.tabSceneTranslateY })

        FlowDayMainBottomNav({
          themePrimary: this.getThemePrimary(),
          glassMode: this.isLiquidGlassTheme(),
          themeKey: this.selectedThemeKey,
          themeDark: this.isDarkChrome(),
          mainTabIndex: $mainTabIndex,
          onTabSelect: (index: number): void => {
            this.switchMainTab(index);
          }
        })
          .margin({
            top: 0,
            bottom: 0
          })
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.page_background_soft'))

      // 各类业务弹层（与底栏互斥展示逻辑由各 Builder 内分支控制）
      if (this.showTaskEditor || this.pendingDeleteTaskId >= 0 || this.showImportBackupDialog ||
        this.showClearDataDialog || this.showFocusResultDialog) {
        this.ModalOverlay()
      }

      if (this.showHuaweiLoginOverlay) {
        this.HuaweiLoginOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_background_soft'))
  }
}
