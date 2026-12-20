import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class ReminderScreen extends StatelessWidget {
  const ReminderScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final r = state.reminder;
          final time = TimeOfDay(hour: r.hour, minute: r.minute);
          return Scaffold(
            appBar: AppBar(title: const Text('Study reminder')),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(children: [
                  SwitchListTile(
                    title: const Text('Daily reminder'),
                    subtitle: const Text('Shown in-app if you have not studied by this time'),
                    value: r.enabled,
                    onChanged: (v) => state.setReminder(Reminder(enabled: v, hour: r.hour, minute: r.minute)),
                  ),
                  ListTile(
                    title: const Text('Time'),
                    trailing: Text(time.format(context)),
                    onTap: () async {
                      final t = await showTimePicker(context: context, initialTime: time);
                      if (t != null) {
                        await state.setReminder(Reminder(enabled: r.enabled, hour: t.hour, minute: t.minute));
                      }
                    },
                  ),
                ]),
              ),
            ),
          );
        },
      );
}
