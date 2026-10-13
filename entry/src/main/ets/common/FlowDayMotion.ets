/**
 * 全局动效时长与位移常量；各面板统一引用，避免魔法数。
 * 低性能场景可将 FLOW_DAY_UI_MOTION_ENABLED 改为 false。
 */

export const FLOW_DAY_UI_MOTION_ENABLED: boolean = true;

/** 主 Tab 内容「落地」淡入 */
export const FLOW_DAY_MOTION_TAB_ENTER_MS: number = 240;
/** 主 Tab 切换起始透明度（立即切页后再弹回 1） */
export const FLOW_DAY_MOTION_TAB_ENTER_FROM_OPACITY: number = 0.45;
export const FLOW_DAY_MOTION_TAB_ENTER_TRANSLATE_Y: number = 8;

export const FLOW_DAY_MOTION_DURATION_MODAL_MS: number = 280;
export const FLOW_DAY_MOTION_MODAL_TRANSLATE_Y: number = 22;

/** 居中弹层（华为登录等）入场缩放起点 */
export const FLOW_DAY_MOTION_CENTER_SHEET_SCALE_FROM: number = 0.92;

export const FLOW_DAY_MOTION_DURATION_NAV_MS: number = 240;
export const FLOW_DAY_MOTION_NAV_ICON_ACTIVE: number = 29;
export const FLOW_DAY_MOTION_NAV_ICON_IDLE: number = 27;

export const FLOW_DAY_MOTION_DURATION_CHIP_MS: number = 200;
export const FLOW_DAY_MOTION_CHIP_SCALE_SELECTED: number = 1.03;

export const FLOW_DAY_MOTION_DURATION_MICRO_MS: number = 200;
export const FLOW_DAY_MOTION_TASK_CARD_DONE_SCALE: number = 0.985;
