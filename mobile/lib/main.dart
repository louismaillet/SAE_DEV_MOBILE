import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:sae_dev_mobile/UI/mytheme.dart';
import 'package:sae_dev_mobile/UI/ecran1.dart';
import 'package:sae_dev_mobile/UI/ecran2.dart';
import 'package:sae_dev_mobile/UI/settings.dart';
import 'package:sae_dev_mobile/viewmodel/settingsVewModel.dart';

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return TD2Home(child: child);
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => const ScreenOne()),
        GoRoute(path: '/map', builder: (context, state) => const ScreenTwo()),
        GoRoute(path: '/settings', builder: (context, state) => EcranSettings()),
      ],
    ),
  ],
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TD2App());
}

class TD2App extends StatelessWidget {
  const TD2App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SettingViewModel(),
      child: Consumer<SettingViewModel>(
        builder: (context, settingViewModel, child){
          return MaterialApp.router(
            title: 'Flight Apps',
            theme: settingViewModel.isDark ? MyTheme.dark() : MyTheme.light(),
            routerConfig: _router,
          );
        }
      )

    );
  }
}

class TD2Home extends StatefulWidget {
  final Widget child;
  const TD2Home({super.key, required this.child});

  @override
  State<TD2Home> createState() => _TD2HomeState();
}

class _TD2HomeState extends State<TD2Home> {
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location == '/map') return 1;
    if (location == '/settings') return 2;
    return 0;
  }

  void _onItemTapped(int index) {
    switch (index) {
      case 0: context.go('/'); break;
      case 1: context.go('/map'); break;
      case 2: context.go('/settings'); break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _calculateSelectedIndex(context),
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Recherche',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Carte',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Paramètres',
          ),
        ],
      ),
    );
  }
}
