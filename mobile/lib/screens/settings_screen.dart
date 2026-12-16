import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "../providers/locale_provider.dart";
import "../providers/theme_provider.dart";
import "../utils/context_ext.dart";

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final loc = context.watch<LocaleProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(context.t.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(context, context.t.appearance),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: Text(context.t.darkMode),
            value: theme.isDark,
            onChanged: theme.setDark,
          ),
          const Divider(),
          _section(context, context.t.language),
          for (final e in LocaleProvider.names.entries)
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(e.value),
              trailing: loc.locale.languageCode == e.key
                  ? Icon(Icons.check, color: context.cs.primary)
                  : null,
              onTap: () => loc.setLocale(Locale(e.key)),
            ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: context.cs.primary,
          ),
        ),
      );
}

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return IconButton(
      tooltip: context.t.darkMode,
      icon: Icon(theme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: theme.toggle,
    );
  }
}

class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.read<LocaleProvider>();
    return PopupMenuButton<String>(
      tooltip: context.t.language,
      icon: const Icon(Icons.language),
      onSelected: (code) => loc.setLocale(Locale(code)),
      itemBuilder: (_) => [
        for (final e in LocaleProvider.names.entries)
          PopupMenuItem(value: e.key, child: Text(e.value)),
      ],
    );
  }
}