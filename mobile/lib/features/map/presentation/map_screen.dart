import 'package:flutter/material.dart';

import '../../../shared/widgets/app_header.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppHeader(subtitle: 'Community reports'),
        Expanded(
          child: Center(
            child: Text(
              'Map goes here',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
      ],
    );
  }
}
