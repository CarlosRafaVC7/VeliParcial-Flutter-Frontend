import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/historia_clinica_repository.dart';
import 'data/repositories/paciente_repository.dart';
import 'data/repositories/medico_repository.dart';
import 'presentation/providers/historia_clinica_provider.dart';
import 'presentation/providers/paciente_provider.dart';
import 'presentation/providers/medico_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/screens/historia_clinica_list_screen.dart';
import 'presentation/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HistoriaClinicaProvider(HistoriaClinicaRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => PacienteProvider(PacienteRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => MedicoProvider(MedicoRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Historias Clínicas',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const HistoriaClinicaListScreen(),
          );
        },
      ),
    );
  }
}

