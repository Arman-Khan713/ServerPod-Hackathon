
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

final serverUrl = Future.value(
  'https://studious-halibut-vpgxg7wwvg5q26vp-8080.app.github.dev/',
);

late final Client client;

Future<void> initializeClient() async {
  client = Client(await serverUrl)
    ..cookieAuth = kIsWeb
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();

  await client.auth.initialize();
}
