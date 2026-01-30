import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/local_storage.dart';
import 'data/repositories/note_repository_postgres.dart';
import 'data/repositories/note_repository_impl.dart';
import 'data/datasources/postgres_database.dart';
import 'core/services/cipher_service.dart';
import 'domain/usecases/note_usecases.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'presentation/providers/notes_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/home_screen.dart';
import 'core/localization/app_localizations.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Dependency Injection
  final cipherService = CipherService();
  final postgresService = PostgresDatabaseService();
  
  // Connect to DB immediately or lazy? Best to await here or handle in service.
  // We'll let the provider/repo trigger connection, or await here if crash on fail is desired.
  // For better UX, let's just init.
  
  final useLocal = const String.fromEnvironment('USE_LOCAL') == '1' || const String.fromEnvironment('USE_LOCAL').toLowerCase() == 'true';
  final repository = useLocal
      ? NoteRepositoryImpl(LocalStorageService())
      : NoteRepositoryPostgres(postgresService, cipherService);
  
  final getNotes = GetNotes(repository);
  final saveNote = SaveNote(repository);
  final deleteNote = DeleteNote(repository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => NotesProvider(
            getNotes: getNotes,
            saveNote: saveNote,
            deleteNote: deleteNote,
          )..loadNotes(),
        ),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const NotesApp(),
    ),
  );
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return CupertinoApp(
      title: 'iOS Notes',
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        brightness: settings.isDarkMode ? Brightness.dark : Brightness.light,
        primaryColor: AppTheme.notesYellow,
        scaffoldBackgroundColor: settings.isDarkMode ? CupertinoColors.black : AppTheme.background,
        barBackgroundColor: settings.isDarkMode ? CupertinoColors.black : AppTheme.background,
      ),
      locale: settings.locale,
      supportedLocales: const [
        Locale('kk'),
        Locale('ru'),
        Locale('en'),
      ],
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(settings.textScale),
          ),
          child: child!,
        );
      },
      home: const HomeScreen(),
    );
  }
}
