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
    this.filePath,
  });

  final String id;
  final String label;
  final String fileName;
  final DateTime capturedAt;
  final String? filePath;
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

  /// Concise purchase recommendation headline derived from score & risk.
  String get recommendationTitle => switch (riskLevel) {
        RiskLevel.low => 'Recommended — Ready for Purchase',
        RiskLevel.medium => 'Caution — Minor Repairs / Verification Advised',
        RiskLevel.high => 'Hold — Further Inspection & Repairs Required',
      };

  /// Detailed actionable recommendations before purchase.
  List<String> get recommendations {
    final items = <String>[];

    if (riskLevel == RiskLevel.low) {
      items.add('Vehicle is in good overall condition based on this inspection.');
      if (damageReports.isNotEmpty) {
        items.add('Review the minor reported cosmetic damage before finalizing price.');
      }
      if (pucStatus != DocumentStatus.verified || serviceRecordsStatus != DocumentStatus.verified) {
        items.add('Request missing/expired PUC or service records from the seller.');
      }
      return items;
    }

    if (hasAirbagDeployment || hadPreviousAccident) {
      items.add('Arrange a professional structural and frame alignment inspection before purchase.');
    }
    if (engineCondition != CheckRating.good ||
        oilLeakage != CheckRating.good ||
        unusualSounds != CheckRating.good ||
        !engineStartsSmoothly ||
        !noExcessiveExhaustSmoke) {
      items.add('Have a certified mechanic inspect and service the engine before finalizing purchase.');
    }
    if (brakePerformance != CheckRating.good ||
        brakeCondition != CheckRating.good ||
        !brakesStraightNoPull) {
      items.add('Repair or service the braking system before driving the vehicle regularly.');
    }
    if (tyreCondition == CheckRating.issue || tyreWear == CheckRating.issue) {
      items.add('Budget for immediate tyre replacement for safe road grip.');
    }
    if (hasOdometerWarning) {
      items.add('Independently verify odometer history with authorized service centers.');
    }
    if (!noWaterDamageOrOdor) {
      items.add('Inspect electrical harnesses and floor panels thoroughly for flood damage.');
    }
    if (!chassisMatchesDocuments || rcStatus != DocumentStatus.verified) {
      items.add('Do not complete purchase until RC and chassis/engine numbers are legally verified.');
    }
    if (insuranceStatus != DocumentStatus.verified) {
      items.add('Ensure valid insurance coverage is in place prior to ownership transfer.');
    }
    if (damageReports.any((d) => d.severity == DamageSeverity.severe || d.severity == DamageSeverity.moderate)) {
      items.add('Obtain a body-shop repair estimate for reported moderate/severe damage.');
    }
    if (items.isEmpty) {
      items.add('Complete a follow-up mechanic check and verify flagged items before purchasing.');
    }
    return items;
  }

  /// Plain-text formatted inspection report ready for sharing/copying.
  String toReportText() {
    final buf = StringBuffer()
      ..writeln('BUYRIGHT AUTO — AUTOMOBILE INSPECTION REPORT')
      ..writeln('============================================')
      ..writeln('Vehicle: $displayName (${vehicleType.label})')
      ..writeln('Registration: $registrationNumber')
      ..writeln('Inspected: ${createdAt.toIso8601String().split('T').first}')
      ..writeln('Condition Score: $conditionScore / 100')
      ..writeln('Risk Level: ${riskLevel.label}')
      ..writeln()
      ..writeln('RECOMMENDATION')
      ..writeln(recommendationTitle);
    for (final rec in recommendations) {
      buf.writeln('- $rec');
    }
    buf
      ..writeln()
      ..writeln('EXTERIOR: Body=${bodyStatus.label}, Doors=${doorsStatus.label}, Paint=${paintStatus.label}, Windows=${windowsStatus.label}')
      ..writeln('ACCIDENTS: Previous=${hadPreviousAccident ? 'Yes' : 'No'}, Body Repairs=${hadBodyRepairs ? 'Yes' : 'No'}, Airbags Deployed=${hasAirbagDeployment ? 'Yes' : 'No'}')
      ..writeln('ENGINE: Condition=${engineCondition.label}, Oil=$oilLeakageLabel, Sounds=$unusualSoundsLabel')
      ..writeln('TYRES & BRAKES: Tyre=${tyreCondition.label}, Wear=$tyreWearLabel, Brake Perf=${brakePerformance.label}, Brake Cond=${brakeCondition.label}')
      ..writeln('INTERIOR: Seats=${seatsStatus.label}, Dashboard=${dashboardStatus.label}, Seat Belts=${seatBeltsStatus.label}, AC=${acStatus.label}')
      ..writeln('ODOMETER: $odometerKm km — $odometerInconsistencySummary')
      ..writeln('DOCUMENTS: Insurance=${insuranceStatus.label}, RC=${rcStatus.label}, PUC=${pucStatus.label}, Service Records=${serviceRecordsStatus.label}')
      ..writeln('DAMAGES REPORTED: ${damageReports.length}');
    for (final d in damageReports) {
      buf.writeln('- ${d.type.label} (${d.severity.label}) at ${d.location}${d.notes.isNotEmpty ? ': ${d.notes}' : ''}');
    }
    buf.writeln('PHOTOS ATTACHED: ${photos.length}');
    if (riskFactors.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('RISK FACTORS');
      for (final f in riskFactors) {
        buf.writeln('- $f');
      }
    }
    return buf.toString();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'brand': brand,
        'model': model,
        'year': year,
        'registrationNumber': registrationNumber,
        'vehicleType': vehicleType.name,
        'bodyStatus': bodyStatus.name,
        'doorsStatus': doorsStatus.name,
        'paintStatus': paintStatus.name,
        'windowsStatus': windowsStatus.name,
        'exteriorPanelsAligned': exteriorPanelsAligned,
        'lightsAndMirrorsWorking': lightsAndMirrorsWorking,
        'exteriorNotes': exteriorNotes,
        'hadPreviousAccident': hadPreviousAccident,
        'hadBodyRepairs': hadBodyRepairs,
        'hasAirbagDeployment': hasAirbagDeployment,
        'accidentDetails': accidentDetails,
        'engineCondition': engineCondition.name,
        'oilLeakage': oilLeakage.name,
        'unusualSounds': unusualSounds.name,
        'engineStartsSmoothly': engineStartsSmoothly,
        'noExcessiveExhaustSmoke': noExcessiveExhaustSmoke,
        'engineNotes': engineNotes,
        'tyreCondition': tyreCondition.name,
        'tyreWear': tyreWear.name,
        'brakePerformance': brakePerformance.name,
        'brakeCondition': brakeCondition.name,
        'spareTyreAvailable': spareTyreAvailable,
        'brakesStraightNoPull': brakesStraightNoPull,
        'tyreBrakeNotes': tyreBrakeNotes,
        'seatsStatus': seatsStatus.name,
        'dashboardStatus': dashboardStatus.name,
        'seatBeltsStatus': seatBeltsStatus.name,
        'acStatus': acStatus.name,
        'allInteriorElectronicsWork': allInteriorElectronicsWork,
        'noWaterDamageOrOdor': noWaterDamageOrOdor,
        'interiorNotes': interiorNotes,
        'odometerKm': odometerKm,
        'odometerInconsistencySuspected': odometerInconsistencySuspected,
        'odometerMatchesServiceRecords': odometerMatchesServiceRecords,
        'odometerNotes': odometerNotes,
        'insuranceStatus': insuranceStatus.name,
        'rcStatus': rcStatus.name,
        'pucStatus': pucStatus.name,
        'serviceRecordsStatus': serviceRecordsStatus.name,
        'chassisMatchesDocuments': chassisMatchesDocuments,
        'damageReports': [
          for (final d in damageReports)
            {
              'id': d.id,
              'type': d.type.name,
              'location': d.location,
              'severity': d.severity.name,
              'notes': d.notes,
            },
        ],
        'photos': [
          for (final p in photos)
            {
              'id': p.id,
              'label': p.label,
              'fileName': p.fileName,
              'capturedAt': p.capturedAt.toIso8601String(),
              if (p.filePath != null) 'filePath': p.filePath,
            },
        ],
      };

  static T _enumByName<T extends Enum>(List<T> values, Object? raw, T fallback) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return fallback;
  }

  factory VehicleInspection.fromJson(Map<String, dynamic> json) {
    final rawDamages = (json['damageReports'] as List<dynamic>? ?? []);
    final rawPhotos = (json['photos'] as List<dynamic>? ?? []);

    return VehicleInspection(
      id: json['id'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      brand: json['brand'] as String? ?? '',
      model: json['model'] as String? ?? '',
      year: json['year'] as String? ?? '',
      registrationNumber: json['registrationNumber'] as String? ?? '',
      vehicleType: _enumByName(VehicleType.values, json['vehicleType'], VehicleType.car),
      bodyStatus: _enumByName(CheckRating.values, json['bodyStatus'], CheckRating.good),
      doorsStatus: _enumByName(CheckRating.values, json['doorsStatus'], CheckRating.good),
      paintStatus: _enumByName(CheckRating.values, json['paintStatus'], CheckRating.good),
      windowsStatus: _enumByName(CheckRating.values, json['windowsStatus'], CheckRating.good),
      exteriorPanelsAligned: json['exteriorPanelsAligned'] as bool? ?? true,
      lightsAndMirrorsWorking: json['lightsAndMirrorsWorking'] as bool? ?? true,
      exteriorNotes: json['exteriorNotes'] as String? ?? '',
      hadPreviousAccident: json['hadPreviousAccident'] as bool? ?? false,
      hadBodyRepairs: json['hadBodyRepairs'] as bool? ?? false,
      hasAirbagDeployment: json['hasAirbagDeployment'] as bool? ?? false,
      accidentDetails: json['accidentDetails'] as String? ?? '',
      engineCondition: _enumByName(CheckRating.values, json['engineCondition'], CheckRating.good),
      oilLeakage: _enumByName(CheckRating.values, json['oilLeakage'], CheckRating.good),
      unusualSounds: _enumByName(CheckRating.values, json['unusualSounds'], CheckRating.good),
      engineStartsSmoothly: json['engineStartsSmoothly'] as bool? ?? true,
      noExcessiveExhaustSmoke: json['noExcessiveExhaustSmoke'] as bool? ?? true,
      engineNotes: json['engineNotes'] as String? ?? '',
      tyreCondition: _enumByName(CheckRating.values, json['tyreCondition'], CheckRating.good),
      tyreWear: _enumByName(CheckRating.values, json['tyreWear'], CheckRating.good),
      brakePerformance: _enumByName(CheckRating.values, json['brakePerformance'], CheckRating.good),
      brakeCondition: _enumByName(CheckRating.values, json['brakeCondition'], CheckRating.good),
      spareTyreAvailable: json['spareTyreAvailable'] as bool? ?? true,
      brakesStraightNoPull: json['brakesStraightNoPull'] as bool? ?? true,
      tyreBrakeNotes: json['tyreBrakeNotes'] as String? ?? '',
      seatsStatus: _enumByName(CheckRating.values, json['seatsStatus'], CheckRating.good),
      dashboardStatus: _enumByName(CheckRating.values, json['dashboardStatus'], CheckRating.good),
      seatBeltsStatus: _enumByName(CheckRating.values, json['seatBeltsStatus'], CheckRating.good),
      acStatus: _enumByName(CheckRating.values, json['acStatus'], CheckRating.good),
      allInteriorElectronicsWork: json['allInteriorElectronicsWork'] as bool? ?? true,
      noWaterDamageOrOdor: json['noWaterDamageOrOdor'] as bool? ?? true,
      interiorNotes: json['interiorNotes'] as String? ?? '',
      odometerKm: (json['odometerKm'] as num?)?.toInt() ?? 0,
      odometerInconsistencySuspected: json['odometerInconsistencySuspected'] as bool? ?? false,
      odometerMatchesServiceRecords: json['odometerMatchesServiceRecords'] as bool? ?? true,
      odometerNotes: json['odometerNotes'] as String? ?? '',
      insuranceStatus: _enumByName(DocumentStatus.values, json['insuranceStatus'], DocumentStatus.verified),
      rcStatus: _enumByName(DocumentStatus.values, json['rcStatus'], DocumentStatus.verified),
      pucStatus: _enumByName(DocumentStatus.values, json['pucStatus'], DocumentStatus.verified),
      serviceRecordsStatus: _enumByName(DocumentStatus.values, json['serviceRecordsStatus'], DocumentStatus.verified),
      chassisMatchesDocuments: json['chassisMatchesDocuments'] as bool? ?? true,
      damageReports: [
        for (final item in rawDamages)
          if (item is Map<String, dynamic>)
            DamageReportItem(
              id: item['id'] as String? ?? '',
              type: _enumByName(DamageType.values, item['type'], DamageType.other),
              location: item['location'] as String? ?? '',
              severity: _enumByName(DamageSeverity.values, item['severity'], DamageSeverity.minor),
              notes: item['notes'] as String? ?? '',
            ),
      ],
      photos: [
        for (final item in rawPhotos)
          if (item is Map<String, dynamic>)
            InspectionPhotoItem(
              id: item['id'] as String? ?? '',
              label: item['label'] as String? ?? '',
              fileName: item['fileName'] as String? ?? '',
              capturedAt: DateTime.tryParse(item['capturedAt'] as String? ?? '') ?? DateTime.now(),
              filePath: item['filePath'] as String?,
            ),
      ],
    );
  }
}
