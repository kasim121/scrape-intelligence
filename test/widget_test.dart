import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scrape_intelligence/app.dart';
import 'package:scrape_intelligence/features/scrape/data/bright_data_client.dart';
import 'package:scrape_intelligence/features/scrape/data/product_repository_impl.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Size size = const Size(1200, 1800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = ProductRepositoryImpl(
      client: BrightDataClient(),
      loadSnapshotJson: () => rootBundle.loadString('assets/sample_run.json'),
    );
    addTearDown(repository.dispose);

    await tester.pumpWidget(ScrapeIntelligenceApp(repository: repository));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('c_mt0e2taf22tsir2jsj'), findsOneWidget);
  }

  testWidgets('shows dashboard title and collector id', (tester) async {
    await pumpApp(tester);

    expect(find.text('Scrape Intelligence'), findsOneWidget);
    expect(find.text('c_mt0e2taf22tsir2jsj'), findsOneWidget);
    expect(find.text('Aurora Wireless Headphones'), findsWidgets);
    expect(find.text('VERIFIED SNAPSHOT'), findsOneWidget);
    expect(find.textContaining(r'$172.40'), findsOneWidget);
  });

  testWidgets('other catalog pages do not reuse the headphones snapshot', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(
      find.byKey(
        const ValueKey(
          'https://shopalto.xyz/product/pulse-smartwatch',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('AWAITING LIVE RUN'), findsOneWidget);
    expect(find.text('Pulse Smartwatch'), findsWidgets);
    expect(find.text('VERIFIED SNAPSHOT'), findsNothing);
    expect(
      find.textContaining('shopalto.xyz/product/pulse-smartwatch'),
      findsOneWidget,
    );
  });

  testWidgets('theme toggle switches to light mode', (tester) async {
    await pumpApp(tester);

    expect(find.byTooltip('Switch to light theme'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('theme-toggle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byTooltip('Switch to dark theme'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Scrape Intelligence'))).brightness,
      Brightness.light,
    );
  });

  testWidgets('self-heal tab shows before and after schema', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Self-heal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Self-heal proof'), findsOneWidget);
    expect(find.textContaining('BEFORE'), findsOneWidget);
    expect(find.textContaining('AFTER'), findsOneWidget);
    expect(find.textContaining('save_new_template'), findsOneWidget);
  });

  testWidgets('compact phone layout still shows core dashboard content', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(390, 844));

    expect(find.text('Scrape Intelligence'), findsOneWidget);
    expect(find.text('Bright Data Scraper Studio'), findsOneWidget);
    expect(find.text('Live scrape'), findsOneWidget);
    expect(find.text('Run collector'), findsOneWidget);
    expect(find.text('Aurora Wireless Headphones'), findsWidgets);
  });

  testWidgets('tablet layout keeps the full studio subtitle', (tester) async {
    await pumpApp(tester, size: const Size(834, 1112));

    expect(find.text('Scrape Intelligence'), findsOneWidget);
    expect(find.text('Live scrape'), findsOneWidget);
    expect(
      find.text('Into the Scrape-Verse  ·  Bright Data Scraper Studio'),
      findsOneWidget,
    );
  });
}
