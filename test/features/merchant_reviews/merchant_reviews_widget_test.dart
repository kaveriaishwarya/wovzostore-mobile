import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/core/auth/auth_role.dart';
import 'package:wovzo_mobile/features/merchant_reviews/data/models/review_model.dart';
import 'package:wovzo_mobile/features/merchant_reviews/domain/repositories/merchant_reviews_repository.dart';
import 'package:wovzo_mobile/features/merchant_reviews/presentation/bloc/merchant_review_detail_cubit.dart';
import 'package:wovzo_mobile/features/merchant_reviews/presentation/bloc/merchant_reviews_cubit.dart';
import 'package:wovzo_mobile/features/merchant_reviews/presentation/screens/merchant_review_detail_screen.dart';
import 'package:wovzo_mobile/features/merchant_reviews/presentation/screens/merchant_reviews_list_screen.dart';

class MockRepository extends Mock implements MerchantReviewsRepository {}

ReviewModel _review({
  String id = 'r1',
  String title = 'Great Fit',
  ReviewStatus status = ReviewStatus.pending,
}) {
  return ReviewModel(
    id: id,
    productId: 'p1',
    customerId: 'c1',
    customerDisplayName: 'Rahul M.',
    rating: 5,
    title: title,
    reviewText: 'Super soft cotton.',
    status: status,
    isVerifiedPurchase: true,
    createdAtUtc: DateTime.utc(2026, 11, 1),
  );
}

void main() {
  late MockRepository repository;

  setUp(() {
    repository = MockRepository();
    when(() => repository.getStoreProducts(pageSize: 50)).thenAnswer(
      (_) async => const [ReviewProductSummary(id: 'p1', name: 'Cotton Kurta')],
    );
  });

  testWidgets('MerchantReviewsListScreen renders reviews and read-only banner for Support',
      (tester) async {
    when(() => repository.getPendingReviews(page: 1, pageSize: 15))
        .thenAnswer(
      (_) async => PagedReviewResult(data: [_review()]),
    );

    final cubit = MerchantReviewsCubit(repository: repository);

    await tester.pumpWidget(
      MaterialApp(
        home: MerchantReviewsListScreen(
          cubit: cubit,
          roleOverride: AppRole.support,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reviews Moderation'), findsOneWidget);
    expect(find.text('Cotton Kurta'), findsOneWidget);
    expect(find.text('Great Fit'), findsOneWidget);
    expect(find.textContaining('Read-only access'), findsOneWidget);
  });

  testWidgets('MerchantReviewDetailScreen approves review after confirmation',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => repository.getReviewById('r1'))
        .thenAnswer((_) async => _review(status: ReviewStatus.pending));
    when(() => repository.approveReview('r1'))
        .thenAnswer((_) async => _review(status: ReviewStatus.approved));

    final cubit = MerchantReviewDetailCubit(repository: repository);

    await tester.pumpWidget(
      MaterialApp(
        home: MerchantReviewDetailScreen(
          reviewId: 'r1',
          cubit: cubit,
          roleOverride: AppRole.admin,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Great Fit'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(find.text('Approve Review'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Approve'),
      ),
    );
    await tester.pumpAndSettle();

    verify(() => repository.approveReview('r1')).called(1);
    expect(find.text('Approved'), findsOneWidget);
  });

  testWidgets('MerchantReviewDetailScreen validates reject notes and hides buttons for Support',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => repository.getReviewById('r1'))
        .thenAnswer((_) async => _review(status: ReviewStatus.pending));
    when(() => repository.rejectReview('r1', 'Inappropriate'))
        .thenAnswer((_) async => _review(status: ReviewStatus.rejected));

    final cubitSupport = MerchantReviewDetailCubit(repository: repository);
    await tester.pumpWidget(
      MaterialApp(
        home: MerchantReviewDetailScreen(
          reviewId: 'r1',
          cubit: cubitSupport,
          roleOverride: AppRole.support,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Approve'), findsNothing);
    expect(find.text('Reject'), findsNothing);

    final cubitAdmin = MerchantReviewDetailCubit(repository: repository);
    await tester.pumpWidget(
      MaterialApp(
        home: MerchantReviewDetailScreen(
          reviewId: 'r1',
          cubit: cubitAdmin,
          roleOverride: AppRole.storeManager,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();

    // Submit empty notes -> validation error
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Reject'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Please provide moderation notes.'), findsOneWidget);

    // Enter valid notes and submit
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'Inappropriate',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Reject'),
      ),
    );
    await tester.pumpAndSettle();

    verify(() => repository.rejectReview('r1', 'Inappropriate')).called(1);
    expect(find.text('Rejected'), findsOneWidget);
  });
}
