import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'data/open_database.dart';
import 'providers/app_state.dart';
import 'services/food_repository.dart';
import 'services/google_auth_service.dart';
import 'services/progress_repository.dart';
import 'services/sheet_setup_service.dart';
import 'services/sheets_gateway.dart';
import 'services/sync_service.dart';
import 'services/train_repository.dart';
import 'services/training_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  try {
    final (db, storage) = await openTwDatabase();
    final training = TrainingRepository(db);
    final auth = GoogleAuthService();
    final gateway = GoogleSheetsGateway(auth);
    final setup = SheetSetupService(gateway);
    final state = AppState(
      repository: TrainRepository(db),
      storage: storage,
      signInWithGoogle: auth.signIn,
      signOutOfGoogle: auth.signOut,
      setup: setup,
      training: training,
      progress: ProgressRepository(db, training),
      food: FoodRepository(db),
      sync: SyncService(db, gateway, setup),
      deviceLanguage:
          WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    );
    // Only local data: nothing at start waits for Google or the network.
    await state.load();
    runApp(TrainWiseApp(state: state));
  } catch (e, stack) {
    debugPrint('Start failed: $e\n$stack');
    runApp(StartFailedApp(error: e));
  }
}
