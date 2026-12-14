import 'package:material_ui/material_ui.dart';

class MotionfitApp extends StatelessWidget {
  const MotionfitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Motionfit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9FE870),
        ),
      ),
      home: const Scaffold(
        body: Center(child: Text('Motionfit')),
      ),
    );
  }
}
