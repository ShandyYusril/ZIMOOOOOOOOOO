import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'routes/app_router.dart';
import 'services/bahasa_service.dart';
import 'services/suara_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BahasaService.muat();
  SuaraService.mulaiMusik();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  GoRouter _router = buatRouter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    BahasaService.versi.addListener(_bahasaBerganti);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    BahasaService.versi.removeListener(_bahasaBerganti);
    super.dispose();
  }

  // Musik berhenti saat aplikasi ke latar belakang
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SuaraService.lanjutMusik();
    } else if (state == AppLifecycleState.paused) {
      SuaraService.jedaMusik();
    }
  }

  // Ganti bahasa = MaterialApp & router dibuat baru di halaman yang sama, supaya semua teks ikut berganti
  void _bahasaBerganti() {
    final lokasi = _router.routeInformationProvider.value.uri.toString();
    setState(() => _router = buatRouter(lokasi));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      key: ValueKey(_router),
      title: 'Zimo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.tema,
      routerConfig: _router,
      builder: (context, child) => Listener(
        onPointerDown: (_) => SuaraService.bunyiKlik(),
        child: child,
      ),
    );
  }
}
