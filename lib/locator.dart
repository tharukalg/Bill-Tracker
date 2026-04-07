
import 'package:bill_tracker/Core/config/supabaseService.dart';
import 'package:get_it/get_it.dart';


final lc = GetIt.instance;

Future<void> initializeDependencies() async {
  final supabaseService = SupabaseService();
  await SupabaseService.init();
  lc.registerLazySingleton(() => supabaseService);
}