import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'install_platform.dart';
import 'install_stub.dart' if (dart.library.js_interop) 'install_web.dart' as impl;

export 'install_platform.dart';

/// Where the web server offers the Android app (see deploy/build-apk.sh).
const apkPath = 'download/serhil-calendar.apk';

/// Current install mode; updates when the browser makes the app installable
/// or when it gets installed.
class InstallModeNotifier extends Notifier<InstallMode> {
  @override
  InstallMode build() {
    impl.onInstallStateChanged(() => state = impl.currentInstallMode());
    return impl.currentInstallMode();
  }

  /// Opens the browser's install dialog. True when the user accepted.
  Future<bool> install() async {
    final ok = await impl.runInstallPrompt();
    state = ok ? InstallMode.installed : impl.currentInstallMode();
    return ok;
  }
}

final installModeProvider = NotifierProvider<InstallModeNotifier, InstallMode>(InstallModeNotifier.new);

bool get isAndroidDevice => impl.isAndroidDevice;

/// Download address of the Android APK, or null when the server has none.
final apkUrlProvider = FutureProvider<Uri?>((ref) async {
  if (ref.watch(installModeProvider) == InstallMode.installed && !isAndroidDevice) return null;
  final url = Uri.base.resolve(apkPath);
  if (!url.isScheme('http') && !url.isScheme('https')) return null;
  try {
    final r = await http.head(url).timeout(const Duration(seconds: 5));
    final type = r.headers['content-type'] ?? '';
    return r.statusCode == 200 && !type.contains('html') ? url : null;
  } catch (_) {
    return null;
  }
});
