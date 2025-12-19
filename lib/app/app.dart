import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../presentation/pages/home_page.dart';
import 'providers.dart';
import 'router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: buildAppProviders(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Digitalizador',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.deepPurple,
        ),
        onGenerateRoute: AppRouter.onGenerateRoute,
        initialRoute: AppRouter.home,
        home: const HomePage(),
      ),
    );
  }
}
