import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/model/constants.dart';
import 'package:hiddify/features/profile/model/profile_entity.dart';
import 'package:hiddify/features/profile/notifier/profile_notifier.dart';
import 'package:hiddify/features/profile/add/widgets/loading.dart';
import 'package:hiddify/utils/utils.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class AddProfileModal extends HookConsumerWidget {
  const AddProfileModal({super.key, this.url});
  final String? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(addProfileNotifierProvider).isLoading;
    ref.listen(addProfileNotifierProvider, (previous, next) {
      if (next case AsyncData(value: final _?)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted && context.canPop()) context.pop();
        });
      }
    });

    useMemoized(() async {
      await Future.delayed(const Duration(milliseconds: 200));
      if (url != null && context.mounted) {
        if (isLoading) return;
        ref.read(addProfileNotifierProvider.notifier).addClipboard(url!);
      }
    });

    return SafeArea(
      child: isLoading
          ? const ProfileLoading()
          : const _AddSubscriptionForm(),
    );
  }
}

class _AddSubscriptionForm extends HookConsumerWidget {
  const _AddSubscriptionForm();

  String _genSliderText(Translations t, int sliderValue) {
    if (sliderValue == 0) return t.common.auto;
    if (sliderValue < 24) return t.common.interval.hour(n: sliderValue);
    final day = t.common.interval.day(n: sliderValue ~/ 24);
    final hour = t.common.interval.hour(n: sliderValue % 24);
    return '$day $hour';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = ref.watch(translationsProvider).requireValue;
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final urlTextController = useTextEditingController();
    final isAutoUpdateDisable = useState<bool>(false);
    final updateInterval = useState(.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => SingleChildScrollView(
            controller: scrollController,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Gap(8),
                  // Title bar
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Добавить подписку',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            if (context.canPop()) context.pop();
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Вставьте ссылку подписки RodinaVPN',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Gap(16),
                  // Quick paste buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.content_paste, size: 18),
                            label: const Text('Из буфера'),
                            onPressed: () async {
                              final cr = await Clipboard.getData(Clipboard.kTextPlain)
                                  .then((v) => v?.text ?? '');
                              if (cr.isNotEmpty) {
                                urlTextController.text = cr.trim();
                              }
                            },
                          ),
                        ),
                        if (!PlatformUtils.isDesktop) ...[
                          const Gap(8),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.qr_code_scanner, size: 18),
                              label: const Text('QR-код'),
                              onPressed: () async {
                                // QR scanning handled by dialog notifier
                                ref.read(addProfileNotifierProvider.notifier).addClipboard('');
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Gap(16),
                  // URL input
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextFormField(
                      controller: urlTextController,
                      maxLines: 2,
                      minLines: 1,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        labelText: 'Ссылка подписки',
                        hintText: 'https://${Constants.allowedSubscriptionHost}/...',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.link),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Введите ссылку подписки';
                        }
                        if (!isUrl(value.trim())) {
                          return 'Неверный формат ссылки';
                        }
                        final host = Uri.tryParse(value.trim())?.host ?? '';
                        if (host != Constants.allowedSubscriptionHost &&
                            !host.endsWith('.${Constants.allowedSubscriptionHost}')) {
                          return 'Принимаются только ссылки RodinaVPN (${Constants.allowedSubscriptionHost})';
                        }
                        return null;
                      },
                    ),
                  ),
                  const Gap(12),
                  // Auto-update toggle
                  SwitchListTile.adaptive(
                    title: Text(
                      t.pages.profileDetails.form.disableAutoUpdate,
                      style: theme.textTheme.titleSmall,
                    ),
                    value: isAutoUpdateDisable.value,
                    onChanged: (v) => isAutoUpdateDisable.value = v,
                  ),
                  // Update interval slider
                  AnimatedSize(
                    alignment: Alignment.topCenter,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: !isAutoUpdateDisable.value
                        ? Column(
                            children: [
                              const Divider(indent: 16, endIndent: 16),
                              const Gap(8),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        t.pages.profileDetails.form.autoUpdateInterval,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                    ),
                                    Text(
                                      _genSliderText(t, updateInterval.value.round()),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Gap(4),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Slider(
                                  value: updateInterval.value,
                                  max: 96,
                                  divisions: 96,
                                  label: updateInterval.value.round().toString(),
                                  onChanged: (v) => updateInterval.value = v,
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  // Add button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: FilledButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Подключить'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          final i = updateInterval.value.toInt();
                          await ref
                              .read(addProfileNotifierProvider.notifier)
                              .addManual(
                                url: urlTextController.text.trim(),
                                userOverride: UserOverride(
                                  isAutoUpdateDisable: isAutoUpdateDisable.value,
                                  updateInterval: i > 0 ? i : null,
                                ),
                              );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
