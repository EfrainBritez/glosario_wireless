import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'data/term_repository.dart';
import 'models/term.dart';
import 'screens/viewer_screen.dart';

void main() {
  runApp(const GlosarioApp());
}

/// Permite arrastrar con el mouse en la PC (en el celular ya funciona el dedo).
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class GlosarioApp extends StatelessWidget {
  const GlosarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glosario Wireless',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _AppScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFF0E1117),
      ),
      home: const _Loader(),
    );
  }
}

class _Loader extends StatefulWidget {
  const _Loader();

  @override
  State<_Loader> createState() => _LoaderState();
}

class _LoaderState extends State<_Loader> {
  late final Future<List<Term>> _future = loadTerms();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Term>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('No se pudo leer el glosario:\n${snapshot.error}'),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return ViewerScreen(terms: snapshot.data!);
      },
    );
  }
}
