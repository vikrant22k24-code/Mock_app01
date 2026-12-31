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

enum DamageType {
  scratch('Scratch'),
  dent('Dent'),
  rust('Rust'),
  other('Other');

  const DamageType(this.label);
  final String label;
}

enum DamageSeverity {
  minor('Minor'),
  moderate('Moderate'),
  severe('Severe');

  const DamageSeverity(this.label);
  final String label;
}

enum RiskLevel {
  low('Low Risk'),
  medium('Medium Risk'),
  high('High Risk');

  const RiskLevel(this.label);
  final String label;
}

class DamageReportItem {
  const DamageReportItem({
    required this.id,
    required this.type,
    required this.location,
    required this.severity,
    this.notes = '',
  });

  final String id;
  final DamageType type;
  final String location;
  final DamageSeverity severity;
  final String notes;
}

class InspectionPhotoItem {
  const InspectionPhotoItem({
    required this.id,
    required this.label,
    required this.fileName,
    required this.capturedAt,
  });

  final String id;
  final String label;
  final String fileName;
  final DateTime capturedAt;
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
    required this.exteriorPanelsAligned,
    required this.lightsAndMirrorsWorking,
    required this.exteriorNotes,
    required this.hadPreviousAccident,
    required this.hadBodyRepairs,
    required this.hasAirbagDeployment,
    required this.accidentDetails,
    required this.engineCondition,
    required this.oilLeakage,
    required this.unusualSounds,
    required this.engineStartsSmoothly,
    required this.noExcessiveExhaustSmoke,
    required this.engineNotes,
    required this.tyreCondition,
    required this.tyreWear,
    required this.brakePerformance,
    required this.brakeCondition,
    required this.spareTyreAvailable,
    required this.brakesStraightNoPull,
    required this.tyreBrakeNotes,
    required this.seatsStatus,
    required this.dashboardStatus,
    required this.seatBeltsStatus,
    required this.acStatus,
    required this.allInteriorElectronicsWork,
    required this.noWaterDamageOrOdor,
    required this.interiorNotes,
    required this.odometerKm,
    required this.odometerInconsistencySuspected,
    required this.odometerMatchesServiceRecords,
    required this.odometerNotes,
    required this.insuranceStatus,
    required this.rcStatus,
    required this.pucStatus,
    required this.serviceRecordsStatus,
    required this.chassisMatchesDocuments,
    this.damageReports = const [],
    this.photos = const [],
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
  final bool exteriorPanelsAligned;
  final bool lightsAndMirrorsWorking;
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
  final bool engineStartsSmoothly;
  final bool noExcessiveExhaustSmoke;
  final String engineNotes;

  // Tyre & brake inspection
  final CheckRating tyreCondition;
  final CheckRating tyreWear;
  final CheckRating brakePerformance;
  final CheckRating brakeCondition;
  final bool spareTyreAvailable;
  final bool brakesStraightNoPull;
  final String tyreBrakeNotes;

  // Interior inspection
  final CheckRating seatsStatus;
  final CheckRating dashboardStatus;
  final CheckRating seatBeltsStatus;
  final CheckRating acStatus;
  final bool allInteriorElectronicsWork;
  final bool noWaterDamageOrOdor;
  final String interiorNotes;

  // Odometer check
  final int odometerKm;
  final bool odometerInconsistencySuspected;
  final bool odometerMatchesServiceRecords;
  final String odometerNotes;

  // Document verification
  final DocumentStatus insuranceStatus;
  final DocumentStatus rcStatus;
  final DocumentStatus pucStatus;
  final DocumentStatus serviceRecordsStatus;
  final bool chassisMatchesDocuments;

  // Phase 4: Damage reporting & photo upload
  final List<DamageReportItem> damageReports;
  final List<InspectionPhotoItem> photos;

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
    if (odometerInconsistencySuspected || !odometerMatchesServiceRecords) {
      return 'Flagged: possible rollback or record mismatch';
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
    if (odometerInconsistencySuspected || !odometerMatchesServiceRecords) {
      return true;
    }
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

  /// Vehicle condition score (0–100) derived from ratings, Yes/No answers,
  /// accident flags, odometer consistency, documents, and damage reports.
  int get conditionScore {
    var score = 100;

    int penalty(CheckRating r, {int fair = 3, int issue = 7}) => switch (r) {
          CheckRating.good => 0,
          CheckRating.fair => fair,
          CheckRating.issue => issue,
        };

    // Exterior
    score -= penalty(bodyStatus);
    score -= penalty(doorsStatus, fair: 2, issue: 5);
    score -= penalty(paintStatus, fair: 2, issue: 4);
    score -= penalty(windowsStatus, fair: 2, issue: 5);
    if (!exteriorPanelsAligned) score -= 4;
    if (!lightsAndMirrorsWorking) score -= 3;

    // Accidents
    if (hadPreviousAccident) score -= 12;
    if (hadBodyRepairs) score -= 6;
    if (hasAirbagDeployment) score -= 15;

    // Engine
    score -= penalty(engineCondition, fair: 5, issue: 12);
    score -= penalty(oilLeakage, fair: 4, issue: 10);
    score -= penalty(unusualSounds, fair: 4, issue: 10);
    if (!engineStartsSmoothly) score -= 6;
    if (!noExcessiveExhaustSmoke) score -= 6;

    // Tyres & brakes
    score -= penalty(tyreCondition, fair: 3, issue: 6);
    score -= penalty(tyreWear, fair: 3, issue: 6);
    score -= penalty(brakePerformance, fair: 4, issue: 9);
    score -= penalty(brakeCondition, fair: 3, issue: 8);
    if (!spareTyreAvailable) score -= 2;
    if (!brakesStraightNoPull) score -= 6;

    // Interior
    score -= penalty(seatsStatus, fair: 2, issue: 4);
    score -= penalty(dashboardStatus, fair: 2, issue: 5);
    score -= penalty(seatBeltsStatus, fair: 3, issue: 7);
    score -= penalty(acStatus, fair: 2, issue: 4);
    if (!allInteriorElectronicsWork) score -= 3;
    if (!noWaterDamageOrOdor) score -= 10;

    // Odometer
    if (hasOdometerWarning) score -= 10;

    // Documents
    for (final doc in [insuranceStatus, rcStatus, pucStatus, serviceRecordsStatus]) {
      if (doc == DocumentStatus.missing) score -= 4;
      if (doc == DocumentStatus.expired) score -= 3;
    }
    if (!chassisMatchesDocuments) score -= 15;

    // Reported damages
    for (final damage in damageReports) {
      score -= switch (damage.severity) {
        DamageSeverity.minor => 2,
        DamageSeverity.moderate => 4,
        DamageSeverity.severe => 8,
      };
    }

    return score.clamp(0, 100);
  }

  /// Highlighted risk factors found during inspection.
  List<String> get riskFactors {
    final factors = <String>[];

    if (hasAirbagDeployment) factors.add('High: Airbags previously deployed');
    if (!chassisMatchesDocuments) factors.add('High: Chassis number mismatch with documents');
    if (rcStatus != DocumentStatus.verified) {
      factors.add('High: Registration Certificate (RC) is ${rcStatus.label.toLowerCase()}');
    }
    if (engineCondition == CheckRating.issue) factors.add('High: Major engine condition issue');
    if (oilLeakage == CheckRating.issue) factors.add('High: Active engine oil leak detected');
    if (unusualSounds == CheckRating.issue) factors.add('High: Loud / knocking engine sounds');
    if (brakePerformance == CheckRating.issue || brakeCondition == CheckRating.issue) {
      factors.add('High: Brake system safety issue');
    }
    if (!noWaterDamageOrOdor) factors.add('High: Suspected interior water/flood damage');
    if (hadPreviousAccident) factors.add('Medium: Previous accident reported');
    if (hasOdometerWarning) factors.add('Medium: Odometer inconsistency flagged');
    if (hadBodyRepairs) factors.add('Medium: Previous body repairs or repainted panels');
    if (!engineStartsSmoothly) factors.add('Medium: Engine does not start smoothly');
    if (!noExcessiveExhaustSmoke) factors.add('Medium: Excessive exhaust smoke observed');
    if (!brakesStraightNoPull) factors.add('Medium: Vehicle pulls while braking');
    if (seatBeltsStatus == CheckRating.issue) factors.add('Medium: Seat belt safety defect');
    if (insuranceStatus != DocumentStatus.verified) {
      factors.add('Medium: Insurance is ${insuranceStatus.label.toLowerCase()}');
    }
    if (pucStatus != DocumentStatus.verified) {
      factors.add('Low: PUC certificate is ${pucStatus.label.toLowerCase()}');
    }
    if (serviceRecordsStatus != DocumentStatus.verified) {
      factors.add('Low: Service records are ${serviceRecordsStatus.label.toLowerCase()}');
    }
    for (final d in damageReports) {
      if (d.severity == DamageSeverity.severe) {
        factors.add('High: Severe ${d.type.label.toLowerCase()} on ${d.location}');
      } else if (d.severity == DamageSeverity.moderate) {
        factors.add('Medium: Moderate ${d.type.label.toLowerCase()} on ${d.location}');
      }
    }

    return factors;
  }

  RiskLevel get riskLevel {
    final score = conditionScore;
    final hasHighFactor = riskFactors.any((f) => f.startsWith('High:'));
    if (hasHighFactor || score < 55) return RiskLevel.high;
    if (riskFactors.isNotEmpty || score < 80) return RiskLevel.medium;
    return RiskLevel.low;
  }
}
