import 'install_platform.dart';

InstallMode currentInstallMode() => InstallMode.installed;
Future<bool> runInstallPrompt() async => false;
bool get isAndroidDevice => false;
void onInstallStateChanged(void Function() listener) {}
