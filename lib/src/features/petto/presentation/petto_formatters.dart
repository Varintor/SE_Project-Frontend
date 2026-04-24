import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/features/petto/domain/petto_models.dart';
import 'package:se_project_frontend/src/features/petto/theme/petto_tokens.dart';

const monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const shortMonthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const weekdayNames = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

bool isSameDay(DateTime a, DateTime b) => dateOnly(a) == dateOnly(b);

String formatMonthYear(DateTime value) {
  return '${monthNames[value.month - 1]} ${value.year}';
}

String formatShortDate(DateTime value) {
  return '${shortMonthNames[value.month - 1]} ${value.day}';
}

String formatFullDate(DateTime value) {
  final weekday = weekdayNames[value.weekday - 1];
  return '$weekday, ${monthNames[value.month - 1]} ${value.day}, ${value.year}';
}

String formatRelativeDay(DateTime value) {
  final today = dateOnly(DateTime.now());
  final diff = dateOnly(value).difference(today).inDays;
  if (diff == 0) {
    return 'Today';
  }
  if (diff == 1) {
    return 'Tomorrow';
  }
  if (diff > 1) {
    return 'In $diff days';
  }
  return '${diff.abs()} days ago';
}

String petTypeLabel(PetType type) => type == PetType.cat ? 'Cat' : 'Dog';

String petStatusLabel(PetStatus status) {
  return status == PetStatus.healthy ? 'Healthy' : 'Alert';
}

Color petStatusColor(PetStatus status) {
  return status == PetStatus.healthy ? PettoColors.sage : PettoColors.terra;
}

String assessmentRiskLabel(AssessmentRisk risk) {
  switch (risk) {
    case AssessmentRisk.low:
      return 'Low Risk';
    case AssessmentRisk.moderate:
      return 'Moderate Risk';
    case AssessmentRisk.high:
      return 'High Risk';
  }
}

Color assessmentRiskColor(AssessmentRisk risk) {
  switch (risk) {
    case AssessmentRisk.low:
      return PettoColors.sage;
    case AssessmentRisk.moderate:
      return PettoColors.amber;
    case AssessmentRisk.high:
      return PettoColors.terra;
  }
}

Color assessmentRiskSurface(AssessmentRisk risk) {
  switch (risk) {
    case AssessmentRisk.low:
      return PettoColors.sagePale;
    case AssessmentRisk.moderate:
      return PettoColors.amberPale;
    case AssessmentRisk.high:
      return PettoColors.terraPale;
  }
}

String eventTypeLabel(PetEventType type) {
  switch (type) {
    case PetEventType.vet:
      return 'Vet Visit';
    case PetEventType.vaccine:
      return 'Vaccine';
    case PetEventType.grooming:
      return 'Grooming';
    case PetEventType.medication:
      return 'Medication';
    case PetEventType.other:
      return 'Other';
  }
}

Color eventTypeColor(PetEventType type) {
  switch (type) {
    case PetEventType.vet:
      return PettoColors.terra;
    case PetEventType.vaccine:
      return PettoColors.sage;
    case PetEventType.grooming:
      return PettoColors.rose;
    case PetEventType.medication:
      return PettoColors.dusk;
    case PetEventType.other:
      return PettoColors.amber;
  }
}

Color eventTypeSurface(PetEventType type) {
  switch (type) {
    case PetEventType.vet:
      return PettoColors.terraPale;
    case PetEventType.vaccine:
      return PettoColors.sagePale;
    case PetEventType.grooming:
      return PettoColors.rosePale;
    case PetEventType.medication:
      return PettoColors.duskPale;
    case PetEventType.other:
      return PettoColors.amberPale;
  }
}

IconData eventTypeIcon(PetEventType type) {
  switch (type) {
    case PetEventType.vet:
      return Icons.medical_services_rounded;
    case PetEventType.vaccine:
      return Icons.vaccines_rounded;
    case PetEventType.grooming:
      return Icons.content_cut_rounded;
    case PetEventType.medication:
      return Icons.medication_rounded;
    case PetEventType.other:
      return Icons.event_rounded;
  }
}
