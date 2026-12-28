import 'package:flutter/material.dart';

import '../screens/help_policy_screen.dart';

const rose = Color(0xFFC2385A);
const green = Color(0xFF98CCAA);
const greenText = Color(0xFF3F6B4F);
const darkText = Color(0xFF654A50);
const muted = Color(0xFF806D70);
const pink = Color(0xFFFFE6EB);
const line = Color(0xFFF0D9DE);
const background = Color(0xFFFFF9F8);
const categories = ['Cakes', 'Cupcakes', 'Macarons'];

TextStyle heading(double size) => TextStyle(
  fontFamily: 'Nunito',
  fontSize: size,
  fontWeight: FontWeight.w800,
  color: rose,
);

void comingSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('A teammate’s screen, not connected yet')),
    );
}

/// Phone-width page with the design's header and optional bottom area.
class AppPage extends StatelessWidget {
  final String title;
  final bool showBack;
  final bool showHelp;
  final Widget? leading;
  final Widget child;
  final Widget? action;
  final Widget? nav;

  const AppPage({
    super.key,
    required this.title,
    required this.child,
    this.showBack = false,
    this.showHelp = false,
    this.leading,
    this.action,
    this.nav,
  });

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    return Theme(
      data: base.copyWith(
        textTheme: base.textTheme.apply(
          fontFamily: 'Inter',
          bodyColor: darkText,
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: rose),
      ),
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: DefaultTextStyle.merge(
                style: const TextStyle(fontFamily: 'Inter', color: darkText),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                      child: Row(
                        children: [
                          if (showBack)
                            IconButton(
                              tooltip: 'Back',
                              onPressed: () => Navigator.maybePop(context),
                              icon: const Icon(Icons.chevron_left),
                            ),
                          ?leading,
                          if (showBack || leading != null)
                            const SizedBox(width: 12),
                          Expanded(child: Text(title, style: heading(22))),
                          if (showHelp)
                            IconButton(
                              tooltip: 'Help',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => const HelpPolicyScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.help_outline, color: rose),
                            ),
                        ],
                      ),
                    ),
                    Expanded(child: child),
                    if (action != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: action,
                      ),
                    ?nav,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const PrimaryButton(this.label, {super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: green,
      foregroundColor: darkText,
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    onPressed: onPressed,
    child: Text(label),
  );
}

class Chips extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  const Chips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (var i = 0; i < labels.length; i++)
        ChoiceChip(
          label: Text(labels[i]),
          selected: i == selected,
          showCheckmark: false,
          backgroundColor: Colors.white,
          selectedColor: pink,
          side: BorderSide(color: i == selected ? rose : line),
          shape: const StadiumBorder(),
          onSelected: (_) => onSelected(i),
        ),
    ],
  );
}

InputDecoration fieldStyle(String hint, {IconData? icon}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color),
  );
  return InputDecoration(
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon),
    filled: true,
    fillColor: Colors.white,
    enabledBorder: border(line),
    focusedBorder: border(rose),
    errorBorder: border(Colors.red),
    focusedErrorBorder: border(Colors.red),
  );
}

class BottomBar extends StatelessWidget {
  final int selected;
  final List<(IconData, String)> items;
  final ValueChanged<int> onTap;

  const BottomBar({
    super.key,
    required this.selected,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: InkWell(
              onTap: () => onTap(i),
              child: Column(
                children: [
                  Icon(items[i].$1, color: i == selected ? rose : muted),
                  Text(
                    items[i].$2,
                    style: TextStyle(
                      fontSize: 10,
                      color: i == selected ? rose : muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
