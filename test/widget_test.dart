import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scrape_intelligence/app.dart';
import 'package:scrape_intelligence/core/theme/app_theme.dart';
import 'package:scrape_intelligence/features/scrape/data/bright_data_client.dart';
import 'package:scrape_intelligence/features/scrape/data/product_repository_impl.dart';
import 'package:scrape_intelligence/features/scrape/presentation/widgets/product_card.dart';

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
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Scrape Intelligence'), findsOneWidget);
  }

  testWidgets('shows dashboard title and product snapshot', (tester) async {
    await pumpApp(tester);

    expect(find.text('Turn any web page into structured data'), findsOneWidget);
    expect(find.text('Aurora Wireless Headphones'), findsWidgets);
    expect(find.text('Verified snapshot'), findsOneWidget);
    expect(find.textContaining(r'$172.40'), findsOneWidget);
    expect(find.text('Collected 5 fields  ✓'), findsOneWidget);
  });

  testWidgets('developer details reveal the collector id', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Developer details'));
    await tester.pump();

    expect(find.text('c_mt0e2taf22tsir2jsj'), findsOneWidget);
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

    expect(find.text('Awaiting live run'), findsOneWidget);
    expect(find.text('Pulse Smartwatch'), findsWidgets);
    expect(find.text('Verified snapshot'), findsNothing);
    expect(
      find.textContaining('No verified snapshot for this page yet'),
      findsOneWidget,
    );
    expect(
      find.textContaining('This page has no saved snapshot'),
      findsOneWidget,
    );
    expect(find.text('View source page'), findsWidgets);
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

  testWidgets('self-heal tab shows before and after fields', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Self-heal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('What changed'), findsOneWidget);
    expect(find.textContaining('BEFORE'), findsOneWidget);
    expect(find.textContaining('AFTER'), findsOneWidget);
    expect(find.text('Saved the fix'), findsOneWidget);
    expect(find.text('c_mt0e2taf22tsir2jsj'), findsOneWidget);
    expect(
      find.textContaining('the first template only asked for name and price'),
      findsOneWidget,
    );

    await tester.tap(find.text('View raw JSON'));
    await tester.pump();
    expect(find.textContaining('https://.../headphones.jpg'), findsNothing);
    expect(
      find.textContaining(
        'https://loremflickr.com/800/800/headphones,audio?lock=0011&v=134',
      ),
      findsOneWidget,
    );
  });

  testWidgets('compact phone layout still shows core dashboard content', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(390, 844));

    expect(find.text('Scrape Intelligence'), findsOneWidget);
    expect(find.text('Turn any web page into structured data'), findsOneWidget);
    expect(find.text('Live scrape'), findsOneWidget);
    expect(find.text('Aurora Wireless Headphones'), findsWidgets);
    expect(find.text('CHOOSE A PAGE'), findsOneWidget);
  });

  testWidgets('tablet layout keeps the product tagline', (tester) async {
    await pumpApp(tester, size: const Size(834, 1112));

    expect(find.text('Scrape Intelligence'), findsOneWidget);
    expect(find.text('Live scrape'), findsOneWidget);
    expect(
      find.text('Turn any web page into structured data'),
      findsOneWidget,
    );
  });

  testWidgets('view source page confirms the destination before leaving', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDarkTheme(),
        home: const Scaffold(
          body: SourceLink(
            label: 'View source page',
            url: 'https://shopalto.xyz/product/aurora-wireless-headphones',
            name: 'Aurora Wireless Headphones',
          ),
        ),
      ),
    );

    await tester.tap(find.text('View source page'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Open source page'), findsOneWidget);
    expect(
      find.text('You’re leaving Scrape Intelligence to visit:'),
      findsOneWidget,
    );
    expect(
      find.text('shopalto.xyz/product/aurora-wireless-headphones'),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Open page'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Open source page'), findsNothing);
  });
}
