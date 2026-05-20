import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

class BootstrapFailureApp extends StatelessWidget {
  const BootstrapFailureApp({
    this.error,
    this.missingKeys = const <String>[],
    this.warningKeys = const <String>[],
    super.key,
  });

  final Object? error;
  final List<String> missingKeys;
  final List<String> warningKeys;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kisan AI',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Theme.of(context).colorScheme.error,
                          size: 44,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Configuration required',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Kisan AI could not finish startup because required local configuration is missing or still uses placeholder values.',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        if (missingKeys.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text(
                            'Update these values in .env:',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          _KeyList(keys: missingKeys),
                        ],
                        if (warningKeys.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text(
                            'Features waiting for credentials:',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          _KeyList(keys: warningKeys),
                        ],
                        if (error != null && kDebugMode) ...[
                          const SizedBox(height: 20),
                          Text(
                            'Debug detail',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          SelectableText(error.toString()),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KeyList extends StatelessWidget {
  const _KeyList({required this.keys});

  final List<String> keys;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final key in keys)
          Chip(
            label: Text(key),
            avatar: const Icon(Icons.key_outlined, size: 18),
          ),
      ],
    );
  }
}
