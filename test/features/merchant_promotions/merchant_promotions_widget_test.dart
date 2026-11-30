import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/core/auth/auth_role.dart';
import 'package:wovzo_mobile/features/merchant_promotions/data/models/promotion_model.dart';
import 'package:wovzo_mobile/features/merchant_promotions/domain/repositories/merchant_promotions_repository.dart';
import 'package:wovzo_mobile/features/merchant_promotions/presentation/bloc/merchant_promotion_detail_cubit.dart';
import 'package:wovzo_mobile/features/merchant_promotions/presentation/bloc/merchant_promotions_cubit.dart';
import 'package:wovzo_mobile/features/merchant_promotions/presentation/screens/merchant_promotion_detail_screen.dart';
import 'package:wovzo_mobile/features/merchant_promotions/presentation/screens/merchant_promotion_form_screen.dart';
import 'package:wovzo_mobile/features/merchant_promotions/presentation/screens/merchant_promotions_list_screen.dart';

class MockRepository extends Mock implements MerchantPromotionsRepository {}

PromotionModel _promo({
  String id = 'p1',
  String code = 'WINTER20',
  String name = 'Winter 20%',
  PromotionType type = PromotionType.couponCode,
  PromotionStatus status = PromotionStatus.active,
}) {
  return PromotionModel(
    id: id,
    promotionCode: code,
    name: name,
    description: 'Seasonal offer',
    promotionType: type,
    promotionTypeName: type.label,
    discountType: DiscountType.percentage,
    discountTypeName: 'Percentage',
    discountValue: 20,
    minimumOrderAmount: 500,
    maximumDiscountAmount: 200,
    usageLimit: 50,
    usageCount: 5,
    status: status,
    statusName: status.label,
  );
}

void main() {
  late MockRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const CreatePromotionRequest(
        promotionCode: 'TEST',
        name: 'Test',
        promotionType: PromotionType.couponCode,
        discountType: DiscountType.percentage,
        discountValue: 10,
      ),
    );
  });

  setUp(() {
    repository = MockRepository();
  });

  testWidgets('MerchantPromotionsListScreen renders list and supports search',
      (tester) async {
    when(() => repository.getPromotions()).thenAnswer((_) async => [
          _promo(id: '1', code: 'SAVE10', name: 'Save 10'),
          _promo(
            id: '2',
            code: 'AUTO50',
            name: 'Auto 50',
            type: PromotionType.automatic,
          ),
        ]);

    final cubit = MerchantPromotionsCubit(repository: repository);

    await tester.pumpWidget(
      MaterialApp(
        home: MerchantPromotionsListScreen(
          cubit: cubit,
          roleOverride: AppRole.admin,
          onCreateTap: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SAVE10'), findsOneWidget);
    expect(find.text('AUTO50'), findsOneWidget);
    expect(find.text('New Promotion'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).first,
      'SAVE10',
    );
    await tester.pumpAndSettle();

    expect(find.text('Save 10'), findsOneWidget);
    expect(find.text('AUTO50'), findsNothing);
  });

  testWidgets('Coupons mode scopes list to CouponCode and hides FAB for Support',
      (tester) async {
    when(() => repository.getPromotions()).thenAnswer((_) async => [
          _promo(id: '1', code: 'COUPON1', type: PromotionType.couponCode),
          _promo(id: '2', code: 'AUTO1', type: PromotionType.automatic),
        ]);

    final cubit = MerchantPromotionsCubit(repository: repository);

    await tester.pumpWidget(
      MaterialApp(
        home: MerchantPromotionsListScreen(
          couponsOnly: true,
          cubit: cubit,
          roleOverride: AppRole.support,
          onCreateTap: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coupons'), findsOneWidget);
    expect(find.text('COUPON1'), findsOneWidget);
    expect(find.text('AUTO1'), findsNothing);
    expect(find.textContaining('Read-only access'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('MerchantPromotionDetailScreen shows confirmation dialog on Activate',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => repository.getPromotionById('p1'))
        .thenAnswer((_) async => _promo(status: PromotionStatus.draft));
    when(() => repository.activatePromotion('p1')).thenAnswer((_) async {});

    final cubit = MerchantPromotionDetailCubit(repository: repository);

    await tester.pumpWidget(
      MaterialApp(
        home: MerchantPromotionDetailScreen(
          promotionId: 'p1',
          cubit: cubit,
          roleOverride: AppRole.admin,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WINTER20'), findsAtLeastNWidgets(1));
    expect(find.text('Draft'), findsOneWidget);

    await tester.tap(find.text('Activate'));
    await tester.pumpAndSettle();

    expect(find.text('Activate Promotion'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Activate'),
      ),
    );
    await tester.pumpAndSettle();

    verify(() => repository.activatePromotion('p1')).called(1);
  });

  testWidgets('MerchantPromotionFormScreen validates required and percentage bounds',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final cubit = MerchantPromotionDetailCubit(repository: repository);

    await tester.pumpWidget(
      MaterialApp(
        home: MerchantPromotionFormScreen(
          couponsOnly: true,
          cubit: cubit,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Create Coupon without filling required fields
    final submitBtn = find.widgetWithText(ElevatedButton, 'Create Coupon');
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Code is required.'), findsOneWidget);
    expect(find.text('Name is required.'), findsOneWidget);
    expect(find.text('Discount value must be greater than 0.'), findsOneWidget);

    // Enter >100% discount
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Coupon Code *'), 'TEST150');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Name *'), 'Over 100');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Discount Percentage (%) *'), '150');

    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Percentage discount cannot exceed 100%.'), findsOneWidget);
  });
}
