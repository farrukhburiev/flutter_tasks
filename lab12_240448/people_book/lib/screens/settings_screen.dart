import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

const _pageSizes = [10, 20, 50];
const _nationalityCodes = ['us', 'gb', 'fr', 'de', 'es', 'nl', 'dk', 'ch'];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: settings.darkMode,
                onChanged: cubit.setDarkMode,
              ),
              const ListTile(title: Text('People per page')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<int>(
                  segments: [
                    for (final size in _pageSizes)
                      ButtonSegment<int>(value: size, label: Text('$size')),
                  ],
                  selected: {settings.pageSize},
                  onSelectionChanged: (selection) =>
                      cubit.setPageSize(selection.first),
                ),
              ),
              const ListTile(title: Text('Nationalities (none = all)')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final code in _nationalityCodes)
                      FilterChip(
                        label: Text(code.toUpperCase()),
                        selected: settings.nationalities.contains(code),
                        onSelected: (_) => cubit.toggleNationality(code),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset'),
                  onPressed: () async {
                    final people = context.read<PeopleCubit>();
                    await cubit.reset();
                    await people.load();
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
