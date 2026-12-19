import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/grocery_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/grocery_summary.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'calendar_screen.dart';
import 'grocery_form_screen.dart';
import 'login_screen.dart';
import 'splash_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final AuthService auth;
  final UserModel user;
  const MainNavigationScreen({
    required this.auth,
    required this.user,
    super.key,
  });
  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with WidgetsBindingObserver {
  int index = 0;
  DateTime day = DateUtils.dateOnly(DateTime.now());
  late UserModel user = widget.user;
  late final service = GroceryService(widget.auth.storage, user.id);
  bool loaded = false;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    service.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() => error = null);
    try {
      await service.load();
      if (mounted) setState(() => loaded = true);
    } catch (e) {
      if (mounted) setState(() => error = errorText(e));
    }
  }

  Future<void> logout() async {
    try {
      await widget.auth.logout();
      if (mounted) replaceAll(context, LoginScreen(auth: widget.auth));
    } catch (e) {
      if (mounted) message(context, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!loaded) {
      return Scaffold(
        body: Center(
          child: error == null
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error!, textAlign: TextAlign.center),
                    TextButton(onPressed: load, child: const Text('Coba lagi')),
                    TextButton(onPressed: logout, child: const Text('Keluar')),
                  ],
                ),
        ),
      );
    }
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: index,
                  children: [
                    HomeScreen(user: user, service: service),
                    CalendarScreen(
                      service: service,
                      day: day,
                      select: (date) => setState(() => day = date),
                    ),
                    ProfileScreen(
                      user: user,
                      service: service,
                      auth: widget.auth,
                      logout: logout,
                      onUpdate: (value) => setState(() => user = value),
                    ),
                  ],
                ),
              ),
              if (index != 2 && !keyboard)
                GrocerySummary(
                  totalCost(index == 0 ? service.items : service.onDate(day)),
                  () => openGroceryForm(
                    context,
                    service,
                    day: index == 1 ? day : DateTime.now(),
                  ),
                ),
            ],
          ),
        ),
        bottomNavigationBar: keyboard
            ? null
            : DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.line)),
                ),
                child: SafeArea(
                  top: false,
                  child: NavigationBar(
                    height: 70,
                    elevation: 0,
                    backgroundColor: Colors.white,
                    indicatorColor: Colors.transparent,
                    labelTextStyle: WidgetStateProperty.resolveWith(
                      (s) => TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: s.contains(WidgetState.selected)
                            ? AppColors.purple
                            : AppColors.muted,
                      ),
                    ),
                    selectedIndex: index,
                    onDestinationSelected: (i) {
                      FocusScope.of(context).unfocus();
                      setState(() => index = i);
                    },
                    destinations: [
                      destination(
                        'Beranda',
                        Icons.home_outlined,
                        Icons.home_rounded,
                      ),
                      destination(
                        'Kalender',
                        Icons.calendar_month_outlined,
                        Icons.calendar_month_rounded,
                      ),
                      destination(
                        'Profil',
                        Icons.person_outline_rounded,
                        Icons.person_rounded,
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  NavigationDestination destination(
    String name,
    IconData icon,
    IconData active,
  ) => NavigationDestination(
    icon: Icon(icon, color: AppColors.muted),
    selectedIcon: Icon(active, color: AppColors.purple),
    label: name,
  );
}
