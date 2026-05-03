import 'package:flutter/material.dart';

enum PettoAuthStage { landing, login, signup, forgotPassword, onboarding, app }

enum PetType { dog, cat }

enum PetStatus { healthy, alert }

enum PettoAppTab { home, health, calendar, aiCare, vets }

enum PettoHealthTab { overview, history, records, meds }

enum PettoVetTab { browse, share, appointments }

enum PetEventType { vet, vaccine, grooming, medication, other }

enum ChatRole { ai, user }

enum AssessmentRisk { low, moderate, high }

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.isNew,
  });

  final String name;
  final String email;
  final bool isNew;
}

class PetHistoryPoint {
  const PetHistoryPoint({
    required this.day,
    required this.heartRate,
    required this.steps,
  });

  final String day;
  final int heartRate;
  final int steps;
}

class PetMedication {
  const PetMedication({
    required this.name,
    required this.dose,
    required this.frequency,
    required this.nextDue,
  });

  final String name;
  final String dose;
  final String frequency;
  final String nextDue;
}

class PetProfile {
  const PetProfile({
    required this.id,
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
    required this.heartRate,
    required this.steps,
    required this.temperature,
    required this.weight,
    required this.status,
    required this.accentColor,
    required this.location,
    required this.history,
    required this.medications,
    required this.notes,
    required this.vaccinated,
    required this.nextVet,
    required this.gender,
  });

  final int id;
  final String name;
  final PetType type;
  final String breed;
  final int age;
  final int heartRate;
  final int steps;
  final double temperature;
  final double weight;
  final PetStatus status;
  final Color accentColor;
  final String location;
  final List<PetHistoryPoint> history;
  final List<PetMedication> medications;
  final String notes;
  final String vaccinated;
  final String nextVet;
  final String gender;

  PetProfile copyWith({
    int? heartRate,
    int? steps,
    double? temperature,
    double? weight,
    PetStatus? status,
    List<PetMedication>? medications,
    String? notes,
  }) {
    return PetProfile(
      id: id,
      name: name,
      type: type,
      breed: breed,
      age: age,
      heartRate: heartRate ?? this.heartRate,
      steps: steps ?? this.steps,
      temperature: temperature ?? this.temperature,
      weight: weight ?? this.weight,
      status: status ?? this.status,
      accentColor: accentColor,
      location: location,
      history: history,
      medications: medications ?? this.medications,
      notes: notes ?? this.notes,
      vaccinated: vaccinated,
      nextVet: nextVet,
      gender: gender,
    );
  }
}

class PetEvent {
  const PetEvent({
    required this.id,
    required this.date,
    required this.title,
    required this.petName,
    required this.type,
    required this.note,
    required this.time,
  });

  final int id;
  final DateTime date;
  final String title;
  final String petName;
  final PetEventType type;
  final String note;
  final String time;
}

class PetAlert {
  const PetAlert({
    required this.id,
    required this.title,
    required this.description,
    required this.timeLabel,
    required this.color,
    required this.read,
  });

  final int id;
  final String title;
  final String description;
  final String timeLabel;
  final Color color;
  final bool read;

  PetAlert copyWith({bool? read}) {
    return PetAlert(
      id: id,
      title: title,
      description: description,
      timeLabel: timeLabel,
      color: color,
      read: read ?? this.read,
    );
  }
}

class VetProfile {
  const VetProfile({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.reviews,
    required this.available,
    required this.experience,
    required this.clinic,
    required this.priceLabel,
  });

  final int id;
  final String name;
  final String specialty;
  final double rating;
  final int reviews;
  final bool available;
  final String experience;
  final String clinic;
  final String priceLabel;
}

class ChatMessage {
  const ChatMessage({required this.role, required this.text, this.timeLabel});

  final ChatRole role;
  final String text;
  final String? timeLabel;
}

class AiAssessment {
  const AiAssessment({
    required this.id,
    required this.petId,
    required this.imageLabel,
    required this.symptomSummary,
    required this.risk,
    required this.observation,
    required this.recommendation,
    required this.analyzedAt,
    required this.sharedWithVet,
  });

  final int id;
  final int petId;
  final String imageLabel;
  final String symptomSummary;
  final AssessmentRisk risk;
  final String observation;
  final String recommendation;
  final DateTime analyzedAt;
  final bool sharedWithVet;

  AiAssessment copyWith({bool? sharedWithVet}) {
    return AiAssessment(
      id: id,
      petId: petId,
      imageLabel: imageLabel,
      symptomSummary: symptomSummary,
      risk: risk,
      observation: observation,
      recommendation: recommendation,
      analyzedAt: analyzedAt,
      sharedWithVet: sharedWithVet ?? this.sharedWithVet,
    );
  }
}

class DailyMission {
  const DailyMission({
    required this.id,
    required this.title,
    required this.description,
    required this.progressLabel,
    required this.icon,
    required this.color,
    required this.isCompleted,
  });

  final int id;
  final String title;
  final String description;
  final String progressLabel;
  final IconData icon;
  final Color color;
  final bool isCompleted;

  DailyMission copyWith({bool? isCompleted}) {
    return DailyMission(
      id: id,
      title: title,
      description: description,
      progressLabel: progressLabel,
      icon: icon,
      color: color,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class TrackingActivity {
  const TrackingActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.timeLabel,
    required this.icon,
    required this.color,
  });

  final int id;
  final String title;
  final String description;
  final String location;
  final String timeLabel;
  final IconData icon;
  final Color color;
}
