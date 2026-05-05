import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:inspire_quotes_app/features/quotes/presentation/pages/quotes_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:inspire_quotes_app/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:inspire_quotes_app/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:inspire_quotes_app/features/authentication/presentation/pages/profile_page.dart';
import 'package:go_router/go_router.dart';
import 'package:inspire_quotes_app/core/theme/theme_cubit.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // MobileAds.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const QuotesPage(),
          routes: [
            GoRoute(
              path: 'profile',
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
      ],
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(AuthRepositoryImpl())..add(AuthStarted())),
        BlocProvider(create: (_) => ThemeCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeModeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
      title: 'InspireQuotes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        textTheme: GoogleFonts.latoTextTheme(),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        textTheme: GoogleFonts.latoTextTheme(),
        useMaterial3: true,
      ),
        themeMode: themeState.mode,
        routerConfig: router,
          );
        },
      ),
    );
  }
}
 
