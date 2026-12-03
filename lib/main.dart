import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/character_list_screen.dart';
import 'services/rick_and_morty_api.dart';
import 'theme/app_theme.dart';
import 'widgets/message_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');

  // Si un widget falla al construirse, mostrar un mensaje amable
  // en lugar de la caja gris (release) o la pantalla roja (debug).
  ErrorWidget.builder = (details) => const Material(
        color: kBackground,
        child: MessageView(
          icon: Icons.sentiment_dissatisfied_outlined,
          title: 'Algo salió mal',
          message: 'No pudimos mostrar esta parte de la app.',
        ),
      );

  runApp(RickAndMortyApp(api: RickAndMortyApi()));
}

class RickAndMortyApp extends StatelessWidget {
  const RickAndMortyApp({super.key, required this.api});

  final RickAndMortyApi api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rick and Morty',
      theme: buildAppTheme(),
      scrollBehavior: const AppScrollBehavior(),
      // Respeta el tamaño de texto del sistema sin romper el diseño.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: child!,
      ),
      home: CharacterListScreen(api: api),
    );
  }
}
