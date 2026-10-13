/**
 * 应用内主题色板：每个 themeKey 一组「主色 + 表面层级 + 边框」，
 * 浅色以低彩度灰底 + 清晰主色为主，深色以 zinc 系为底、主色略提亮。
 */

export class FlowDayIndexTheme {
  static primary(themeKey: string, dark: boolean): ResourceColor {
    if (themeKey === 'ios') {
      return dark ? '#0A84FF' : '#007AFF';
    }
    if (themeKey === 'liquidGlass') {
      return dark ? '#A78BFA' : '#6D4BD4';
    }
    if (themeKey === 'droplet') {
      return dark ? '#2DD4BF' : '#0D9488';
    }
    if (themeKey === 'ocean') {
      return dark ? '#818CF8' : '#4F46E5';
    }
    if (themeKey === 'sunrise') {
      return dark ? '#FB923C' : '#EA580C';
    }
    if (themeKey === 'forest') {
      return dark ? '#4ADE80' : '#15803D';
    }
    return dark ? '#0A84FF' : '#007AFF';
  }

  static secondary(themeKey: string, dark: boolean): ResourceColor {
    if (themeKey === 'ios') {
      return dark ? '#32D74B' : '#34C759';
    }
    if (themeKey === 'liquidGlass') {
      return dark ? '#C4B5FD' : '#8B7CE8';
    }
    if (themeKey === 'droplet') {
      return dark ? '#5EEAD4' : '#14B8A6';
    }
    if (themeKey === 'ocean') {
      return dark ? '#A5B4FC' : '#6366F1';
    }
    if (themeKey === 'sunrise') {
      return dark ? '#FDBA74' : '#F97316';
    }
    if (themeKey === 'forest') {
      return dark ? '#86EFAC' : '#22C55E';
    }
    return dark ? '#32D74B' : '#34C759';
  }

  static warning(themeKey: string, dark: boolean): ResourceColor {
    if (themeKey === 'sunrise') {
      return dark ? '#FBBF24' : '#C2410C';
    }
    if (themeKey === 'forest') {
      return dark ? '#FBBF24' : '#CA8A04';
    }
    return dark ? '#FBBF24' : '#D97706';
  }

  static purple(themeKey: string, dark: boolean): ResourceColor {
    if (themeKey === 'liquidGlass') {
      return dark ? '#DDD6FE' : '#7C6AE6';
    }
    if (themeKey === 'ocean') {
      return dark ? '#C7D2FE' : '#6366F1';
    }
    if (themeKey === 'droplet') {
      return dark ? '#99F6E4' : '#0F766E';
    }
    if (themeKey === 'sunrise') {
      return dark ? '#FED7AA' : '#EA580C';
    }
    if (themeKey === 'forest') {
      return dark ? '#BBF7D0' : '#16A34A';
    }
    if (themeKey === 'ios') {
      return dark ? '#C4B5FD' : '#5856D6';
    }
    return dark ? '#DDD6FE' : '#6D4BD4';
  }

  static selectedSurface(themeKey: string, dark: boolean): ResourceColor {
    if (themeKey === 'ios') {
      return dark ? '#2C2C2E' : '#ECECF0';
    }
    if (themeKey === 'liquidGlass') {
      return dark ? '#221A35' : '#F0EBFF';
    }
    if (themeKey === 'droplet') {
      return dark ? '#0C2729' : '#E6FFFA';
    }
    if (themeKey === 'ocean') {
      return dark ? '#15182B' : '#E8EDFF';
    }
    if (themeKey === 'sunrise') {
      return dark ? '#2A1810' : '#FFF1E6';
    }
    if (themeKey === 'forest') {
      return dark ? '#0F2418' : '#E8F8EE';
    }
    return dark ? '#2C2C2E' : '#ECECF0';
  }

  static swatch(themeKey: string, dark: boolean): ResourceColor {
    return FlowDayIndexTheme.primary(themeKey, dark);
  }

  static label(themeKey: string): string {
    if (themeKey === 'ios') {
      return '系统蓝';
    }
    if (themeKey === 'liquidGlass') {
      return '雾光紫';
    }
    if (themeKey === 'droplet') {
      return '薄荷青';
    }
    if (themeKey === 'ocean') {
      return '靛海蓝';
    }
    if (themeKey === 'sunrise') {
      return '晨曦橙';
    }
    if (themeKey === 'forest') {
      return '森雾绿';
    }
    return '系统蓝';
  }

  static surface(themeKey: string, dark: boolean): ResourceColor {
    if (themeKey === 'ios') {
      return dark ? '#000000' : '#F7F7F8';
    }
    if (themeKey === 'liquidGlass') {
      return dark ? '#0F0B18' : '#FAF8FF';
    }
    if (themeKey === 'droplet') {
      return dark ? '#071214' : '#F6FBFA';
    }
    if (themeKey === 'ocean') {
      return dark ? '#0A0E1A' : '#F7F8FF';
    }
    if (themeKey === 'sunrise') {
      return dark ? '#140C08' : '#FFFBF7';
    }
    if (themeKey === 'forest') {
      return dark ? '#070F0B' : '#F7FAF8';
    }
    return dark ? '#000000' : '#F7F7F8';
  }

  static titleBarColor(themeKey: string, dark: boolean): ResourceColor {
    if (dark) {
      return '#F3F4F6';
    }
    return '#111827';
  }

  static cardBackground(themeKey: string, dark: boolean): ResourceColor {
    if (themeKey === 'ios') {
      return dark ? '#1C1C1E' : '#FFFFFF';
    }
    if (themeKey === 'liquidGlass') {
      return dark ? '#1A1526' : '#FFFFFF';
    }
    if (themeKey === 'droplet') {
      return dark ? '#0F2528' : '#FFFFFF';
    }
    if (themeKey === 'ocean') {
      return dark ? '#12182A' : '#FFFFFF';
    }
    if (themeKey === 'sunrise') {
      return dark ? '#1F1410' : '#FFFFFF';
    }
    if (themeKey === 'forest') {
      return dark ? '#0F1A12' : '#FFFFFF';
    }
    return dark ? '#1C1C1E' : '#FFFFFF';
  }

  static gradientStart(themeKey: string, dark: boolean): ResourceColor {
    return FlowDayIndexTheme.primary(themeKey, dark);
  }

  static gradientEnd(themeKey: string, dark: boolean): ResourceColor {
    if (themeKey === 'ios') {
      return dark ? '#5E5CE6' : '#5856D6';
    }
    if (themeKey === 'liquidGlass') {
      return dark ? '#C4B5FD' : '#9B87E5';
    }
    if (themeKey === 'droplet') {
      return dark ? '#5EEAD4' : '#0F766E';
    }
    if (themeKey === 'ocean') {
      return dark ? '#A5B4FC' : '#4338CA';
    }
    if (themeKey === 'sunrise') {
      return dark ? '#FDBA74' : '#C2410C';
    }
    if (themeKey === 'forest') {
      return dark ? '#86EFAC' : '#166534';
    }
    return dark ? '#5E5CE6' : '#5856D6';
  }

  static iconColor(themeKey: string, dark: boolean): ResourceColor {
    return FlowDayIndexTheme.primary(themeKey, dark);
  }

  static cardBorder(themeKey: string, dark: boolean): ResourceColor {
    if (themeKey === 'ios') {
      return dark ? '#3A3A3C' : '#E5E7EB';
    }
    if (themeKey === 'liquidGlass') {
      return dark ? '#2D2438' : '#E8E0F5';
    }
    if (themeKey === 'droplet') {
      return dark ? '#164E52' : '#D0F0ED';
    }
    if (themeKey === 'ocean') {
      return dark ? '#1E293B' : '#DDE4FF';
    }
    if (themeKey === 'sunrise') {
      return dark ? '#422006' : '#FFE4CC';
    }
    if (themeKey === 'forest') {
      return dark ? '#14532D' : '#D1E7DD';
    }
    return dark ? '#3A3A3C' : '#E5E7EB';
  }

  /** 底栏、标签等次要铬色（未选中 Tab 文字） */
  static chromeMuted(themeKey: string, dark: boolean): ResourceColor {
    if (dark) {
      return '#9CA3AF';
    }
    if (themeKey === 'liquidGlass') {
      return '#7C7490';
    }
    if (themeKey === 'droplet') {
      return '#5F7A78';
    }
    if (themeKey === 'ocean') {
      return '#6B7280';
    }
    if (themeKey === 'sunrise') {
      return '#8B7355';
    }
    if (themeKey === 'forest') {
      return '#5F7366';
    }
    return '#8E8E93';
  }
}
