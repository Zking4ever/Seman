import 'package:material_ui/material_ui.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    this.subtitle = '',
    this.badgeText,
    this.uppercaseSubtitle = false,
  });

  final String subtitle;
  final String? badgeText;
  final bool uppercaseSubtitle;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, top: 10, bottom: 6),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Image.asset(
            'assets/images/seman_logo.png',
            width: 38,
            height: 38,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
