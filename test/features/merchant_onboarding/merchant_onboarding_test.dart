import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/merchant_onboarding/data/models/merchant_onboarding_models.dart';
import 'package:wovzo_mobile/features/merchant_onboarding/domain/repositories/merchant_onboarding_repository.dart';
import 'package:wovzo_mobile/features/merchant_onboarding/presentation/bloc/merchant_onboarding_cubit.dart';
import 'package:wovzo_mobile/features/merchant_onboarding/presentation/screens/merchant_onboarding_screen.dart';
import 'package:wovzo_mobile/features/merchant_theme/data/models/store_theme_models.dart';
import 'package:wovzo_mobile/features/merchant_theme/domain/repositories/merchant_theme_repository.dart';

class _FakeOnboardingRepo implements MerchantOnboardingRepository {
  @override
  Future<StoreSlugAvailabilityModel> checkSlugAvailability(String slug) async =>
      StoreSlugAvailabilityModel(
        normalizedSlug: slug,
        isValidFormat: true,
        available: true,
      );

  @override
  Future<StoreOnboardingStatusModel> completeOnboarding() async => _sampleStatus(
        isPublished: true,
        isCompleted: true,
      );

  @override
  Future<Map<String, dynamic>> createStore({
    required String name,
    required String slug,
  }) async =>
      {'id': 'store-1', 'name': name, 'slug': slug};

  @override
  Future<StoreOnboardingStatusModel> getStatus() async => _sampleStatus();

  @override
  Future<StoreOnboardingStatusModel> updateProgress(
    UpdateOnboardingProgressPayload payload,
  ) async =>
      _sampleStatus();

  StoreOnboardingStatusModel _sampleStatus({
    bool isPublished = false,
    bool isCompleted = false,
  }) =>
      StoreOnboardingStatusModel(
        storeId: 'store-1',
        storeName: 'Mobile Test Store',
        storeSlug: 'mobile-test-store',
        currentStep: 4,
        completedSteps: const [1, 2, 3],
        skippedSteps: const [],
        businessCategory: 'Fashion & Apparel',
        businessDescription: 'Apparel',
        seoTitle: null,
        seoDescription: null,
        previewCompleted: false,
        isCompleted: isCompleted,
        completedAt: null,
        isStorePublished: isPublished,
        canPublish: true,
        publishBlockers: const [],
        completedChecklistCount: 6,
        totalChecklistCount: 9,
        completionPercentage: 67,
        checklist: const [
          OnboardingChecklistItemModel(
            key: 'select_theme',
            title: 'Select a storefront theme',
            description: 'Choose one of 4 themes.',
            completed: true,
            actionPath: '/appearance',
          ),
        ],
      );
}

class _FakeThemeRepo implements MerchantThemeRepository {
  final _config = const ThemeConfigurationModel(
    themeId: 'fashion',
    primaryColor: '#111827',
    secondaryColor: '#374151',
    accentColor: '#4F46E5',
    backgroundColor: '#FFFFFF',
    textColor: '#111827',
    buttonColor: '#111827',
    fontFamily: 'Inter',
    headingStyle: 'bold',
    bodyStyle: 'regular',
    homepageSections: [],
  );

  @override
  Future<StoreThemeStateModel> getStoreTheme() async => StoreThemeStateModel(
        storeId: 'store-1',
        selectedThemeId: 'fashion',
        isPublished: false,
        hasUnpublishedChanges: false,
        canRevert: false,
        draftConfiguration: _config,
        publishedConfiguration: _config,
      );

  @override
  Future<List<ThemeDefinitionModel>> getThemesCatalog() async => [
        ThemeDefinitionModel(
          themeId: 'fashion',
          name: 'Fashion',
          description: 'Editorial lookbook layout',
          previewBadge: 'Fashion',
          layoutStyle: 'editorial',
          defaultConfiguration: _config,
        ),
        ThemeDefinitionModel(
          themeId: 'minimal',
          name: 'Minimal',
          description: 'Clean minimal layout',
          previewBadge: 'Minimal',
          layoutStyle: 'minimal',
          defaultConfiguration: _config,
        ),
      ];

  @override
  Future<PreviewStoreThemeResponseModel> previewTheme(
    String themeId,
    ThemeConfigurationModel configuration,
  ) =>
      throw UnimplementedError();

  @override
  Future<StoreThemeStateModel> publishTheme() => getStoreTheme();

  @override
  Future<StoreThemeStateModel> revertTheme() => getStoreTheme();

  @override
  Future<StoreThemeStateModel> saveDraft(
    String selectedThemeId,
    ThemeConfigurationModel draftConfiguration,
  ) =>
      getStoreTheme();
}

void main() {
  testWidgets('MerchantOnboardingScreen displays store progress, themes, and checklist',
      (tester) async {
    final cubit = MerchantOnboardingCubit(
      repository: _FakeOnboardingRepo(),
      themeRepository: _FakeThemeRepo(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MerchantOnboardingScreen(cubit: cubit),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Mobile Test Store'), findsOneWidget);
    expect(find.text('67% Ready'), findsOneWidget);
    expect(find.text('Fashion'), findsOneWidget);
    expect(find.text('Minimal'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Select a storefront theme'), findsOneWidget);
    expect(find.text('Publish Storefront'), findsOneWidget);
  });
}
