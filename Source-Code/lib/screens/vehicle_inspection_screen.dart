import 'dart:io';

import 'package:image_picker/image_picker.dart';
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
    'Tyres & Brakes',
    'Interior Inspection',
    'Odometer & Documents',
    'Photos, Damage & Review',
  ];

  int _step = 0;
  final _detailsFormKey = GlobalKey<FormState>();
  final _odometerFormKey = GlobalKey<FormState>();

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
  bool _exteriorPanelsAligned = true;
  bool _lightsAndMirrorsWorking = true;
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
  bool _engineStartsSmoothly = true;
  bool _noExcessiveExhaustSmoke = true;
  final _engineNotesController = TextEditingController();

  // Step 5: Tyres & Brakes
  CheckRating _tyreCondition = CheckRating.good;
  CheckRating _tyreWear = CheckRating.good;
  CheckRating _brakePerformance = CheckRating.good;
  CheckRating _brakeCondition = CheckRating.good;
  bool _spareTyreAvailable = true;
  bool _brakesStraightNoPull = true;
  final _tyreBrakeNotesController = TextEditingController();

  // Step 6: Interior Inspection
  CheckRating _seatsStatus = CheckRating.good;
  CheckRating _dashboardStatus = CheckRating.good;
  CheckRating _seatBeltsStatus = CheckRating.good;
  CheckRating _acStatus = CheckRating.good;
  bool _allInteriorElectronicsWork = true;
  bool _noWaterDamageOrOdor = true;
  final _interiorNotesController = TextEditingController();

  // Step 7: Odometer & Documents
  final _odometerController = TextEditingController();
  bool _odometerInconsistencySuspected = false;
  bool _odometerMatchesServiceRecords = true;
  final _odometerNotesController = TextEditingController();
  DocumentStatus _insuranceStatus = DocumentStatus.verified;
  DocumentStatus _rcStatus = DocumentStatus.verified;
  DocumentStatus _pucStatus = DocumentStatus.verified;
  DocumentStatus _serviceRecordsStatus = DocumentStatus.verified;
  bool _chassisMatchesDocuments = true;

  // Step 8: Photos & Damage Reporting
  final List<InspectionPhotoItem> _photos = [];
  final List<DamageReportItem> _damageReports = [];
  static const _photoCategories = [
    'Front',
    'Rear',
    'Left Side',
    'Right Side',
    'Engine Bay',
    'Interior',
    'Odometer',
    'Damage Close-up',
  ];
  String _selectedPhotoCategory = 'Front';
  DamageType _selectedDamageType = DamageType.scratch;
  DamageSeverity _selectedDamageSeverity = DamageSeverity.minor;
  final _damageLocationController = TextEditingController();
  final _damageNotesController = TextEditingController();

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _regController.dispose();
    _exteriorNotesController.dispose();
    _accidentDetailsController.dispose();
    _engineNotesController.dispose();
    _tyreBrakeNotesController.dispose();
    _interiorNotesController.dispose();
    _odometerController.dispose();
    _odometerNotesController.dispose();
    _damageLocationController.dispose();
    _damageNotesController.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0 && !(_detailsFormKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_step == 6 && !(_odometerFormKey.currentState?.validate() ?? false)) {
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

  VehicleInspection _buildInspectionDraft() {
    return VehicleInspection(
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
      exteriorPanelsAligned: _exteriorPanelsAligned,
      lightsAndMirrorsWorking: _lightsAndMirrorsWorking,
      exteriorNotes: _exteriorNotesController.text.trim(),
      hadPreviousAccident: _hadPreviousAccident,
      hadBodyRepairs: _hadBodyRepairs,
      hasAirbagDeployment: _hasAirbagDeployment,
      accidentDetails: _accidentDetailsController.text.trim(),
      engineCondition: _engineCondition,
      oilLeakage: _oilLeakage,
      unusualSounds: _unusualSounds,
      engineStartsSmoothly: _engineStartsSmoothly,
      noExcessiveExhaustSmoke: _noExcessiveExhaustSmoke,
      engineNotes: _engineNotesController.text.trim(),
      tyreCondition: _tyreCondition,
      tyreWear: _tyreWear,
      brakePerformance: _brakePerformance,
      brakeCondition: _brakeCondition,
      spareTyreAvailable: _spareTyreAvailable,
      brakesStraightNoPull: _brakesStraightNoPull,
      tyreBrakeNotes: _tyreBrakeNotesController.text.trim(),
      seatsStatus: _seatsStatus,
      dashboardStatus: _dashboardStatus,
      seatBeltsStatus: _seatBeltsStatus,
      acStatus: _acStatus,
      allInteriorElectronicsWork: _allInteriorElectronicsWork,
      noWaterDamageOrOdor: _noWaterDamageOrOdor,
      interiorNotes: _interiorNotesController.text.trim(),
      odometerKm: int.tryParse(_odometerController.text.trim()) ?? 0,
      odometerInconsistencySuspected: _odometerInconsistencySuspected,
      odometerMatchesServiceRecords: _odometerMatchesServiceRecords,
      odometerNotes: _odometerNotesController.text.trim(),
      insuranceStatus: _insuranceStatus,
      rcStatus: _rcStatus,
      pucStatus: _pucStatus,
      serviceRecordsStatus: _serviceRecordsStatus,
      chassisMatchesDocuments: _chassisMatchesDocuments,
      damageReports: List<DamageReportItem>.unmodifiable(_damageReports),
      photos: List<InspectionPhotoItem>.unmodifiable(_photos),
    );
  }

  void _submit() {
    final inspection = _buildInspectionDraft();
    widget.onSave(inspection);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved ${inspection.displayName} — Score ${inspection.conditionScore}/100 (${inspection.riskLevel.label})',
        ),
      ),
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
                  3 => _buildEngineStep(context),
                  4 => _buildTyresBrakesStep(context),
                  5 => _buildInteriorStep(context),
                  6 => _buildOdometerAndDocsStep(context),
                  _ => _buildPhotosDamageReviewStep(context),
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
        const SizedBox(height: 12),
        _YesNoQuestionCard(
          question: 'Are all exterior panels properly aligned?',
          subtitle: 'Check gaps around hood, trunk, bumpers, and doors',
          value: _exteriorPanelsAligned,
          positiveIsYes: true,
          onChanged: (v) => setState(() => _exteriorPanelsAligned = v),
        ),
        const SizedBox(height: 12),
        _YesNoQuestionCard(
          question: 'Are headlights, brake lights, and mirrors working?',
          subtitle: 'Confirm lenses are intact and indicators function',
          value: _lightsAndMirrorsWorking,
          positiveIsYes: true,
          onChanged: (v) => setState(() => _lightsAndMirrorsWorking = v),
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
        const SizedBox(height: 12),
        _YesNoQuestionCard(
          question: 'Does the engine start smoothly without hesitation?',
          subtitle: 'Observe cold start and idle RPM stability',
          value: _engineStartsSmoothly,
          positiveIsYes: true,
          onChanged: (v) => setState(() => _engineStartsSmoothly = v),
        ),
        const SizedBox(height: 12),
        _YesNoQuestionCard(
          question: 'Is exhaust free from excessive smoke?',
          subtitle: 'Check for heavy blue, white, or black smoke',
          value: _noExcessiveExhaustSmoke,
          positiveIsYes: true,
          onChanged: (v) => setState(() => _noExcessiveExhaustSmoke = v),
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

  Widget _buildTyresBrakesStep(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Tyre Inspection',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        _RatingChecklistCard(
          title: 'Tyre Condition',
          subtitle: 'Inspect sidewalls for cracks, bulges, or cuts',
          icon: Icons.tire_repair_outlined,
          value: _tyreCondition,
          onChanged: (v) => setState(() => _tyreCondition = v),
        ),
        const SizedBox(height: 12),
        _RatingChecklistCard(
          title: 'Tyre Wear',
          subtitle: 'Check tread depth and even wear across tyres',
          icon: Icons.speed_outlined,
          value: _tyreWear,
          labels: const {
            CheckRating.good: 'Minimal',
            CheckRating.fair: 'Moderate',
            CheckRating.issue: 'Worn',
          },
          onChanged: (v) => setState(() => _tyreWear = v),
        ),
        const SizedBox(height: 20),
        Text(
          'Brake Inspection',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        _RatingChecklistCard(
          title: 'Brake Performance',
          subtitle: 'Check stopping responsiveness, pulling, or vibration',
          icon: Icons.disc_full_outlined,
          value: _brakePerformance,
          onChanged: (v) => setState(() => _brakePerformance = v),
        ),
        const SizedBox(height: 12),
        _RatingChecklistCard(
          title: 'Brake Condition',
          subtitle: 'Inspect brake pads, rotors, drums, and fluid level',
          icon: Icons.handyman_outlined,
          value: _brakeCondition,
          onChanged: (v) => setState(() => _brakeCondition = v),
        ),
        const SizedBox(height: 12),
        _YesNoQuestionCard(
          question: 'Is a spare tyre and toolkit available?',
          subtitle: 'Verify spare condition, jack, and wrench',
          value: _spareTyreAvailable,
          positiveIsYes: true,
          onChanged: (v) => setState(() => _spareTyreAvailable = v),
        ),
        const SizedBox(height: 12),
        _YesNoQuestionCard(
          question: 'Does the vehicle brake straight without pulling?',
          subtitle: 'Check steering stability during moderate braking',
          value: _brakesStraightNoPull,
          positiveIsYes: true,
          onChanged: (v) => setState(() => _brakesStraightNoPull = v),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _tyreBrakeNotesController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Tyres & Brakes Notes (Optional)',
            hintText: 'Note uneven wear, low pads, or brake noise',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  Widget _buildInteriorStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RatingChecklistCard(
          title: 'Seats',
          subtitle: 'Check upholstery, tears, stains, and adjustments',
          icon: Icons.airline_seat_recline_normal_rounded,
          value: _seatsStatus,
          onChanged: (v) => setState(() => _seatsStatus = v),
        ),
        const SizedBox(height: 12),
        _RatingChecklistCard(
          title: 'Dashboard',
          subtitle: 'Check gauges, infotainment, switches, and warning lights',
          icon: Icons.dashboard_outlined,
          value: _dashboardStatus,
          onChanged: (v) => setState(() => _dashboardStatus = v),
        ),
        const SizedBox(height: 12),
        _RatingChecklistCard(
          title: 'Seat Belts',
          subtitle: 'Verify webbing condition, latches, and retraction',
          icon: Icons.health_and_safety_outlined,
          value: _seatBeltsStatus,
          onChanged: (v) => setState(() => _seatBeltsStatus = v),
        ),
        const SizedBox(height: 12),
        _RatingChecklistCard(
          title: 'Air Conditioning',
          subtitle: 'Test cooling strength, airflow, and cabin odor',
          icon: Icons.ac_unit_rounded,
          value: _acStatus,
          onChanged: (v) => setState(() => _acStatus = v),
        ),
        const SizedBox(height: 12),
        _YesNoQuestionCard(
          question: 'Do all interior electronics and power windows work?',
          subtitle: 'Check infotainment, locks, lights, and window switches',
          value: _allInteriorElectronicsWork,
          positiveIsYes: true,
          onChanged: (v) => setState(() => _allInteriorElectronicsWork = v),
        ),
        const SizedBox(height: 12),
        _YesNoQuestionCard(
          question: 'Is the cabin free of water damage or damp odor?',
          subtitle: 'Inspect carpets, under seats, and trunk lining',
          value: _noWaterDamageOrOdor,
          positiveIsYes: true,
          onChanged: (v) => setState(() => _noWaterDamageOrOdor = v),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _interiorNotesController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Interior Notes (Optional)',
            hintText: 'Add any cabin wear or electrical observations',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  (bool warning, String message) _evaluateOdometer(String rawKm) {
    final km = int.tryParse(rawKm.trim());
    if (km == null) {
      return (false, 'Enter the kilometre reading to check for inconsistencies.');
    }
    if (_odometerInconsistencySuspected) {
      return (true, 'Flagged manually: possible rollback or wear mismatch.');
    }
    final parsedYear = int.tryParse(_yearController.text.trim());
    if (parsedYear == null) {
      return (false, 'Reading entered: $km km.');
    }
    final age = (DateTime.now().year - parsedYear).clamp(1, 50);
    final avgPerYear = km / age;
    if (age >= 4 && km < 10000) {
      return (
        true,
        'Unusually low for a $age-year-old vehicle (~${avgPerYear.round()} km/yr). Verify service records.',
      );
    }
    if (avgPerYear > 30000) {
      return (
        true,
        'High usage (~${avgPerYear.round()} km/yr). Inspect wear parts carefully.',
      );
    }
    return (false, 'Looks consistent with vehicle age (~${avgPerYear.round()} km/yr).');
  }

  Widget _buildOdometerAndDocsStep(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (hasWarning, statusMessage) = _evaluateOdometer(_odometerController.text);
    final statusColor = hasWarning ? const Color(0xFFB45309) : const Color(0xFF0F766E);

    return Form(
      key: _odometerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Odometer Check',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _odometerController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Odometer Reading (km)',
              hintText: 'e.g. 42500',
              prefixIcon: Icon(Icons.speed_rounded),
              suffixText: 'km',
            ),
            validator: (v) {
              final km = int.tryParse(v?.trim() ?? '');
              if (km == null || km < 0) {
                return 'Enter a valid kilometre reading';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Icon(
                  hasWarning ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                  color: statusColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    statusMessage,
                    style: textTheme.bodySmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: SwitchListTile(
              title: Text(
                'Suspect odometer inconsistency',
                style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'Toggle if wear does not match reading or service logs',
                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
              value: _odometerInconsistencySuspected,
              onChanged: (v) => setState(() => _odometerInconsistencySuspected = v),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _odometerNotesController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Odometer Notes (Optional)',
              hintText: 'Any discrepancy with service history or pedal/seat wear',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Document Verification',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _DocumentStatusCard(
            title: 'Insurance',
            subtitle: 'Active policy matching vehicle details',
            icon: Icons.shield_outlined,
            value: _insuranceStatus,
            onChanged: (v) => setState(() => _insuranceStatus = v),
          ),
          const SizedBox(height: 10),
          _DocumentStatusCard(
            title: 'Registration Certificate (RC)',
            subtitle: 'Original RC matching owner and chassis/engine no.',
            icon: Icons.description_outlined,
            value: _rcStatus,
            onChanged: (v) => setState(() => _rcStatus = v),
          ),
          const SizedBox(height: 10),
          _DocumentStatusCard(
            title: 'Pollution Certificate (PUC)',
            subtitle: 'Valid emissions compliance certificate',
            icon: Icons.eco_outlined,
            value: _pucStatus,
            onChanged: (v) => setState(() => _pucStatus = v),
          ),
          const SizedBox(height: 10),
          _DocumentStatusCard(
            title: 'Service Records',
            subtitle: 'Authorized service history and maintenance bills',
            icon: Icons.receipt_long_outlined,
            value: _serviceRecordsStatus,
            onChanged: (v) => setState(() => _serviceRecordsStatus = v),
          ),
          const SizedBox(height: 12),
          _YesNoQuestionCard(
            question: 'Does the odometer reading match service records?',
            subtitle: 'Confirm readings increase consistently over time',
            value: _odometerMatchesServiceRecords,
            positiveIsYes: true,
            onChanged: (v) => setState(() => _odometerMatchesServiceRecords = v),
          ),
          const SizedBox(height: 12),
          _YesNoQuestionCard(
            question: 'Do chassis and engine numbers match documents?',
            subtitle: 'Verify VIN/chassis stamping against RC and insurance',
            value: _chassisMatchesDocuments,
            positiveIsYes: true,
            onChanged: (v) => setState(() => _chassisMatchesDocuments = v),
          ),
        ],
      ),
    );
  }

  final _imagePicker = ImagePicker();
  bool _isPickingPhoto = false;

  Future<void> _showPhotoSourceSheet() async {
    if (_isPickingPhoto) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take Photo (Camera)'),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (source == null || !mounted) return;
    await _pickPhoto(source);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() => _isPickingPhoto = true);
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (picked == null || !mounted) return;

      final index = _photos.length + 1;
      setState(() {
        _photos.add(
          InspectionPhotoItem(
            id: '${DateTime.now().microsecondsSinceEpoch}_$index',
            label: _selectedPhotoCategory,
            fileName: picked.name,
            filePath: picked.path,
            capturedAt: DateTime.now(),
          ),
        );
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Could not open camera. Please check camera permission and try again.'
                : 'Could not open gallery. Please check storage/photo permission and try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  void _addDamageReport() {
    final location = _damageLocationController.text.trim();
    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a damage location (e.g. Front Bumper)')),
      );
      return;
    }
    setState(() {
      _damageReports.add(
        DamageReportItem(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          type: _selectedDamageType,
          location: location,
          severity: _selectedDamageSeverity,
          notes: _damageNotesController.text.trim(),
        ),
      );
      _damageLocationController.clear();
      _damageNotesController.clear();
    });
  }

  Widget _buildPhotosDamageReviewStep(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final draft = _buildInspectionDraft();
    final riskColor = switch (draft.riskLevel) {
      RiskLevel.low => const Color(0xFF0F766E),
      RiskLevel.medium => const Color(0xFFB45309),
      RiskLevel.high => const Color(0xFFB91C1C),
    };
    final factors = draft.riskFactors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Score & Risk Summary Card
        Container(
          padding: const EdgeInsets.all(18),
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
                          'Inspection Score',
                          style: textTheme.bodySmall?.copyWith(
                            color: riskColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${draft.conditionScore} / 100',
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
                      draft.riskLevel.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (factors.isEmpty)
                Text(
                  'No major risk factors detected.',
                  style: textTheme.bodySmall?.copyWith(color: riskColor),
                )
              else
                for (final f in factors)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      '• $f',
                      style: textTheme.bodySmall?.copyWith(
                        color: riskColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Photo Upload Section
        Text(
          'Vehicle Photos',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final category in _photoCategories)
              ChoiceChip(
                label: Text(category),
                selected: _selectedPhotoCategory == category,
                onSelected: (_) => setState(() => _selectedPhotoCategory = category),
              ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _isPickingPhoto ? null : _showPhotoSourceSheet,
          icon: _isPickingPhoto
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_a_photo_outlined),
          label: Text(
            _isPickingPhoto ? 'Opening Picker...' : 'Upload $_selectedPhotoCategory Photo',
          ),
        ),
        if (_photos.isNotEmpty) ...[
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (final photo in _photos)
                  ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: photo.filePath != null && File(photo.filePath!).existsSync()
                            ? Image.file(
                                File(photo.filePath!),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Icon(
                                  Icons.broken_image_outlined,
                                  color: colors.onSurfaceVariant,
                                ),
                              )
                            : Container(
                                color: colors.primary.withValues(alpha: 0.1),
                                child: Icon(Icons.photo_outlined, color: colors.primary),
                              ),
                      ),
                    ),
                    title: Text(photo.label),
                    subtitle: Text(
                      photo.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => setState(() => _photos.remove(photo)),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),

        // Damage Reporting Section
        Text(
          'Damage Reporting',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final type in DamageType.values)
                      ChoiceChip(
                        label: Text(type.label),
                        selected: _selectedDamageType == type,
                        onSelected: (_) => setState(() => _selectedDamageType = type),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _damageLocationController,
                  decoration: const InputDecoration(
                    labelText: 'Location / Panel',
                    hintText: 'e.g. Rear Bumper, Left Door',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final severity in DamageSeverity.values) ...[
                      Expanded(
                        child: ChoiceChip(
                          label: Center(child: Text(severity.label)),
                          selected: _selectedDamageSeverity == severity,
                          onSelected: (_) => setState(() => _selectedDamageSeverity = severity),
                        ),
                      ),
                      if (severity != DamageSeverity.values.last) const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _damageNotesController,
                  decoration: const InputDecoration(
                    labelText: 'Damage Notes (Optional)',
                    hintText: 'Size or description of damage',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: _addDamageReport,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Damage Report'),
                ),
              ],
            ),
          ),
        ),
        if (_damageReports.isNotEmpty) ...[
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (final damage in _damageReports)
                  ListTile(
                    leading: Icon(Icons.report_problem_outlined, color: colors.secondary),
                    title: Text('${damage.type.label} — ${damage.location}'),
                    subtitle: Text(
                      damage.notes.isNotEmpty
                          ? '${damage.severity.label} • ${damage.notes}'
                          : damage.severity.label,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => setState(() => _damageReports.remove(damage)),
                    ),
                  ),
              ],
            ),
          ),
        ],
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

class _DocumentStatusCard extends StatelessWidget {
  const _DocumentStatusCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final DocumentStatus value;
  final ValueChanged<DocumentStatus> onChanged;

  Color _chipColor(DocumentStatus status) => switch (status) {
        DocumentStatus.verified => const Color(0xFF0F766E),
        DocumentStatus.missing => const Color(0xFFB45309),
        DocumentStatus.expired => const Color(0xFFB91C1C),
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
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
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
                for (final status in DocumentStatus.values) ...[
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text(status.label)),
                      selected: value == status,
                      selectedColor: _chipColor(status).withValues(alpha: 0.16),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: value == status ? _chipColor(status) : colors.onSurfaceVariant,
                      ),
                      side: BorderSide(
                        color: value == status ? _chipColor(status) : colors.outlineVariant,
                      ),
                      onSelected: (_) => onChanged(status),
                    ),
                  ),
                  if (status != DocumentStatus.values.last) const SizedBox(width: 8),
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
    this.positiveIsYes = false,
  });

  final String question;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool positiveIsYes;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    const goodColor = Color(0xFF0F766E);
    const warnColor = Color(0xFFB45309);
    final noColor = positiveIsYes ? warnColor : goodColor;
    final yesColor = positiveIsYes ? goodColor : warnColor;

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
                    selectedColor: noColor.withValues(alpha: 0.16),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: !value ? noColor : colors.onSurfaceVariant,
                    ),
                    side: BorderSide(
                      color: !value ? noColor : colors.outlineVariant,
                    ),
                    onSelected: (_) => onChanged(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Yes')),
                    selected: value,
                    selectedColor: yesColor.withValues(alpha: 0.16),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: value ? yesColor : colors.onSurfaceVariant,
                    ),
                    side: BorderSide(
                      color: value ? yesColor : colors.outlineVariant,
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
