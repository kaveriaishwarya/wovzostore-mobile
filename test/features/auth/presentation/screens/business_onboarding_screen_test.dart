import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wovzo_mobile/features/auth/presentation/screens/business_onboarding_screen.dart';
import 'package:wovzo_mobile/features/store_context/domain/repositories/store_repository.dart';
import 'package:wovzo_mobile/features/store_context/presentation/bloc/store_context_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockStoreRepository extends Mock implements StoreRepository {}
class MockStoreContextCubit extends Mock implements StoreContextCubit {}

void main() {
  late MockStoreRepository mockRepository;
  late MockStoreContextCubit mockCubit;

  setUp(() {
    mockRepository = MockStoreRepository();
    mockCubit = MockStoreContextCubit();
  });

  Widget createWidgetUnderTest() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<StoreContextCubit>.value(value: mockCubit),
      ],
      child: RepositoryProvider<StoreRepository>.value(
        value: mockRepository,
        child: const MaterialApp(
          home: BusinessOnboardingScreen(),
        ),
      ),
    );
  }

  testWidgets('Renders fields correctly', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    expect(find.text('Store Name'), findsOneWidget);
    expect(find.text('Store Slug (URL)'), findsOneWidget);
    expect(find.text('Create Store'), findsOneWidget);
  });
}
