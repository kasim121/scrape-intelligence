import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrape_intelligence/core/layout/app_layout.dart';

void main() {
  test('classifies phone, tablet, and desktop widths', () {
    expect(AppLayout.fromWidth(390).breakpoint, AppBreakpoint.compact);
    expect(AppLayout.fromWidth(834).breakpoint, AppBreakpoint.medium);
    expect(AppLayout.fromWidth(1280).breakpoint, AppBreakpoint.expanded);
    expect(AppLayout.fromWidth(1099).useDesktopDash, isFalse);
    expect(AppLayout.fromWidth(1100).useDesktopDash, isTrue);
  });

  test('phone stacks the photo; tablet and desktop put it beside details', () {
    final phone = ProductSplit.from(const BoxConstraints.tightFor(width: 390));
    final tablet = ProductSplit.from(const BoxConstraints.tightFor(width: 800));
    final desktop = ProductSplit.from(const BoxConstraints.tightFor(width: 1100));

    expect(phone.sideBySide, isFalse);
    expect(tablet.sideBySide, isTrue);
    expect(desktop.sideBySide, isTrue);
    expect(phone.imageWidth, 390);
    expect(tablet.imageWidth, 368);
    expect(desktop.imageWidth, 440);
  });

  test('full-page desktop puts the photo beside the details', () {
    expect(
      ProductSplit.useSideBySide(
        true,
        const BoxConstraints.tightFor(width: 1100, height: 800),
      ),
      isTrue,
    );
    expect(
      ProductSplit.useSideBySide(
        false,
        const BoxConstraints.tightFor(width: 1100, height: 800),
      ),
      isFalse,
    );
    expect(
      ProductSplit.useSideBySide(
        true,
        const BoxConstraints.tightFor(width: 390, height: 800),
      ),
      isFalse,
    );
  });

  test('phone photos are square; iPad Mini keeps a tall enough frame', () {
    expect(ProductSplit.stackImageHeight(390), 390);
    expect(ProductSplit.stackImageHeight(420), 420);
    expect(ProductSplit.stackImageHeight(768), 520);
    expect(ProductSplit.stackImageHeight(800), 520);
  });
}
