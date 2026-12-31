import 'dart:io';

import 'package:flutter/services.dart';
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
                final riskColor = _colorForRisk(item.riskLevel);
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
                                      label: 'Score: ${item.conditionScore}/100',
                                      color: riskColor,
                                    ),
                                    _StatusPill(
                                      label: item.riskLevel.label,
                                      color: riskColor,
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

Color _colorForRisk(RiskLevel risk) => switch (risk) {
      RiskLevel.low => const Color(0xFF0F766E),
      RiskLevel.medium => const Color(0xFFB45309),
      RiskLevel.high => const Color(0xFFB91C1C),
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
    final textTheme = Theme.of(context).textTheme;
    final riskColor = _colorForRisk(inspection.riskLevel);
    final factors = inspection.riskFactors;

    return Scaffold(
      appBar: AppBar(
        title: Text(inspection.registrationNumber),
        actions: [
          IconButton(
            tooltip: 'Copy Report',
            icon: const Icon(Icons.copy_rounded),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: inspection.toReportText()));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Full inspection report copied to clipboard')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: riskColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: riskColor.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Condition Score',
                            style: textTheme.bodySmall?.copyWith(
                              color: riskColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${inspection.conditionScore} / 100',
                            style: textTheme.headlineMedium?.copyWith(
                              color: riskColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: riskColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        inspection.riskLevel.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (factors.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final f in factors)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '• $f',
                        style: textTheme.bodySmall?.copyWith(
                          color: riskColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ] else ...[
                  const SizedBox(height: 8),
                  Text(
                    'No major risk factors identified.',
                    style: textTheme.bodySmall?.copyWith(color: riskColor),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        inspection.riskLevel == RiskLevel.low
                            ? Icons.verified_rounded
                            : Icons.build_circle_outlined,
                        color: riskColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Recommendations',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    inspection.recommendationTitle,
                    style: textTheme.titleSmall?.copyWith(
                      color: riskColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final rec in inspection.recommendations)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: TextStyle(color: riskColor, fontWeight: FontWeight.w700)),
                          Expanded(
                            child: Text(
                              rec,
                              style: textTheme.bodyMedium?.copyWith(height: 1.35),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: inspection.toReportText()));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Full inspection report copied to clipboard')),
                      );
                    },
                    icon: const Icon(Icons.assignment_outlined),
                    label: const Text('Copy Full Report'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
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
              ('Panels Aligned', inspection.exteriorPanelsAligned ? 'Yes' : 'No'),
              ('Lights & Mirrors Working', inspection.lightsAndMirrorsWorking ? 'Yes' : 'No'),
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
              ('Starts Smoothly', inspection.engineStartsSmoothly ? 'Yes' : 'No'),
              ('No Excessive Smoke', inspection.noExcessiveExhaustSmoke ? 'Yes' : 'No'),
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
              ('Spare Tyre Available', inspection.spareTyreAvailable ? 'Yes' : 'No'),
              ('Brakes Straight (No Pull)', inspection.brakesStraightNoPull ? 'Yes' : 'No'),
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
              ('Electronics Working', inspection.allInteriorElectronicsWork ? 'Yes' : 'No'),
              ('No Water Damage / Odor', inspection.noWaterDamageOrOdor ? 'Yes' : 'No'),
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
                'Matches Service Records',
                inspection.odometerMatchesServiceRecords ? 'Yes' : 'No',
              ),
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
              ('Chassis Matches Docs', inspection.chassisMatchesDocuments ? 'Yes' : 'No'),
            ],
          ),
          const SizedBox(height: 12),
          _DetailCard(
            title: 'Damage Report (${inspection.damageReports.length})',
            rows: inspection.damageReports.isEmpty
                ? const [('Status', 'No damage reported')]
                : [
                    for (final d in inspection.damageReports)
                      (
                        '${d.type.label} (${d.severity.label})',
                        d.notes.isNotEmpty ? '${d.location} — ${d.notes}' : d.location,
                      ),
                  ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Inspection Photos (${inspection.photos.length})',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  if (inspection.photos.isEmpty)
                    Text(
                      'No photos uploaded',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    for (final p in inspection.photos)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: p.filePath != null && File(p.filePath!).existsSync()
                                ? Image.file(
                                    File(p.filePath!),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
                                  )
                                : Container(
                                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                    child: Icon(
                                      Icons.photo_outlined,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                          ),
                        ),
                        title: Text(p.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          p.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: p.filePath != null && File(p.filePath!).existsSync()
                            ? () => showDialog<void>(
                                  context: context,
                                  builder: (_) => Dialog(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Image.file(File(p.filePath!), fit: BoxFit.contain),
                                        Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Text(
                                            p.label,
                                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                            : null,
                      ),
                ],
              ),
            ),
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
