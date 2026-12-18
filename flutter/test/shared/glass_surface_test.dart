import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motionfit/core/theme/wise_dimens.dart';
import 'package:motionfit/core/theme/wise_glass_tokens.dart';
import 'package:motionfit/core/theme/wise_theme.dart';
import 'package:motionfit/shared/navigation/top_destination.dart';
import 'package:motionfit/shared/widgets/floating_nav_bar.dart';
import 'package:motionfit/shared/widgets/glass_surface.dart';

Widget _host(Widget child, {bool disableAnimations = false}) {
  return MaterialApp(
    theme: motionfitTheme(),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  group('Wise glass tokens', () {
    test('are registered on the Wise theme with distinct fills', () {
      final tokens = motionfitTheme().extension<WiseGlassTokens>();

      expect(tokens, isNotNull);
      expect(tokens!.blur, 20);
      expect(tokens.navBlur, greaterThan(tokens.blur));
      expect(tokens.shadow.a, closeTo(0.3, 0.02));
      expect(tokens.surfaceTop, isNot(equals(tokens.surfaceBottom)));
      expect(tokens.navTop, isNot(equals(tokens.surfaceTop)));
      expect(tokens.heroTop, isNot(equals(tokens.surfaceTop)));
    });

    testWidgets('resolve through the theme and fall back to the dark preset', (
      tester,
    ) async {
      late WiseGlassTokens tokens;
      await tester.pumpWidget(
        MaterialApp(
          theme: motionfitTheme(),
          home: Builder(
            builder: (BuildContext context) {
              tokens = WiseGlassTokens.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(tokens.surfaceTop, WiseGlassTokens.dark.surfaceTop);
    });
  });

  group('GlassSurface', () {
    testWidgets('renders its child inside a clipped backdrop blur', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const Center(
            child: SizedBox(
              width: 320,
              child: GlassCard(child: Text('Recovery score')),
            ),
          ),
        ),
      );

      expect(find.text('Recovery score'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(GlassSurface),
          matching: find.byType(ClipRRect),
        ),
        findsOneWidget,
      );
    });

    testWidgets('supports the hero tone for focal panels', (tester) async {
      await tester.pumpWidget(
        _host(
          const Center(
            child: SizedBox(
              width: 320,
              child: GlassCard(tone: GlassTone.hero, child: Text('Steps')),
            ),
          ),
        ),
      );

      final surface = tester.widget<GlassSurface>(find.byType(GlassSurface));
      expect(surface.tone, GlassTone.hero);
      expect(find.text('Steps'), findsOneWidget);
    });

    testWidgets('the backdrop paints and hosts content without semantics', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const WiseGlassBackdrop(child: Center(child: Text('Today')))),
      );

      expect(find.text('Today'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('Glass navigation', () {
    testWidgets('keeps five labels usable at 360dp and 1.3x text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      TopDestination? chosen;
      await tester.pumpWidget(
        MaterialApp(
          theme: motionfitTheme(),
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: 320,
                    child: FloatingNavBar(
                      selected: TopDestination.today,
                      onSelect: (TopDestination value) => chosen = value,
                      glass: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      for (final destination in TopDestination.values) {
        expect(find.text(destination.label), findsOneWidget);
        final size = tester.getSize(
          find.byKey(ValueKey<String>(destination.testTag)),
        );
        expect(size.width, greaterThanOrEqualTo(WiseDimens.touchMin));
        expect(size.height, greaterThanOrEqualTo(WiseDimens.touchMin));
      }

      await tester.tap(find.byKey(const ValueKey<String>('nav_progress')));
      expect(chosen, TopDestination.progress);
    });

    testWidgets('drops the highlight animation under reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const Center(
            child: SizedBox(
              width: 350,
              child: FloatingNavBar(
                selected: TopDestination.workouts,
                onSelect: _ignoreDestination,
                glass: true,
              ),
            ),
          ),
          disableAnimations: true,
        ),
      );

      final highlight = tester.widget<AnimatedPositioned>(
        find.byType(AnimatedPositioned),
      );
      expect(highlight.duration, Duration.zero);
    });
  });
}

void _ignoreDestination(TopDestination _) {}
