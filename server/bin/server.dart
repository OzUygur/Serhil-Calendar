import 'dart:ffi';
import 'dart:io';

import 'package:kalindar_server/kalindar_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:sqlite3/open.dart';

/// Environment:
///   JWT_SECRET          required, at least 32 random characters
///   DB_PATH             SQLite file (default /data/kalindar.db)
///   PORT                default 8080
///   ALLOW_REGISTRATION  "false" to close sign-ups (default true)
///   ALLOWED_ORIGINS     comma-separated extra web origins (CORS)
Future<void> main() async {
  final env = Platform.environment;
  final secret = env['JWT_SECRET'] ?? '';
  if (secret.length < 32) {
    stderr.writeln('JWT_SECRET must be set to at least 32 random characters (openssl rand -hex 32).');
    exit(64);
  }
  // Distro images ship only libsqlite3.so.0 (the unversioned name comes with -dev packages).
  open.overrideFor(OperatingSystem.linux, () {
    try {
      return DynamicLibrary.open('libsqlite3.so.0');
    } on ArgumentError {
      return DynamicLibrary.open('libsqlite3.so');
    }
  });
  final dbPath = env['DB_PATH'] ?? '/data/kalindar.db';
  final store = SyncStore.open(dbPath);
  final api = Api(
    store,
    ServerConfig(
      jwtSecret: secret,
      allowRegistration: (env['ALLOW_REGISTRATION'] ?? 'true').toLowerCase() != 'false',
      allowedOrigins: [for (final o in (env['ALLOWED_ORIGINS'] ?? '').split(',')) if (o.trim().isNotEmpty) o.trim()],
    ),
  );
  final handler = const Pipeline().addMiddleware(logRequests()).addHandler(api.handler);
  final port = int.tryParse(env['PORT'] ?? '') ?? 8080;
  final server = await io.serve(handler, InternetAddress.anyIPv4, port);
  server.autoCompress = true;
  stdout.writeln('Kalindar API listening on :${server.port} (db: $dbPath)');

  Future<void> shutdown(ProcessSignal s) async {
    await server.close();
    store.close();
    exit(0);
  }

  ProcessSignal.sigterm.watch().listen(shutdown);
  ProcessSignal.sigint.watch().listen(shutdown);
}
