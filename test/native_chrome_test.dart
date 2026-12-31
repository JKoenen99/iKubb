import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaato/app.dart';
import 'package:kaato/features/onboarding/onboarding_state.dart';
import 'package:kaato/theme/glass.dart';
import 'package:kaato/theme/native_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for `ios/Runner/NativeChrome.swift`: records what each UIKit
/// view was asked to show, and taps buttons by id.
class FakeUiKit {
  FakeUiKit(this.tester) {
    messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
      call,
    ) async {
      final args = call.arguments;
      switch (call.method) {
        case 'create':
          final id = (args as Map)['id'] as int;
          final bytes = args['params'] as Uint8List;
          views[id] = _map(
            const StandardMessageCodec().decodeMessage(
              ByteData.sublistView(bytes),
            ),
          );
          messenger.setMockMethodCallHandler(_channel(id), (call) async {
            views[id] = _map(call.arguments);
            updates++;
            return null;
          });
        case 'dispose':
          views.remove(args as int);
      }
      return null;
    });
  }

  final WidgetTester tester;
  final Map<int, Map<String, Object?>> views = {};
  int updates = 0;

  TestDefaultBinaryMessenger get messenger =>
      tester.binding.defaultBinaryMessenger;

  static MethodChannel _channel(int id) =>
      MethodChannel('${NativeChrome.viewType}/$id');

  static Map<String, Object?> _map(Object? value) =>
      (value! as Map).cast<String, Object?>();

  /// The newest view of [kind].
  int id(String kind) =>
      views.entries.lastWhere((e) => e.value['kind'] == kind).key;

  List<Map<String, Object?>> items(String kind, String key) => [
    for (final item in views[id(kind)]![key]! as List) _map(item),
  ];

  Future<void> tap(String kind, String action) async {
    await messenger.handlePlatformMessage(
      _channel(id(kind)).name,
      const StandardMethodCodec().encodeMethodCall(
        MethodCall('action', action),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> onIPhone(
    WidgetTester tester,
    Future<void> Function(FakeUiKit) body,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    NativeChrome.debugAvailable = true;
    try {
      final uiKit = FakeUiKit(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [onboardingSeenProvider.overrideWithValue(true)],
          child: const KaatoApp(),
        ),
      );
      await tester.pumpAndSettle();
      await body(uiKit);
    } finally {
      debugDefaultTargetPlatformOverride = null;
      NativeChrome.debugAvailable = null;
    }
  }

  testWidgets(
    'the game chrome is UIKit: grouped bar items, a menu and two buttons',
    (tester) => onIPhone(tester, (uiKit) async {
      await tester.tap(find.text('Quick start'));
      await tester.pumpAndSettle();

      final trailing = uiKit.items('bar', 'trailing');
      expect(trailing.map((i) => i['label']), ['Rules', 'Undo', 'Show menu']);
      expect(trailing[1]['enabled'], isFalse);
      expect(trailing[2]['menu'], hasLength(3));
      final buttons = uiKit.items('buttons', 'buttons');
      expect(buttons.map((b) => b['primary']), [false, true]);
      expect(buttons.map((b) => b['enabled']), [true, false]);
      // Nothing imitates the material next to the real thing.
      expect(find.byType(KaatoGlass), findsNothing);
      expect(find.byType(BackdropFilter), findsNothing);

      // A tap in UIKit plays the throw, and the state goes back.
      await uiKit.tap('buttons', '0');
      expect(uiKit.items('bar', 'trailing')[1]['enabled'], isTrue);
      await uiKit.tap('bar', '1');
      expect(uiKit.items('bar', 'trailing')[1]['enabled'], isFalse);

      await uiKit.tap('bar', '2/1');
      expect(find.text('Stats'), findsOneWidget);
    }),
  );

  testWidgets(
    'a sheet over the game leaves its Home button alone',
    (tester) => onIPhone(tester, (uiKit) async {
      await tester.tap(find.text('Quick start'));
      await tester.pumpAndSettle();
      String? leading() =>
          uiKit.items('bar', 'leading').single['symbol'] as String?;
      expect(leading(), 'house');

      await uiKit.tap('bar', '0');
      expect(find.text('Search the rules'), findsOneWidget);
      expect(leading(), 'house');
      await tester.tapAt(const Offset(200, 10));
      await tester.pumpAndSettle();

      await uiKit.tap('bar', 'leading');
      expect(find.text('Quick start'), findsOneWidget);
    }),
  );

  testWidgets(
    'the status bar is dark text on the light page',
    (tester) => onIPhone(tester, (uiKit) async {
      await tester.tap(find.text('Quick start'));
      await tester.pumpAndSettle();
      expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.light);
    }),
  );

  testWidgets(
    'unchanged chrome is not sent again',
    (tester) => onIPhone(tester, (uiKit) async {
      await tester.tap(find.text('Quick start'));
      await tester.pumpAndSettle();
      final before = uiKit.updates;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [onboardingSeenProvider.overrideWithValue(true)],
          child: const KaatoApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(uiKit.updates, before);
    }),
  );

  testWidgets(
    'settings: language opens a system menu, Back is the native item',
    (tester) => onIPhone(tester, (uiKit) async {
      await uiKit.tap('buttons', 'button');
      final options = uiKit.items('menu', 'items');
      expect(options.first['selected'], isTrue);
      final dutch = options.indexWhere((o) => o['label'] == 'Nederlands');
      await uiKit.tap('menu', '$dutch');
      expect(find.text('Instellingen'), findsOneWidget);
      expect(uiKit.items('menu', 'items')[dutch]['selected'], isTrue);

      await uiKit.tap('bar', 'leading');
      expect(find.text('Instellingen'), findsNothing);
    }),
  );

  testWidgets(
    'confirming goes through the system alert',
    (tester) => onIPhone(tester, (uiKit) async {
      MethodCall? asked;
      uiKit.messenger.setMockMethodCallHandler(
        const MethodChannel('kaato/native_chrome'),
        (call) async {
          asked = call;
          return true;
        },
      );
      await tester.tap(find.text('Quick start'));
      await tester.pumpAndSettle();
      await uiKit.tap('buttons', '0');
      await uiKit.tap('bar', '2/2');
      expect(asked?.method, 'confirm');
      expect(uiKit.items('bar', 'trailing')[1]['enabled'], isFalse);
    }),
  );
}
