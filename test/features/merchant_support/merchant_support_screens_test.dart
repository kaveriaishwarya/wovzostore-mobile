import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wovzo_mobile/features/merchant_support/presentation/bloc/merchant_support_detail_cubit.dart';
import 'package:wovzo_mobile/features/merchant_support/presentation/bloc/merchant_support_list_cubit.dart';
import 'package:wovzo_mobile/features/merchant_support/presentation/screens/merchant_support_detail_screen.dart';
import 'package:wovzo_mobile/features/merchant_support/presentation/screens/merchant_support_list_screen.dart';

import 'merchant_support_cubits_test.dart';

void main() {
  group('Merchant Support UI Tests', () {
    late FakeMerchantSupportRepository repository;
    late MerchantSupportListCubit listCubit;
    late MerchantSupportDetailCubit detailCubit;

    setUp(() {
      repository = FakeMerchantSupportRepository();
      listCubit = MerchantSupportListCubit(repository: repository);
      detailCubit = MerchantSupportDetailCubit(repository: repository);
    });

    tearDown(() {
      listCubit.close();
      detailCubit.close();
    });

    testWidgets('MerchantSupportListScreen renders tickets and navigates on tap', (tester) async {
      String? tappedTicketId;
      await tester.pumpWidget(
        MaterialApp(
          home: MerchantSupportListScreen(
            cubit: listCubit,
            onTicketTap: (id) => tappedTicketId = id,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('TKT-1001'), findsOneWidget);
      expect(find.text('Missing item in order'), findsOneWidget);
      expect(find.textContaining('Asha Buyer'), findsOneWidget);

      await tester.tap(find.text('Missing item in order'));
      await tester.pump();
      expect(tappedTicketId, 't1');
    });

    testWidgets('MerchantSupportDetailScreen renders conversation, internal note toggle, and attachment upload', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MerchantSupportDetailScreen(
            ticketId: 't1',
            cubit: detailCubit,
            onPickAttachment: () async => const PickedSupportFile(
              fileName: 'receipt.pdf',
              bytes: [0x25, 0x50, 0x44, 0x46],
              contentType: 'application/pdf',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('TKT-1001'), findsOneWidget);
      expect(find.text('Please help!'), findsOneWidget);

      // Toggle internal note and send
      await tester.tap(find.byKey(const Key('internal_note_switch')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('support_reply_field')),
        'Internal staff note',
      );
      await tester.tap(find.byKey(const Key('send_reply_button')));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(find.text('Internal staff note'), findsOneWidget);
      expect(find.textContaining('Internal Note'), findsOneWidget);

      // Scroll back up to attachment card and upload attachment
      await tester.drag(find.byType(ListView), const Offset(0, 300));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('attach_file_button')));
      await tester.pumpAndSettle();

      expect(find.text('receipt.pdf'), findsOneWidget);
    });
  });
}
