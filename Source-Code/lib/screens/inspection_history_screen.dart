import 'package:material_ui/material_ui.dart';

import '../models/vehicle_inspection.dart';

class InspectionHistoryScreen extends StatelessWidget {
  const InspectionHistoryScreen({
    super.key,
    required this.inspections,
  });

  final List<VehicleInspection> inspections;

  IconData _iconForType(VehicleType type) => switch (type) {
        VehicleType.car => Icons.directions_car_rounded,
        VehicleType.bike => Icons.two_wheeler_rounded,
        VehicleType.suv => Icons.airport_shuttle_rounded,
        VehicleType.van => Icons.local_shipping_rounded,
      };

  String _formatDate(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d  $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Inspection History')),
      body: inspections.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.history_rounded, size: 38, color: colors.primary),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'No inspections yet',
                      style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Completed vehicle inspections will appear here.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: inspections.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = inspections[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _InspectionDetailScreen(
                          inspection: item,
                          formattedDate: _formatDate(item.createdAt),
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(_iconForType(item.vehicleType), color: colors.primary),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.displayName,
                                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.vehicleType.label} • ${item.registrationNumber}',
                                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    _StatusPill(
                                      label: item.hasAnyAccidentFlag
                                          ? 'Accident / Repair Flagged'
                                          : 'No Accidents',
                                      color: item.hasAnyAccidentFlag
                                          ? const Color(0xFFB45309)
                                          : const Color(0xFF0F766E),
                                    ),
                                    _StatusPill(
                                      label: 'Engine: ${item.engineCondition.label}',
                                      color: _colorForRating(item.engineCondition),
                                    ),
                                    _StatusPill(
                                      label: '${item.odometerKm} km',
                                      color: item.hasOdometerWarning
                                          ? const Color(0xFFB45309)
                                          : colors.primary,
                                    ),
                                    _StatusPill(
                                      label: 'Docs: ${item.verifiedDocumentCount}/4',
                                      color: item.verifiedDocumentCount == 4
                                          ? const Color(0xFF0F766E)
                                          : const Color(0xFFB45309),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

Color _colorForRating(CheckRating rating) => switch (rating) {
      CheckRating.good => const Color(0xFF0F766E),
      CheckRating.fair => const Color(0xFFB45309),
      CheckRating.issue => const Color(0xFFB91C1C),
    };

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _InspectionDetailScreen extends StatelessWidget {
  const _InspectionDetailScreen({
    required this.inspection,
    required this.formattedDate,
  });

  final VehicleInspection inspection;
  final String formattedDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(inspection.registrationNumber)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DetailCard(
            title: 'Vehicle Details',
            rows: [
              ('Vehicle', inspection.displayName),
              ('Type', inspection.vehicleType.label),
              ('Registration', inspection.registrationNumber),
              ('Inspected On', formattedDate),
            ],
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Exterior Inspection',
            rows: [
              ('Body', inspection.bodyStatus.label),
              ('Doors', inspection.doorsStatus.label),
              ('Paint', inspection.paintStatus.label),
              ('Windows', inspection.windowsStatus.label),
              if (inspection.exteriorNotes.isNotEmpty) ('Notes', inspection.exteriorNotes),
            ],
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Accident Detection',
            rows: [
              ('Previous Accident', inspection.hadPreviousAccident ? 'Yes' : 'No'),
              ('Body Repairs', inspection.hadBodyRepairs ? 'Yes' : 'No'),
              ('Airbag Deployment', inspection.hasAirbagDeployment ? 'Yes' : 'No'),
              if (inspection.accidentDetails.isNotEmpty) ('Details', inspection.accidentDetails),
            ],
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Engine Inspection',
            rows: [
              ('Engine Condition', inspection.engineCondition.label),
              ('Oil Leakage', inspection.oilLeakageLabel),
              ('Unusual Sounds', inspection.unusualSoundsLabel),
              if (inspection.engineNotes.isNotEmpty) ('Notes', inspection.engineNotes),
            ],
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Tyres & Brakes',
            rows: [
              ('Tyre Condition', inspection.tyreCondition.label),
              ('Tyre Wear', inspection.tyreWearLabel),
              ('Brake Performance', inspection.brakePerformance.label),
              ('Brake Condition', inspection.brakeCondition.label),
              if (inspection.tyreBrakeNotes.isNotEmpty) ('Notes', inspection.tyreBrakeNotes),
            ],
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Interior Inspection',
            rows: [
              ('Seats', inspection.seatsStatus.label),
              ('Dashboard', inspection.dashboardStatus.label),
              ('Seat Belts', inspection.seatBeltsStatus.label),
              ('Air Conditioning', inspection.acStatus.label),
              if (inspection.interiorNotes.isNotEmpty) ('Notes', inspection.interiorNotes),
            ],
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Odometer Check',
            rows: [
              ('Reading', '${inspection.odometerKm} km'),
              ('Check Status', inspection.odometerInconsistencySummary),
              (
                'Manual Flag',
                inspection.odometerInconsistencySuspected ? 'Inconsistency suspected' : 'None',
              ),
              if (inspection.odometerNotes.isNotEmpty) ('Notes', inspection.odometerNotes),
            ],
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Document Verification',
            rows: [
              ('Insurance', inspection.insuranceStatus.label),
              ('Registration Certificate (RC)', inspection.rcStatus.label),
              ('Pollution Certificate (PUC)', inspection.pucStatus.label),
              ('Service Records', inspection.serviceRecordsStatus.label),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final (label, value) in rows) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        label,
                        style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        value,
                        textAlign: TextAlign.right,
                        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
