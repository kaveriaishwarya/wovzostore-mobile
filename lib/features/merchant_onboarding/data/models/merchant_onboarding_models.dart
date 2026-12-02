class OnboardingChecklistItemModel {
  final String key;
  final String title;
  final String description;
  final bool completed;
  final String actionPath;

  const OnboardingChecklistItemModel({
    required this.key,
    required this.title,
    required this.description,
    required this.completed,
    required this.actionPath,
  });

  factory OnboardingChecklistItemModel.fromJson(Map<String, dynamic> json) {
    return OnboardingChecklistItemModel(
      key: json['key'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      completed: json['completed'] as bool? ?? false,
      actionPath: json['actionPath'] as String? ?? '',
    );
  }
}

class StoreOnboardingStatusModel {
  final String storeId;
  final String storeName;
  final String storeSlug;
  final int currentStep;
  final List<int> completedSteps;
  final List<int> skippedSteps;
  final String? businessCategory;
  final String? businessDescription;
  final String? seoTitle;
  final String? seoDescription;
  final bool previewCompleted;
  final bool isCompleted;
  final String? completedAt;
  final bool isStorePublished;
  final bool canPublish;
  final List<String> publishBlockers;
  final int completedChecklistCount;
  final int totalChecklistCount;
  final int completionPercentage;
  final List<OnboardingChecklistItemModel> checklist;

  const StoreOnboardingStatusModel({
    required this.storeId,
    required this.storeName,
    required this.storeSlug,
    required this.currentStep,
    required this.completedSteps,
    required this.skippedSteps,
    this.businessCategory,
    this.businessDescription,
    this.seoTitle,
    this.seoDescription,
    required this.previewCompleted,
    required this.isCompleted,
    this.completedAt,
    required this.isStorePublished,
    required this.canPublish,
    required this.publishBlockers,
    required this.completedChecklistCount,
    required this.totalChecklistCount,
    required this.completionPercentage,
    required this.checklist,
  });

  factory StoreOnboardingStatusModel.fromJson(Map<String, dynamic> json) {
    return StoreOnboardingStatusModel(
      storeId: json['storeId'] as String? ?? '',
      storeName: json['storeName'] as String? ?? '',
      storeSlug: json['storeSlug'] as String? ?? '',
      currentStep: (json['currentStep'] as num?)?.toInt() ?? 1,
      completedSteps: (json['completedSteps'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      skippedSteps: (json['skippedSteps'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      businessCategory: json['businessCategory'] as String?,
      businessDescription: json['businessDescription'] as String?,
      seoTitle: json['seoTitle'] as String?,
      seoDescription: json['seoDescription'] as String?,
      previewCompleted: json['previewCompleted'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedAt: json['completedAt'] as String?,
      isStorePublished: json['isStorePublished'] as bool? ?? false,
      canPublish: json['canPublish'] as bool? ?? false,
      publishBlockers: (json['publishBlockers'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      completedChecklistCount:
          (json['completedChecklistCount'] as num?)?.toInt() ?? 0,
      totalChecklistCount: (json['totalChecklistCount'] as num?)?.toInt() ?? 0,
      completionPercentage:
          (json['completionPercentage'] as num?)?.toInt() ?? 0,
      checklist: (json['checklist'] as List<dynamic>? ?? [])
          .map(
            (e) =>
                OnboardingChecklistItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class StoreSlugAvailabilityModel {
  final String normalizedSlug;
  final bool isValidFormat;
  final bool available;

  const StoreSlugAvailabilityModel({
    required this.normalizedSlug,
    required this.isValidFormat,
    required this.available,
  });

  factory StoreSlugAvailabilityModel.fromJson(Map<String, dynamic> json) {
    return StoreSlugAvailabilityModel(
      normalizedSlug: json['normalizedSlug'] as String? ?? '',
      isValidFormat: json['isValidFormat'] as bool? ?? false,
      available: json['available'] as bool? ?? false,
    );
  }
}

class UpdateOnboardingProgressPayload {
  final int currentStep;
  final List<int> completedSteps;
  final List<int> skippedSteps;
  final String? businessCategory;
  final String? businessDescription;
  final String? seoTitle;
  final String? seoDescription;
  final bool previewCompleted;

  const UpdateOnboardingProgressPayload({
    required this.currentStep,
    required this.completedSteps,
    required this.skippedSteps,
    this.businessCategory,
    this.businessDescription,
    this.seoTitle,
    this.seoDescription,
    required this.previewCompleted,
  });

  Map<String, dynamic> toJson() => {
        'currentStep': currentStep,
        'completedSteps': completedSteps,
        'skippedSteps': skippedSteps,
        'businessCategory': businessCategory,
        'businessDescription': businessDescription,
        'seoTitle': seoTitle,
        'seoDescription': seoDescription,
        'previewCompleted': previewCompleted,
      };
}
