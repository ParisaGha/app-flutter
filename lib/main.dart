import 'package:flutter/material.dart';

import 'package:prove_it/app/prove_it_app.dart';
import 'package:prove_it/features/account/data/party_account.dart';

/// Starts the app: connects Firebase (if configured), then shows the UI.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PartyAccount.initialize();
  runApp(const ProveItApp());
}
