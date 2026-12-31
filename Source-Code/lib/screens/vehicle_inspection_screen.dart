import 'package:material_ui/material_ui.dart';

import '../models/vehicle_inspection.dart';

class VehicleInspectionScreen extends StatefulWidget {
  const VehicleInspectionScreen({
    super.key,
    required this.onSave,
  });

  final ValueChanged<VehicleInspection> onSave;

  @override
  State<VehicleInspectionScreen> createState() => _VehicleInspectionScreenState();
}

class _VehicleInspectionScreenState extends State<VehicleInspectionScreen> {
  static const _stepTitles = [
    'Vehicle Details',
    'Exterior Inspection',
    'Accident Detection',
    'Engine Inspection',
  ];

  int _step = 0;
  final _detailsFormKey = GlobalKey<FormState>();

  // Step 1: Vehicle Details & Type
  VehicleType _vehicleType = VehicleType.car;
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _regController = TextEditingController();

  // Step 2: Exterior Inspection
  CheckRating _bodyStatus = CheckRating.good;
  CheckRating _doorsStatus = CheckRating.good;
  CheckRating _paintStatus = CheckRating.good;
  CheckRating _windowsStatus = CheckRating.good;
  final _exteriorNotesController = TextEditingController();

  // Step 3: Accident Detection
  bool _hadPreviousAccident = false;
  bool _hadBodyRepairs = false;
  bool _hasAirbagDeployment = false;
  final _accidentDetailsController = TextEditingController();

  // Step 4: Engine Inspection
  CheckRating _engineCondition = CheckRating.good;
  CheckRating _oilLeakage = CheckRating.good;
  CheckRating _unusualSounds = CheckRating.good;
  final _engineNotesController = TextEditingController();

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _regController.dispose();
    _exteriorNotesController.dispose();
    _accidentDetailsController.dispose();
    _engineNotesController.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0 && !(_detailsFormKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_step < _stepTitles.length - 1) {
      setState(() => _step++);
      return;
    }
    _submit();
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _submit() {
    final inspection = VehicleInspection(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      year: _yearController.text.trim(),
      registrationNumber: _regController.text.trim().toUpperCase(),
      vehicleType: _vehicleType,
      bodyStatus: _bodyStatus,
      doorsStatus: _doorsStatus,
      paintStatus: _paintStatus,
      windowsStatus: _windowsStatus,
      exteriorNotes: _exteriorNotesController.text.trim(),
      hadPreviousAccident: _hadPreviousAccident,
      hadBodyRepairs: _hadBodyRepairs,
      hasAirbagDeployment: _hasAirbagDeployment,
      accidentDetails: _accidentDetailsController.text.trim(),
      engineCondition: _engineCondition,
      oilLeakage: _oilLeakage,
      unusualSounds: _unusualSounds,
      engineNotes: _engineNotesController.text.trim(),
    );

    widget.onSave(inspection);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Inspection saved for ${inspection.displayName}')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final progress = (_step + 1) / _stepTitles.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle Inspection'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _stepTitles[_step],
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Step ${_step + 1} of ${_stepTitles.length}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: switch (_step) {
                  0 => _buildVehicleDetailsStep(context),
                  1 => _buildExteriorStep(context),
                  2 => _buildAccidentStep(context),
                  _ => _buildEngineStep(context),
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                border: Border(top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _back,
                      child: Text(_step == 0 ? 'Cancel' : 'Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _next,
                      child: Text(
                        _step == _stepTitles.length - 1 ? 'Save Inspection' : 'Next',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleDetailsStep(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Form(
      key: _detailsFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vehicle Type',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final type in VehicleType.values)
                _VehicleTypeOption(
                  type: type,
                  selected: _vehicleType == type,
                  onTap: () => setState(() => _vehicleType = type),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Vehicle Details',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _brandController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Brand',
              hintText: 'e.g. Toyota, Honda, Hyundai',
              prefixIcon: Icon(Icons.directions_car_outlined),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Please enter vehicle brand' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _modelController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Model',
              hintText: 'e.g. Corolla, Civic, Creta',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Please enter vehicle model' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _yearController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Year',
              hintText: 'e.g. 2022',
              prefixIcon: Icon(Icons.calendar_today_outlined),
            ),
            validator: (v) {
              final text = v?.trim() ?? '';
              final year = int.tryParse(text);
              if (year == null || text.length != 4 || year < 1950 || year > 2100) {
                return 'Enter a valid 4-digit year';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _regController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Registration Number',
              hintText: 'e.g. MH12AB1234',
              prefixIcon: Icon(Icons.confirmation_number_outlined),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Please enter registration number' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildExteriorStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RatingChecklistCard(
          title: 'Body',
          subtitle: 'Check panels for dents, rust, or alignment issues',
          icon: Icons.directions_car_filled_outlined,
          value: _bodyStatus,
          onChanged: (v) => setState(() => _bodyStatus = v),
        ),
        const SizedBox(height: 12),
        _RatingChecklistCard(
          title: 'Doors',
          subtitle: 'Inspect hinges, seals, locks, and smooth closing',
          icon: Icons.sensor_door_outlined,
          value: _doorsStatus,
          onChanged: (v) => setState(() => _doorsStatus = v),
        ),
        const SizedBox(height: 12),
        _RatingChecklistCard(
          title: 'Paint',
          subtitle: 'Look for scratches, fading, chips, or mismatched shades',
          icon: Icons.format_paint_outlined,
          value: _paintStatus,
          onChanged: (v) => setState(() => _paintStatus = v),
        ),
        const SizedBox(height: 12),
        _RatingChecklistCard(
          title: 'Windows',
          subtitle: 'Check windshield and glass for cracks or chips',
          icon: Icons.window_outlined,
          value: _windowsStatus,
          onChanged: (v) => setState(() => _windowsStatus = v),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _exteriorNotesController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Exterior Notes (Optional)',
            hintText: 'Record any scratches, dents, or glass damage',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  Widget _buildAccidentStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _YesNoQuestionCard(
          question: 'Has the vehicle been in a previous accident?',
          subtitle: 'Any minor or major collision history reported or visible',
          value: _hadPreviousAccident,
          onChanged: (v) => setState(() => _hadPreviousAccident = v),
        ),
        const SizedBox(height: 12),
        _YesNoQuestionCard(
          question: 'Have there been any previous body repairs?',
          subtitle: 'Replaced panels, filler, welding, or repainted areas',
          value: _hadBodyRepairs,
          onChanged: (v) => setState(() => _hadBodyRepairs = v),
        ),
        const SizedBox(height: 12),
        _YesNoQuestionCard(
          question: 'Have the airbags ever been deployed?',
          subtitle: 'Check dashboard, steering wheel, and airbag warning light',
          value: _hasAirbagDeployment,
          onChanged: (v) => setState(() => _hasAirbagDeployment = v),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _accidentDetailsController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Accident / Repair Details (Optional)',
            hintText: 'Describe any past incidents or repaired panels',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  Widget _buildEngineStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RatingChecklistCard(
          title: 'Engine Condition',
          subtitle: 'Overall startup, idling stability, and performance',
          icon: Icons.build_circle_outlined,
          value: _engineCondition,
          onChanged: (v) => setState(() => _engineCondition = v),
        ),
        const SizedBox(height: 12),
        _RatingChecklistCard(
          title: 'Oil Leakage',
          subtitle: 'Inspect engine block, gasket, and underneath for oil',
          icon: Icons.opacity_outlined,
          value: _oilLeakage,
          labels: const {
            CheckRating.good: 'No Leak',
            CheckRating.fair: 'Seepage',
            CheckRating.issue: 'Leak',
          },
          onChanged: (v) => setState(() => _oilLeakage = v),
        ),
        const SizedBox(height: 12),
        _RatingChecklistCard(
          title: 'Unusual Sounds',
          subtitle: 'Listen for knocking, rattling, squealing, or misfires',
          icon: Icons.graphic_eq_rounded,
          value: _unusualSounds,
          labels: const {
            CheckRating.good: 'None',
            CheckRating.fair: 'Minor',
            CheckRating.issue: 'Loud',
          },
          onChanged: (v) => setState(() => _unusualSounds = v),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _engineNotesController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Engine Notes (Optional)',
            hintText: 'Add observations about engine health or noises',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}

class _VehicleTypeOption extends StatelessWidget {
  const _VehicleTypeOption({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final VehicleType type;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (type) {
        VehicleType.car => Icons.directions_car_rounded,
        VehicleType.bike => Icons.two_wheeler_rounded,
        VehicleType.suv => Icons.airport_shuttle_rounded,
        VehicleType.van => Icons.local_shipping_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colors.primary.withValues(alpha: 0.12) : colors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(_icon, color: selected ? colors.primary : colors.onSurfaceVariant),
              const SizedBox(width: 10),
              Text(
                type.label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? colors.primary : colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingChecklistCard extends StatelessWidget {
  const _RatingChecklistCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
    this.labels,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final CheckRating value;
  final ValueChanged<CheckRating> onChanged;
  final Map<CheckRating, String>? labels;

  Color _chipColor(CheckRating rating) => switch (rating) {
        CheckRating.good => const Color(0xFF0F766E),
        CheckRating.fair => const Color(0xFFB45309),
        CheckRating.issue => const Color(0xFFB91C1C),
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        subtitle,
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final rating in CheckRating.values) ...[
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text(labels?[rating] ?? rating.label)),
                      selected: value == rating,
                      selectedColor: _chipColor(rating).withValues(alpha: 0.16),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: value == rating ? _chipColor(rating) : colors.onSurfaceVariant,
                      ),
                      side: BorderSide(
                        color: value == rating ? _chipColor(rating) : colors.outlineVariant,
                      ),
                      onSelected: (_) => onChanged(rating),
                    ),
                  ),
                  if (rating != CheckRating.values.last) const SizedBox(width: 8),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _YesNoQuestionCard extends StatelessWidget {
  const _YesNoQuestionCard({
    required this.question,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String question;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question,
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('No')),
                    selected: !value,
                    selectedColor: const Color(0xFF0F766E).withValues(alpha: 0.16),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: !value ? const Color(0xFF0F766E) : colors.onSurfaceVariant,
                    ),
                    side: BorderSide(
                      color: !value ? const Color(0xFF0F766E) : colors.outlineVariant,
                    ),
                    onSelected: (_) => onChanged(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Yes')),
                    selected: value,
                    selectedColor: const Color(0xFFB45309).withValues(alpha: 0.16),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: value ? const Color(0xFFB45309) : colors.onSurfaceVariant,
                    ),
                    side: BorderSide(
                      color: value ? const Color(0xFFB45309) : colors.outlineVariant,
                    ),
                    onSelected: (_) => onChanged(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
