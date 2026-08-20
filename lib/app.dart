import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/scrape/domain/repositories/product_repository.dart';
import 'features/scrape/presentation/bloc/home/home_cubit.dart';
import 'features/scrape/presentation/bloc/scrape/scrape_bloc.dart';
import 'features/scrape/presentation/bloc/scrape/scrape_event.dart';
import 'features/scrape/presentation/bloc/theme/theme_cubit.dart';
import 'features/scrape/presentation/pages/home_shell.dart';

class ScrapeIntelligenceApp extends StatelessWidget {
  const ScrapeIntelligenceApp({super.key, required this.repository});

  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ProductRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => HomeCubit()),
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(
            create: (_) => ScrapeBloc(repository: repository)
              ..add(const ScrapeStarted()),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'Scrape Intelligence',
              debugShowCheckedModeBanner: false,
              theme: buildLightTheme(),
              darkTheme: buildDarkTheme(),
              themeMode: themeMode,
              home: const HomeShell(),
            );
          },
        ),
      ),
    );
  }
}
