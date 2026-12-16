import 'dart:js_interop';

import 'install_platform.dart';

// Defined in web/index.html, which catches the browser's install event before
// Flutter starts.
@JS('serhilInstallState')
external JSString _state();

@JS('serhilInstallRun')
external JSPromise<JSString> _run();

@JS('serhilIsAndroid')
external JSBoolean _isAndroid();

@JS('addEventListener')
external void _addEventListener(JSString type, JSFunction listener);

InstallMode currentInstallMode() {
  try {
    return switch (_state().toDart) {
      'installed' => InstallMode.installed,
      'prompt' => InstallMode.prompt,
      'ios' => InstallMode.ios,
      _ => InstallMode.manual,
    };
  } catch (_) {
    return InstallMode.manual;
  }
}

Future<bool> runInstallPrompt() async {
  try {
    return (await _run().toDart).toDart == 'accepted';
  } catch (_) {
    return false;
  }
}

bool get isAndroidDevice {
  try {
    return _isAndroid().toDart;
  } catch (_) {
    return false;
  }
}

void onInstallStateChanged(void Function() listener) {
  for (final type in ['serhil-installable', 'appinstalled']) {
    _addEventListener(type.toJS, ((JSAny? _) => listener()).toJS);
  }
}
