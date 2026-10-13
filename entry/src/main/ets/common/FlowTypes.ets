export interface FlowTask {
  id: number;
  title: string;
  time: string;
  status: string;
  priority: string;
  done: boolean;
}

/** 本地持久化的华为账号展示信息（登录成功后写入 preferences） */
export interface FlowHuaweiAccountPersisted {
  nickName: string;
  avatarUri: string;
  unionID: string;
  openID: string;
}

/** 未填写计划时间等场景使用的占位字符串；卡片上不展示该字面文案 */
export const FLOW_TASK_MANUAL_PLACEHOLDER = '手动添加';

export function flowTaskHasDisplayTime(time: string): boolean {
  return time.length > 0 && time !== FLOW_TASK_MANUAL_PLACEHOLDER;
}

export function flowTaskHasDisplayPriority(priority: string): boolean {
  return priority.length > 0 && priority !== FLOW_TASK_MANUAL_PLACEHOLDER;
}

export interface TimelineItem {
  time: string;
  title: string;
  detail: string;
  accent: ResourceColor;
}

export interface FlowReminder {
  id: number;
  title: string;
  remindAt: string;
  done: boolean;
  /** 所属日历日 yyyy-MM-dd（与当日记录一致；用于到期判断与系统日历提醒） */
  dateKey?: string;
  /** 系统代理提醒 publishReminder 返回的 id，用于取消 */
  agentReminderId?: number;
  /** 重复类型：'none' | 'daily' | 'weekly' | 'monthly' */
  repeatType?: string;
  /** 关联任务 ID（可选） */
  linkedTaskId?: number;
  /** 创建时间戳 */
  createdAt?: number;
}

export interface ContextOption {
  name: string;
  description: string;
}

export interface FlowTemplate {
  name: string;
  status: string;
  focusMinutes: number;
  taskTitle: string;
  priority: string;
  accent: ResourceColor;
}

export interface ServiceCardData {
  status: string;
  nextTask: string;
  focusTime: string;
  completionRate: number;
  openCount: number;
}

/** 桌面 Form 卡片与 createFormBindingData 字段一一对应 */
export interface FlowFormBinding {
  cardStatus: string;
  cardNextTask: string;
  cardFocusTime: string;
  cardCompletion: string;
  cardOpenTasks: string;
}

export function flowFormBindingToRecord(binding: FlowFormBinding): Record<string, string> {
  const r: Record<string, string> = {};
  r['cardStatus'] = binding.cardStatus;
  r['cardNextTask'] = binding.cardNextTask;
  r['cardFocusTime'] = binding.cardFocusTime;
  r['cardCompletion'] = binding.cardCompletion;
  r['cardOpenTasks'] = binding.cardOpenTasks;
  return r;
}

export interface FlowHistoryStats {
  dayCount: number;
  taskCount: number;
  doneCount: number;
  averageCompletionRate: number;
  bestDayLabel: string;
  bestCompletionRate: number;
}

/** 复盘：近若干天内出现次数最多的优先级标签 */
export interface FlowTopPriorityStat {
  label: string;
  count: number;
}

export interface FlowPeriodReport {
  title: string;
  rangeLabel: string;
  summary: string;
  doneCount: number;
  taskCount: number;
  completionRate: number;
  focusCount: number;
  nextActions: string[];
  priorityBreakdown: string;
}

export interface FlowDaySnapshot {
  selectedDateKey: string;
  currentStatus: string;
  focusMinutes: number;
  remainingSeconds: number;
  currentFocus: string;
  manualTaskPriority: string;
  taskFilter: string;
  taskSearchQuery?: string;
  timelineFilter: string;
  generatedReview: string;
  exportSummary: string;
  quickCapture: string;
  /** 时间线「快速添加」标题草稿，按日期随快照保存 */
  manualTaskTitle?: string;
  /** 设置页提醒标题/时间输入草稿，按日期随快照保存 */
  reminderDraftTitle?: string;
  reminderDraftTime?: string;
  /** 时间线页右下角 + 快捷区是否展开，按日期保存 */
  timelineQuickExpanded?: boolean;
  tasks: FlowTask[];
  timeline: TimelineItem[];
  reminders?: FlowReminder[];
}

export interface FlowDayRecord {
  dateKey: string;
  dateLabel: string;
  snapshot: FlowDaySnapshot;
}

/**
 * 剪贴板完整备份信封：兼容旧版「裸 FlowDayStore」JSON；新版导出优先使用本结构。
 */
export interface FlowDayBackupEnvelope {
  /** 固定为 v1 表示信封格式 */
  flowdayBackup: string;
  schemaVersion: number;
  exportedAt: string;
  appVersionName: string;
  store: FlowDayStore;
}

export interface FlowDayStore {
  selectedDateKey: string;
  records: FlowDayRecord[];
  hasCompletedOnboarding?: boolean;
  customTemplates?: FlowTemplate[];
  selectedThemeKey?: string;
  /** 'system' | 'light' | 'dark' — 控制深浅色与资源限定符 */
  appearanceMode?: string;
  /** 可选：远程拆分碎片事项的 HTTPS POST 接口（请求体 JSON `{"text":"..."}`，响应 `{"lines":["..."]}`），留空则仅用本地规则 */
  aiSplitUrl?: string;
  /** AI 服务配置（API Key、服务商等） */
  aiConfig?: AiConfig;
  /** 保存自定义模板名称输入草稿（全局，随备份导出） */
  customTemplateName?: string;
  /** 最近一次生成的阶段报告标题（全局，重启后可复制） */
  periodReportTitle?: string;
  /** 最近一次生成的阶段报告正文 */
  periodReportText?: string;
}

/** 远程 AI 拆分接口约定响应（自建网关需兼容） */
export interface AiSplitHttpResponse {
  lines?: string[];
}

/** 远程拆分调用结果：`remoteFailed` 表示已配置 URL 且已请求但未得到有效 lines */
export interface AiSplitOutcome {
  lines: string[];
  remoteFailed: boolean;
}

/** AI 服务商类型 */
export type AiProviderType = 'custom' | 'ernern' | 'openai' | 'siliconflow';

/** AI 服务配置 */
export interface AiConfig {
  provider: AiProviderType;
  apiKey: string;
  baseUrl: string;
  model: string;
}

/** AI 服务商选项 */
export interface AiProviderOption {
  type: AiProviderType;
  name: string;
  defaultBaseUrl: string;
  defaultModel: string;
  supportReview: boolean;
}

export const AI_PROVIDERS: AiProviderOption[] = [
  { type: 'custom', name: '自定义 HTTP', defaultBaseUrl: '', defaultModel: '', supportReview: false },
  { type: 'ernern', name: '文心一言', defaultBaseUrl: 'https://qianfan.baidubce.com/v2', defaultModel: 'ernie-4.0-8k', supportReview: true },
  { type: 'openai', name: 'OpenAI', defaultBaseUrl: 'https://api.openai.com/v1', defaultModel: 'gpt-3.5-turbo', supportReview: true },
  { type: 'siliconflow', name: '硅基流动', defaultBaseUrl: 'https://api.siliconflow.cn/v1', defaultModel: 'Qwen/Qwen2-7B-Instruct', supportReview: true }
];

export function getDefaultAiConfig(): AiConfig {
  return {
    provider: 'custom',
    apiKey: '',
    baseUrl: '',
    model: ''
  };
}

export const STORE_NAME: string = 'flowday_store';
export const SNAPSHOT_KEY: string = 'flowday_snapshot';

export const STATUS_OPTIONS: ContextOption[] = [
  { name: '专注中', description: '通知降噪，记录当前目标' },
  { name: '通勤中', description: '衔接路线、会议和音频内容' },
  { name: '会议中', description: '保留重点提醒，会后生成行动项' },
  { name: '学习中', description: '按章节推进，沉淀笔记' },
  { name: '休息中', description: '暂停任务压力，恢复精力' }
];

export const FLOW_TEMPLATES: FlowTemplate[] = [
  { name: '通勤接续', status: '通勤中', focusMinutes: 25, taskTitle: '听会议摘要并确认第一项行动', priority: '普通', accent: $r('app.color.warning') },
  { name: '深度专注', status: '专注中', focusMinutes: 45, taskTitle: '完成一个高优先级交付物', priority: '紧急', accent: $r('app.color.secondary') },
  { name: '学习整理', status: '学习中', focusMinutes: 45, taskTitle: '整理一页知识笔记和三个问题', priority: '重要', accent: $r('app.color.primary') },
  { name: '晚间复盘', status: '休息中', focusMinutes: 25, taskTitle: '复盘今日完成项并选出明日第一件事', priority: '重要', accent: $r('app.color.purple') }
];

export const INITIAL_TASKS: FlowTask[] = [
  { id: 1, title: '整理 FlowDay 产品范围', time: '09:30', status: '专注中', priority: '重要', done: true },
  { id: 2, title: '完成 HarmonyOS MVP 首页', time: '10:30', status: '专注中', priority: '紧急', done: false },
  { id: 3, title: '拆解 AI 任务整理接口', time: '14:00', status: '学习中', priority: '重要', done: false },
  { id: 4, title: '准备晚间复盘模板', time: '20:30', status: '休息中', priority: '普通', done: false }
];

export const INITIAL_TIMELINE: TimelineItem[] = [
  { time: '07:30', title: '轻量计划', detail: '手表状态触发后，手机展示今日三件事。', accent: $r('app.color.primary') },
  { time: '09:30', title: '专注块', detail: '45 分钟推进 FlowDay MVP 首页。', accent: $r('app.color.secondary') },
  { time: '14:00', title: '任务整理', detail: '把碎片输入转成下一步行动。', accent: $r('app.color.warning') },
  { time: '21:00', title: '每日复盘', detail: '总结完成项，生成明日优先级。', accent: $r('app.color.purple') }
];
