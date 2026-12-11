import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/schedule_provider.dart';
import 'providers/assignment_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/holiday_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/schedules/schedule_screen.dart';
import 'screens/schedules/schedule_form_screen.dart';
import 'screens/assignments/assignment_screen.dart';
import 'screens/holidays/holiday_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'utils/constants.dart';
import 'routes/app_routes.dart';
import 'screens/auth/register_screen.dart';
import 'screens/profile/settings_screen.dart';

class KampusKuApp extends StatelessWidget {
  const KampusKuApp({super.key});
  @override
  Widget build(BuildContext context) => MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => ScheduleProvider()),
            ChangeNotifierProvider(create: (_) => AssignmentProvider()),
            ChangeNotifierProvider(create: (_) => HolidayProvider()),
            ChangeNotifierProvider(create: (_) => SettingsProvider()..load())
          ],
          child: MaterialApp(
              title: 'KampusKu',
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                  useMaterial3: true,
                  colorScheme:
                      ColorScheme.fromSeed(seedColor: AppColors.primary),
                  scaffoldBackgroundColor: AppColors.background,
                  appBarTheme: const AppBarTheme(
                      backgroundColor: AppColors.background,
                      foregroundColor: AppColors.text),
                  inputDecorationTheme: const InputDecorationTheme(
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white)),
              routes: {
                AppRoutes.login: (_) => const LoginScreen(),
                AppRoutes.register: (_) => const RegisterScreen(),
                AppRoutes.settings: (_) => const SettingsScreen(),
                AppRoutes.scheduleForm: (_) => const ScheduleFormScreen()
              },
              home: const AuthGate()));
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder(
      stream: context.read<AuthProvider>().authChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.data == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            context.read<ScheduleProvider>().reset();
            context.read<AssignmentProvider>().reset();
          });
          return const LoginScreen();
        }
        final uid = snapshot.data!.uid;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<ScheduleProvider>().load(uid);
          context.read<AssignmentProvider>().load(uid);
        });
        return const MainShell();
      });
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  late final pages = <Widget>[
    HomeScreen(onNavigate: _navigate),
    const ScheduleScreen(),
    const AssignmentScreen(),
    const HolidayScreen(),
    const ProfileScreen()
  ];
  final titles = [
    'Beranda',
    'Jadwal Kuliah',
    'Tugas Kuliah',
    'Hari Libur Nasional',
    'Profil'
  ];

  void _navigate(int targetIndex) {
    if (!mounted || targetIndex < 0 || targetIndex >= pages.length) return;
    setState(() => index = targetIndex);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(titles[index]), centerTitle: false),
      drawer: Drawer(
          child: SafeArea(
              child: Column(children: [
        const SizedBox(height: 20),
        const Icon(Icons.school, size: 48, color: AppColors.primary),
        const Text('KampusKu',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Divider(height: 32),
        for (var i = 0; i < titles.length; i++)
          ListTile(
              leading: Icon([
                Icons.home_outlined,
                Icons.calendar_month,
                Icons.assignment_outlined,
                Icons.event,
                Icons.person_outline
              ][i]),
              title: Text(titles[i]),
              selected: index == i,
              onTap: () {
                setState(() => index = i);
                Navigator.pop(context);
              })
      ]))),
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (v) => setState(() => index = v),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined), label: 'Beranda'),
            NavigationDestination(
                icon: Icon(Icons.calendar_month), label: 'Jadwal'),
            NavigationDestination(
                icon: Icon(Icons.assignment_outlined), label: 'Tugas'),
            NavigationDestination(icon: Icon(Icons.event), label: 'Libur'),
            NavigationDestination(
                icon: Icon(Icons.person_outline), label: 'Profil')
          ]));
}
