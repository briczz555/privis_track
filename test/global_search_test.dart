import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privis_track/core/theme/app_theme.dart';
import 'package:privis_track/features/global_search/domain/entities/global_search_result_entity.dart';
import 'package:privis_track/features/global_search/domain/repositories/global_search_repository.dart';
import 'package:privis_track/features/global_search/presentation/providers/global_search_provider.dart';
import 'package:privis_track/features/global_search/presentation/screens/global_search_screen.dart';

import 'support/fakes.dart';
import 'support/fixtures.dart';

Widget _app(FakeGlobalSearchRepository repository) => ProviderScope(
  overrides: [
    globalSearchRepositoryProvider.overrideWith((ref) => repository),
  ],
  child: MaterialApp(theme: AppTheme.light, home: const GlobalSearchScreen()),
);

Future<void> _type(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField).first, query);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    // layar lebar supaya hasil tidak terpotong
    // (view direset otomatis oleh addTearDown di tiap test)
  });

  testWidgets('menampilkan petunjuk sebelum ada kata kunci', (tester) async {
    await tester.pumpWidget(
      _app(FakeGlobalSearchRepository(result: testGlobalSearchResult)),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Cari proyek, meeting, atau dokumen'),
      findsOneWidget,
    );
    expect(find.text('Proyek'), findsNothing);
  });

  testWidgets('mencari setelah debounce dan menampilkan tiga kategori', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repository = FakeGlobalSearchRepository(
      result: testGlobalSearchResult,
    );

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await _type(tester, 'ecom');

    expect(repository.queries, contains('ecom'));
    expect(find.text('PRJ-001 · E-Commerce App'), findsOneWidget);
    expect(find.text('Meeting Mingguan'), findsOneWidget);
    expect(find.text('SRS Document.pdf'), findsOneWidget);
    expect(find.text('Proyek'), findsOneWidget);
    expect(find.text('Meeting'), findsOneWidget);
    expect(find.text('Dokumen'), findsOneWidget);
  });

  testWidgets('menampilkan pesan saat tidak ada hasil', (tester) async {
    final repository = FakeGlobalSearchRepository(
      result: const GlobalSearchResult(
        query: 'zzz',
        projects: [],
        meetings: [],
        documents: [],
      ),
    );

    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await _type(tester, 'zzz');

    expect(find.text('Tidak ada hasil untuk "zzz"'), findsOneWidget);
  });

  testWidgets('memakai circular loading, bukan linear progress', (
    tester,
  ) async {
    final repository = _PendingSearchRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          globalSearchRepositoryProvider.overrideWith((ref) => repository),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const GlobalSearchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'ecom');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
}

class _PendingSearchRepository implements GlobalSearchRepository {
  final _completer = Completer<GlobalSearchResult>();

  @override
  Future<GlobalSearchResult> search(String query) => _completer.future;
}
