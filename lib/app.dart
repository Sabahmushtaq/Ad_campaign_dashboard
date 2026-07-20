import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'injection_container.dart';
import 'presentation/dashboard/bloc/theme_cubit.dart';
import 'presentation/dashboard/pages/shell_page.dart';
import 'presentation/dashboard/pages/campaign_detail_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: "Ad Dashboard",
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            initialRoute: '/',
            onGenerateRoute: (settings) {
              if (settings.name == '/') {
                return MaterialPageRoute(builder: (_) => const ShellPage());
              }
              if (settings.name == '/detail') {
                final campaignId = settings.arguments as String;
                return MaterialPageRoute(
                  builder: (_) => CampaignDetailPage(campaignId: campaignId),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
