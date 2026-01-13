import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/supabase_client.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseService.initialize(
    url: 'https://oroqtwpthkkqcujhvpqw.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9yb3F0d3B0aGtrcWN1amh2cHF3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgzMTEwOTUsImV4cCI6MjA4Mzg4NzA5NX0.-D4cNlM4QMcmRVjBvVjEP69KpUJA24pMRQ_OWbecz3Q',
  );

  runApp(const ProviderScope(child: IceFlowApp()));
}

class IceFlowApp extends ConsumerWidget {
  const IceFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'IceFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      routerConfig: router,
    );
  }
}
