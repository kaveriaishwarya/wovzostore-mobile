import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/features/merchant_theme/data/models/store_theme_models.dart';
import 'package:wovzo_mobile/features/merchant_theme/domain/repositories/merchant_theme_repository.dart';
import 'package:wovzo_mobile/features/merchant_theme/presentation/cubit/merchant_theme_cubit.dart';
import 'package:wovzo_mobile/features/merchant_theme/presentation/cubit/merchant_theme_state.dart';
import 'package:wovzo_mobile/features/merchant_theme/presentation/screens/merchant_theme_screen.dart';

class MockMerchantThemeRepository extends Mock implements MerchantThemeRepository {}

ThemeConfigurationModel _buildConfig(String themeId, String primary, String accent) {
  return ThemeConfigurationModel(
    themeId: themeId,
    storeDisplayName: 'Test Store',
    primaryColor: primary,
    secondaryColor: '#222222',
    accentColor: accent,
    backgroundColor: '#FFFFFF',
    textColor: '#111111',
    buttonColor: primary,
    fontFamily: 'Inter',
    headingStyle: 'clean',
    bodyStyle: 'regular',
    homepageSections: const [
      ThemeSectionConfigModel(key: 'hero_banner', title: 'Hero', enabled: true, order: 1),
    ],
  );
}

void main() {
  late MockMerchantThemeRepository mockRepo;

  final fashionDef = ThemeDefinitionModel(
    themeId: 'fashion',
    name: 'Fashion Store',
    description: 'Editorial luxury lookbook',
    previewBadge: 'Editorial',
    layoutStyle: 'editorial-lookbook',
    defaultConfiguration: _buildConfig('fashion', '#111111', '#B76E79'),
  );
  final electronicsDef = ThemeDefinitionModel(
    themeId: 'electronics',
    name: 'Electronics Store',
    description: 'Modern tech showcase',
    previewBadge: 'Tech Grid',
    layoutStyle: 'tech-showcase',
    defaultConfiguration: _buildConfig('electronics', '#0F172A', '#2563EB'),
  );

  final initialState = StoreThemeStateModel(
    storeId: 'store-1',
    selectedThemeId: 'fashion',
    isPublished: true,
    hasUnpublishedChanges: false,
    canRevert: true,
    draftConfiguration: _buildConfig('fashion', '#111111', '#B76E79'),
    publishedConfiguration: _buildConfig('fashion', '#111111', '#B76E79'),
  );

  setUpAll(() {
    registerFallbackValue(_buildConfig('minimal', '#27272A', '#D6C7B2'));
  });

  setUp(() {
    mockRepo = MockMerchantThemeRepository();
    when(() => mockRepo.getThemesCatalog()).thenAnswer((_) async => [fashionDef, electronicsDef]);
    when(() => mockRepo.getStoreTheme()).thenAnswer((_) async => initialState);
  });

  group('MerchantThemeCubit Tests', () {
    test('loadThemeWorkspace loads catalog and current store theme', () async {
      final cubit = MerchantThemeCubit(repository: mockRepo);
      await cubit.loadThemeWorkspace();

      expect(cubit.state.status, MerchantThemeStatus.loaded);
      expect(cubit.state.themes.length, 2);
      expect(cubit.state.editingDraft?.themeId, 'fashion');
      await cubit.close();
    });

    test('selectTheme, updateCustomization, saveDraft, and publishTheme work end-to-end', () async {
      final savedState = StoreThemeStateModel(
        storeId: 'store-1',
        selectedThemeId: 'electronics',
        isPublished: false,
        hasUnpublishedChanges: true,
        canRevert: true,
        draftConfiguration: _buildConfig('electronics', '#0F172A', '#2563EB'),
        publishedConfiguration: _buildConfig('fashion', '#111111', '#B76E79'),
      );
      final publishedState = StoreThemeStateModel(
        storeId: 'store-1',
        selectedThemeId: 'electronics',
        isPublished: true,
        hasUnpublishedChanges: false,
        canRevert: true,
        draftConfiguration: _buildConfig('electronics', '#0F172A', '#2563EB'),
        publishedConfiguration: _buildConfig('electronics', '#0F172A', '#2563EB'),
      );

      when(() => mockRepo.saveDraft(any(), any())).thenAnswer((_) async => savedState);
      when(() => mockRepo.publishTheme()).thenAnswer((_) async => publishedState);

      final cubit = MerchantThemeCubit(repository: mockRepo);
      await cubit.loadThemeWorkspace();
      cubit.selectTheme(electronicsDef);
      expect(cubit.state.editingDraft?.themeId, 'electronics');
      expect(cubit.state.hasLocalEdits, isTrue);

      await cubit.saveDraft();
      expect(cubit.state.hasLocalEdits, isFalse);
      expect(cubit.state.feedbackMessage, contains('Draft saved'));

      await cubit.publishTheme();
      expect(cubit.state.themeState?.isPublished, isTrue);
      expect(cubit.state.themeState?.selectedThemeId, 'electronics');
      await cubit.close();
    });

    test('saveDraft handles API failure gracefully', () async {
      when(() => mockRepo.saveDraft(any(), any())).thenThrow(Exception('Forbidden: Tenant mismatch'));

      final cubit = MerchantThemeCubit(repository: mockRepo);
      await cubit.loadThemeWorkspace();
      await cubit.saveDraft();

      expect(cubit.state.status, MerchantThemeStatus.loaded);
      expect(cubit.state.errorMessage, contains('Tenant mismatch'));
      await cubit.close();
    });
  });

  group('MerchantThemeScreen Widget Tests', () {
    testWidgets('renders themes, preview, customization fields and actions', (tester) async {
      final cubit = MerchantThemeCubit(repository: mockRepo);
      await tester.pumpWidget(
        MaterialApp(
          home: MerchantThemeScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Store Appearance'), findsOneWidget);
      expect(find.text('Fashion Store'), findsOneWidget);
      expect(find.text('Electronics Store'), findsOneWidget);
      expect(find.text('Storefront Preview'), findsOneWidget);
      expect(find.text('Save Draft'), findsOneWidget);
      expect(find.text('Publish'), findsOneWidget);
    });
  });
}
