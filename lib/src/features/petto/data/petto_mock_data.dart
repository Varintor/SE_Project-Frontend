import 'dart:math';

import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/features/petto/domain/petto_models.dart';
import 'package:se_project_frontend/src/features/petto/theme/petto_tokens.dart';

abstract final class PettoMockData {
  static List<PetProfile> pets() {
    return [
      PetProfile(
        id: 1,
        name: 'Mochi',
        type: PetType.dog,
        breed: 'Shiba Inu',
        age: 3,
        heartRate: 82,
        steps: 4200,
        temperature: 38.5,
        weight: 10.2,
        status: PetStatus.healthy,
        accentColor: PettoColors.amber,
        location: 'Nimman Park',
        history: const [
          PetHistoryPoint(day: 'M', heartRate: 80, steps: 3800),
          PetHistoryPoint(day: 'T', heartRate: 85, steps: 4200),
          PetHistoryPoint(day: 'W', heartRate: 78, steps: 5100),
          PetHistoryPoint(day: 'T', heartRate: 90, steps: 2900),
          PetHistoryPoint(day: 'F', heartRate: 82, steps: 4400),
          PetHistoryPoint(day: 'S', heartRate: 76, steps: 6200),
          PetHistoryPoint(day: 'S', heartRate: 88, steps: 3600),
        ],
        medications: const [],
        notes: 'Loves morning walks and gets excited around other dogs.',
        vaccinated: 'Jan 2025',
        nextVet: 'Aug 2025',
        gender: 'Male',
      ),
      PetProfile(
        id: 2,
        name: 'Luna',
        type: PetType.cat,
        breed: 'Persian',
        age: 5,
        heartRate: 140,
        steps: 1800,
        temperature: 38.2,
        weight: 4.1,
        status: PetStatus.alert,
        accentColor: PettoColors.terra,
        location: 'Home',
        history: const [
          PetHistoryPoint(day: 'M', heartRate: 130, steps: 900),
          PetHistoryPoint(day: 'T', heartRate: 135, steps: 1100),
          PetHistoryPoint(day: 'W', heartRate: 128, steps: 1400),
          PetHistoryPoint(day: 'T', heartRate: 145, steps: 700),
          PetHistoryPoint(day: 'F', heartRate: 138, steps: 1200),
          PetHistoryPoint(day: 'S', heartRate: 140, steps: 800),
          PetHistoryPoint(day: 'S', heartRate: 143, steps: 600),
        ],
        medications: const [
          PetMedication(
            name: 'Hairball Supplement',
            dose: '1 tablet',
            frequency: 'Daily',
            nextDue: 'Today',
          ),
        ],
        notes: 'Sensitive tummy and prefers quiet spaces in the afternoon.',
        vaccinated: 'Nov 2024',
        nextVet: 'Jun 2025',
        gender: 'Female',
      ),
    ];
  }

  static List<PetEvent> events() {
    final today = _today();
    return [
      PetEvent(
        id: 1,
        date: today,
        title: "Luna's Cardiology Check",
        petName: 'Luna',
        type: PetEventType.vet,
        note: 'Dr. Aika · HeartPet',
        time: '10:00',
      ),
      PetEvent(
        id: 2,
        date: today.add(const Duration(days: 4)),
        title: "Mochi's Vaccine",
        petName: 'Mochi',
        type: PetEventType.vaccine,
        note: 'Rabies + DHPP',
        time: '14:30',
      ),
      PetEvent(
        id: 3,
        date: today.add(const Duration(days: 8)),
        title: "Luna's Grooming",
        petName: 'Luna',
        type: PetEventType.grooming,
        note: 'Full bath & trim',
        time: '11:00',
      ),
      PetEvent(
        id: 4,
        date: today.add(const Duration(days: 16)),
        title: "Mochi's Wellness Check",
        petName: 'Mochi',
        type: PetEventType.vet,
        note: 'General check',
        time: '09:00',
      ),
    ];
  }

  static List<PetAlert> alerts() {
    return const [
      PetAlert(
        id: 1,
        title: 'Elevated Heart Rate',
        description: "Luna's heart rate is above her usual range at 140 bpm.",
        timeLabel: '2m ago',
        color: PettoColors.terra,
        read: false,
      ),
      PetAlert(
        id: 2,
        title: 'Safe Zone Update',
        description: 'Mochi arrived at Nimman Park.',
        timeLabel: '15m ago',
        color: PettoColors.amber,
        read: false,
      ),
      PetAlert(
        id: 3,
        title: 'Medication Due',
        description: "Luna's Hairball Supplement is due today.",
        timeLabel: '1h ago',
        color: PettoColors.rose,
        read: true,
      ),
    ];
  }

  static List<VetProfile> vets() {
    return const [
      VetProfile(
        id: 1,
        name: 'Dr. Sarah Chen',
        specialty: 'Internal Medicine',
        rating: 4.9,
        reviews: 128,
        available: true,
        experience: '12 yrs',
        clinic: 'Paws & Care Clinic',
        priceLabel: '฿500',
      ),
      VetProfile(
        id: 2,
        name: 'Dr. Mark Johnson',
        specialty: 'Dermatology',
        rating: 4.7,
        reviews: 94,
        available: false,
        experience: '8 yrs',
        clinic: 'Happy Paws Hospital',
        priceLabel: '฿450',
      ),
      VetProfile(
        id: 3,
        name: 'Dr. Aika Tanaka',
        specialty: 'Cardiology',
        rating: 4.8,
        reviews: 156,
        available: true,
        experience: '15 yrs',
        clinic: 'HeartPet Clinic',
        priceLabel: '฿600',
      ),
      VetProfile(
        id: 4,
        name: 'Dr. Wanchai P.',
        specialty: 'General Practice',
        rating: 4.6,
        reviews: 210,
        available: true,
        experience: '10 yrs',
        clinic: 'NimmanVet',
        priceLabel: '฿350',
      ),
    ];
  }

  static List<ChatMessage> initialMessages() {
    return const [
      ChatMessage(
        role: ChatRole.ai,
        text:
            "Hello! I'm PETTO AI. Share a photo and symptoms for a preliminary assessment, then ask follow-up questions anytime.",
        timeLabel: 'now',
      ),
    ];
  }

  static List<String> quickPrompts(PetProfile pet) {
    return [
      'Is ${pet.name} okay?',
      'Diet tips',
      'Vet needed?',
      'Assessment summary',
    ];
  }

  static String aiReply({required String input, required PetProfile pet}) {
    final lower = input.toLowerCase();
    if (lower.contains('diet')) {
      return '${pet.name} would benefit from smaller balanced meals and steady hydration today. If appetite drops further, keep a note for the next vet visit.';
    }
    if (lower.contains('vet')) {
      return pet.status == PetStatus.alert
          ? '${pet.name} is showing a mild warning state, so a consult is reasonable if the elevated reading continues. Bring the recent heart rate and temperature trend for context.'
          : '${pet.name} looks stable right now, so a routine visit is enough unless new symptoms appear. Keep monitoring activity and appetite.';
    }
    if (lower.contains('summary') || lower.contains('assessment')) {
      return '${pet.name} is at ${pet.heartRate} bpm, ${pet.temperature.toStringAsFixed(1)}°C, and ${pet.status.name}. Activity is ${pet.steps.toString()} steps today with ${pet.history.last.steps} steps on the latest history point.';
    }
    return pet.status == PetStatus.alert
        ? '${pet.name} needs a bit more attention today because the readings are slightly elevated. Watch behavior, appetite, and breathing, then escalate if the pattern persists.'
        : '${pet.name} looks steady overall and the current readings are within a comfortable range. Keep the routine consistent and check again later today.';
  }

  static PetProfile createOnboardedPet({
    required String name,
    required PetType type,
    required String breed,
    required String gender,
    required int age,
    required double weight,
  }) {
    final color = type == PetType.cat ? PettoColors.terra : PettoColors.amber;
    return PetProfile(
      id: DateTime.now().millisecondsSinceEpoch,
      name: name,
      type: type,
      breed: breed.isEmpty ? 'Mixed' : breed,
      age: age <= 0 ? 1 : age,
      heartRate: type == PetType.cat ? 132 : 86,
      steps: type == PetType.cat ? 1400 : 3200,
      temperature: type == PetType.cat ? 38.2 : 38.5,
      weight: weight <= 0 ? (type == PetType.cat ? 4.0 : 8.0) : weight,
      status: PetStatus.healthy,
      accentColor: color,
      location: 'Home',
      history: const [
        PetHistoryPoint(day: 'M', heartRate: 80, steps: 2200),
        PetHistoryPoint(day: 'T', heartRate: 84, steps: 2800),
        PetHistoryPoint(day: 'W', heartRate: 78, steps: 2600),
        PetHistoryPoint(day: 'T', heartRate: 82, steps: 3100),
        PetHistoryPoint(day: 'F', heartRate: 88, steps: 2900),
        PetHistoryPoint(day: 'S', heartRate: 85, steps: 3400),
        PetHistoryPoint(day: 'S', heartRate: 83, steps: 3000),
      ],
      medications: const [],
      notes: '',
      vaccinated: 'Pending',
      nextVet: 'To schedule',
      gender: gender.isEmpty ? 'Unknown' : gender,
    );
  }

  static List<PetProfile> pulse(List<PetProfile> pets) {
    final random = Random();
    return pets.map((pet) {
      final variance = random.nextBool() ? 1 : -1;
      final nextHeartRate = (pet.heartRate + variance).clamp(
        pet.type == PetType.cat ? 110 : 60,
        pet.type == PetType.cat ? 160 : 180,
      );
      return pet.copyWith(heartRate: nextHeartRate);
    }).toList();
  }

  static List<AiAssessment> assessments(List<PetProfile> pets) {
    final now = DateTime.now();
    return pets.map((pet) {
      final risk = pet.status == PetStatus.alert
          ? AssessmentRisk.high
          : AssessmentRisk.low;
      return AiAssessment(
        id: pet.id * 100,
        petId: pet.id,
        imageLabel: pet.type == PetType.cat
            ? 'Selected photo: resting posture'
            : 'Camera capture: walking posture',
        symptomSummary: pet.status == PetStatus.alert
            ? 'Lower activity, faster heart rate, occasional appetite drop.'
            : 'Routine wellness snapshot with no major symptoms reported.',
        risk: risk,
        observation: pet.status == PetStatus.alert
            ? '${pet.name} shows an abnormal pattern compared with the recent baseline. The combination of lower movement and elevated heart rate suggests closer veterinary attention.'
            : '${pet.name} is close to the recent baseline. Current signs look stable and do not suggest an urgent abnormal condition.',
        recommendation: pet.status == PetStatus.alert
            ? 'High Risk. Contact a veterinarian soon and share this AI-assisted report before making medical decisions.'
            : 'Low Risk. Keep monitoring behavior, hydration, and appetite, then repeat the assessment if symptoms change.',
        analyzedAt: now.subtract(
          Duration(minutes: pet.status == PetStatus.alert ? 42 : 110),
        ),
        sharedWithVet: pet.status == PetStatus.alert,
      );
    }).toList();
  }

  static AiAssessment analyzeSymptoms({
    required PetProfile pet,
    required String symptoms,
    required String imageLabel,
  }) {
    final lower = symptoms.toLowerCase();
    final urgentKeywords = [
      'seizure',
      'blood',
      'collapsed',
      'collapse',
      'faint',
      'can\'t breathe',
      'breathing fast',
      'vomit',
      'not eating',
      'lethargic',
    ];
    final warningKeywords = [
      'itch',
      'cough',
      'sneeze',
      'limp',
      'low appetite',
      'tired',
      'diarrhea',
      'vomiting',
    ];

    final hasUrgentKeyword = urgentKeywords.any(lower.contains);
    final hasWarningKeyword = warningKeywords.any(lower.contains);
    final risk = hasUrgentKeyword || pet.status == PetStatus.alert
        ? AssessmentRisk.high
        : hasWarningKeyword
        ? AssessmentRisk.moderate
        : AssessmentRisk.low;

    final observation = switch (risk) {
      AssessmentRisk.low =>
        '${pet.name} appears relatively stable from the submitted image and symptom note. No strong abnormal pattern stands out in this mock assessment.',
      AssessmentRisk.moderate =>
        '${pet.name} may be showing a mild abnormal pattern. The symptom description suggests monitoring within the next 24 hours and preparing records for consultation.',
      AssessmentRisk.high =>
        '${pet.name} may be showing a concerning abnormal pattern. The submitted symptoms suggest this case should be reviewed by a veterinarian as soon as possible.',
    };

    final recommendation = switch (risk) {
      AssessmentRisk.low =>
        'Low Risk. Continue monitoring and repeat the assessment if symptoms persist or worsen.',
      AssessmentRisk.moderate =>
        'Moderate Risk. Share the report with a veterinarian and consider scheduling a clinic visit if signs continue.',
      AssessmentRisk.high =>
        'High Risk. Seek veterinary attention promptly. This result is supportive only and not a clinical diagnosis.',
    };

    return AiAssessment(
      id: DateTime.now().millisecondsSinceEpoch,
      petId: pet.id,
      imageLabel: imageLabel,
      symptomSummary: symptoms,
      risk: risk,
      observation: observation,
      recommendation: recommendation,
      analyzedAt: DateTime.now(),
      sharedWithVet: false,
    );
  }

  static List<DailyMission> dailyMissions(PetProfile pet) {
    return [
      DailyMission(
        id: pet.id * 10 + 1,
        title: 'Morning wellness check',
        description:
            'Review appetite, water intake, and body language before noon.',
        progressLabel: '2/3 checks done',
        icon: Icons.health_and_safety_rounded,
        color: PettoColors.sage,
        isCompleted: pet.status == PetStatus.healthy,
      ),
      DailyMission(
        id: pet.id * 10 + 2,
        title: pet.type == PetType.cat
            ? 'Indoor play mission'
            : 'Walk and sniff mission',
        description: pet.type == PetType.cat
            ? 'Complete at least 15 minutes of active play for mobility.'
            : 'Reach a calm 20-minute walk tracked by GPS or BLE collar.',
        progressLabel: pet.type == PetType.cat
            ? '11/15 min'
            : '${pet.steps}/5000 steps',
        icon: pet.type == PetType.cat ? Icons.toys_rounded : Icons.pets_rounded,
        color: PettoColors.amber,
        isCompleted: false,
      ),
      DailyMission(
        id: pet.id * 10 + 3,
        title: 'Evening symptom log',
        description:
            'Capture a symptom note or a routine photo to update the history.',
        progressLabel: 'Pending',
        icon: Icons.edit_note_rounded,
        color: PettoColors.rose,
        isCompleted: false,
      ),
    ];
  }

  static List<TrackingActivity> trackingActivities(PetProfile pet) {
    return [
      TrackingActivity(
        id: pet.id * 1000 + 1,
        title: 'Safe-zone entry detected',
        description: '${pet.name} returned near the owner device range.',
        location: pet.location,
        timeLabel: '8 min ago',
        icon: Icons.near_me_rounded,
        color: PettoColors.sage,
      ),
      TrackingActivity(
        id: pet.id * 1000 + 2,
        title: 'Activity burst recorded',
        description: 'GPS/BLE data shows a short active movement session.',
        location: 'Activity path synced',
        timeLabel: '47 min ago',
        icon: Icons.route_rounded,
        color: PettoColors.amber,
      ),
      TrackingActivity(
        id: pet.id * 1000 + 3,
        title: 'Resting pattern saved',
        description: 'Past tracking data stored for history review.',
        location: 'Home zone',
        timeLabel: 'Yesterday',
        icon: Icons.history_rounded,
        color: PettoColors.dusk,
      ),
    ];
  }

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
}
