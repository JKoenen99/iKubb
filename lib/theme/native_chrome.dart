import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// Apple's own chrome inside the Flutter screens: the Dart side of
/// `ios/Runner/NativeChrome.swift`.
///
/// Flutter has no Liquid Glass of its own, so on an iPhone or iPad the
/// bars, floating buttons, menus, alerts and half-sheet surfaces are real
/// UIKit components in platform views. Everywhere else (Android, web, the
/// design-system preview, widget tests) [isAvailable] is false and the
/// callers draw their Flutter version.
abstract final class NativeChrome {
  static const viewType = 'kaato/native_chrome';
  static const _channel = MethodChannel('kaato/native_chrome');

  /// Forces the native path on or off in tests.
  @visibleForTesting
  static bool? debugAvailable;

  /// The real host, not `Theme.platform`: only UIKit can draw these.
  static bool get isAvailable => debugAvailable ?? (!kIsWeb && Platform.isIOS);

  /// A system alert with a cancel and a confirm button.
  static Future<bool> confirm({
    required bool dark,
    required String title,
    required String message,
    required String cancel,
    required String confirm,
    required bool destructive,
  }) async =>
      await _channel.invokeMethod<bool>('confirm', {
        'dark': dark,
        'title': title,
        'message': message,
        'cancel': cancel,
        'confirm': confirm,
        'destructive': destructive,
      }) ??
      false;
}

/// One UIKit piece of chrome. [params] describes it completely and is sent
/// again whenever it changes; [onAction] receives the id of what was
/// tapped.
class NativeChromeView extends StatefulWidget {
  const NativeChromeView({
    super.key,
    required this.kind,
    this.params = const {},
    this.onAction,
    this.scrollsThrough = false,
  });

  /// `bar`, `buttons`, `menu` or `surface`.
  final String kind;

  /// JSON-like values only.
  final Map<String, Object?> params;
  final ValueChanged<String>? onAction;

  /// Whether a drag that starts here belongs to the list around it. Fixed
  /// chrome claims every touch at once, so UIKit can track the press.
  final bool scrollsThrough;

  @override
  State<NativeChromeView> createState() => _NativeChromeViewState();
}

class _NativeChromeViewState extends State<NativeChromeView> {
  MethodChannel? _view;

  /// What UIKit shows now, encoded to compare by value.
  String? _sent;

  Map<String, Object?> get _params => {
    ...widget.params,
    'kind': widget.kind,
    'dark': Theme.of(context).brightness == Brightness.dark,
  };

  void _created(int id) {
    _view = MethodChannel('${NativeChrome.viewType}/$id')
      ..setMethodCallHandler((call) async {
        if (call.method == 'action' && mounted) {
          widget.onAction?.call(call.arguments as String);
        }
      });
    // The parameters may have changed while UIKit was building the view.
    _sync();
  }

  void _sync() {
    final view = _view;
    if (view == null || !mounted) return;
    final params = _params;
    final encoded = jsonEncode(params);
    if (encoded == _sent) return;
    _sent = encoded;
    view.invokeMethod<void>('update', params);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(NativeChromeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _view?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final params = _params;
    _sent ??= jsonEncode(params);
    return UiKitView(
      viewType: NativeChrome.viewType,
      creationParams: params,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: _created,
      hitTestBehavior: widget.onAction == null
          ? PlatformViewHitTestBehavior.transparent
          : PlatformViewHitTestBehavior.opaque,
      gestureRecognizers: {
        if (widget.onAction != null)
          widget.scrollsThrough
              ? Factory<OneSequenceGestureRecognizer>(TapGestureRecognizer.new)
              : Factory<OneSequenceGestureRecognizer>(
                  EagerGestureRecognizer.new,
                ),
      },
    );
  }
}

/// A row of native glass buttons.
class NativeButtons extends StatelessWidget {
  const NativeButtons({
    super.key,
    required this.buttons,
    required this.onAction,
  });

  /// Room the view keeps around the buttons, for the press animation and
  /// the shadow. Matches `ButtonsContent.bleed`.
  static const double bleed = KaatoSpacing.sm;

  final List<Map<String, Object?>> buttons;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) => NativeChromeView(
    kind: 'buttons',
    params: {'buttons': buttons},
    onAction: onAction,
  );
}
