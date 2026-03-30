import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:sae_dev_mobile/UI/bookmarks.dart';
import 'package:sae_dev_mobile/UI/mytheme.dart';
import 'package:sae_dev_mobile/UI/dashboard.dart';
import 'package:sae_dev_mobile/UI/airportsMap.dart';
import 'package:sae_dev_mobile/UI/itinerary_detail.dart';
import 'package:sae_dev_mobile/UI/settings.dart';
import 'package:sae_dev_mobile/viewmodel/bookmark_view_model.dart';
import 'package:sae_dev_mobile/viewmodel/settingsVewModel.dart';
import 'package:sae_dev_mobile/service/notification_service.dart';

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return Home(child: child);
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => const Dashboard()),
        GoRoute(path: '/map', builder: (context, state) => const AirportsMap()),
        GoRoute(
          path: '/bookmarks',
          builder: (context, state) => const BookmarksPage(),
        ),
        GoRoute(path: '/settings', builder: (context, state) => Settings()),
      ],
    ),
    GoRoute(
      path: '/itinerary-detail',
      builder: (context, state) {
        final itinerary = state.extra! as Itinerary;
        return ItineraryDetailPage(itinerary: itinerary);
      },
    ),
  ],
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final notificationService = NotificationService();
  await notificationService.initialize();
  runApp(const App());
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService().checkAndScheduleNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingViewModel()),
        ChangeNotifierProvider(create: (_) => BookmarkViewModel()),
      ],
      child: Consumer<SettingViewModel>(
        builder: (context, settingViewModel, child) {
          return MaterialApp.router(
            title: 'Flight Apps',
            theme: settingViewModel.isDark ? MyTheme.dark() : MyTheme.light(),
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

class Home extends StatefulWidget {
  final Widget child;
  const Home({super.key, required this.child});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location == '/map') return 1;
    if (location == '/bookmarks') return 2;
    if (location == '/settings') return 3;
    return 0;
  }

  void _onItemTapped(int index) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/map');
        break;
      case 2:
        context.go('/bookmarks');
        break;
      case 3:
        context.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Added AppBar here so the Map content starts below the notch
      appBar: AppBar(
        title: const Text(
          'FlightDeck',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _calculateSelectedIndex(context),
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Recherche'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Carte'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Favoris'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Paramètres',
          ),
        ],
      ),
    );
  }
}
