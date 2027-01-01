import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/dialog/watch_time_deviation_dialog.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/forms/offset_rate_form.dart';
import 'package:regulate/repository/offset_rate_repository.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Widget _buildRunningMeasurements(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return StreamBuilder<List<RunningMeasurement>>(
      stream: AppController.to.offsetRateRepository.getRunningStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text('Could not load measurements: ${snapshot.error}'),
          );
        }

        final measurements = snapshot.data ?? [];
        if (measurements.isEmpty) {
          return Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: colorScheme.secondaryContainer,
                foregroundColor: colorScheme.onSecondaryContainer,
                child: const Icon(Icons.speed_outlined),
              ),
              title: Text(
                'No measurements running',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Start a measurement to see it here',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
              for (var index = 0; index < measurements.length; index++) ...[
                if (index > 0) const Divider(height: 1),
                Builder(
                  builder: (context) {
                    final measurement = measurements[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: colorScheme.tertiaryContainer,
                        foregroundColor: colorScheme.onTertiaryContainer,
                        child: const Icon(Icons.speed),
                      ),
                      title: Text(measurement.watch.name),
                      subtitle: Text(measurement.position.description),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        final formKey = GlobalKey<FormState>();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            fullscreenDialog: true,
                            builder: (_) => OffsetRateForm(
                              watch: measurement.watch,
                              position: measurement.position,
                              config: FormConfig<OffsetRate>(
                                formKey: formKey,
                                title: 'Finish measurement',
                                submitText: 'Finish',
                                submitIcon: Icons.save,
                                initialValue: measurement.rate,
                                onSubmit: (offsetRate) async {
                                  await AppController.to.offsetRateRepository
                                      .save(offsetRate);
                                },
                                onDelete: (offsetRate) async {
                                  await AppController.to.offsetRateRepository
                                      .delete(offsetRate);
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        centerTitle: false,
        scrolledUnderElevation: 0,
        actions: [
          PopupMenuButton<void>(
            tooltip: 'Tools',
            icon: Icon(Icons.build_outlined, color: colorScheme.primary),
            itemBuilder: (context) => [
              const PopupMenuItem<void>(
                enabled: false,
                child: Row(
                  children: [
                    Icon(Icons.bedtime_outlined),
                    SizedBox(width: 12),
                    Flexible(child: Text('Night position')),
                  ],
                ),
              ),
              const PopupMenuItem<void>(
                enabled: false,
                child: Row(
                  children: [
                    Icon(Icons.add),
                    SizedBox(width: 12),
                    Flexible(child: Text('Measurement')),
                  ],
                ),
              ),
              PopupMenuItem<void>(
                key: const ValueKey('check-watch-time-deviation'),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => WatchTimeDeviationDialog(
                    offsetService: AppController.to.offsetService,
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.straighten),
                    SizedBox(width: 12),
                    Flexible(child: Text('Check watch time deviation')),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        children: [
          Text(
            'Running measurements',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _buildRunningMeasurements(context),
        ],
      ),
    );
  }
}
