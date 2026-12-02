import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_builder2/responsive_builder2.dart';

void main() {
  tearDown(() => ResponsiveSizingConfig.instance.isWebOrDesktop = null);

  group('ResponsiveSizingConfig.isWebOrDesktop', () {
    test('defaults to null', () {
      expect(ResponsiveSizingConfig.instance.isWebOrDesktop, isNull);
    });

    test('false classifies both orientations by shortestSide as tablet', () {
      ResponsiveSizingConfig.instance.isWebOrDesktop = false;
      expect(getDeviceType(const Size(800, 1280)), DeviceScreenType.tablet);
      expect(getDeviceType(const Size(1280, 800)), DeviceScreenType.tablet);
    });

    test('true classifies 1280x800 as desktop', () {
      ResponsiveSizingConfig.instance.isWebOrDesktop = true;
      expect(getDeviceType(const Size(1280, 800)), DeviceScreenType.desktop);
    });

    test('per-call argument beats the global override', () {
      ResponsiveSizingConfig.instance.isWebOrDesktop = false;
      expect(
        getDeviceType(const Size(1280, 800), null, true),
        DeviceScreenType.desktop,
      );
      ResponsiveSizingConfig.instance.isWebOrDesktop = true;
      expect(
        getDeviceType(const Size(1280, 800), null, false),
        DeviceScreenType.tablet,
      );
    });

    test('override applies to getRefinedSize', () {
      // Width 1280 on desktop is desktopSmall; shortestSide 800 on mobile is
      // tabletNormal.
      ResponsiveSizingConfig.instance.isWebOrDesktop = true;
      expect(getRefinedSize(const Size(1280, 800)), RefinedSize.small);
      ResponsiveSizingConfig.instance.isWebOrDesktop = false;
      expect(getRefinedSize(const Size(1280, 800)), RefinedSize.normal);
    });

    test('resetting to null restores platform detection', () {
      final detected = getDeviceType(const Size(1280, 800));
      ResponsiveSizingConfig.instance.isWebOrDesktop =
          !(detected == DeviceScreenType.desktop);
      expect(getDeviceType(const Size(1280, 800)), isNot(detected));
      ResponsiveSizingConfig.instance.isWebOrDesktop = null;
      expect(getDeviceType(const Size(1280, 800)), detected);
    });

    testWidgets('ScreenTypeLayout.builder2 picks tablet under override false', (
      tester,
    ) async {
      ResponsiveSizingConfig.instance.isWebOrDesktop = false;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1280, 800)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ScreenTypeLayout.builder2(
              phone: (_, __) => const Text('phone'),
              tablet: (_, __) => const Text('tablet'),
              desktop: (_, __) => const Text('desktop'),
            ),
          ),
        ),
      );
      expect(find.text('tablet'), findsOneWidget);
      expect(find.text('desktop'), findsNothing);
    });
  });
}
