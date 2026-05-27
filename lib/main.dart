import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';
import 'package:medicine_reminder/features/localization/locale_controller.dart';
import 'package:medicine_reminder/features/notifications/local_notification_service.dart';
import 'package:medicine_reminder/features/theme/app_theme.dart';
import 'package:medicine_reminder/screens/main_scaffold.dart';
import 'package:medicine_reminder/services/ai_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.ensureTimezoneInit();
  await NotificationService().init();
  await ThemeController().load();
  await LocaleController().load();

  await dotenv.load(fileName: ".env");

  // Load API key from environment variables
  final geminiApiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
  AiService().init(geminiApiKey);

  runApp(MyApp(
    themeController: ThemeController(),
    localeController: LocaleController(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.themeController,
    required this.localeController,
  });

  final ThemeController themeController;
  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([themeController, localeController]),
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeResolutionCallback: (locale, supported) {
            if (locale == null) return supported.first;
            return supported.firstWhere(
              (supportedLocale) =>
                  supportedLocale.languageCode == locale.languageCode,
              orElse: () => supported.first,
            );
          },
          locale: localeController.locale,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeController.mode,
          home: const MainScaffold(),
        );
      },
    );
  }
}
