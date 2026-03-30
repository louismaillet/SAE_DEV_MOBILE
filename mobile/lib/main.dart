import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:sae_dev_mobile/UI/bookmarks.dart';
import 'package:sae_dev_mobile/UI/home_page.dart';
import 'package:sae_dev_mobile/UI/mytheme.dart';
import 'package:sae_dev_mobile/UI/search_page.dart';
import 'package:sae_dev_mobile/UI/airports_map.dart';
import 'package:sae_dev_mobile/UI/itinerary_detail.dart';
import 'package:sae_dev_mobile/UI/settings.dart';
import 'package:sae_dev_mobile/viewmodel/bookmark_view_model.dart';
import 'package:sae_dev_mobile/viewmodel/recent_search_view_model.dart';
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
        GoRoute(path: '/', builder: (context, state) => const HomePage()),
        GoRoute(
          path: '/search',
          builder: (context, state) {
            final extra = state.extra;
            if (extra is Map<String, dynamic>) {
              return SearchPage(
                initialDeparture: extra['departure'] as Airport?,
                initialArrival: extra['arrival'] as Airport?,
                initialDate: extra['date'] as DateTime?,
                initialArrivalCity: extra['arrivalCity'] as String?,
                initialMaxStops: extra['maxStops'] as int?,
              );
            }
            return const SearchPage();
          },
        ),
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
        ChangeNotifierProvider(create: (_) => RecentSearchViewModel()),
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
    if (location == '/search') return 1;
    if (location == '/map') return 2;
    if (location == '/bookmarks') return 3;
    if (location == '/settings') return 4;
    return 0;
  }

  void _onDestinationSelected(int index) {
    switch (index) {
      case 0:
        context.go('/');
      case 1:
        context.go('/search');
      case 2:
        context.go('/map');
      case 3:
        context.go('/bookmarks');
      case 4:
        context.go('/settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: _onDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Recherche'),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Carte',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Favoris',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Paramètres',
          ),
        ],
      ),
    );
  }
}
