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

enum DocumentStatus {
  verified('Verified'),
  missing('Missing'),
  expired('Expired');

  const DocumentStatus(this.label);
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
    required this.tyreCondition,
    required this.tyreWear,
    required this.brakePerformance,
    required this.brakeCondition,
    required this.tyreBrakeNotes,
    required this.seatsStatus,
    required this.dashboardStatus,
    required this.seatBeltsStatus,
    required this.acStatus,
    required this.interiorNotes,
    required this.odometerKm,
    required this.odometerInconsistencySuspected,
    required this.odometerNotes,
    required this.insuranceStatus,
    required this.rcStatus,
    required this.pucStatus,
    required this.serviceRecordsStatus,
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

  // Tyre & brake inspection
  final CheckRating tyreCondition;
  final CheckRating tyreWear;
  final CheckRating brakePerformance;
  final CheckRating brakeCondition;
  final String tyreBrakeNotes;

  // Interior inspection
  final CheckRating seatsStatus;
  final CheckRating dashboardStatus;
  final CheckRating seatBeltsStatus;
  final CheckRating acStatus;
  final String interiorNotes;

  // Odometer check
  final int odometerKm;
  final bool odometerInconsistencySuspected;
  final String odometerNotes;

  // Document verification
  final DocumentStatus insuranceStatus;
  final DocumentStatus rcStatus;
  final DocumentStatus pucStatus;
  final DocumentStatus serviceRecordsStatus;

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

  String get tyreWearLabel => switch (tyreWear) {
        CheckRating.good => 'Minimal Wear',
        CheckRating.fair => 'Moderate Wear',
        CheckRating.issue => 'Heavily Worn',
      };

  String get odometerInconsistencySummary {
    final parsedYear = int.tryParse(year);
    if (parsedYear == null) {
      return odometerInconsistencySuspected
          ? 'Manual flag: possible inconsistency'
          : 'Reading recorded';
    }
    final age = (createdAt.year - parsedYear).clamp(1, 50);
    final avgPerYear = odometerKm / age;
    if (odometerInconsistencySuspected) {
      return 'Flagged: possible rollback or wear mismatch';
    }
    if (age >= 4 && odometerKm < 10000) {
      return 'Low reading for age (~${avgPerYear.round()} km/yr) — verify records';
    }
    if (avgPerYear > 30000) {
      return 'High usage (~${avgPerYear.round()} km/yr) — inspect wear closely';
    }
    return 'Consistent with vehicle age (~${avgPerYear.round()} km/yr)';
  }

  bool get hasOdometerWarning {
    final parsedYear = int.tryParse(year);
    if (odometerInconsistencySuspected) return true;
    if (parsedYear == null) return false;
    final age = (createdAt.year - parsedYear).clamp(1, 50);
    final avgPerYear = odometerKm / age;
    return (age >= 4 && odometerKm < 10000) || avgPerYear > 30000;
  }

  int get verifiedDocumentCount => [
        insuranceStatus,
        rcStatus,
        pucStatus,
        serviceRecordsStatus,
      ].where((s) => s == DocumentStatus.verified).length;
}
