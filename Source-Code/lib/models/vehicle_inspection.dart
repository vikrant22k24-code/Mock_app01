enum VehicleType {
  car('Car'),
  bike('Bike'),
  suv('SUV'),
  van('Van');

  const VehicleType(this.label);
  final String label;
}

enum CheckRating {
  good('Good'),
  fair('Fair'),
  issue('Issue');

  const CheckRating(this.label);
  final String label;
}

class VehicleInspection {
  const VehicleInspection({
    required this.id,
    required this.createdAt,
    required this.brand,
    required this.model,
    required this.year,
    required this.registrationNumber,
    required this.vehicleType,
    required this.bodyStatus,
    required this.doorsStatus,
    required this.paintStatus,
    required this.windowsStatus,
    required this.exteriorNotes,
    required this.hadPreviousAccident,
    required this.hadBodyRepairs,
    required this.hasAirbagDeployment,
    required this.accidentDetails,
    required this.engineCondition,
    required this.oilLeakage,
    required this.unusualSounds,
    required this.engineNotes,
  });

  final String id;
  final DateTime createdAt;

  // Vehicle details & type
  final String brand;
  final String model;
  final String year;
  final String registrationNumber;
  final VehicleType vehicleType;

  // Exterior inspection
  final CheckRating bodyStatus;
  final CheckRating doorsStatus;
  final CheckRating paintStatus;
  final CheckRating windowsStatus;
  final String exteriorNotes;

  // Accident detection
  final bool hadPreviousAccident;
  final bool hadBodyRepairs;
  final bool hasAirbagDeployment;
  final String accidentDetails;

  // Engine inspection
  final CheckRating engineCondition;
  final CheckRating oilLeakage;
  final CheckRating unusualSounds;
  final String engineNotes;

  String get displayName => '$year $brand $model'.trim();

  bool get hasAnyAccidentFlag =>
      hadPreviousAccident || hadBodyRepairs || hasAirbagDeployment;

  String get oilLeakageLabel => switch (oilLeakage) {
        CheckRating.good => 'No Leakage',
        CheckRating.fair => 'Minor Seepage',
        CheckRating.issue => 'Leak Detected',
      };

  String get unusualSoundsLabel => switch (unusualSounds) {
        CheckRating.good => 'None',
        CheckRating.fair => 'Minor Noise',
        CheckRating.issue => 'Loud / Knocking',
      };
}
