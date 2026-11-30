import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/core/auth/auth_role.dart';
import 'package:wovzo_mobile/features/merchant_banners/data/models/merchant_banner_model.dart';
import 'package:wovzo_mobile/features/merchant_banners/domain/repositories/merchant_banners_repository.dart';
import 'package:wovzo_mobile/features/merchant_banners/presentation/bloc/merchant_banner_detail_cubit.dart';
import 'package:wovzo_mobile/features/merchant_banners/presentation/bloc/merchant_banners_cubit.dart';
import 'package:wovzo_mobile/features/merchant_banners/presentation/screens/merchant_banner_detail_screen.dart';
import 'package:wovzo_mobile/features/merchant_banners/presentation/screens/merchant_banner_form_screen.dart';
import 'package:wovzo_mobile/features/merchant_banners/presentation/screens/merchant_banners_list_screen.dart';

class MockRepository extends Mock implements MerchantBannersRepository {}

MerchantBannerModel _banner({
  String id = 'b1',
  String title = 'Festive Offers',
  bool isActive = true,
}) {
  return MerchantBannerModel(
    id: id,
    title: title,
    imageUrl: '',
    linkType: BannerLinkType.externalUrl,
    linkValue: 'https://wovzo.test/offers',
    sortOrder: 1,
    isActive: isActive,
  );
}

void main() {
  late MockRepository repository;

  setUp(() {
    repository = MockRepository();
  });

  testWidgets('MerchantBannersListScreen renders banners and hides FAB for Support',
      (tester) async {
    when(() => repository.getBanners(includeInactive: true))
        .thenAnswer((_) async => [_banner()]);

    final cubit = MerchantBannersCubit(repository: repository);

    await tester.pumpWidget(
      MaterialApp(
        home: MerchantBannersListScreen(
          cubit: cubit,
          roleOverride: AppRole.support,
          onCreateTap: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Banners'), findsOneWidget);
    expect(find.text('Festive Offers'), findsOneWidget);
    expect(find.textContaining('Read-only access'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('MerchantBannerDetailScreen confirms Deactivate action',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => repository.getBannerById('b1'))
        .thenAnswer((_) async => _banner(isActive: true));
    when(() => repository.deactivateBanner('b1')).thenAnswer((_) async {});

    final cubit = MerchantBannerDetailCubit(repository: repository);

    await tester.pumpWidget(
      MaterialApp(
        home: MerchantBannerDetailScreen(
          bannerId: 'b1',
          cubit: cubit,
          roleOverride: AppRole.admin,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Festive Offers'), findsAtLeastNWidgets(1));
    await tester.tap(find.text('Deactivate'));
    await tester.pumpAndSettle();

    expect(find.text('Deactivate Banner'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Deactivate'),
      ),
    );
    await tester.pumpAndSettle();

    verify(() => repository.deactivateBanner('b1')).called(1);
  });

  testWidgets('MerchantBannerFormScreen validates fields and picked image format',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final cubit = MerchantBannerDetailCubit(repository: repository);

    await tester.pumpWidget(
      MaterialApp(
        home: MerchantBannerFormScreen(
          cubit: cubit,
          imagePicker: () async => const PickedBannerImage(
            path: '/tmp/invalid.gif',
            name: 'invalid.gif',
            sizeBytes: 1024,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Pick invalid image format
    await tester.tap(find.text('Upload Image'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unsupported image format'), findsOneWidget);

    // Submit empty form
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Banner'));
    await tester.pumpAndSettle();
    expect(find.text('Image URL or uploaded file is required.'), findsOneWidget);
    expect(find.text('Title is required.'), findsOneWidget);
  });
}
