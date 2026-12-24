import 'package:workmanager/workmanager.dart';
import '../providers/catalog_provider.dart';
import '../services/hive_init.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == 'syncCatalog') {
      try {
        await HiveInit.init();
        final cat = CatalogProvider();
        await cat.load();
        return true;
      } catch (e) {
        return false;
      }
    }
    return true;
  });
}

class BackgroundSync {
  static Future<void> init() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
    await Workmanager().registerPeriodicTask(
      'syncCatalog',
      'syncCatalog',
      frequency: const Duration(hours: 6),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: true,
      ),
    );
  }
}