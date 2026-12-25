import 'dart:async';

import 'package:app/data/data.dart';
import 'package:app/features/settings/bloc/settings_cubit.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class const SettingsPage({
  super.key,
  final Uri? defaultApiBaseUri,
  final VoidCallback? onReplayOnboarding,
  final VoidCallback? onPrivacyPolicyPressed,
}) extends StatefulWidget {
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with WidgetsBindingObserver {
  late final TextEditingController _serverUrlController;
  bool _canPostNotifications = true;
  String? _serverUrlError;
  bool _hasEditedServerUrl = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final initialSettings = context.read<SettingsCubit>().state;
    _serverUrlController = TextEditingController(
      text:
          initialSettings.customServerUrl ??
          widget.defaultApiBaseUri?.toString() ??
          "",
    );
    unawaited(_refreshNotificationPermission());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _serverUrlController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == .resumed && mounted) {
      setState(() {});
      unawaited(_refreshNotificationPermission());
    }
  }

  Future<void> _refreshNotificationPermission() async {
    final installRepository = context.read<PackageInstallRepository>();
    final granted = await installRepository.hasNotificationPermission();
    if (!mounted || granted == _canPostNotifications) return;
    setState(() => _canPostNotifications = granted);
  }

  Future<void> _requestNotificationPermission() async {
    final installRepository = context.read<PackageInstallRepository>();
    final granted = await installRepository.requestNotificationPermission();
    if (!mounted) return;
    setState(() => _canPostNotifications = granted);
  }

  Future<void> _saveServerUrl() async {
    final raw = _serverUrlController.text.trim();
    if (raw.isEmpty) {
      setState(() => _serverUrlError = null);
      await context.read<SettingsCubit>().resetServerUrl();
      if (!mounted) return;
      _hasEditedServerUrl = false;
      _serverUrlController.text = widget.defaultApiBaseUri?.toString() ?? "";
      return;
    }

    final parsed = AppSettings.tryParseServerUri(raw);
    if (parsed == null) {
      setState(
        () => _serverUrlError = "Введите корректный адрес http:// или https://",
      );
      return;
    }

    setState(() => _serverUrlError = null);
    final cubit = context.read<SettingsCubit>();
    await cubit.setCustomServerUrl(parsed.toString());
    await cubit.setUseCustomServerUrl(true);
    if (!mounted) return;
    _hasEditedServerUrl = false;
  }

  Future<void> _toggleCustomServerUrl(bool enabled) async {
    final cubit = context.read<SettingsCubit>();
    if (!enabled) {
      if (_serverUrlError != null) {
        setState(() => _serverUrlError = null);
      }
      await cubit.setUseCustomServerUrl(false);
      return;
    }

    final currentSettings = cubit.state;
    if (_hasEditedServerUrl || currentSettings.customServerUrl == null) {
      final raw = _serverUrlController.text.trim();
      final parsed = AppSettings.tryParseServerUri(raw);
      if (parsed == null) {
        setState(
          () => _serverUrlError = "Введите корректный адрес http:// или https://",
        );
        return;
      }
      setState(() => _serverUrlError = null);
      await cubit.setCustomServerUrl(parsed.toString());
      await cubit.setUseCustomServerUrl(true);
      if (!mounted) return;
      _hasEditedServerUrl = false;
      return;
    }

    await cubit.setUseCustomServerUrl(true);
  }

  Future<void> _resetServerUrl() async {
    setState(() {
      _serverUrlError = null;
      _hasEditedServerUrl = false;
      _serverUrlController.text = widget.defaultApiBaseUri?.toString() ?? "";
    });
    await context.read<SettingsCubit>().resetServerUrl();
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Padding(
      padding: const .fromLTRB(16.0, 16.0, 16.0, 8.0),
      child: Text(
        title,
        style: typescaleTheme.labelLarge.toTextStyle(
          color: colorTheme.primary,
        ),
      ),
    );
  }

  List<Widget> _wrapSection(List<Widget> entries) => [
    for (var i = 0; i < entries.length; i++) ...[
      ListItemContainer(
        isFirst: i == 0,
        isLast: i == entries.length - 1,
        child: entries[i],
      ),
      if (i < entries.length - 1) const SizedBox(height: 2.0),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);

    final settings = context.watch<SettingsCubit>().state;
    final cubit = context.read<SettingsCubit>();
    final packageManager = context.read<PackageManagerRepository>();
    final isAndroidSupported = packageManager.isSupported;
    final canInstall = packageManager.canRequestPackageInstalls();
    final defaultUri = widget.defaultApiBaseUri;
    final effectiveUri = defaultUri != null
        ? settings.resolveEffectiveServerUri(defaultUri)
        : settings.activeCustomServerUri;

    if (!_hasEditedServerUrl) {
      final expectedText =
          settings.customServerUrl ?? defaultUri?.toString() ?? "";
      if (_serverUrlController.text != expectedText) {
        _serverUrlController.value = TextEditingValue(
          text: expectedText,
          selection: .collapsed(offset: expectedText.length),
        );
      }
    }

    final appearanceEntries = <Widget>[
      Padding(
        padding: const .fromLTRB(16.0, 14.0, 16.0, 14.0),
        child: Flex.vertical(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: 12.0,
          children: [
            Flex.horizontal(
              spacing: 16.0,
              crossAxisAlignment: .center,
              children: [
                Icon(
                  switch (settings.themeMode) {
                    .system => MaterialSymbols.brightness_auto_rounded,
                    .light => MaterialSymbols.light_mode_rounded,
                    .dark => MaterialSymbols.dark_mode_rounded,
                  },
                  color: colorTheme.onSurfaceVariant,
                ),
                Flexible.tight(
                  child: Flex.vertical(
                    mainAxisSize: .min,
                    crossAxisAlignment: .start,
                    spacing: 2.0,
                    children: [
                      Text(
                        "Тема",
                        style: typescaleTheme.bodyLarge.toTextStyle(
                          color: colorTheme.onSurface,
                        ),
                      ),
                      Text(
                        switch (settings.themeMode) {
                          .system => "Как в системе",
                          .light => "Всегда светлая",
                          .dark => "Всегда тёмная",
                        },
                        style: typescaleTheme.bodyMedium.toTextStyle(
                          color: colorTheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Flex.horizontal(
              spacing: 8.0,
              children: [
                for (final mode in AppThemeMode.values)
                  Flexible.tight(
                    child: _ThemeModeButton(
                      mode: mode,
                      selected: settings.themeMode == mode,
                      onPressed: () => unawaited(cubit.setThemeMode(mode)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      ListItemInteraction(
        onTap: () =>
            unawaited(cubit.setUseDynamicColor(!settings.useDynamicColor)),
        child: ListItemLayout(
          leading: const Icon(MaterialSymbols.palette_rounded),
          label: const Text("Динамические цвета"),
          supporting: Text(
            settings.useDynamicColor
                ? "Подстраиваются под цвета обоев"
                : "Используется фирменная палитра ITMO.Market",
          ),
          trailing: Switch(
            checked: settings.useDynamicColor,
            onCheckedChanged: (value) =>
                unawaited(cubit.setUseDynamicColor(value)),
          ),
        ),
      ),
    ];

    final permissionEntries = <Widget>[
      if (isAndroidSupported)
        ListItemInteraction(
          onTap: packageManager.openInstallUnknownAppsSettings,
          child: ListItemLayout(
            leading: Icon(
              canInstall
                  ? MaterialSymbols.verified_user_rounded
                  : MaterialSymbols.install_mobile_rounded,
              color: canInstall ? colorTheme.primary : colorTheme.error,
            ),
            label: const Text("Установка неизвестных приложений"),
            supporting: Text(
              canInstall
                  ? "Разрешено · ITMO.Market может устанавливать APK"
                  : "Требуется разрешение для установки приложений",
            ),
            trailing: const ChevronForwardIcon(),
          ),
        ),
      if (isAndroidSupported)
        ListItemInteraction(
          onTap: _canPostNotifications
              ? null
              : () => unawaited(_requestNotificationPermission()),
          child: ListItemLayout(
            leading: Icon(
              _canPostNotifications
                  ? MaterialSymbols.notifications_active_rounded
                  : MaterialSymbols.notifications_off_rounded,
              color: _canPostNotifications
                  ? colorTheme.primary
                  : colorTheme.tertiary,
            ),
            label: const Text("Уведомления о скачивании"),
            supporting: Text(
              _canPostNotifications
                  ? "Разрешено · Показывает прогресс фонового скачивания"
                  : "Нажмите, чтобы разрешить уведомления о скачивании",
            ),
            trailing: _canPostNotifications
                ? null
                : const ChevronForwardIcon(),
          ),
        ),
    ];

    final debugEntries = <Widget>[
      ListItemInteraction(
        onTap: () => unawaited(
          _toggleCustomServerUrl(!settings.useCustomServerUrl),
        ),
        child: ListItemLayout(
          leading: const Icon(MaterialSymbols.dns_rounded),
          label: const Text("Свой адрес сервера"),
          supporting: Text(
            effectiveUri != null
                ? "Активен: $effectiveUri"
                : "Используется сервер по умолчанию",
          ),
          trailing: Switch(
            checked: settings.useCustomServerUrl,
            onCheckedChanged: (value) =>
                unawaited(_toggleCustomServerUrl(value)),
          ),
        ),
      ),
      Padding(
        padding: const .fromLTRB(16.0, 14.0, 16.0, 14.0),
        child: Flex.vertical(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: 10.0,
          children: [
            Text(
              "Адрес сервера API",
              style: typescaleTheme.bodyLarge.toTextStyle(
                color: colorTheme.onSurface,
              ),
            ),
            if (defaultUri != null)
              Text(
                "По умолчанию: $defaultUri",
                style: typescaleTheme.bodySmall.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
              ),
            TextField(
              controller: _serverUrlController,
              keyboardType: .url,
              textInputAction: .done,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: (_) {
                _hasEditedServerUrl = true;
                if (_serverUrlError != null) {
                  setState(() => _serverUrlError = null);
                }
              },
              onSubmitted: (_) => unawaited(_saveServerUrl()),
              decoration: InputDecoration(
                hintText: defaultUri?.toString() ?? "http://45.88.177.236:8000",
                errorText: _serverUrlError,
                filled: true,
                fillColor: colorTheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: .circular(12.0),
                  borderSide: BorderSide(color: colorTheme.outlineVariant),
                ),
              ),
            ),
            Flex.horizontal(
              spacing: 8.0,
              children: [
                SizedTouchTarget(
                  minimumSize: const .square(48.0),
                  child: FilledButton(
                    style: LegacyThemeFactory.createButtonStyle(
                      colorTheme: colorTheme,
                      elevationTheme: elevationTheme,
                      shapeTheme: shapeTheme,
                      stateTheme: stateTheme,
                      typescaleTheme: typescaleTheme,
                      size: .small,
                      color: .tonal,
                      tapTargetSize: .shrinkWrap,
                    ),
                    onPressed: () => unawaited(_saveServerUrl()),
                    child: const Text("Сохранить"),
                  ),
                ),
                SizedTouchTarget(
                  minimumSize: const .square(48.0),
                  child: TextButton(
                    style: LegacyThemeFactory.createButtonStyle(
                      colorTheme: colorTheme,
                      elevationTheme: elevationTheme,
                      shapeTheme: shapeTheme,
                      stateTheme: stateTheme,
                      typescaleTheme: typescaleTheme,
                      size: .small,
                      color: .text,
                      tapTargetSize: .shrinkWrap,
                    ),
                    onPressed: () => unawaited(_resetServerUrl()),
                    child: const Text("Сбросить"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ListItemInteraction(
        onTap: () => unawaited(cubit.setFirstRun(!settings.isFirstRun)),
        child: ListItemLayout(
          leading: const Icon(MaterialSymbols.flag_rounded),
          label: const Text("Флаг первого запуска"),
          supporting: Text(
            settings.isFirstRun
                ? "Активен · При следующем запуске откроется приветствие"
                : "Пройден · Открывается сразу каталог",
          ),
          trailing: Switch(
            checked: settings.isFirstRun,
            onCheckedChanged: (value) => unawaited(cubit.setFirstRun(value)),
          ),
        ),
      ),
    ];

    final aboutEntries = <Widget>[
      if (widget.onReplayOnboarding case final onReplayOnboarding?)
        ListItemInteraction(
          onTap: onReplayOnboarding,
          child: const ListItemLayout(
            leading: Icon(MaterialSymbols.replay_rounded),
            label: Text("Показать приветствие снова"),
            supporting: Text("Открыть экран знакомства и настройки разрешений"),
            trailing: ChevronForwardIcon(),
          ),
        ),
      if (widget.onPrivacyPolicyPressed case final onPrivacyPolicyPressed?)
        ListItemInteraction(
          onTap: onPrivacyPolicyPressed,
          child: const ListItemLayout(
            leading: Icon(MaterialSymbols.policy_rounded),
            label: Text("Политика конфиденциальности"),
            supporting: Text("Сведения об обработке данных и разрешениях"),
            trailing: ChevronForwardIcon(),
          ),
        ),
    ];

    final children = <Widget>[
      _buildSectionHeader(context, "Оформление"),
      ..._wrapSection(appearanceEntries),
      if (permissionEntries.isNotEmpty) ...[
        _buildSectionHeader(context, "Разрешения"),
        ..._wrapSection(permissionEntries),
      ],
      _buildSectionHeader(context, "Сервер и отладка"),
      ..._wrapSection(debugEntries),
      if (aboutEntries.isNotEmpty) ...[
        _buildSectionHeader(context, "О приложении"),
        ..._wrapSection(aboutEntries),
      ],
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.largeFlexible(
            containerColor: colorTheme.surfaceContainer,
            scrolledUnderContainerColor: colorTheme.surfaceContainerHighest,
            leading: const AppBarBackButton(),
            title: const Text("Настройки"),
            subtitle: const Text("Параметры и разрешения ITMO.Market"),
          ),
          SliverPadding(
            padding: .fromLTRB(
              padding.left + 8.0,
              0.0,
              padding.right + 8.0,
              padding.bottom + 24.0,
            ),
            sliver: SliverList.list(children: children),
          ),
        ],
      ),
    );
  }
}

class const _ThemeModeButton({
  required final AppThemeMode mode,
  required final bool selected,
  required final VoidCallback onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    final (icon, label) = switch (mode) {
      .system => (MaterialSymbols.brightness_auto_rounded, "Системная"),
      .light => (MaterialSymbols.light_mode_rounded, "Светлая"),
      .dark => (MaterialSymbols.dark_mode_rounded, "Тёмная"),
    };

    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: FilledButton(
        style:
            LegacyThemeFactory.createButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              size: .extraSmall,
              color: selected ? .filled : .tonal,
              tapTargetSize: .shrinkWrap,
            ).copyWith(
              padding: const WidgetStatePropertyAll(
                .symmetric(horizontal: 8.0),
              ),
            ),
        onPressed: onPressed,
        child: Flex.horizontal(
          mainAxisSize: .min,
          spacing: 4.0,
          children: [
            Icon(icon, size: 16.0, opticalSize: 18.0),
            Flexible.loose(
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: .ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
