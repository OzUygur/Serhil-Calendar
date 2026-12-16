/// How this copy of the app can be installed on the device it runs on.
enum InstallMode {
  /// Native app, or the web app already opened from the home screen.
  installed,

  /// The browser offers its own install dialog (Chrome, Edge, Samsung Internet).
  prompt,

  /// iPhone / iPad Safari: Share → Add to Home Screen.
  ios,

  /// Any other browser: install from the browser menu.
  manual,
}
