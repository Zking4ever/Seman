import 'package:flutter/material.dart';

import '../../../shared/widgets/app_header.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppHeader(subtitle: 'Anonymous report'),
        Expanded(
          child: Center(
            child: Text(
              'Report form goes here',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
      ],
    );
  }
}
