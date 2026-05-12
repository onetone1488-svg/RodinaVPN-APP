import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:hiddify/core/preferences/general_preferences.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Windows-specific page for managing process names that bypass the VPN.
/// Users add .exe process names (e.g. "chrome.exe", "telegram.exe") and
/// those processes are routed directly, bypassing the VPN tunnel.
class WindowsProcessBypassPage extends HookConsumerWidget {
  const WindowsProcessBypassPage({super.key});

  static const _suggestions = [
    'chrome.exe',
    'msedge.exe',
    'firefox.exe',
    'telegram.exe',
    'discord.exe',
    'steam.exe',
    'teams.exe',
    'zoom.exe',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final processes = ref.watch(Preferences.excludeProcesses);
    final controller = useTextEditingController();
    final formKey = useMemoized(() => GlobalKey<FormState>());

    void addProcess(String name) {
      final trimmed = name.trim().toLowerCase();
      if (trimmed.isEmpty) return;
      final updated = name.endsWith('.exe') ? trimmed : '$trimmed.exe';
      if (!processes.contains(updated)) {
        ref.read(Preferences.excludeProcesses.notifier).update([...processes, updated]);
      }
      controller.clear();
    }

    void removeProcess(String name) {
      ref.read(Preferences.excludeProcesses.notifier).update(
        processes.where((p) => p != name).toList(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Обход VPN по приложениям'),
        actions: [
          if (processes.isNotEmpty)
            TextButton.icon(
              icon: const Icon(Icons.delete_sweep_outlined, size: 18),
              label: const Text('Очистить'),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Очистить список?'),
                    content: const Text('Все процессы будут удалены из списка обхода.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Отмена'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Очистить'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  ref.read(Preferences.excludeProcesses.notifier).update([]);
                }
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Info banner
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: theme.colorScheme.secondary, size: 20),
                const Gap(8),
                Expanded(
                  child: Text(
                    'Указанные процессы будут работать напрямую, минуя VPN. '
                    'Введите имя .exe файла (например: chrome.exe)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Input form
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Form(
              key: formKey,
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: controller,
                      decoration: const InputDecoration(
                        labelText: 'Имя процесса',
                        hintText: 'chrome.exe',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.terminal_outlined),
                      ),
                      onFieldSubmitted: addProcess,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Введите имя процесса';
                        return null;
                      },
                    ),
                  ),
                  const Gap(8),
                  FilledButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Добавить'),
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        addProcess(controller.text);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const Gap(8),
          // Quick suggestions
          if (processes.length < 8)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _suggestions
                      .where((s) => !processes.contains(s))
                      .take(6)
                      .map(
                        (s) => ActionChip(
                          label: Text(s),
                          avatar: const Icon(Icons.add, size: 16),
                          onPressed: () => addProcess(s),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          const Gap(8),
          // Process list
          Expanded(
            child: processes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.apps_rounded, size: 64, color: theme.colorScheme.outlineVariant),
                        const Gap(12),
                        Text(
                          'Список обхода пуст',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Gap(4),
                        Text(
                          'Добавьте .exe процессы, которые должны\nработать без VPN',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: processes.length,
                    padding: const EdgeInsets.only(bottom: 80),
                    itemBuilder: (ctx, i) {
                      final process = processes[i];
                      return ListTile(
                        leading: const Icon(Icons.settings_applications_outlined),
                        title: Text(process),
                        subtitle: const Text('Обходит VPN'),
                        trailing: IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          color: theme.colorScheme.error,
                          onPressed: () => removeProcess(process),
                          tooltip: 'Удалить',
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
