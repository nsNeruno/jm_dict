import 'package:flutter/material.dart';
import 'package:jm_dict/jm_dict.dart';

import 'src/search_page.dart';
import 'src/setup_page.dart';

void main() => runApp(const JMDictExampleApp());

/// A small dictionary app built on the `jm_dict` package.
class JMDictExampleApp extends StatelessWidget {
  const JMDictExampleApp({super.key});

  static ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF264B8C),
      brightness: brightness,
    ),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'JMdict',
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: const HomePage(),
  );
}

/// Opens the local database, then shows the setup or the search page
/// depending on whether a dictionary has been imported.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // open() only opens the database of an earlier run. Importing is left to
  // the setup page, so the user can choose what to import.
  late Future<void> _opening = JMDict().open();

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _opening,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  Text(
                    'The dictionary database could not be opened.\n'
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                  FilledButton(
                    onPressed: () => setState(() {
                      _opening = JMDict().open();
                    }),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return JMDict().isEmpty
          ? SetupPage(onImported: _refresh)
          : SearchPage(onDictionaryChanged: _refresh);
    },
  );
}
