class ThemeSectionConfigModel {
  final String key;
  final String title;
  final bool enabled;
  final int order;

  const ThemeSectionConfigModel({
    required this.key,
    required this.title,
    required this.enabled,
    required this.order,
  });

  factory ThemeSectionConfigModel.fromJson(Map<String, dynamic> json) {
    return ThemeSectionConfigModel(
      key: json['key'] as String? ?? '',
      title: json['title'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? true,
      order: (json['order'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'title': title,
        'enabled': enabled,
        'order': order,
      };

  ThemeSectionConfigModel copyWith({
    String? key,
    String? title,
    bool? enabled,
    int? order,
  }) {
    return ThemeSectionConfigModel(
      key: key ?? this.key,
      title: title ?? this.title,
      enabled: enabled ?? this.enabled,
      order: order ?? this.order,
    );
  }
}

class ThemeConfigurationModel {
  final String themeId;
  final String? storeDisplayName;
  final String? logoUrl;
  final String? faviconUrl;
  final String primaryColor;
  final String secondaryColor;
  final String accentColor;
  final String backgroundColor;
  final String textColor;
  final String buttonColor;
  final String fontFamily;
  final String headingStyle;
  final String bodyStyle;
  final List<ThemeSectionConfigModel> homepageSections;

  const ThemeConfigurationModel({
    required this.themeId,
    this.storeDisplayName,
    this.logoUrl,
    this.faviconUrl,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.textColor,
    required this.buttonColor,
    required this.fontFamily,
    required this.headingStyle,
    required this.bodyStyle,
    required this.homepageSections,
  });

  factory ThemeConfigurationModel.fromJson(Map<String, dynamic> json) {
    final sectionsRaw = json['homepageSections'] as List<dynamic>? ?? const [];
    return ThemeConfigurationModel(
      themeId: json['themeId'] as String? ?? 'minimal',
      storeDisplayName: json['storeDisplayName'] as String?,
      logoUrl: json['logoUrl'] as String?,
      faviconUrl: json['faviconUrl'] as String?,
      primaryColor: json['primaryColor'] as String? ?? '#27272A',
      secondaryColor: json['secondaryColor'] as String? ?? '#52525B',
      accentColor: json['accentColor'] as String? ?? '#D6C7B2',
      backgroundColor: json['backgroundColor'] as String? ?? '#FAF9F6',
      textColor: json['textColor'] as String? ?? '#18181B',
      buttonColor: json['buttonColor'] as String? ?? '#27272A',
      fontFamily: json['fontFamily'] as String? ?? 'DM Sans',
      headingStyle: json['headingStyle'] as String? ?? 'minimal',
      bodyStyle: json['bodyStyle'] as String? ?? 'relaxed',
      homepageSections: sectionsRaw
          .map((e) => ThemeSectionConfigModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'themeId': themeId,
        'storeDisplayName': storeDisplayName,
        'logoUrl': logoUrl,
        'faviconUrl': faviconUrl,
        'primaryColor': primaryColor,
        'secondaryColor': secondaryColor,
        'accentColor': accentColor,
        'backgroundColor': backgroundColor,
        'textColor': textColor,
        'buttonColor': buttonColor,
        'fontFamily': fontFamily,
        'headingStyle': headingStyle,
        'bodyStyle': bodyStyle,
        'homepageSections': homepageSections.map((s) => s.toJson()).toList(),
      };

  ThemeConfigurationModel copyWith({
    String? themeId,
    String? storeDisplayName,
    bool clearStoreDisplayName = false,
    String? logoUrl,
    bool clearLogoUrl = false,
    String? faviconUrl,
    String? primaryColor,
    String? secondaryColor,
    String? accentColor,
    String? backgroundColor,
    String? textColor,
    String? buttonColor,
    String? fontFamily,
    String? headingStyle,
    String? bodyStyle,
    List<ThemeSectionConfigModel>? homepageSections,
  }) {
    return ThemeConfigurationModel(
      themeId: themeId ?? this.themeId,
      storeDisplayName:
          clearStoreDisplayName ? null : (storeDisplayName ?? this.storeDisplayName),
      logoUrl: clearLogoUrl ? null : (logoUrl ?? this.logoUrl),
      faviconUrl: faviconUrl ?? this.faviconUrl,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      accentColor: accentColor ?? this.accentColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textColor: textColor ?? this.textColor,
      buttonColor: buttonColor ?? this.buttonColor,
      fontFamily: fontFamily ?? this.fontFamily,
      headingStyle: headingStyle ?? this.headingStyle,
      bodyStyle: bodyStyle ?? this.bodyStyle,
      homepageSections: homepageSections ?? this.homepageSections,
    );
  }
}

class ThemeDefinitionModel {
  final String themeId;
  final String name;
  final String description;
  final String previewBadge;
  final String layoutStyle;
  final ThemeConfigurationModel defaultConfiguration;

  const ThemeDefinitionModel({
    required this.themeId,
    required this.name,
    required this.description,
    required this.previewBadge,
    required this.layoutStyle,
    required this.defaultConfiguration,
  });

  factory ThemeDefinitionModel.fromJson(Map<String, dynamic> json) {
    return ThemeDefinitionModel(
      themeId: json['themeId'] as String? ?? 'minimal',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      previewBadge: json['previewBadge'] as String? ?? '',
      layoutStyle: json['layoutStyle'] as String? ?? '',
      defaultConfiguration: ThemeConfigurationModel.fromJson(
        json['defaultConfiguration'] as Map<String, dynamic>,
      ),
    );
  }
}

class StoreThemeStateModel {
  final String storeId;
  final String selectedThemeId;
  final bool isPublished;
  final bool hasUnpublishedChanges;
  final bool canRevert;
  final DateTime? publishedAt;
  final DateTime? updatedAt;
  final ThemeConfigurationModel draftConfiguration;
  final ThemeConfigurationModel publishedConfiguration;

  const StoreThemeStateModel({
    required this.storeId,
    required this.selectedThemeId,
    required this.isPublished,
    required this.hasUnpublishedChanges,
    required this.canRevert,
    this.publishedAt,
    this.updatedAt,
    required this.draftConfiguration,
    required this.publishedConfiguration,
  });

  factory StoreThemeStateModel.fromJson(Map<String, dynamic> json) {
    return StoreThemeStateModel(
      storeId: json['storeId'] as String? ?? '',
      selectedThemeId: json['selectedThemeId'] as String? ?? 'minimal',
      isPublished: json['isPublished'] as bool? ?? false,
      hasUnpublishedChanges: json['hasUnpublishedChanges'] as bool? ?? false,
      canRevert: json['canRevert'] as bool? ?? false,
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
      draftConfiguration: ThemeConfigurationModel.fromJson(
        json['draftConfiguration'] as Map<String, dynamic>,
      ),
      publishedConfiguration: ThemeConfigurationModel.fromJson(
        json['publishedConfiguration'] as Map<String, dynamic>,
      ),
    );
  }
}

class PreviewStoreThemeResponseModel {
  final String storeId;
  final String themeId;
  final bool isLivePublished;
  final ThemeConfigurationModel previewConfiguration;

  const PreviewStoreThemeResponseModel({
    required this.storeId,
    required this.themeId,
    required this.isLivePublished,
    required this.previewConfiguration,
  });

  factory PreviewStoreThemeResponseModel.fromJson(Map<String, dynamic> json) {
    return PreviewStoreThemeResponseModel(
      storeId: json['storeId'] as String? ?? '',
      themeId: json['themeId'] as String? ?? 'minimal',
      isLivePublished: json['isLivePublished'] as bool? ?? false,
      previewConfiguration: ThemeConfigurationModel.fromJson(
        json['previewConfiguration'] as Map<String, dynamic>,
      ),
    );
  }
}
