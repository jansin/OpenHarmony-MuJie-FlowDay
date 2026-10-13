import { common } from '@kit.AbilityKit';
import { FlowDayUiPrompt } from '../../common/FlowDayUiPrompt';
import { FLOW_DAY_CARD_BORDER, FLOW_DAY_CARD_RADIUS } from '../../common/FlowDayCardStyle';
import {
  FLOW_DAY_GLASS_BLUR,
  FLOW_DAY_GLASS_BORDER,
  FLOW_DAY_GLASS_PAGE_BG,
  FLOW_DAY_GLASS_SHADOW,
  FLOW_DAY_GLASS_SURFACE,
  FLOW_DAY_GLASS_SURFACE_SOFT,
  FLOW_DAY_GLASS_TINT
} from '../../common/FlowDayGlassStyle';
import { FLOW_DAY_SCREEN_TITLE_PAD_H, FLOW_DAY_SCREEN_TITLE_PAD_TOP } from '../../common/FlowDayTitleBarTokens';
import { FlowLogic } from '../../common/FlowLogic';
import { FLOW_DAY_PRIVACY_POLICY_URL } from '../../common/FlowDayReleaseConfig';
import { FlowReminder, FlowTemplate } from '../../common/FlowTypes';
import { FlowDayScreenTitleBar } from '../FlowDayAppTitleBar';

/**
 * 「设置」Tab：按 settingsRoute 展示首页汇总或子页（主题、自动化模板、提醒、数据与备份、关于）。
 * 大量 @Prop 来自 Index 的状态快照；用户操作通过各类 onXxx 回调回写给主页。
 */

const SETTINGS_HUB = 'hub';
const SETTINGS_THEME = 'theme';
const SETTINGS_TEMPLATES = 'templates';
const SETTINGS_REMINDERS = 'reminders';
const SETTINGS_DATA = 'data';
const SETTINGS_ABOUT = 'about';
const SETTINGS_AI = 'ai';

@Component
struct FlowDaySettingsSoftCard {
  glassMode: boolean = false;
  onTap: () => void = () => {};

  @BuilderParam content: () => void = this.defaultSlot;

  @Builder
  defaultSlot() {
    Column()
  }

  build() {
    Column() {
      this.content()
    }
    .width('100%')
    .padding({ left: 16, right: 14, top: 14, bottom: 14 })
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .borderWidth(1)
    .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.glassMode ? {
      radius: 16,
      color: FLOW_DAY_GLASS_SHADOW,
      offsetX: 0,
      offsetY: 8
    } : {
      radius: 0,
      color: '#00000000',
      offsetX: 0,
      offsetY: 0
    })
    .stateStyles({
      pressed: {
        .scale({ x: 0.98, y: 0.98 })
          .opacity(0.92)
      },
      normal: {
        .scale({ x: 1, y: 1 })
          .opacity(1)
      }
    })
    .onClick(() => {
      this.onTap();
    })
  }
}

@Component
struct FlowDaySettingsNavRow {
  iconGlyph: string = '';
  title: ResourceStr = '';
  subtitle: ResourceStr = '';
  iconBg: ResourceColor = $r('app.color.surface_blue');
  iconColor: ResourceColor = '#7467F7';
  glassMode: boolean = false;
  onTap: () => void = () => {};

  build() {
    FlowDaySettingsSoftCard({
      glassMode: this.glassMode,
      onTap: (): void => {
        this.onTap();
      },
      content: (): void => {
        this.navInner()
      }
    })
  }

  @Builder
  navInner() {
    Row({ space: 14 }) {
      Column() {
        Text(this.iconGlyph)
          .fontSize(20)
      }
      .width(44)
      .height(44)
      .borderRadius(22)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.iconBg)

      Column({ space: 4 }) {
        Text(this.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
        Text(this.subtitle)
          .fontSize(12)
          .fontColor($r('app.color.text_muted'))
          .maxLines(2)
          .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('›')
        .fontSize(22)
        .fontColor($r('app.color.text_muted'))
    }
    .width('100%')
  }
}

@Component
struct FlowDaySettingsActionRow {
  icon: string = '';
  label: ResourceStr = '';
  detail: ResourceStr = '';
  danger: boolean = false;
  color: ResourceColor = '#7467F7';
  glassMode: boolean = false;
  onTap: () => void = () => {};

  build() {
    FlowDaySettingsSoftCard({
      glassMode: this.glassMode,
      onTap: (): void => {
        this.onTap();
      },
      content: (): void => {
        this.actionInner()
      }
    })
  }

  @Builder
  actionInner() {
    Row({ space: 14 }) {
      Column() {
        Text(this.icon)
          .fontSize(22)
          .fontColor(this.danger ? $r('app.color.danger_text') : this.color)
      }
      .width(42)
      .height(42)
      .borderRadius(21)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.danger ? $r('app.color.danger_bg') : this.accentIconBg())

      Column({ space: 4 }) {
        Text(this.label)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.danger ? $r('app.color.danger_text') : $r('app.color.text_primary'))
        Text(this.detail)
          .fontSize(12)
          .fontColor($r('app.color.text_muted'))
          .maxLines(2)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('›')
        .fontSize(22)
        .fontColor($r('app.color.text_muted'))
    }
    .width('100%')
  }

  private accentIconBg(): ResourceColor {
    return $r('app.color.surface_blue');
  }
}

@Component
export struct FlowDayTabSettingsPanel {
  @Prop compactLayout: boolean = false;
  @Prop settingsRoute: string = SETTINGS_HUB;
  @Prop phoneActionDetail: string = '';
  @Prop watchActionDetail: string = '';
  @Prop tabletActionDetail: string = '';
  @Prop screenActionDetail: string = '';
  @Prop sortedReminders: FlowReminder[] = [];
  @Prop reminderTitle: string = '';
  @Prop reminderTime: string = '';
  @Prop openReminderCount: number = 0;
  @Prop dueReminderCount: number = 0;
  /** 数据与备份页顶部：当前库摘要（天数、日期跨度、约体积） */
  @Prop dataBackupSummaryPrimary: string = '';
  @Prop profileOnGoingCount: number = 0;
  @Prop profileCompleteCount: number = 0;
  @Prop themePrimary: ResourceColor = '#7467F7';
  @Prop themeSecondary: ResourceColor = $r('app.color.secondary');
  @Prop themeWarning: ResourceColor = $r('app.color.warning');
  @Prop themePurple: ResourceColor = $r('app.color.purple');
  @Prop customTemplateName: string = '';
  @Prop templates: FlowTemplate[] = [];
  @Prop selectedThemeKey: string = 'forest';
  @Prop appearanceMode: string = 'system';
  @Prop swatchForest: ResourceColor = '#0F9D8A';
  @Prop swatchOcean: ResourceColor = '#2563EB';
  @Prop swatchSunrise: ResourceColor = '#C2410C';
  @Prop swatchDroplet: ResourceColor = '#06B6D4';
  @Prop swatchGlass: ResourceColor = '#6E7DFF';
  @Prop selectedSurface: ResourceColor = '#DDF4EE';
  @Prop forestLabel: string = '森雾绿';
  @Prop oceanLabel: string = '靛海蓝';
  @Prop sunriseLabel: string = '晨曦橙';
  @Prop dropletLabel: string = '薄荷青';
  @Prop glassLabel: string = '雾光紫';
  @Prop aiSplitUrl: string = '';
  @Prop aiProvider: string = 'custom';
  @Prop aiApiKey: string = '';
  @Prop aiBaseUrl: string = '';
  @Prop aiModel: string = '';
  @Prop flowDayVersionName: string = '1.0.0';
  @Prop glassMode: boolean = false;
  /** 返回 getReminderScheduleKind 同类：done / due / waiting / expired / future */
  reminderScheduleKind: (r: FlowReminder) => string = (_r: FlowReminder) => 'waiting';
  reminderDateCaption: (r: FlowReminder) => string = (_r: FlowReminder) => '';
  templateIsCustom: (t: FlowTemplate) => boolean = (_t: FlowTemplate) => false;
  onSettingsRouteChange: (route: string) => void = (_route: string) => {
  };
  onReminderTitleChange: (v: string) => void = (_v: string) => {
  };
  onReminderTimeChange: (v: string) => void = (_v: string) => {
  };
  onAddReminder: () => void = () => {
  };
  onCompleteReminder: (id: number) => void = (_id: number) => {
  };
  onDeleteReminder: (id: number) => void = (_id: number) => {
  };
  onCustomTemplateNameChange: (v: string) => void = (_v: string) => {
  };
  onSaveCustomTemplate: () => void = () => {
  };
  onApplyTemplate: (t: FlowTemplate) => void = (_t: FlowTemplate) => {
  };
  onDeleteTemplate: (t: FlowTemplate) => void = (_t: FlowTemplate) => {
  };
  onCopyDaySnapshot: () => void = () => {
  };
  onCopyFullBackup: () => void = () => {
  };
  onImportBackup: () => void = () => {
  };
  onClearAllData: () => void = () => {
  };
  onQuickAddTask: () => void = () => {
  };
  onQuickStartFocus: () => void = () => {
  };
  onQuickViewReport: () => void = () => {
  };
  onQuickExport: () => void = () => {
  };
  onGenerateWeekReport: () => void = () => {
  };
  onGenerateMonthReport: () => void = () => {
  };
  onCopyPeriodReport: () => void = () => {
  };
  onArchiveDoneTasks: () => void = () => {
  };
  onThemeSelect: (k: string) => void = (_k: string) => {
  };
  onAppearanceSelect: (m: string) => void = (_m: string) => {
  };
  onAiSplitUrlChange: (v: string) => void = (_v: string) => {
  };
  onAiProviderChange: (v: string) => void = (_v: string) => {
  };
  onAiApiKeyChange: (v: string) => void = (_v: string) => {
  };
  onAiBaseUrlChange: (v: string) => void = (_v: string) => {
  };
  onAiModelChange: (v: string) => void = (_v: string) => {
  };
  @Prop huaweiAccountLinked: boolean = false;
  @Prop huaweiAccountNickname: string = '';
  @Prop huaweiAccountAvatarUri: string = '';
  onHuaweiAccountCardTap: () => void = () => {
  };
  onHuaweiAccountLogout: () => void = () => {
  };

  private reminderKindToStatusLabel(kind: string): Resource {
    if (kind === 'due') {
      return $r('app.string.reminder_due');
    }
    if (kind === 'waiting') {
      return $r('app.string.reminder_waiting');
    }
    if (kind === 'expired') {
      return $r('app.string.reminder_expired');
    }
    if (kind === 'future') {
      return $r('app.string.reminder_future');
    }
    return $r('app.string.reminder_waiting');
  }

  private reminderKindToStatusColor(kind: string): ResourceColor {
    if (kind === 'due') {
      return $r('app.color.warning');
    }
    if (kind === 'expired') {
      return $r('app.color.danger_text');
    }
    if (kind === 'future') {
      return $r('app.color.text_muted');
    }
    return $r('app.color.text_muted');
  }

  build() {
    // 单一路由容器：hub / theme / templates / reminders / ai / data / about
    Column() {
      if (this.isHubRoute()) {
        this.buildHubFigma()
      } else if (this.settingsRoute === SETTINGS_THEME) {
        this.buildThemeDetail()
      } else if (this.settingsRoute === SETTINGS_TEMPLATES) {
        this.buildTemplatesDetail()
      } else if (this.settingsRoute === SETTINGS_REMINDERS) {
        this.buildRemindersDetail()
      } else if (this.settingsRoute === SETTINGS_AI) {
        this.buildAiDetail()
      } else if (this.settingsRoute === SETTINGS_DATA) {
        this.buildDataDetail()
      } else if (this.settingsRoute === SETTINGS_ABOUT) {
        this.buildAboutDetail()
      } else {
        this.buildHub()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_PAGE_BG :
      (this.isHubRoute() ? '#FFFFFF' : $r('app.color.page_background_soft')))
  }

  private isHubRoute(): boolean {
    return this.settingsRoute === SETTINGS_HUB || this.settingsRoute === '';
  }

  private reminderTimePickerDate(): Date {
    const t = this.reminderTime.trim();
    if (FlowLogic.isValidReminderTime(t)) {
      const n = FlowLogic.normalizeReminderTimeLabel(t);
      const matched = /^(\d{2}):(\d{2})$/.exec(n);
      if (matched !== null) {
        const d = new Date();
        d.setHours(Number(matched[1]), Number(matched[2]), 0, 0);
        d.setSeconds(0);
        d.setMilliseconds(0);
        return d;
      }
    }
    const d = new Date();
    d.setHours(9, 0, 0, 0);
    d.setSeconds(0);
    d.setMilliseconds(0);
    return d;
  }

  private emitReminderTimeFromPicker(hour: number, minute: number): void {
    const hh = `${hour}`.padStart(2, '0');
    const mm = `${minute}`.padStart(2, '0');
    this.onReminderTimeChange(`${hh}:${mm}`);
  }

  private openPrivacyPolicyIfConfigured(): void {
    const url = FLOW_DAY_PRIVACY_POLICY_URL.trim();
    if (!FlowLogic.isSecureRemoteSplitUrl(url)) {
      return;
    }
    const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
    ctx.openLink(url).catch((_e: Error): void => {
      FlowDayUiPrompt.showToast(this.getUIContext(), $r('app.string.toast_open_link_failed'), 2200);
    });
  }

  private aiProviderSummaryResource(): ResourceStr {
    if (this.aiProvider === 'custom') {
      return $r('app.string.ai_provider_name_custom');
    }
    if (this.aiProvider === 'ernern') {
      return $r('app.string.ai_provider_name_ernern');
    }
    if (this.aiProvider === 'openai') {
      return $r('app.string.ai_provider_name_openai');
    }
    return $r('app.string.ai_provider_name_siliconflow');
  }

  @Builder
  aboutPrivacySubsection(title: ResourceStr, body: ResourceStr) {
    Column({ space: 4 }) {
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text(body)
        .fontSize(13)
        .fontColor($r('app.color.text_muted'))
        .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  aboutPrivacySections() {
    Column({ space: 14 }) {
      Text($r('app.string.privacy_title'))
        .fontSize(17)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text($r('app.string.privacy_subtitle'))
        .fontSize(13)
        .fontColor($r('app.color.text_muted'))
        .width('100%')

      this.aboutPrivacySubsection($r('app.string.privacy_local_title'), $r('app.string.privacy_local_detail'))
      this.aboutPrivacySubsection($r('app.string.privacy_ai_title'), $r('app.string.privacy_ai_detail'))
      this.aboutPrivacySubsection($r('app.string.privacy_card_title'), $r('app.string.privacy_card_detail'))

      if (FlowLogic.isSecureRemoteSplitUrl(FLOW_DAY_PRIVACY_POLICY_URL.trim())) {
        Text($r('app.string.about_privacy_open_policy'))
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.themePrimary)
          .margin({ top: 4 })
          .onClick((): void => {
            this.openPrivacyPolicyIfConfigured();
          })
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  buildAccountSection() {
    Column({ space: 8 }) {
      FlowDaySettingsSoftCard({
        glassMode: this.glassMode,
        onTap: (): void => {
          if (!this.huaweiAccountLinked) {
            this.onHuaweiAccountCardTap();
          }
        },
        content: (): void => {
          this.accountCardInner()
        }
      })

      if (this.huaweiAccountLinked) {
        Text($r('app.string.account_logout'))
          .fontSize(13)
          .fontColor(this.themePrimary)
          .width('100%')
          .padding({ left: 4, top: 2 })
          .onClick((): void => {
            this.onHuaweiAccountLogout();
          })
      }
    }
    .width('100%')
  }

  @Builder
  accountCardInner() {
    Row({ space: 14 }) {
      if (this.huaweiAccountAvatarUri.length > 0) {
        Image(this.huaweiAccountAvatarUri)
          .width(52)
          .height(52)
          .borderRadius(26)
          .objectFit(ImageFit.Cover)
      } else {
        Image($r('app.media.flowday_avatar_profile'))
          .width(52)
          .height(52)
          .borderRadius(26)
          .objectFit(ImageFit.Cover)
      }

      Column({ space: 4 }) {
        Text(this.huaweiAccountLinked ? this.huaweiAccountNickname : $r('app.string.account_not_logged_in'))
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
        Text(this.huaweiAccountLinked ? $r('app.string.account_huawei_bound_hint') :
          $r('app.string.account_tap_bind_hint'))
          .fontSize(12)
          .fontColor($r('app.color.text_muted'))
          .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (!this.huaweiAccountLinked) {
        Text('›')
          .fontSize(22)
          .fontColor($r('app.color.text_muted'))
      }
    }
    .width('100%')
  }

  @Builder
  buildHub() {
    Column() {
      Column() {
        FlowDayScreenTitleBar({
          titleRes: $r('app.string.settings_page_title')
        })
      }
      .width('100%')
      .padding({
        left: FLOW_DAY_SCREEN_TITLE_PAD_H,
        right: FLOW_DAY_SCREEN_TITLE_PAD_H,
        top: FLOW_DAY_SCREEN_TITLE_PAD_TOP
      })

      Scroll() {
        Column({ space: 14 }) {
        this.buildAccountSection()

        Column({ space: 8 }) {
          Text($r('app.string.settings_quick_actions_title'))
            .fontSize(13)
            .fontColor($r('app.color.text_muted'))
            .margin({ left: 4, bottom: 4 })
          Row({ space: 8 }) {
            Column() {
              Text('➕').fontSize(18)
              Text($r('app.string.settings_quick_action_add_task')).fontSize(10).fontColor($r('app.color.text_secondary'))
            }
            .alignItems(HorizontalAlign.Center)
            .layoutWeight(1)
            .padding({ top: 10, bottom: 10 })
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
            .borderRadius(12)
            .borderWidth(1)
            .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
            .stateStyles({
              pressed: {
                .scale({ x: 0.96, y: 0.96 })
                  .opacity(0.9)
              },
              normal: {
                .scale({ x: 1, y: 1 })
                  .opacity(1)
              }
            })
            .onClick(() => this.onQuickAddTask?.())

            Column() {
              Text('⏱️').fontSize(18)
              Text($r('app.string.settings_quick_action_start_focus')).fontSize(10).fontColor($r('app.color.text_secondary'))
            }
            .alignItems(HorizontalAlign.Center)
            .layoutWeight(1)
            .padding({ top: 10, bottom: 10 })
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
            .borderRadius(12)
            .borderWidth(1)
            .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
            .stateStyles({
              pressed: {
                .scale({ x: 0.96, y: 0.96 })
                  .opacity(0.9)
              },
              normal: {
                .scale({ x: 1, y: 1 })
                  .opacity(1)
              }
            })
            .onClick(() => this.onQuickStartFocus?.())

            Column() {
              Text('📋').fontSize(18)
              Text($r('app.string.settings_quick_action_view_report')).fontSize(10).fontColor($r('app.color.text_secondary'))
            }
            .alignItems(HorizontalAlign.Center)
            .layoutWeight(1)
            .padding({ top: 10, bottom: 10 })
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
            .borderRadius(12)
            .borderWidth(1)
            .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
            .stateStyles({
              pressed: {
                .scale({ x: 0.96, y: 0.96 })
                  .opacity(0.9)
              },
              normal: {
                .scale({ x: 1, y: 1 })
                  .opacity(1)
              }
            })
            .onClick(() => this.onQuickViewReport?.())

            Column() {
              Text('📤').fontSize(18)
              Text($r('app.string.settings_quick_action_export')).fontSize(10).fontColor($r('app.color.text_secondary'))
            }
            .alignItems(HorizontalAlign.Center)
            .layoutWeight(1)
            .padding({ top: 10, bottom: 10 })
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
            .borderRadius(12)
            .borderWidth(1)
            .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
            .stateStyles({
              pressed: {
                .scale({ x: 0.96, y: 0.96 })
                  .opacity(0.9)
              },
              normal: {
                .scale({ x: 1, y: 1 })
                  .opacity(1)
              }
            })
            .onClick(() => this.onQuickExport?.())
          }
          .width('100%')
        }
        .width('100%')

        FlowDaySettingsNavRow({
          iconGlyph: '🎨',
          title: $r('app.string.settings_nav_theme_title'),
          subtitle: $r('app.string.settings_nav_theme_sub'),
          iconBg: $r('app.color.surface_warm'),
          iconColor: this.themePrimary,
          glassMode: this.glassMode,
          onTap: (): void => {
            this.onSettingsRouteChange(SETTINGS_THEME);
          }
        })

        FlowDaySettingsNavRow({
          iconGlyph: '⚡',
          title: $r('app.string.settings_nav_templates_title'),
          subtitle: $r('app.string.settings_nav_templates_sub'),
          iconBg: $r('app.color.surface_purple'),
          iconColor: this.themePurple,
          glassMode: this.glassMode,
          onTap: (): void => {
            this.onSettingsRouteChange(SETTINGS_TEMPLATES);
          }
        })

        FlowDaySettingsNavRow({
          iconGlyph: '🔔',
          title: $r('app.string.settings_nav_reminders_title'),
          subtitle: $r('app.string.settings_nav_reminders_sub'),
          iconBg: $r('app.color.surface_blue'),
          iconColor: this.themePrimary,
          glassMode: this.glassMode,
          onTap: (): void => {
            this.onSettingsRouteChange(SETTINGS_REMINDERS);
          }
        })

        FlowDaySettingsNavRow({
          iconGlyph: '🤖',
          title: $r('app.string.settings_nav_ai_title'),
          subtitle: $r('app.string.settings_nav_ai_sub'),
          iconBg: $r('app.color.surface_warm'),
          iconColor: this.themePrimary,
          glassMode: this.glassMode,
          onTap: (): void => {
            this.onSettingsRouteChange(SETTINGS_AI);
          }
        })

        // 暂时隐藏「数据与备份」入口
        // FlowDaySettingsNavRow({
        //   iconGlyph: '💾',
        //   title: $r('app.string.settings_nav_data_title'),
        //   subtitle: $r('app.string.settings_nav_data_sub'),
        //   iconBg: $r('app.color.surface_muted'),
        //   iconColor: this.themePrimary,
        //   glassMode: this.glassMode,
        //   onTap: (): void => {
        //     this.onSettingsRouteChange(SETTINGS_DATA);
        //   }
        // })

        FlowDaySettingsNavRow({
          iconGlyph: 'ℹ️',
          title: $r('app.string.settings_nav_about_title'),
          subtitle: $r('app.string.settings_nav_about_sub'),
          iconBg: $r('app.color.surface_purple'),
          iconColor: this.themePurple,
          glassMode: this.glassMode,
          onTap: (): void => {
            this.onSettingsRouteChange(SETTINGS_ABOUT);
          }
        })
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 20, right: 20, top: 14, bottom: 28 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  buildHubFigma() {
    Column() {
      Scroll() {
        Column({ space: 14 }) {
          this.profileTitleBar()
          this.profileAccountSummaryCard()
          Column({ space: 14 }) {
            this.profileMenuRow($r('app.string.settings_nav_theme_title'), SETTINGS_THEME)
            this.profileMenuRow($r('app.string.settings_nav_templates_title'), SETTINGS_TEMPLATES)
            this.profileMenuRow($r('app.string.settings_nav_reminders_title'), SETTINGS_REMINDERS)
            this.profileMenuRow($r('app.string.settings_nav_ai_title'), SETTINGS_AI)
            // 暂时隐藏「数据与备份」入口
            // this.profileMenuRow($r('app.string.settings_nav_data_title'), SETTINGS_DATA)
            this.profileMenuRow($r('app.string.settings_nav_about_title'), SETTINGS_ABOUT)
          }
          .width('100%')
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .padding({
          left: FLOW_DAY_SCREEN_TITLE_PAD_H,
          right: FLOW_DAY_SCREEN_TITLE_PAD_H,
          top: FLOW_DAY_SCREEN_TITLE_PAD_TOP,
          bottom: 106
        })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_PAGE_BG : '#FFFFFF')
  }

  @Builder
  profileTitleBar() {
    FlowDayScreenTitleBar({
      titleRes: $r('app.string.tab_settings')
    })
  }

  @Builder
  profileAccountSummaryCard() {
    Column({ space: 0 }) {
      Column({ space: 6 }) {
        if (this.huaweiAccountAvatarUri.length > 0) {
          Image(this.huaweiAccountAvatarUri)
            .width(52)
            .height(52)
            .borderRadius(26)
            .objectFit(ImageFit.Cover)
            .borderWidth(2)
            .borderColor($r('app.color.border_subtle'))
        } else {
          Image($r('app.media.flowday_avatar_profile'))
            .width(52)
            .height(52)
            .borderRadius(26)
            .objectFit(ImageFit.Cover)
            .borderWidth(2)
            .borderColor($r('app.color.border_subtle'))
        }
        Text(this.huaweiAccountLinked && this.huaweiAccountNickname.length > 0 ? this.huaweiAccountNickname :
          $r('app.string.account_not_logged_in'))
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
        Text(this.huaweiAccountLinked ? '@huawei.account' : $r('app.string.account_tap_bind_hint'))
          .fontSize(12)
          .fontColor($r('app.color.text_muted'))
          .lineHeight(18)
          .maxLines(2)
          .textAlign(TextAlign.Center)
          .padding({ left: 8, right: 8 })
        if (this.huaweiAccountLinked) {
          Button($r('app.string.account_logout'))
            .type(ButtonType.Normal)
            .height(28)
            .padding({ left: 16, right: 16 })
            .borderRadius(FLOW_DAY_CARD_RADIUS)
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.themePrimary)
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted'))
            .borderWidth(1)
            .borderColor(this.themePrimary)
            .onClick((): void => {
              this.onHuaweiAccountLogout();
            })
        }
      }
      .alignItems(HorizontalAlign.Center)
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 12 })
      .stateStyles({
        pressed: {
          .scale({ x: 0.99, y: 0.99 })
            .opacity(0.94)
        },
        normal: {
          .scale({ x: 1, y: 1 })
            .opacity(1)
        }
      })
      .onClick((): void => {
        if (!this.huaweiAccountLinked) {
          this.onHuaweiAccountCardTap();
        }
      })

      Column()
        .width('100%')
        .height(1)
        .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : $r('app.color.border_subtle'))

      this.profileStats()
    }
    .width('100%')
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .borderWidth(1)
    .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.glassMode ? {
      radius: 16,
      color: FLOW_DAY_GLASS_SHADOW,
      offsetX: 0,
      offsetY: 8
    } : {
      radius: 0,
      color: '#00000000',
      offsetX: 0,
      offsetY: 0
    })
  }

  @Builder
  profileStatCheckbox(done: boolean) {
    Column() {
      if (done) {
        Column() {
          Image($r('app.media.flowday_icon_check'))
            .width(14)
            .height(14)
        }
        .width(24)
        .height(24)
        .borderRadius(FLOW_DAY_CARD_RADIUS)
        .justifyContent(FlexAlign.Center)
        .backgroundColor($r('app.color.task_checkbox_done_bg'))
      } else {
        Column()
          .width(22)
          .height(22)
          .borderRadius(11)
          .borderWidth(2)
          .borderColor($r('app.color.timeline_pending'))
      }
    }
    .width(28)
    .height(28)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  profileStatItem(done: boolean, value: number, label: string, valueColor: ResourceColor) {
    Column({ space: 5 }) {
      this.profileStatCheckbox(done)
      Text(`${value}`)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(valueColor)
      Text(label)
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_muted'))
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  profileStats() {
    Row() {
      this.profileStatItem(false, this.profileOnGoingCount, 'On Going', $r('app.color.warning'))
      Column()
        .width(1)
        .height(48)
        .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : $r('app.color.border_subtle'))
      this.profileStatItem(true, this.profileCompleteCount, 'Total Complete', $r('app.color.primary'))
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding({
      left: 20,
      right: 20,
      top: 12,
      bottom: 14
    })
  }

  @Builder
  profileMenuRow(title: ResourceStr, route: string) {
    Row() {
      Text(title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
      Text('›')
        .fontSize(22)
        .fontColor($r('app.color.text_muted'))
        .fontWeight(FontWeight.Medium)
    }
    .width('100%')
    .height(56)
    .padding({ left: 20, right: 20 })
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor($r('app.color.surface'))
    .borderWidth(1)
    .borderColor(FLOW_DAY_CARD_BORDER)
    .alignItems(VerticalAlign.Center)
    .stateStyles({
      pressed: {
        .scale({ x: 0.99, y: 0.99 })
          .opacity(0.9)
      },
      normal: {
        .scale({ x: 1, y: 1 })
          .opacity(1)
      }
    })
    .onClick((): void => {
      this.onSettingsRouteChange(route);
    })
  }

  @Builder
  detailToolbarUnified(title: ResourceStr) {
    FlowDayScreenTitleBar({
      titleRes: title,
      showBackButton: true,
      onBackTap: (): void => {
        this.onSettingsRouteChange(SETTINGS_HUB);
      }
    })
    .width('100%')
    .padding({
      left: FLOW_DAY_SCREEN_TITLE_PAD_H,
      right: FLOW_DAY_SCREEN_TITLE_PAD_H,
      top: FLOW_DAY_SCREEN_TITLE_PAD_TOP,
      bottom: 16
    })
  }

  @Builder
  themePickDivider() {
    Column()
      .width('100%')
      .height(1)
      .margin({ left: 70 })
      .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : $r('app.color.border_subtle'))
  }

  @Builder
  themePickRow(themeKey: string, label: string, swatch: ResourceColor) {
    Row({ space: 14 }) {
      Stack({ alignContent: Alignment.Center }) {
        Column()
          .width(38)
          .height(38)
          .borderRadius(19)
          .backgroundColor(swatch)
      }
      .width(42)
      .height(42)
      .borderRadius(21)
      .borderWidth(this.selectedThemeKey === themeKey ? 2 : 0)
      .borderColor(this.themePrimary)

      Text(label)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)

      if (this.selectedThemeKey === themeKey) {
        Text('✓')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.themePrimary)
      }
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .borderRadius(12)
    .backgroundColor(this.selectedThemeKey === themeKey ?
      (this.glassMode ? FLOW_DAY_GLASS_TINT : $r('app.color.surface_purple')) :
      '#00000000')
    .onClick((): void => {
      this.onThemeSelect(themeKey);
    })
  }

  @Builder
  appearanceSegment(mode: string, label: ResourceStr) {
    Text(label)
      .fontSize(12)
      .fontWeight(this.appearanceMode === mode ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(this.appearanceMode === mode ? $r('app.color.white') : $r('app.color.text_primary'))
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .padding({
        top: 10,
        bottom: 10,
        left: 4,
        right: 4
      })
      .borderRadius(11)
      .backgroundColor(this.appearanceMode === mode ? this.themePrimary : '#00000000')
      .maxLines(2)
      .onClick((): void => {
        this.onAppearanceSelect(mode);
      })
  }

  @Builder
  appearanceSegmentBar() {
    Row({ space: 4 }) {
      this.appearanceSegment('system', $r('app.string.appearance_system'))
      this.appearanceSegment('light', $r('app.string.appearance_light'))
      this.appearanceSegment('dark', $r('app.string.appearance_dark'))
    }
    .width('100%')
    .padding(4)
    .borderRadius(14)
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted'))
    .borderWidth(1)
    .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
  }

  @Builder
  themeSectionAppearance() {
    Column({ space: 14 }) {
      Column({ space: 4 }) {
        Text($r('app.string.theme_title'))
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
        Text($r('app.string.theme_subtitle'))
          .fontSize(12)
          .fontColor($r('app.color.text_muted'))
          .lineHeight(18)
          .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      Column({ space: 0 }) {
        this.themePickRow('forest', this.forestLabel, this.swatchForest)
        this.themePickDivider()
        this.themePickRow('ocean', this.oceanLabel, this.swatchOcean)
        this.themePickDivider()
        this.themePickRow('sunrise', this.sunriseLabel, this.swatchSunrise)
        this.themePickDivider()
        this.themePickRow('droplet', this.dropletLabel, this.swatchDroplet)
        this.themePickDivider()
        this.themePickRow('liquidGlass', this.glassLabel, this.swatchGlass)
      }
      .width('100%')
      .borderRadius(FLOW_DAY_CARD_RADIUS)
      .clip(true)
      .borderWidth(1)
      .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
      .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted'))

      Column({ space: 8 }) {
        Column({ space: 4 }) {
          Text($r('app.string.appearance_title'))
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
          Text($r('app.string.appearance_subtitle'))
            .fontSize(12)
            .fontColor($r('app.color.text_muted'))
            .lineHeight(18)
            .width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        this.appearanceSegmentBar()
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  aiServiceConfigForm() {
    Column({ space: 16 }) {
      Column({ space: 6 }) {
        Text($r('app.string.settings_ai_section_title'))
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
        Text($r('app.string.ai_service_config_hint'))
          .fontSize(12)
          .fontColor($r('app.color.text_muted'))
          .lineHeight(18)
          .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      Row({ space: 8 }) {
        Text($r('app.string.ai_provider_label'))
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
        Column() {
          Text(this.aiProviderSummaryResource())
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')

      Row({ space: 8 }) {
        Button($r('app.string.ai_provider_button_custom'))
          .type(ButtonType.Normal)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.aiProvider === 'custom' ? $r('app.color.white') : $r('app.color.text_primary'))
          .height(36)
          .padding({ left: 14, right: 14 })
          .borderRadius(10)
          .backgroundColor(this.aiProvider === 'custom' ? this.themePrimary :
            (this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted')))
          .borderWidth(this.aiProvider === 'custom' ? 0 : 1)
          .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
          .onClick(() => this.onAiProviderChange('custom'))
        Button($r('app.string.ai_provider_button_ernern'))
          .type(ButtonType.Normal)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.aiProvider === 'ernern' ? $r('app.color.white') : $r('app.color.text_primary'))
          .height(36)
          .padding({ left: 14, right: 14 })
          .borderRadius(10)
          .backgroundColor(this.aiProvider === 'ernern' ? this.themePrimary :
            (this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted')))
          .borderWidth(this.aiProvider === 'ernern' ? 0 : 1)
          .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
          .onClick(() => this.onAiProviderChange('ernern'))
        Button($r('app.string.ai_provider_name_openai'))
          .type(ButtonType.Normal)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.aiProvider === 'openai' ? $r('app.color.white') : $r('app.color.text_primary'))
          .height(36)
          .padding({ left: 14, right: 14 })
          .borderRadius(10)
          .backgroundColor(this.aiProvider === 'openai' ? this.themePrimary :
            (this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted')))
          .borderWidth(this.aiProvider === 'openai' ? 0 : 1)
          .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
          .onClick(() => this.onAiProviderChange('openai'))
        Button($r('app.string.ai_provider_button_siliconflow'))
          .type(ButtonType.Normal)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.aiProvider === 'siliconflow' ? $r('app.color.white') : $r('app.color.text_primary'))
          .height(36)
          .padding({ left: 14, right: 14 })
          .borderRadius(10)
          .backgroundColor(this.aiProvider === 'siliconflow' ? this.themePrimary :
            (this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted')))
          .borderWidth(this.aiProvider === 'siliconflow' ? 0 : 1)
          .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
          .onClick(() => this.onAiProviderChange('siliconflow'))
      }
      .width('100%')

      Column({ space: 8 }) {
        Text($r('app.string.ai_api_key_label'))
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
        TextInput({ text: this.aiApiKey, placeholder: $r('app.string.ai_api_key_placeholder') })
          .height(44)
          .width('100%')
          .fontSize(14)
          .type(InputType.Password)
          .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted'))
          .borderRadius(10)
          .onChange((value: string) => {
            this.onAiApiKeyChange(value);
          })
      }
      .width('100%')

      if (this.aiProvider === 'custom') {
        Column({ space: 8 }) {
          Text($r('app.string.ai_endpoint_label'))
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
          TextInput({ text: this.aiBaseUrl, placeholder: $r('app.string.ai_endpoint_placeholder') })
            .height(44)
            .width('100%')
            .fontSize(14)
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted'))
            .borderRadius(10)
            .onChange((value: string) => {
              this.onAiBaseUrlChange(value);
            })
          Text($r('app.string.ai_model_label'))
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
            .margin({ top: 8 })
          TextInput({ text: this.aiModel, placeholder: $r('app.string.ai_model_placeholder') })
            .height(44)
            .width('100%')
            .fontSize(14)
            .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted'))
            .borderRadius(10)
            .onChange((value: string) => {
              this.onAiModelChange(value);
            })
        }
        .width('100%')
      }

      Text($r('app.string.ai_split_url_title'))
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .margin({ top: 8 })
      Text($r('app.string.ai_split_url_subtitle'))
        .fontSize(11)
        .fontColor($r('app.color.text_muted'))
        .lineHeight(16)
        .width('100%')
      TextInput({ text: this.aiSplitUrl, placeholder: $r('app.string.ai_split_url_placeholder') })
        .height(40)
        .width('100%')
        .fontSize(13)
        .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE_SOFT : $r('app.color.surface_muted'))
        .borderRadius(10)
        .onChange((value: string) => {
          this.onAiSplitUrlChange(value);
        })
    }
    .width('100%')
  }

  @Builder
  themeSectionTemplates() {
    Column({ space: 12 }) {
      Text($r('app.string.automation_templates'))
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text($r('app.string.custom_template_hint'))
        .fontSize(12)
        .fontColor($r('app.color.text_muted'))
        .width('100%')
      TextInput({
        text: this.customTemplateName,
        placeholder: $r('app.string.custom_template_name_placeholder')
      })
        .height(48)
        .width('100%')
        .backgroundColor($r('app.color.surface_muted'))
        .borderRadius(FLOW_DAY_CARD_RADIUS)
        .borderWidth(1)
        .borderColor(FLOW_DAY_CARD_BORDER)
        .onChange((value: string) => {
          this.onCustomTemplateNameChange(value);
        })
      Button($r('app.string.save_template'))
        .height(46)
        .width('100%')
        .borderRadius(FLOW_DAY_CARD_RADIUS)
        .backgroundColor(this.themePrimary)
        .fontColor($r('app.color.white'))
        .onClick(() => {
          this.onSaveCustomTemplate();
        })

      Column({ space: 10 }) {
        ForEach(this.templates, (t: FlowTemplate, index: number) => {
          Row({ space: 10 }) {
            Column({ space: 4 }) {
              Text(t.name)
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .width('100%')
              Text(`${t.taskTitle} · ${t.focusMinutes} min`)
                .fontSize(12)
                .fontColor($r('app.color.text_muted'))
                .width('100%')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Button($r('app.string.apply'))
              .height(36)
              .fontSize(13)
              .backgroundColor(this.themePrimary)
              .fontColor($r('app.color.white'))
              .borderRadius(FLOW_DAY_CARD_RADIUS)
              .onClick(() => {
                this.onApplyTemplate(t);
              })

            if (this.templateIsCustom(t)) {
              Button($r('app.string.delete_template'))
                .height(36)
                .fontSize(13)
                .backgroundColor($r('app.color.danger_bg'))
                .fontColor($r('app.color.danger_text'))
                .borderRadius(FLOW_DAY_CARD_RADIUS)
                .onClick(() => {
                  this.onDeleteTemplate(t);
                })
            }
          }
          .width('100%')
          .padding(12)
          .borderRadius(FLOW_DAY_CARD_RADIUS)
          .backgroundColor($r('app.color.surface_muted'))
        }, (t: FlowTemplate, index: number) => `${t.name}_${index}`)
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  themeDetailUnifiedShell() {
    Column({ space: 0 }) {
      this.themeSectionAppearance()
    }
    .width('100%')
    .padding({
      left: 16,
      right: 16,
      top: 16,
      bottom: 16
    })
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .borderWidth(1)
    .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.glassMode ? {
      radius: 16,
      color: FLOW_DAY_GLASS_SHADOW,
      offsetX: 0,
      offsetY: 8
    } : {
      radius: 0,
      color: '#00000000',
      offsetX: 0,
      offsetY: 0
    })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  themeTemplatesShell() {
    Column() {
      this.themeSectionTemplates()
    }
    .width('100%')
    .padding(18)
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor($r('app.color.surface'))
    .borderWidth(1)
    .borderColor(FLOW_DAY_CARD_BORDER)
  }

  @Builder
  buildThemeDetail() {
    Column() {
      this.detailToolbarUnified($r('app.string.settings_detail_theme'))
      Scroll() {
        Column({ space: 18 }) {
          this.themeDetailUnifiedShell()
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 20, right: 20, bottom: 28 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  aiServicePurposeIntro() {
    Column({ space: 10 }) {
      Text($r('app.string.ai_service_purpose_title'))
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
      Text($r('app.string.ai_service_purpose_body'))
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(22)
        .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(18)
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .borderWidth(1)
    .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.glassMode ? {
      radius: 16,
      color: FLOW_DAY_GLASS_SHADOW,
      offsetX: 0,
      offsetY: 8
    } : {
      radius: 0,
      color: '#00000000',
      offsetX: 0,
      offsetY: 0
    })
  }

  @Builder
  aiDetailConfigShell() {
    Column({ space: 0 }) {
      this.aiServiceConfigForm()
    }
    .width('100%')
    .padding({
      left: 18,
      right: 18,
      top: 18,
      bottom: 18
    })
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface'))
    .borderWidth(1)
    .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
    .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
    .shadow(this.glassMode ? {
      radius: 16,
      color: FLOW_DAY_GLASS_SHADOW,
      offsetX: 0,
      offsetY: 8
    } : {
      radius: 0,
      color: '#00000000',
      offsetX: 0,
      offsetY: 0
    })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  buildAiDetail() {
    Column() {
      this.detailToolbarUnified($r('app.string.settings_detail_ai'))
      Scroll() {
        Column({ space: 18 }) {
          this.aiServicePurposeIntro()
          this.aiDetailConfigShell()
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 20, right: 20, bottom: 28 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  buildTemplatesDetail() {
    Column() {
      this.detailToolbarUnified($r('app.string.settings_detail_templates'))
      Scroll() {
        Column({ space: 18 }) {
          this.themeTemplatesShell()
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 20, right: 20, bottom: 28 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  remindersFormShell() {
    Column({ space: 12 }) {
      Text($r('app.string.reminder_title_input'))
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
      Row({ space: 12 }) {
        TextInput({ text: this.reminderTitle, placeholder: $r('app.string.reminder_title_placeholder') })
          .height(50)
          .layoutWeight(1)
          .backgroundColor($r('app.color.surface_muted'))
          .borderRadius(FLOW_DAY_CARD_RADIUS)
          .borderWidth(1)
          .borderColor(FLOW_DAY_CARD_BORDER)
          .onChange((value: string) => {
            this.onReminderTitleChange(value);
          })
      }
      .width('100%')

      Text($r('app.string.reminder_time_section_title'))
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
      Text($r('app.string.reminder_time_picker_hint'))
        .fontSize(11)
        .fontColor($r('app.color.text_muted'))
        .lineHeight(16)
        .width('100%')

      Column({ space: 2 }) {
        Text(FlowLogic.isValidReminderTime(this.reminderTime.trim()) ?
          FlowLogic.normalizeReminderTimeLabel(this.reminderTime.trim()) :
          '--:--')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .textAlign(TextAlign.Center)
        TimePicker({ selected: this.reminderTimePickerDate() })
          .useMilitaryTime(true)
          .height(78)
          .width('100%')
          .onChange((value: TimePickerResult) => {
            this.emitReminderTimeFromPicker(value.hour, value.minute);
          })
      }
      .width('100%')
      .height(116)
      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
      .backgroundColor(this.glassMode ? FLOW_DAY_GLASS_SURFACE : $r('app.color.surface_muted'))
      .borderRadius(FLOW_DAY_CARD_RADIUS)
      .borderWidth(1)
      .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : FLOW_DAY_CARD_BORDER)
      .backdropBlur(this.glassMode ? FLOW_DAY_GLASS_BLUR : 0)
      .onAppear((): void => {
        if (!FlowLogic.isValidReminderTime(this.reminderTime.trim())) {
          this.emitReminderTimeFromPicker(9, 0);
        }
      })

      Button($r('app.string.add_reminder'))
        .height(48)
        .width('100%')
        .margin({ top: 8 })
        .borderRadius(FLOW_DAY_CARD_RADIUS)
        .backgroundColor(this.themePrimary)
        .fontColor($r('app.color.white'))
        .enabled(this.reminderTitle.trim().length > 0 && this.reminderTime.trim().length > 0)
        .onClick(() => {
          this.onAddReminder();
        })
    }
    .width('100%')
    .padding(18)
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor($r('app.color.surface'))
    .borderWidth(1)
    .borderColor(FLOW_DAY_CARD_BORDER)
  }

  @Builder
  remindersListShell() {
    Column({ space: 12 }) {
      Text($r('app.string.settings_reminder_list_title'))
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      if (this.sortedReminders.length === 0) {
        Text($r('app.string.empty_reminders_title'))
          .fontSize(14)
          .fontColor($r('app.color.text_muted'))
          .width('100%')
        Text($r('app.string.empty_reminders_detail'))
          .fontSize(12)
          .fontColor($r('app.color.text_muted'))
          .width('100%')
      } else {
        ForEach(this.sortedReminders, (r: FlowReminder) => {
          Column({ space: 10 }) {
            Row({ space: 8 }) {
              Column({ space: 4 }) {
                Text(r.title)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(r.done ? $r('app.color.text_muted') : $r('app.color.text_primary'))
                  .decoration({
                    type: r.done ? TextDecorationType.LineThrough : TextDecorationType.None
                  })
                  .width('100%')
                Text(r.remindAt)
                  .fontSize(12)
                  .fontColor($r('app.color.text_muted'))
                  .width('100%')
                if (this.reminderDateCaption(r).length > 0) {
                  Row({ space: 0 }) {
                    Text($r('app.string.reminder_belongs_prefix'))
                      .fontSize(11)
                      .fontColor($r('app.color.text_muted'))
                    Text('：')
                      .fontSize(11)
                      .fontColor($r('app.color.text_muted'))
                    Text(this.reminderDateCaption(r))
                      .fontSize(11)
                      .fontColor($r('app.color.text_muted'))
                  }
                  .width('100%')
                }
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text(r.done ? $r('app.string.reminder_done') :
                this.reminderKindToStatusLabel(this.reminderScheduleKind(r)))
                .fontSize(11)
                .fontColor(r.done ? $r('app.color.secondary') :
                  this.reminderKindToStatusColor(this.reminderScheduleKind(r)))
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .borderRadius(10)
                .backgroundColor($r('app.color.surface_muted'))
            }
            .width('100%')

            Row({ space: 10 }) {
              if (!r.done) {
                Button($r('app.string.complete_reminder'))
                  .height(36)
                  .layoutWeight(1)
                  .fontSize(13)
                  .backgroundColor($r('app.color.secondary'))
                  .fontColor($r('app.color.white'))
                  .borderRadius(FLOW_DAY_CARD_RADIUS)
                  .onClick(() => {
                    this.onCompleteReminder(r.id);
                  })
              }
              Button($r('app.string.delete_task'))
                .height(36)
                .layoutWeight(1)
                .fontSize(13)
                .backgroundColor($r('app.color.danger_bg'))
                .fontColor($r('app.color.danger_text'))
                .borderRadius(FLOW_DAY_CARD_RADIUS)
                .onClick(() => {
                  this.onDeleteReminder(r.id);
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .borderRadius(FLOW_DAY_CARD_RADIUS)
          .backgroundColor($r('app.color.surface_muted'))
          .borderWidth(1)
          .borderColor(FLOW_DAY_CARD_BORDER)
        }, (r: FlowReminder) => `${r.id}`)
      }
    }
    .width('100%')
    .padding(18)
    .borderRadius(FLOW_DAY_CARD_RADIUS)
    .backgroundColor($r('app.color.surface'))
    .borderWidth(1)
    .borderColor(FLOW_DAY_CARD_BORDER)
  }

  @Builder
  buildRemindersDetail() {
    Column() {
      this.detailToolbarUnified($r('app.string.settings_detail_reminders'))
      Scroll() {
        Column({ space: 18 }) {
          this.remindersFormShell()
          this.remindersListShell()
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 20, right: 20, bottom: 28 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  buildDataDetail() {
    Column() {
      this.detailToolbarUnified($r('app.string.settings_nav_data_title'))
      Scroll() {
        Column({ space: 14 }) {
          Column({ space: 8 }) {
            Text($r('app.string.settings_data_local_card_title'))
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .width('100%')
            Text(this.dataBackupSummaryPrimary.length > 0 ? this.dataBackupSummaryPrimary : '—')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(22)
              .width('100%')
            Text($r('app.string.data_backup_capability_hint'))
              .fontSize(12)
              .fontColor($r('app.color.text_muted'))
              .lineHeight(18)
              .width('100%')
          }
          .width('100%')
          .padding(16)
          .borderRadius(FLOW_DAY_CARD_RADIUS)
          .backgroundColor($r('app.color.surface_muted'))
          .borderWidth(1)
          .borderColor(FLOW_DAY_CARD_BORDER)

          FlowDaySettingsActionRow({
            icon: '📈',
            label: $r('app.string.settings_data_week_report_title'),
            detail: $r('app.string.settings_data_week_report_detail'),
            color: this.themePrimary,
            onTap: (): void => {
              this.onGenerateWeekReport();
            }
          })
          FlowDaySettingsActionRow({
            icon: '📉',
            label: $r('app.string.settings_data_month_report_title'),
            detail: $r('app.string.settings_data_month_report_detail'),
            color: this.themePrimary,
            onTap: (): void => {
              this.onGenerateMonthReport();
            }
          })
          FlowDaySettingsActionRow({
            icon: '📄',
            label: $r('app.string.settings_data_copy_report_title'),
            detail: $r('app.string.settings_data_copy_report_detail'),
            color: this.themePrimary,
            onTap: (): void => {
              this.onCopyPeriodReport();
            }
          })
          FlowDaySettingsActionRow({
            icon: '🗂️',
            label: $r('app.string.settings_data_archive_done_title'),
            detail: $r('app.string.settings_data_archive_done_detail'),
            color: this.themeSecondary,
            onTap: (): void => {
              this.onArchiveDoneTasks();
            }
          })
          FlowDaySettingsActionRow({
            icon: '📋',
            label: $r('app.string.copy_day_snapshot_export'),
            detail: $r('app.string.copy_day_snapshot_detail'),
            color: this.themePrimary,
            onTap: (): void => {
              this.onCopyDaySnapshot();
            }
          })
          FlowDaySettingsActionRow({
            icon: '⇩',
            label: $r('app.string.export_data_title'),
            detail: $r('app.string.export_data_detail'),
            color: this.themePrimary,
            onTap: (): void => {
              this.onCopyFullBackup();
            }
          })
          FlowDaySettingsActionRow({
            icon: '⇧',
            label: $r('app.string.import_data_title'),
            detail: $r('app.string.import_data_detail'),
            color: this.themePrimary,
            onTap: (): void => {
              this.onImportBackup();
            }
          })
          FlowDaySettingsActionRow({
            icon: '×',
            label: $r('app.string.clear_data_title'),
            detail: $r('app.string.clear_data_detail'),
            danger: true,
            onTap: (): void => {
              this.onClearAllData();
            }
          })
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 20, right: 20, bottom: 28 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  buildAboutDetail() {
    Column() {
      this.detailToolbarUnified($r('app.string.settings_detail_about'))
      Scroll() {
        Column({ space: 20 }) {
          Column({ space: 16 }) {
            Image($r('app.media.layered_image'))
              .width(72)
              .height(72)
              .borderRadius(18)
              .objectFit(ImageFit.Cover)
              .borderWidth(1)
              .borderColor(this.glassMode ? FLOW_DAY_GLASS_BORDER : $r('app.color.border_subtle'))
            Text($r('app.string.EntryAbility_label'))
              .fontSize(20)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
            Text(`v${this.flowDayVersionName}`)
              .fontSize(14)
              .fontColor($r('app.color.text_muted'))
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)
          .alignItems(HorizontalAlign.Center)

          this.aboutPrivacySections()
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 24, right: 24, top: 12, bottom: 48 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
  }
}
