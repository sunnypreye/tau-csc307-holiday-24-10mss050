import 'package:app1_student_pass/design/palette.dart';
import 'package:app1_student_pass/design/theme_controller.dart';
import 'package:app1_student_pass/domain/student_profile.dart';
import 'package:app1_student_pass/screens/pass_screen.dart';
import 'package:app1_student_pass/widgets/academic_panel.dart';
import 'package:app1_student_pass/widgets/bio_panel.dart';
import 'package:app1_student_pass/widgets/contact_panel.dart';
import 'package:app1_student_pass/widgets/pass_header.dart';
import 'package:app1_student_pass/widgets/student_id_card.dart';
import 'package:app1_student_pass/widgets/theme_toggle.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_pass.dart';

void main() {
  group('Campus Pass — confirmed profile', () {
    testWidgets('opens directly on the full digital ID in Light Mode', (
      tester,
    ) async {
      await pumpPass(tester, size: const Size(430, 932));

      // Brand bar and theme control.
      expect(find.byType(PassHeader), findsOneWidget);
      expect(find.text('CAMPUS PASS'), findsOneWidget);
      expect(find.text('Student Digital ID'), findsOneWidget);
      expect(find.byType(ThemeToggle), findsOneWidget);

      // Student ID card.
      final card = find.byKey(StudentIdCard.cardKey);
      expect(card, findsOneWidget);
      for (final text in [
        'THOMAS ADEWUMI UNIVERSITY',
        'Student Pass',
        'Joel Olubusoro Igbekele',
        'Known as Joe',
        '24/10mss050',
        'JI',
      ]) {
        expect(
          find.descendant(of: card, matching: find.text(text)),
          findsOneWidget,
          reason: '"$text" should appear on the ID card.',
        );
      }
      expect(
        find.descendant(of: card, matching: find.text('Software Engineering')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('300 Level')),
        findsOneWidget,
      );

      // About panel.
      expect(find.text('About Joe'), findsOneWidget);
      expect(
        find.text(
          'Software Engineering student at Thomas Adewumi University, '
          'currently taking TAU-CSC 307 — Mobile App Development with Flutter.',
        ),
        findsOneWidget,
      );

      // Academic record.
      expect(find.byKey(AcademicPanel.levelRowKey), findsOneWidget);
      expect(find.byKey(AcademicPanel.departmentRowKey), findsOneWidget);
      expect(find.byKey(AcademicPanel.courseRowKey), findsOneWidget);
      expect(find.byKey(AcademicPanel.universityRowKey), findsOneWidget);
      expect(find.text('300 Level'), findsNWidgets(2));
      expect(find.text('Software Engineering'), findsNWidgets(2));
      expect(
        find.text('TAU-CSC 307 — Mobile App Development with Flutter'),
        findsNWidgets(2),
      );
      expect(find.text('Thomas Adewumi University'), findsOneWidget);

      // Contact panel.
      expect(find.text('joeloluwaseun51@gmail.com'), findsOneWidget);
      expect(find.text('09101512770'), findsOneWidget);
      expect(find.byKey(ContactPanel.copyEmailKey), findsOneWidget);
      expect(find.byKey(ContactPanel.copyPhoneKey), findsOneWidget);
      expect(find.byKey(ContactPanel.copyGithubKey), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(ContactPanel.githubRowKey),
          matching: find.text(StudentProfile.notProvided),
        ),
        findsOneWidget,
      );
      expect(find.text(StudentProfile.notProvided), findsOneWidget);

      // Initial appearance follows the device (light).
      expect(appThemeMode(tester), ThemeMode.system);
      expect(screenBrightness(tester), Brightness.light);
      expect(backgroundColors(tester), [
        PassPalette.light.background,
        PassPalette.light.backgroundAlt,
      ]);
      expect(find.byType(PassScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('avatar shows JI initials and has an image semantic label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpPass(tester);

      final avatar = find.byKey(StudentIdCard.avatarKey);
      expect(avatar, findsOneWidget);
      expect(
        find.descendant(of: avatar, matching: find.text('JI')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Profile avatar with initials JI'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets(
      'replaces the entire palette when switching Light → Dark → Light',
      (tester) async {
        final controller = ThemeControllerForTest.create();
        await pumpPass(tester, controller: controller.value);
        addTearDown(controller.value.dispose);

        expect(appThemeMode(tester), ThemeMode.system);
        expect(screenBrightness(tester), Brightness.light);
        var toggle = tester.widget<Switch>(find.byKey(ThemeToggle.switchKey));
        expect(toggle.value, isFalse);
        expect(backgroundColors(tester), [
          PassPalette.light.background,
          PassPalette.light.backgroundAlt,
        ]);
        expect(
          tester.widget<Text>(find.text('CAMPUS PASS')).style?.color,
          PassPalette.light.ink,
        );
        expect(
          tester
              .widget<Text>(find.text('Joel Olubusoro Igbekele'))
              .style
              ?.color,
          const Color(0xFFFFFBF2),
        );

        // Light → Dark.
        await tester.tap(find.byKey(ThemeToggle.switchKey));
        await tester.pumpAndSettle();

        expect(controller.value.mode, ThemeMode.dark);
        expect(appThemeMode(tester), ThemeMode.dark);
        expect(screenBrightness(tester), Brightness.dark);
        toggle = tester.widget<Switch>(find.byKey(ThemeToggle.switchKey));
        expect(toggle.value, isTrue);
        expect(backgroundColors(tester), [
          PassPalette.dark.background,
          PassPalette.dark.backgroundAlt,
        ]);
        expect(
          tester.widget<Text>(find.text('CAMPUS PASS')).style?.color,
          PassPalette.dark.ink,
        );
        final bioCard = tester.widget<Container>(
          find
              .descendant(
                of: find.byKey(BioPanel.panelKey),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(
          (bioCard.decoration! as BoxDecoration).color,
          PassPalette.dark.surface,
        );

        // Profile content is still fully present in Dark Mode.
        expect(find.text('Joel Olubusoro Igbekele'), findsOneWidget);
        expect(find.text('24/10mss050'), findsOneWidget);
        expect(find.text('joeloluwaseun51@gmail.com'), findsOneWidget);
        expect(find.text(StudentProfile.notProvided), findsOneWidget);

        // Dark → Light.
        await tester.tap(find.byKey(ThemeToggle.switchKey));
        await tester.pumpAndSettle();

        expect(controller.value.mode, ThemeMode.light);
        expect(screenBrightness(tester), Brightness.light);
        toggle = tester.widget<Switch>(find.byKey(ThemeToggle.switchKey));
        expect(toggle.value, isFalse);
        expect(backgroundColors(tester), [
          PassPalette.light.background,
          PassPalette.light.backgroundAlt,
        ]);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'starts in Dark Mode on a dark device and can switch to Light',
      (tester) async {
        await pumpPass(tester, brightness: Brightness.dark);

        expect(appThemeMode(tester), ThemeMode.system);
        expect(screenBrightness(tester), Brightness.dark);
        expect(
          tester.widget<Switch>(find.byKey(ThemeToggle.switchKey)).value,
          isTrue,
        );
        expect(backgroundColors(tester), [
          PassPalette.dark.background,
          PassPalette.dark.backgroundAlt,
        ]);

        await tester.tap(find.byKey(ThemeToggle.switchKey));
        await tester.pumpAndSettle();

        // The manual choice overrides the still-dark device preference.
        expect(tester.platformDispatcher.platformBrightness, Brightness.dark);
        expect(appThemeMode(tester), ThemeMode.light);
        expect(screenBrightness(tester), Brightness.light);
        expect(
          tester.widget<Switch>(find.byKey(ThemeToggle.switchKey)).value,
          isFalse,
        );
        expect(backgroundColors(tester), [
          PassPalette.light.background,
          PassPalette.light.backgroundAlt,
        ]);
        expect(find.text('Joel Olubusoro Igbekele'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('the Day/Night switch exposes label, state and tap action', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final controller = ThemeControllerForTest.create();
      await pumpPass(tester, controller: controller.value);
      addTearDown(controller.value.dispose);

      final finder = find.semantics.byLabel('Dark mode');
      expect(finder.evaluate(), hasLength(1));
      final node = tester.getSemantics(find.byKey(ThemeToggle.semanticsKey));
      expect(
        node,
        matchesSemantics(
          label: 'Dark mode',
          isToggled: false,
          hasToggledState: true,
          hasTapAction: true,
          isEnabled: true,
          hasEnabledState: true,
        ),
      );

      tester.semantics.tap(finder);
      await tester.pumpAndSettle();

      expect(controller.value.mode, ThemeMode.dark);
      expect(screenBrightness(tester), Brightness.dark);
      final toggledNode = tester.getSemantics(
        find.byKey(ThemeToggle.semanticsKey),
      );
      expect(
        toggledNode,
        matchesSemantics(
          label: 'Dark mode',
          isToggled: true,
          hasToggledState: true,
          hasTapAction: true,
          isEnabled: true,
          hasEnabledState: true,
        ),
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  });

  group('Campus Pass — contact actions', () {
    late List<MethodCall> platformCalls;

    setUp(() {
      platformCalls = <MethodCall>[];
    });

    void mockClipboard(WidgetTester tester) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            platformCalls.add(call);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
    }

    testWidgets('copies the confirmed email and confirms with a SnackBar', (
      tester,
    ) async {
      mockClipboard(tester);
      await pumpPass(tester, size: const Size(430, 932));

      await tapVisible(tester, find.byKey(ContactPanel.copyEmailKey));

      expect(platformCalls, hasLength(1));
      expect(platformCalls.single.arguments, {
        'text': 'joeloluwaseun51@gmail.com',
      });
      expect(find.text('Email copied to clipboard'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.byIcon(Icons.copy_rounded), findsNWidgets(2));
    });

    testWidgets('copies the confirmed phone number and replaces the SnackBar', (
      tester,
    ) async {
      mockClipboard(tester);
      await pumpPass(tester, size: const Size(430, 932));

      await tapVisible(tester, find.byKey(ContactPanel.copyPhoneKey));
      expect(platformCalls.single.arguments, {'text': '09101512770'});
      expect(find.text('Phone copied to clipboard'), findsOneWidget);

      await tapVisible(tester, find.byKey(ContactPanel.copyEmailKey));
      await tester.pumpAndSettle();

      expect(platformCalls, hasLength(2));
      expect(platformCalls.last.arguments, {
        'text': 'joeloluwaseun51@gmail.com',
      });
      expect(find.text('Phone copied to clipboard'), findsNothing);
      expect(find.text('Email copied to clipboard'), findsOneWidget);
    });

    testWidgets('GitHub placeholder has no copy action', (tester) async {
      mockClipboard(tester);
      await pumpPass(tester);

      final githubRow = find.byKey(ContactPanel.githubRowKey);
      expect(githubRow, findsOneWidget);
      expect(
        find.descendant(of: githubRow, matching: find.byType(IconButton)),
        findsNothing,
      );
      expect(find.byKey(ContactPanel.copyGithubKey), findsNothing);
      expect(platformCalls, isEmpty);
    });
  });

  group('Campus Pass — unconfirmed details stay private', () {
    const incomplete = StudentProfile(
      fullName: 'Joe Sample',
      preferredName: 'Joe',
      matricNumber: '24/10test001',
      department: 'Software Engineering',
      institution: 'Thomas Adewumi University',
      course: 'TAU-CSC 307 — Mobile App Development with Flutter',
      biography: 'Test biography for widget verification.',
    );

    testWidgets('hides Level and shows placeholders when nothing is supplied', (
      tester,
    ) async {
      await pumpPass(tester, profile: incomplete);

      expect(find.text('Joe Sample'), findsOneWidget);
      expect(find.text('JS'), findsOneWidget);

      // Level is omitted from both the card and the academic panel.
      expect(find.text('LEVEL'), findsNothing);
      expect(find.byKey(AcademicPanel.levelRowKey), findsNothing);
      expect(find.textContaining('Level'), findsNothing);

      // Every contact row falls back to the neutral placeholder.
      expect(find.text(StudentProfile.notProvided), findsNWidgets(3));
      expect(find.byKey(ContactPanel.copyEmailKey), findsNothing);
      expect(find.byKey(ContactPanel.copyPhoneKey), findsNothing);
      expect(find.byKey(ContactPanel.copyGithubKey), findsNothing);
      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('shows a supplied GitHub handle with a copy action', (
      tester,
    ) async {
      const withGithub = StudentProfile(
        fullName: 'Joe Sample',
        preferredName: 'Joe',
        matricNumber: '24/10test001',
        department: 'Software Engineering',
        institution: 'Thomas Adewumi University',
        course: 'TAU-CSC 307 — Mobile App Development with Flutter',
        biography: 'Test biography for widget verification.',
        level: '200 Level',
        email: 'joe@example.com',
        phone: '+234 800 000 0000',
        github: 'joe-dev',
      );
      await pumpPass(tester, profile: withGithub);

      expect(find.text('joe@example.com'), findsOneWidget);
      expect(find.text('+234 800 000 0000'), findsOneWidget);
      expect(find.text('joe-dev'), findsOneWidget);
      expect(find.text('200 Level'), findsNWidgets(2));
      expect(find.text(StudentProfile.notProvided), findsNothing);
      expect(find.byKey(ContactPanel.copyGithubKey), findsOneWidget);
      expect(find.byIcon(Icons.copy_rounded), findsNWidgets(3));
    });
  });

  group('Campus Pass — responsive layouts', () {
    const sizes = <String, Size>{
      'small phone 320x568': Size(320, 568),
      'phone 375x812': Size(375, 812),
      'large phone 412x915': Size(412, 915),
      'tablet 834x1112': Size(834, 1112),
      'desktop 1280x900': Size(1280, 900),
    };

    for (final entry in sizes.entries) {
      testWidgets('renders and switches themes on ${entry.key}', (
        tester,
      ) async {
        await pumpPass(tester, size: entry.value);

        final switchFinder = find.byKey(ThemeToggle.switchKey);
        expect(switchFinder.hitTestable(), findsOneWidget);
        expect(
          tester.getRect(switchFinder).right,
          lessThanOrEqualTo(entry.value.width),
        );
        expect(find.text('Joel Olubusoro Igbekele'), findsOneWidget);
        expect(find.text('JI'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(switchFinder);
        await tester.pumpAndSettle();
        expect(screenBrightness(tester), Brightness.dark);
        expect(tester.takeException(), isNull);

        // The whole page scrolls to the last contact row without overflow.
        await tester.ensureVisible(find.byKey(ContactPanel.githubRowKey));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byKey(ContactPanel.githubRowKey)).bottom,
          lessThanOrEqualTo(entry.value.height + 0.5),
        );
        expect(find.text(StudentProfile.notProvided), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('uses a single column on phones and tablets', (tester) async {
      for (final size in const [
        Size(320, 568),
        Size(430, 932),
        Size(834, 1112),
      ]) {
        await pumpPass(tester, size: size);
        expect(find.byKey(PassScreen.singleColumnLayoutKey), findsOneWidget);
        expect(find.byKey(PassScreen.twoColumnLayoutKey), findsNothing);

        final card = tester.getRect(find.byKey(StudentIdCard.cardKey));
        final bio = tester.getRect(find.byKey(BioPanel.panelKey));
        expect(bio.top, greaterThan(card.bottom));
        expect(card.width, greaterThan(size.width * 0.85));
      }
    });

    testWidgets('places the ID card beside the detail panels on desktop', (
      tester,
    ) async {
      await pumpPass(tester, size: const Size(1280, 900));

      expect(find.byKey(PassScreen.twoColumnLayoutKey), findsOneWidget);
      expect(find.byKey(PassScreen.singleColumnLayoutKey), findsNothing);

      final card = tester.getRect(find.byKey(StudentIdCard.cardKey));
      final bio = tester.getRect(find.byKey(BioPanel.panelKey));
      final academic = tester.getRect(find.byKey(AcademicPanel.panelKey));
      final contact = tester.getRect(find.byKey(ContactPanel.panelKey));
      expect(card.right, lessThan(bio.left));
      expect(bio.left, closeTo(academic.left, 0.01));
      expect(bio.left, closeTo(contact.left, 0.01));
      expect(academic.top, greaterThan(bio.bottom));
      expect(contact.top, greaterThan(academic.bottom));

      // Content is capped and centred rather than stretched edge to edge.
      expect(card.left, greaterThan(30));
      expect(bio.right, lessThan(1280 - 30));
    });

    testWidgets('switches to two columns exactly at 920 px', (tester) async {
      await pumpPass(tester, size: const Size(919, 900));
      expect(find.byKey(PassScreen.singleColumnLayoutKey), findsOneWidget);

      await pumpPass(tester, size: const Size(920, 900));
      expect(find.byKey(PassScreen.twoColumnLayoutKey), findsOneWidget);
    });

    testWidgets('small phone can scroll to and use the copy action', (
      tester,
    ) async {
      await pumpPass(tester, size: const Size(320, 568));

      final copyEmail = find.byKey(ContactPanel.copyEmailKey);
      expect(copyEmail, findsOneWidget);
      await tester.ensureVisible(copyEmail);
      await tester.pumpAndSettle();
      expect(copyEmail.hitTestable(), findsOneWidget);

      // The theme toggle remains reachable at the top of the page.
      await tester.ensureVisible(find.byKey(ThemeToggle.switchKey));
      await tester.pumpAndSettle();
      expect(find.byKey(ThemeToggle.switchKey).hitTestable(), findsOneWidget);
    });
  });
}

/// Small holder so tests can share a controller instance with both the app and
/// the test body without exposing a nullable variable.
class ThemeControllerForTest {
  ThemeControllerForTest._(this.value);

  factory ThemeControllerForTest.create() =>
      ThemeControllerForTest._(ThemeController());

  final ThemeController value;
}
