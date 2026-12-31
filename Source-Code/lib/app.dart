import 'package:material_ui/material_ui.dart';

import 'providers/chit_provider.dart';
import 'screens/auctions_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/groups_screen.dart';
import 'screens/members_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class ChitTrackApp extends StatefulWidget {
  const ChitTrackApp({
    super.key,
    this.provider,
    this.showSplash = true,
    this.requireAuth = true,
  });

  final ChitProvider? provider;
  final bool showSplash;
  final bool requireAuth;

  @override
  State<ChitTrackApp> createState() => _ChitTrackAppState();
}

class _ChitTrackAppState extends State<ChitTrackApp> {
  late final ChitProvider _provider;
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  late bool _showSplash;
  late bool _isAuthenticated;

  @override
  void initState() {
    super.initState();
    _showSplash = widget.showSplash;
    _isAuthenticated = !widget.requireAuth;
    _provider = widget.provider ?? ChitProvider();
    if (!_provider.loaded) {
      _provider.load();
    }
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        final destinations = <Widget>[
          DashboardScreen(
            provider: _provider,
            onNavigate: (index) => setState(() => _selectedIndex = index),
            onToggleTheme: _toggleTheme,
          ),
          GroupsScreen(provider: _provider),
          MembersScreen(provider: _provider),
          AuctionsScreen(provider: _provider),
        ];

        return MaterialApp(
          title: 'Chit Track',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: _showSplash
                ? SplashScreen(
                    key: const ValueKey('splash'),
                    onFinished: () => setState(() => _showSplash = false),
                  )
                : !_isAuthenticated
                    ? AuthScreen(
                        key: const ValueKey('auth'),
                        onAuthenticated: () =>
                            setState(() => _isAuthenticated = true),
                      )
                    : Scaffold(
                    key: const ValueKey('main'),
                    body: IndexedStack(
                        index: _selectedIndex, children: destinations),
                    bottomNavigationBar: NavigationBar(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (index) =>
                          setState(() => _selectedIndex = index),
                      destinations: const [
                        NavigationDestination(
                          icon: Icon(Icons.dashboard_outlined),
                          selectedIcon: Icon(Icons.dashboard),
                          label: 'Home',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.groups_outlined),
                          selectedIcon: Icon(Icons.groups),
                          label: 'Groups',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.people_outline),
                          selectedIcon: Icon(Icons.people),
                          label: 'Members',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.gavel_outlined),
                          selectedIcon: Icon(Icons.gavel),
                          label: 'Auctions',
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}
