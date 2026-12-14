import 'package:material_ui/material_ui.dart';

import 'core/theme/wise_theme.dart';

class MotionfitApp extends StatelessWidget {
  const MotionfitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Motionfit',
      debugShowCheckedModeBanner: false,
      theme: motionfitTheme(),
      home: const Scaffold(
        body: Center(child: Text('Motionfit')),
      ),
    );
  }
}
