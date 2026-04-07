import 'package:bill_tracker/app/app.dart';
import 'package:bill_tracker/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
