import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/menu_provider.dart';
import 'providers/pesanan_provider.dart';
import 'router.dart';
import 'services/database_service.dart';
import 'services/foto_service.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  Intl.defaultLocale = 'id_ID';

  final db = DatabaseService();
  final foto = FotoService();

  runApp(
    MultiProvider(
      providers: [
        Provider<FotoService>.value(value: foto),
        ChangeNotifierProvider(create: (_) => MenuProvider(db, foto)..muat()),
        ChangeNotifierProvider(create: (_) => PesananProvider(db)..muat()),
      ],
      child: const AplikasiKatering(),
    ),
  );
}

class AplikasiKatering extends StatelessWidget {
  const AplikasiKatering({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CateringGo',
      debugShowCheckedModeBanner: false,
      theme: temaAplikasi,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    );
  }
}
