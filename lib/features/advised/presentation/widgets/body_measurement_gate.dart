import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

class BodyMeasurementGate extends StatefulWidget {
  const BodyMeasurementGate({
    super.key,
    required this.enabled,
    required this.child,
  });
  final Future<bool> Function() enabled;
  final Widget child;

  @override
  State<BodyMeasurementGate> createState() => _BodyMeasurementGateState();
}

class _BodyMeasurementGateState extends State<BodyMeasurementGate> {
  late Future<bool> access = widget.enabled();

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: access,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return TextButton.icon(
          onPressed: () => setState(() => access = widget.enabled()),
          icon: const Icon(Icons.refresh),
          label: Text(AppLocalizations.of(context).bodyRetryAccess),
        );
      }
      return snapshot.data == true ? widget.child : const SizedBox.shrink();
    },
  );
}
