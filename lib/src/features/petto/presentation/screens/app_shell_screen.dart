import 'dart:async';

import 'package:flutter/material.dart';
import 'package:se_project_frontend/src/features/petto/data/petto_mock_data.dart';
import 'package:se_project_frontend/src/features/petto/domain/petto_models.dart';
import 'package:se_project_frontend/src/features/petto/presentation/petto_formatters.dart';
import 'package:se_project_frontend/src/features/petto/presentation/screens/calendar_screen.dart';
import 'package:se_project_frontend/src/features/petto/presentation/widgets/petto_charts.dart';
import 'package:se_project_frontend/src/features/petto/presentation/widgets/petto_widgets.dart';
import 'package:se_project_frontend/src/features/petto/theme/petto_tokens.dart';

class PettoAppShellScreen extends StatefulWidget {
  const PettoAppShellScreen({
    super.key,
    required this.user,
    required this.initialPets,
    required this.onLogout,
  });

  final UserProfile user;
  final List<PetProfile> initialPets;
  final VoidCallback onLogout;

  @override
  State<PettoAppShellScreen> createState() => _PettoAppShellScreenState();
}

class _PettoAppShellScreenState extends State<PettoAppShellScreen> {
  late List<PetProfile> _pets;
  late List<PetEvent> _events;
  late List<PetAlert> _alerts;
  late List<ChatMessage> _messages;
  late List<AiAssessment> _assessments;
  late List<DailyMission> _missions;
  late List<TrackingActivity> _trackingActivities;
  late int _selectedPetId;
  PettoAppTab _tab = PettoAppTab.home;
  PettoHealthTab _healthTab = PettoHealthTab.overview;
  PettoVetTab _vetTab = PettoVetTab.browse;
  final TextEditingController _chatController = TextEditingController();
  final TextEditingController _symptomController = TextEditingController();
  String _selectedImageLabel = 'No photo selected yet';
  bool _sending = false;
  bool _analyzingAssessment = false;
  Timer? _pulseTimer;

  @override
  void initState() {
    super.initState();
    _pets = widget.initialPets;
    _events = PettoMockData.events();
    _alerts = PettoMockData.alerts();
    _messages = PettoMockData.initialMessages();
    _assessments = PettoMockData.assessments(_pets);
    _missions = _pets.expand(PettoMockData.dailyMissions).toList();
    _trackingActivities = _pets
        .expand(PettoMockData.trackingActivities)
        .toList();
    _selectedPetId = _pets.first.id;
    _pulseTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _pets = PettoMockData.pulse(_pets);
      });
    });
  }

  @override
  void dispose() {
    _chatController.dispose();
    _symptomController.dispose();
    _pulseTimer?.cancel();
    super.dispose();
  }

  PetProfile get _selectedPet =>
      _pets.firstWhere((pet) => pet.id == _selectedPetId);

  List<PetAlert> get _unreadAlerts =>
      _alerts.where((alert) => !alert.read).toList();

  List<PetEvent> get _todayEvents {
    return _events
        .where((event) => isSameDay(event.date, DateTime.now()))
        .toList();
  }

  AiAssessment? get _selectedAssessment {
    final matches =
        _assessments
            .where((assessment) => assessment.petId == _selectedPetId)
            .toList()
          ..sort((a, b) => b.analyzedAt.compareTo(a.analyzedAt));
    return matches.isEmpty ? null : matches.first;
  }

  List<DailyMission> get _selectedMissions =>
      _missions.where((mission) => mission.id ~/ 10 == _selectedPetId).toList();

  List<TrackingActivity> get _selectedTracking => _trackingActivities
      .where((activity) => activity.id ~/ 1000 == _selectedPetId)
      .toList();

  void _saveAssessment(AiAssessment assessment) {
    setState(() {
      _assessments = [
        assessment,
        ..._assessments.where((item) => item.id != assessment.id),
      ];
    });
  }

  Future<void> _runAssessment() async {
    final symptoms = _symptomController.text.trim();
    if (symptoms.isEmpty || _analyzingAssessment) {
      return;
    }

    setState(() => _analyzingAssessment = true);
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (!mounted) {
      return;
    }

    final assessment = PettoMockData.analyzeSymptoms(
      pet: _selectedPet,
      symptoms: symptoms,
      imageLabel: _selectedImageLabel,
    );
    setState(() {
      _analyzingAssessment = false;
      _assessments = [
        assessment,
        ..._assessments.where((item) => item.petId != _selectedPetId),
      ];
      _messages = [
        ..._messages,
        ChatMessage(
          role: ChatRole.ai,
          text:
              '${assessmentRiskLabel(assessment.risk)} for ${_selectedPet.name}. ${assessment.recommendation}',
        ),
      ];
    });
    _showToast('AI assessment updated');
  }

  void _shareAssessmentToVet() {
    final assessment = _selectedAssessment;
    if (assessment == null) {
      _showToast('Run an assessment before sharing to a veterinarian');
      return;
    }

    setState(() {
      _assessments = _assessments.map((item) {
        if (item.id != assessment.id) {
          return item;
        }
        return item.copyWith(sharedWithVet: true);
      }).toList();
      _vetTab = PettoVetTab.share;
      _tab = PettoAppTab.vets;
    });
    _showToast('AI-assessed data sent to veterinarian');
  }

  void _toggleMission(int missionId) {
    setState(() {
      _missions = _missions.map((mission) {
        if (mission.id != missionId) {
          return mission;
        }
        return mission.copyWith(isCompleted: !mission.isCompleted);
      }).toList();
    });
  }

  void _openPetProfileEditor() {
    final pet = _selectedPet;
    final nameController = TextEditingController(text: pet.name);
    final breedController = TextEditingController(text: pet.breed);
    final ageController = TextEditingController(text: '${pet.age}');
    final weightController = TextEditingController(
      text: pet.weight.toStringAsFixed(1),
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: PettoColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manage Pet Profile',
                    style: PettoTextStyles.heading(PettoColors.ink0, size: 22),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Pet name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: breedController,
                    decoration: const InputDecoration(labelText: 'Breed'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ageController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Age'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: weightController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Weight',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  PettoButton(
                    label: 'Save Profile',
                    onPressed: () {
                      final age = int.tryParse(ageController.text.trim());
                      final weight = double.tryParse(
                        weightController.text.trim(),
                      );
                      if (nameController.text.trim().isEmpty ||
                          age == null ||
                          weight == null) {
                        return;
                      }
                      setState(() {
                        _pets = _pets.map((item) {
                          if (item.id != pet.id) {
                            return item;
                          }
                          return PetProfile(
                            id: item.id,
                            name: nameController.text.trim(),
                            type: item.type,
                            breed: breedController.text.trim().isEmpty
                                ? item.breed
                                : breedController.text.trim(),
                            age: age,
                            heartRate: item.heartRate,
                            steps: item.steps,
                            temperature: item.temperature,
                            weight: weight,
                            status: item.status,
                            accentColor: item.accentColor,
                            location: item.location,
                            history: item.history,
                            medications: item.medications,
                            notes: item.notes,
                            vaccinated: item.vaccinated,
                            nextVet: item.nextVet,
                            gender: item.gender,
                          );
                        }).toList();
                      });
                      Navigator.of(context).pop();
                      _showToast('Pet profile updated');
                    },
                    fullWidth: true,
                    icon: Icons.save_rounded,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openAddPetProfile() {
    final nameController = TextEditingController();
    final breedController = TextEditingController();
    final ageController = TextEditingController(text: '1');
    final weightController = TextEditingController(text: '4.0');
    var petType = PetType.cat;
    var gender = 'Unknown';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: PettoColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create Pet Profile',
                        style: PettoTextStyles.heading(
                          PettoColors.ink0,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<PetType>(
                        segments: const [
                          ButtonSegment(
                            value: PetType.dog,
                            icon: Icon(Icons.pets_rounded),
                            label: Text('Dog'),
                          ),
                          ButtonSegment(
                            value: PetType.cat,
                            icon: Icon(Icons.pets_outlined),
                            label: Text('Cat'),
                          ),
                        ],
                        selected: {petType},
                        onSelectionChanged: (selection) {
                          setModalState(() => petType = selection.first);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Pet name',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: breedController,
                        decoration: const InputDecoration(labelText: 'Breed'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: gender,
                        decoration: const InputDecoration(labelText: 'Gender'),
                        items: const [
                          DropdownMenuItem(value: 'Male', child: Text('Male')),
                          DropdownMenuItem(
                            value: 'Female',
                            child: Text('Female'),
                          ),
                          DropdownMenuItem(
                            value: 'Unknown',
                            child: Text('Unknown'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setModalState(() => gender = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: ageController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Age',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: weightController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Weight',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      PettoButton(
                        label: 'Create Profile',
                        onPressed: () {
                          if (nameController.text.trim().isEmpty) {
                            return;
                          }
                          final pet = PettoMockData.createOnboardedPet(
                            name: nameController.text.trim(),
                            type: petType,
                            breed: breedController.text.trim(),
                            gender: gender,
                            age: int.tryParse(ageController.text.trim()) ?? 1,
                            weight:
                                double.tryParse(weightController.text.trim()) ??
                                0,
                          );
                          setState(() {
                            _pets = [..._pets, pet];
                            _missions = [
                              ..._missions,
                              ...PettoMockData.dailyMissions(pet),
                            ];
                            _trackingActivities = [
                              ..._trackingActivities,
                              ...PettoMockData.trackingActivities(pet),
                            ];
                            _assessments = [
                              ..._assessments,
                              ...PettoMockData.assessments([pet]),
                            ];
                            _selectedPetId = pet.id;
                          });
                          Navigator.of(context).pop();
                          _showToast('Pet profile created');
                        },
                        fullWidth: true,
                        icon: Icons.add_rounded,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _chatController.text).trim();
    if (text.isEmpty || _sending) {
      return;
    }

    setState(() {
      _messages = [..._messages, ChatMessage(role: ChatRole.user, text: text)];
      _chatController.clear();
      _sending = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) {
      return;
    }

    setState(() {
      _messages = [
        ..._messages,
        ChatMessage(
          role: ChatRole.ai,
          text: PettoMockData.aiReply(input: text, pet: _selectedPet),
        ),
      ];
      _sending = false;
    });
  }

  void _openConsultDialog(VetProfile vet) {
    final controller = TextEditingController();
    var sent = false;
    final assessment = _selectedAssessment;
    showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: PettoColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Consult Request',
                      style: PettoTextStyles.heading(
                        PettoColors.ink0,
                        size: 20,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              content: sent
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            color: PettoColors.sagePale,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: PettoColors.sageBorder,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: PettoColors.sage,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Request Sent!',
                          style: PettoTextStyles.heading(
                            PettoColors.ink0,
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${vet.name} will reply within 30 minutes.',
                          textAlign: TextAlign.center,
                          style: PettoTextStyles.body(
                            PettoColors.ink2,
                            size: 14,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: PettoColors.amberPale,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: PettoColors.amberLight,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: PettoColors.cream1,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: PettoColors.amber,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      vet.name,
                                      style: PettoTextStyles.heading(
                                        PettoColors.ink0,
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${vet.specialty} · ${vet.clinic}',
                                      style: PettoTextStyles.body(
                                        PettoColors.ink2,
                                        size: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${vet.rating} · ${vet.priceLabel}',
                                      style: PettoTextStyles.body(
                                        PettoColors.amber,
                                        size: 12,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: controller,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText:
                                'Tell ${vet.name.split(' ').length > 1 ? vet.name.split(' ')[1] : vet.name} about ${_selectedPet.name}',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: PettoColors.sagePale,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: PettoColors.sageBorder),
                          ),
                          child: Text(
                            'Sharing ${_selectedPet.name}\'s data: ${_selectedPet.heartRate} bpm · ${_selectedPet.temperature.toStringAsFixed(1)}°C · ${_selectedPet.weight.toStringAsFixed(1)} kg',
                            style: PettoTextStyles.body(
                              PettoColors.sage,
                              size: 12,
                            ),
                          ),
                        ),
                        if (assessment != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: assessmentRiskSurface(assessment.risk),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: assessmentRiskColor(assessment.risk),
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              'AI assessment attached: ${assessmentRiskLabel(assessment.risk)} · ${assessment.symptomSummary}',
                              style: PettoTextStyles.body(
                                assessmentRiskColor(assessment.risk),
                                size: 12,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              actions: [
                PettoButton(
                  label: sent ? 'Done' : 'Send Request',
                  onPressed: sent
                      ? () => Navigator.of(context).pop()
                      : () {
                          if (controller.text.trim().isEmpty) {
                            return;
                          }
                          if (assessment != null) {
                            _saveAssessment(
                              assessment.copyWith(sharedWithVet: true),
                            );
                          }
                          setDialogState(() => sent = true);
                        },
                  fullWidth: true,
                  icon: sent ? Icons.check_rounded : Icons.send_rounded,
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openHealthLog() {
    final weightController = TextEditingController(
      text: _selectedPet.weight.toStringAsFixed(1),
    );
    final tempController = TextEditingController(
      text: _selectedPet.temperature.toStringAsFixed(1),
    );
    final noteController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: PettoColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Log Health',
                  style: PettoTextStyles.heading(PettoColors.ink0, size: 22),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(labelText: 'Weight'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: tempController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Temperature',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
                const SizedBox(height: 18),
                PettoButton(
                  label: 'Save & Analyse',
                  onPressed: () {
                    final weight = double.tryParse(weightController.text);
                    final temp = double.tryParse(tempController.text);
                    if (weight == null || temp == null) {
                      return;
                    }
                    setState(() {
                      _pets = _pets.map((pet) {
                        if (pet.id != _selectedPetId) {
                          return pet;
                        }
                        return pet.copyWith(
                          weight: weight,
                          temperature: temp,
                          notes: noteController.text.trim().isEmpty
                              ? pet.notes
                              : noteController.text.trim(),
                        );
                      }).toList();
                    });
                    Navigator.of(context).pop();
                    _showToast("${_selectedPet.name}'s health logged");
                  },
                  fullWidth: true,
                  icon: Icons.check_rounded,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: IndexedStack(
            index: PettoAppTab.values.indexOf(_tab),
            children: [
              _buildHome(),
              _buildHealth(),
              CalendarScreen(
                pets: _pets,
                events: _events,
                onAddEvent: (event) {
                  setState(() => _events = [..._events, event]);
                  _showToast('Appointment added');
                },
                onDeleteEvent: (id) {
                  setState(
                    () => _events = _events
                        .where((event) => event.id != id)
                        .toList(),
                  );
                  _showToast('Appointment removed');
                },
              ),
              _buildAiCare(),
              _buildVets(),
            ],
          ),
        ),
        PettoBottomNav(
          currentTab: _tab,
          onSelect: (tab) => setState(() => _tab = tab),
        ),
      ],
    );
  }

  Widget _buildHome() {
    final compact = context.pettoCompact;
    final petsRailHeight = context.pettoClamp(250, min: 228, max: 268);
    final horizontalInset = compact ? 12.0 : 14.0;
    final firstName = widget.user.name.split(' ').first;
    final petCount = _pets.length;
    final careItemCount = _todayEvents.length;
    final careSummary = careItemCount == 0
        ? 'Everything looks calm today.'
        : '$careItemCount task${careItemCount == 1 ? '' : 's'} waiting for today.';
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PettoReveal(
          delay: const Duration(milliseconds: 70),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              horizontalInset,
              compact ? 10 : 12,
              horizontalInset,
              compact ? 12 : 14,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [PettoColors.cream1, PettoColors.cream0],
              ),
              border: const Border(
                bottom: BorderSide(color: PettoColors.cream2, width: 1),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 4 : 6,
                vertical: compact ? 6 : 8,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PettoBob(
                    offset: 2,
                    duration: const Duration(milliseconds: 2400),
                    child: Container(
                      width: compact ? 40 : 44,
                      height: compact ? 40 : 44,
                      decoration: BoxDecoration(
                        color: PettoColors.amberPale,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.pets_rounded,
                        color: PettoColors.amber,
                        size: 21,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Morning, $firstName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PettoTextStyles.heading(
                            PettoColors.ink0,
                            size: compact ? 22 : 24,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          careSummary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PettoTextStyles.body(
                            PettoColors.ink2,
                            size: compact ? 11 : 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            PettoPill(
                              label:
                                  '$petCount ${petCount == 1 ? 'pet' : 'pets'}',
                              background: PettoColors.white,
                              foreground: PettoColors.amber,
                              borderColor: PettoColors.cream2,
                            ),
                            if (careItemCount > 0)
                              PettoPill(
                                label: '$careItemCount today',
                                background: PettoColors.sagePale,
                                foreground: PettoColors.sage,
                                borderColor: PettoColors.sageBorder,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_unreadAlerts.isNotEmpty)
                        Container(
                          width: compact ? 28 : 30,
                          height: compact ? 28 : 30,
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: const BoxDecoration(
                            color: PettoColors.terra,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${_unreadAlerts.length}',
                              style: PettoTextStyles.body(
                                PettoColors.white,
                                size: 11,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      Container(
                        decoration: BoxDecoration(
                          color: PettoColors.white.withValues(alpha: .96),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: PettoColors.cream2,
                            width: 1.2,
                          ),
                        ),
                        child: IconButton(
                          onPressed: widget.onLogout,
                          icon: const Icon(Icons.person_outline_rounded),
                          color: PettoColors.ink2,
                          iconSize: compact ? 22 : 24,
                          padding: EdgeInsets.all(compact ? 10 : 11),
                          constraints: const BoxConstraints(),
                          tooltip: 'Profile',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(horizontalInset, 14, horizontalInset, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EyebrowText('My Pets'),
              const SizedBox(height: 14),
              SizedBox(
                height: petsRailHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    if (index == _pets.length) {
                      return InkWell(
                        onTap: _openAddPetProfile,
                        borderRadius: BorderRadius.circular(24),
                        child: Ink(
                          width: 88,
                          decoration: BoxDecoration(
                            color: PettoColors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: PettoColors.cream2,
                              width: 2,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_rounded,
                                color: PettoColors.ink3,
                                size: 26,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'ADD PET',
                                style: PettoTextStyles.label(
                                  PettoColors.ink3,
                                  size: 10,
                                  spacing: .8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final pet = _pets[index];
                    return PetCard(
                      pet: pet,
                      onTap: () {
                        setState(() {
                          _selectedPetId = pet.id;
                          _tab = PettoAppTab.health;
                        });
                      },
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemCount: _pets.length + 1,
                ),
              ),
              const SizedBox(height: 24),
              HealthSummaryCard(pet: _selectedPet),
              const SizedBox(height: 22),
              if (_todayEvents.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: PettoColors.duskPale,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: PettoColors.duskBorder),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.event_rounded,
                                  color: PettoColors.dusk,
                                  size: 15,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Today',
                                  style: PettoTextStyles.heading(
                                    PettoColors.dusk,
                                    size: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _tab = PettoAppTab.calendar),
                            child: Text(
                              'View all',
                              style: PettoTextStyles.body(
                                PettoColors.dusk,
                                size: 12,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      ..._todayEvents.map(
                        (event) => Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: EventTile(event: event),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
              ],
              WeeklyActivityCard(pet: _selectedPet),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Icon(
                    Icons.task_alt_rounded,
                    size: 16,
                    color: PettoColors.ink2,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Daily Missions',
                    style: PettoTextStyles.heading(PettoColors.ink0, size: 15),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ..._selectedMissions.map(
                (mission) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () => _toggleMission(mission.id),
                    borderRadius: BorderRadius.circular(18),
                    child: Ink(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: PettoColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: PettoColors.cream2,
                          width: 1.4,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: PettoColors.shadow,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: mission.color.withOpacity(.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(mission.icon, color: mission.color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mission.title,
                                  style: PettoTextStyles.body(
                                    PettoColors.ink0,
                                    size: 13,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  mission.description,
                                  style: PettoTextStyles.body(
                                    PettoColors.ink2,
                                    size: 12,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  mission.progressLabel,
                                  style: PettoTextStyles.body(
                                    mission.color,
                                    size: 11,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            mission.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: mission.isCompleted
                                ? PettoColors.sage
                                : PettoColors.ink3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: PettoColors.ink2,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Location',
                    style: PettoTextStyles.heading(PettoColors.ink0, size: 15),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              MapCard(pet: _selectedPet),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: PettoColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: PettoColors.cream2, width: 1.4),
                  boxShadow: const [
                    BoxShadow(
                      color: PettoColors.shadow,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.route_rounded,
                          size: 16,
                          color: PettoColors.dusk,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Tracking Activity',
                          style: PettoTextStyles.heading(
                            PettoColors.ink0,
                            size: 15,
                          ),
                        ),
                        const Spacer(),
                        const PettoPill(
                          label: 'GPS / BLE',
                          background: PettoColors.duskPale,
                          foreground: PettoColors.dusk,
                          borderColor: PettoColors.duskBorder,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ..._selectedTracking
                        .take(2)
                        .map(
                          (activity) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: activity.color.withOpacity(.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    activity.icon,
                                    size: 18,
                                    color: activity.color,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        activity.title,
                                        style: PettoTextStyles.body(
                                          PettoColors.ink0,
                                          size: 13,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        activity.description,
                                        style: PettoTextStyles.body(
                                          PettoColors.ink2,
                                          size: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${activity.location} · ${activity.timeLabel}',
                                        style: PettoTextStyles.body(
                                          PettoColors.ink3,
                                          size: 11,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [PettoColors.sagePale, PettoColors.cream1],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: PettoColors.sageBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: PettoColors.sage.withOpacity(.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.eco_rounded,
                        color: PettoColors.sage,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Care tip of the day',
                            style: PettoTextStyles.heading(
                              PettoColors.sage,
                              size: 14,
                            ).copyWith(fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _selectedPet.type == PetType.cat
                                ? 'Daily 5-minute brushing helps reduce hairballs and keeps the coat naturally silky.'
                                : 'A 15-minute morning walk keeps joints healthy and gives a real mood boost.',
                            style: PettoTextStyles.body(
                              PettoColors.ink1,
                              size: 13,
                              height: 1.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_unreadAlerts.isNotEmpty) ...[
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      size: 16,
                      color: PettoColors.ink2,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Alerts',
                      style: PettoTextStyles.heading(
                        PettoColors.ink0,
                        size: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._unreadAlerts
                    .take(2)
                    .map(
                      (alert) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _alerts = _alerts
                                  .map(
                                    (item) => item.id == alert.id
                                        ? item.copyWith(read: true)
                                        : item,
                                  )
                                  .toList();
                            });
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Ink(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: PettoColors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: PettoColors.cream2,
                                width: 1.4,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: PettoColors.shadow,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: alert.color.withOpacity(.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.warning_amber_rounded,
                                    color: alert.color,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        alert.title,
                                        style: PettoTextStyles.body(
                                          PettoColors.ink0,
                                          size: 13,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        alert.description,
                                        style: PettoTextStyles.body(
                                          PettoColors.ink2,
                                          size: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: alert.color,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: alert.color.withOpacity(.36),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHealth() {
    final pet = _selectedPet;
    final compact = context.pettoCompact;
    final gridColumns = context.pettoWidth < 350 ? 1 : 2;
    final gridAspectRatio = context.pettoWidth < 350 ? 2.4 : 1.18;

    Widget tabButton(PettoHealthTab tab, String label) {
      final active = _healthTab == tab;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _healthTab = tab),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: active ? PettoColors.amber : Colors.transparent,
                  width: 2.6,
                ),
              ),
            ),
            child: Center(
              child: Text(
                label.toUpperCase(),
                style: PettoTextStyles.body(
                  active ? PettoColors.amber : PettoColors.ink3,
                  size: 12,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 18),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [PettoColors.cream1, PettoColors.cream0],
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => setState(() => _tab = PettoAppTab.home),
                    style: IconButton.styleFrom(
                      backgroundColor: PettoColors.white,
                      foregroundColor: PettoColors.ink1,
                      side: const BorderSide(
                        color: PettoColors.cream2,
                        width: 1.4,
                      ),
                    ),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  PetAvatar(pet: pet, size: 44, showCameraBadge: true),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        style: PettoTextStyles.heading(
                          PettoColors.ink0,
                          size: 18,
                        ),
                      ),
                      Text(
                        pet.breed,
                        style: PettoTextStyles.body(PettoColors.ink2, size: 11),
                      ),
                    ],
                  ),
                  const Spacer(),
                  StatusPill(status: pet.status),
                ],
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _pets
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: PetSelectorChip(
                            pet: item,
                            selected: item.id == _selectedPetId,
                            onTap: () =>
                                setState(() => _selectedPetId = item.id),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            tabButton(PettoHealthTab.overview, 'overview'),
            tabButton(PettoHealthTab.history, 'history'),
            tabButton(PettoHealthTab.records, 'records'),
            tabButton(PettoHealthTab.meds, 'meds'),
          ],
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              compact ? 16 : 20,
              20,
              compact ? 16 : 20,
              24,
            ),
            children: [
              if (_healthTab == PettoHealthTab.overview) ...[
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: PettoColors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: PettoColors.cream2, width: 1.4),
                    boxShadow: const [
                      BoxShadow(
                        color: PettoColors.shadow,
                        blurRadius: 16,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const EyebrowText('Heart Rate'),
                      const SizedBox(height: 10),
                      Text(
                        '${pet.heartRate}',
                        style: PettoTextStyles.display(
                          PettoColors.terra,
                          size: 70,
                        ),
                      ),
                      Text(
                        'beats per minute',
                        style: PettoTextStyles.body(PettoColors.ink2, size: 13),
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: PettoColors.cream1),
                      const SizedBox(height: 12),
                      const EcgStrip(color: PettoColors.terra, height: 38),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: gridColumns,
                  shrinkWrap: true,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: gridAspectRatio,
                  children: [
                    MetricTile(
                      label: 'Temperature',
                      value: pet.temperature.toStringAsFixed(1),
                      unit: '°C',
                      icon: Icons.thermostat_rounded,
                      color: PettoColors.rose,
                    ),
                    MetricTile(
                      label: 'Weight',
                      value: pet.weight.toStringAsFixed(1),
                      unit: 'kg',
                      icon: Icons.monitor_weight_outlined,
                      color: PettoColors.amber,
                    ),
                    MetricTile(
                      label: 'Steps Today',
                      value: pet.steps.toString(),
                      unit: '',
                      icon: Icons.directions_walk_rounded,
                      color: PettoColors.terra,
                    ),
                    const MetricTile(
                      label: 'Active Hours',
                      value: '4.5',
                      unit: 'hrs',
                      icon: Icons.schedule_rounded,
                      color: PettoColors.sage,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: PettoButton(
                        label: 'Log Health',
                        onPressed: _openHealthLog,
                        icon: Icons.edit_note_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PettoButton(
                        label: 'Consult Vet',
                        onPressed: () =>
                            setState(() => _tab = PettoAppTab.vets),
                        outline: true,
                        icon: Icons.search_rounded,
                      ),
                    ),
                  ],
                ),
              ],
              if (_healthTab == PettoHealthTab.history) ...[
                HistoryChartCard(
                  title: 'Heart Rate - 7 days',
                  icon: Icons.favorite_rounded,
                  color: PettoColors.terra,
                  chart: SparkLine(
                    values: pet.history
                        .map((point) => point.heartRate)
                        .toList(),
                    color: PettoColors.terra,
                  ),
                  bottomLabels: pet.history.map((point) => point.day).toList(),
                ),
                const SizedBox(height: 16),
                HistoryChartCard(
                  title: 'Daily Steps - 7 days',
                  icon: Icons.directions_walk_rounded,
                  color: PettoColors.amber,
                  chart: ActivityBars(
                    data: pet.history,
                    color: pet.accentColor,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: PettoColors.duskPale,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PettoColors.duskBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Consultation support',
                        style: PettoTextStyles.heading(
                          PettoColors.dusk,
                          size: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'This 7-day history can be shared with veterinarians to support long-term evaluation and follow-up consultations.',
                        style: PettoTextStyles.body(
                          PettoColors.dusk,
                          size: 13,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_healthTab == PettoHealthTab.records) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: PettoColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: PettoColors.cream2, width: 1.4),
                    boxShadow: const [
                      BoxShadow(
                        color: PettoColors.shadow,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          PetAvatar(pet: pet, size: 66, showCameraBadge: true),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pet.name,
                                style: PettoTextStyles.heading(
                                  PettoColors.ink0,
                                  size: 20,
                                ),
                              ),
                              Text(
                                '${pet.breed} · ${pet.gender}',
                                style: PettoTextStyles.body(
                                  PettoColors.ink2,
                                  size: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(color: PettoColors.cream1),
                      InfoRow(label: 'Species', value: petTypeLabel(pet.type)),
                      const Divider(color: PettoColors.cream1),
                      InfoRow(label: 'Age', value: '${pet.age} years'),
                      const Divider(color: PettoColors.cream1),
                      InfoRow(
                        label: 'Weight',
                        value: '${pet.weight.toStringAsFixed(1)} kg',
                      ),
                      const Divider(color: PettoColors.cream1),
                      InfoRow(label: 'Last Vaccinated', value: pet.vaccinated),
                      const Divider(color: PettoColors.cream1),
                      InfoRow(label: 'Next Vet Visit', value: pet.nextVet),
                      const SizedBox(height: 18),
                      PettoButton(
                        label: 'Manage Profile',
                        onPressed: _openPetProfileEditor,
                        fullWidth: true,
                        outline: true,
                        icon: Icons.edit_rounded,
                      ),
                    ],
                  ),
                ),
                if (pet.notes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: PettoColors.sagePale,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: PettoColors.sageBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notes',
                          style: PettoTextStyles.heading(
                            PettoColors.sage,
                            size: 13,
                          ).copyWith(fontStyle: FontStyle.italic),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          pet.notes,
                          style: PettoTextStyles.body(
                            PettoColors.ink1,
                            size: 13,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
              if (_healthTab == PettoHealthTab.meds) ...[
                if (pet.medications.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(36),
                    decoration: BoxDecoration(
                      color: PettoColors.sagePale,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: PettoColors.sageBorder,
                        width: 1.4,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.medication_rounded,
                          color: PettoColors.sage,
                          size: 38,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No medications logged',
                          style: PettoTextStyles.heading(
                            PettoColors.sage,
                            size: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Add medications to track dosing schedules.',
                          textAlign: TextAlign.center,
                          style: PettoTextStyles.body(
                            PettoColors.sage,
                            size: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...pet.medications.map(
                    (medication) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: PettoColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: PettoColors.cream2,
                            width: 1.4,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: PettoColors.shadow,
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.medication_rounded,
                              color: PettoColors.rose,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    medication.name,
                                    style: PettoTextStyles.body(
                                      PettoColors.ink0,
                                      size: 14,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${medication.dose} · ${medication.frequency}',
                                    style: PettoTextStyles.body(
                                      PettoColors.ink2,
                                      size: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PettoPill(
                              label: medication.nextDue,
                              background: medication.nextDue == 'Today'
                                  ? PettoColors.terraPale
                                  : PettoColors.sagePale,
                              foreground: medication.nextDue == 'Today'
                                  ? PettoColors.terra
                                  : PettoColors.sage,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                PettoButton(
                  label: 'Add Medication',
                  onPressed: () => _showToast(
                    'Medication form can be added in this health module.',
                  ),
                  fullWidth: true,
                  outline: true,
                  icon: Icons.add_rounded,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAiCare() {
    final pet = _selectedPet;
    final assessment = _selectedAssessment;
    final compact = context.pettoCompact;
    final horizontalInset = compact ? 16.0 : 20.0;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PettoReveal(
          delay: const Duration(milliseconds: 80),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              horizontalInset,
              compact ? 22 : 28,
              horizontalInset,
              20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [PettoColors.cream1, PettoColors.cream0],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: PettoColors.amberPale,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: PettoColors.amberLight,
                      width: 1.4,
                    ),
                  ),
                  child: const Icon(
                    Icons.pets_rounded,
                    color: PettoColors.amber,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PETTO AI',
                      style: PettoTextStyles.heading(
                        PettoColors.ink0,
                        size: 20,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: PettoColors.sage,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Always here for you',
                          style: PettoTextStyles.body(
                            PettoColors.sage,
                            size: 12,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                const PettoPill(
                  label: 'Mock AI',
                  background: PettoColors.duskPale,
                  foreground: PettoColors.dusk,
                  borderColor: PettoColors.duskBorder,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(horizontalInset, 14, horizontalInset, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _pets
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: PetSelectorChip(
                            pet: item,
                            selected: item.id == _selectedPetId,
                            onTap: () =>
                                setState(() => _selectedPetId = item.id),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 14),
              PettoReveal(
                delay: const Duration(milliseconds: 170),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: PettoColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: PettoColors.cream2, width: 1.4),
                    boxShadow: const [
                      BoxShadow(
                        color: PettoColors.shadow,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const EyebrowText('Health Assessment'),
                      const SizedBox(height: 8),
                      Text(
                        'Upload a photo and describe symptoms',
                        style: PettoTextStyles.heading(
                          PettoColors.ink0,
                          size: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'PETTO AI provides a preliminary observation only. Always consult a licensed veterinarian before taking medical action.',
                        style: PettoTextStyles.body(
                          PettoColors.ink2,
                          size: 13,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: PettoColors.amberPale,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: PettoColors.amberLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: PettoColors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.photo_camera_back_rounded,
                                    color: PettoColors.amber,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _selectedImageLabel,
                                    style: PettoTextStyles.body(
                                      PettoColors.ink1,
                                      size: 13,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: PettoButton(
                                    label: 'Take Photo',
                                    onPressed: () {
                                      setState(() {
                                        _selectedImageLabel =
                                            'Camera capture for ${pet.name}';
                                      });
                                    },
                                    outline: true,
                                    icon: Icons.camera_alt_rounded,
                                    compact: true,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: PettoButton(
                                    label: 'Select Photo',
                                    onPressed: () {
                                      setState(() {
                                        _selectedImageLabel =
                                            'Gallery photo for ${pet.name}';
                                      });
                                    },
                                    color: PettoColors.sage,
                                    icon: Icons.photo_library_rounded,
                                    compact: true,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _symptomController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: 'Symptoms and behavior notes',
                          hintText:
                              'Example: breathing fast, low appetite, less active than usual...',
                          suffixIcon: IconButton(
                            onPressed: () => _symptomController.clear(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: PettoButton(
                              label: _analyzingAssessment
                                  ? 'Analyzing...'
                                  : 'Analyze Symptoms',
                              onPressed: _analyzingAssessment
                                  ? null
                                  : _runAssessment,
                              icon: Icons.psychology_alt_rounded,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: PettoButton(
                              label: 'Send to Vet',
                              onPressed: assessment == null
                                  ? null
                                  : _shareAssessmentToVet,
                              outline: true,
                              icon: Icons.forward_to_inbox_rounded,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (assessment != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: PettoColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: PettoColors.cream2, width: 1.4),
                    boxShadow: const [
                      BoxShadow(
                        color: PettoColors.shadow,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const EyebrowText('Assessment Result'),
                                const SizedBox(height: 6),
                                Text(
                                  'Interactive AI result for ${pet.name}',
                                  style: PettoTextStyles.heading(
                                    PettoColors.ink0,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PettoPill(
                            label: assessmentRiskLabel(assessment.risk),
                            background: assessmentRiskSurface(assessment.risk),
                            foreground: assessmentRiskColor(assessment.risk),
                            borderColor: assessmentRiskColor(assessment.risk),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: PettoColors.cream1,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${assessment.imageLabel}\nSubmitted: ${assessment.symptomSummary}',
                          style: PettoTextStyles.body(
                            PettoColors.ink1,
                            size: 13,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        assessment.observation,
                        style: PettoTextStyles.body(
                          PettoColors.ink1,
                          size: 14,
                          height: 1.65,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: assessmentRiskSurface(assessment.risk),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: assessmentRiskColor(assessment.risk),
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          assessment.recommendation,
                          style: PettoTextStyles.body(
                            assessmentRiskColor(assessment.risk),
                            size: 13,
                            weight: FontWeight.w700,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            formatRelativeDay(assessment.analyzedAt),
                            style: PettoTextStyles.body(
                              PettoColors.ink3,
                              size: 11,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          PettoPill(
                            label: assessment.sharedWithVet
                                ? 'Shared with Vet'
                                : 'Not Shared Yet',
                            background: assessment.sharedWithVet
                                ? PettoColors.sagePale
                                : PettoColors.cream1,
                            foreground: assessment.sharedWithVet
                                ? PettoColors.sage
                                : PettoColors.ink2,
                            borderColor: assessment.sharedWithVet
                                ? PettoColors.sageBorder
                                : PettoColors.cream2,
                            icon: assessment.sharedWithVet
                                ? Icons.check_rounded
                                : Icons.schedule_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PettoColors.amberPale,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: PettoColors.amberLight),
                ),
                child: Text(
                  'Follow-up chat for ${pet.name} — HR ${pet.heartRate} bpm · ${pet.temperature.toStringAsFixed(1)}°C · ${petStatusLabel(pet.status)}',
                  style: PettoTextStyles.body(PettoColors.ink1, size: 12),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 320,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PettoColors.cream0,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ListView.separated(
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    final user = message.role == ChatRole.user;
                    return Row(
                      mainAxisAlignment: user
                          ? MainAxisAlignment.end
                          : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!user) ...[
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: PettoColors.amberPale,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: PettoColors.amberLight,
                                width: 1.2,
                              ),
                            ),
                            child: const Icon(
                              Icons.pets_rounded,
                              size: 16,
                              color: PettoColors.amber,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: user
                                  ? PettoColors.amber
                                  : PettoColors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(20),
                                topRight: const Radius.circular(20),
                                bottomLeft: Radius.circular(user ? 20 : 6),
                                bottomRight: Radius.circular(user ? 6 : 20),
                              ),
                              border: user
                                  ? null
                                  : Border.all(
                                      color: PettoColors.cream2,
                                      width: 1.4,
                                    ),
                              boxShadow: user
                                  ? [
                                      BoxShadow(
                                        color: PettoColors.amber.withOpacity(
                                          .18,
                                        ),
                                        blurRadius: 14,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : const [
                                      BoxShadow(
                                        color: PettoColors.shadow,
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                            ),
                            child: Text(
                              message.text,
                              style: PettoTextStyles.body(
                                user ? PettoColors.white : PettoColors.ink0,
                                size: 14,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemCount: _messages.length,
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: PettoMockData.quickPrompts(pet)
                      .map(
                        (prompt) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            onPressed: () => _sendMessage(prompt),
                            backgroundColor: PettoColors.white,
                            side: const BorderSide(
                              color: PettoColors.cream2,
                              width: 1.3,
                            ),
                            label: Text(
                              prompt,
                              style: PettoTextStyles.body(
                                PettoColors.ink1,
                                size: 12,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _chatController,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Ask about ${pet.name}...',
                        filled: true,
                        fillColor: PettoColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _sending ? null : _sendMessage,
                    style: FilledButton.styleFrom(
                      backgroundColor: _sending
                          ? PettoColors.cream1
                          : PettoColors.amber,
                      minimumSize: const Size(52, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Icon(
                      Icons.send_rounded,
                      color: _sending ? PettoColors.ink3 : PettoColors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVets() {
    final pet = _selectedPet;
    final assessment = _selectedAssessment;
    final compact = context.pettoCompact;
    final shareRows =
        <({String label, String value, IconData icon, Color color})>[
          (
            label: 'Heart Rate',
            value: '${pet.heartRate} bpm',
            icon: Icons.favorite_rounded,
            color: PettoColors.terra,
          ),
          (
            label: 'Temperature',
            value: '${pet.temperature.toStringAsFixed(1)}°C',
            icon: Icons.thermostat_rounded,
            color: PettoColors.rose,
          ),
          (
            label: 'Weight',
            value: '${pet.weight.toStringAsFixed(1)} kg',
            icon: Icons.monitor_weight_outlined,
            color: PettoColors.amber,
          ),
          (
            label: '7-day history',
            value: 'Included',
            icon: Icons.show_chart_rounded,
            color: PettoColors.sage,
          ),
          (
            label: 'Appointments',
            value: 'Included',
            icon: Icons.event_rounded,
            color: PettoColors.dusk,
          ),
          if (assessment != null)
            (
              label: 'AI Assessment',
              value: assessmentRiskLabel(assessment.risk),
              icon: Icons.psychology_alt_rounded,
              color: assessmentRiskColor(assessment.risk),
            ),
        ];

    Widget tabButton(PettoVetTab tab, String label) {
      final active = _vetTab == tab;
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _vetTab = tab),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: active ? PettoColors.amber : Colors.transparent,
                  width: 2.6,
                ),
              ),
            ),
            child: Center(
              child: Text(
                label.toUpperCase(),
                style: PettoTextStyles.body(
                  active ? PettoColors.amber : PettoColors.ink3,
                  size: 12,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        PettoReveal(
          delay: const Duration(milliseconds: 80),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [PettoColors.cream1, PettoColors.cream0],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const EyebrowText('Trusted professionals'),
                const SizedBox(height: 6),
                Text(
                  'Veterinarians',
                  style: PettoTextStyles.display(PettoColors.ink0, size: 28),
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            tabButton(PettoVetTab.browse, 'browse'),
            tabButton(PettoVetTab.share, 'share'),
            tabButton(PettoVetTab.appointments, 'appointments'),
          ],
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              compact ? 16 : 20,
              20,
              compact ? 16 : 20,
              24,
            ),
            children: [
              if (_vetTab == PettoVetTab.browse) ...[
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search vets, specialties...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 18),
                ...PettoMockData.vets().map(
                  (vet) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: PettoColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: PettoColors.cream2,
                          width: 1.4,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: PettoColors.shadow,
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: PettoColors.amberPale,
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(
                                color: PettoColors.amberLight,
                                width: 1.2,
                              ),
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              color: PettoColors.amber,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      vet.name,
                                      style: PettoTextStyles.heading(
                                        PettoColors.ink0,
                                        size: 16,
                                      ),
                                    ),
                                    if (vet.available)
                                      const PettoPill(
                                        label: 'Online',
                                        background: PettoColors.sagePale,
                                        foreground: PettoColors.sage,
                                        borderColor: PettoColors.sageBorder,
                                        icon: Icons.circle,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${vet.specialty} · ${vet.experience}',
                                  style: PettoTextStyles.body(
                                    PettoColors.ink2,
                                    size: 12,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  vet.clinic,
                                  style: PettoTextStyles.body(
                                    PettoColors.ink3,
                                    size: 11,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      color: PettoColors.amber,
                                      size: 12,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${vet.rating}',
                                      style: PettoTextStyles.body(
                                        PettoColors.amber,
                                        size: 12,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${vet.reviews} reviews',
                                      style: PettoTextStyles.body(
                                        PettoColors.ink3,
                                        size: 11,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      vet.priceLabel,
                                      style: PettoTextStyles.body(
                                        PettoColors.ink1,
                                        size: 12,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          PettoButton(
                            label: vet.available ? 'Consult' : 'Offline',
                            onPressed: vet.available
                                ? () => _openConsultDialog(vet)
                                : null,
                            compact: true,
                            color: vet.available
                                ? PettoColors.amber
                                : PettoColors.cream1,
                            foregroundColor: vet.available
                                ? PettoColors.white
                                : PettoColors.ink3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              if (_vetTab == PettoVetTab.share) ...[
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: PettoColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: PettoColors.cream2, width: 1.4),
                    boxShadow: const [
                      BoxShadow(
                        color: PettoColors.shadow,
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          PetAvatar(pet: pet, size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Sharing ${pet.name}'s AI-Assessed Data",
                              style: PettoTextStyles.heading(
                                PettoColors.ink0,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Send ${pet.name}\'s historical records, current vitals, and AI-based preliminary assessment to support veterinary consultation.',
                        style: PettoTextStyles.body(
                          PettoColors.ink2,
                          size: 13,
                          height: 1.7,
                        ),
                      ),
                      if (assessment != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: assessmentRiskSurface(assessment.risk),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: assessmentRiskColor(assessment.risk),
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            '${assessmentRiskLabel(assessment.risk)} detected. ${assessment.observation}',
                            style: PettoTextStyles.body(
                              assessmentRiskColor(assessment.risk),
                              size: 12,
                              weight: FontWeight.w700,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      ...shareRows.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Icon(entry.icon, size: 14, color: entry.color),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry.label,
                                  style: PettoTextStyles.body(
                                    PettoColors.ink2,
                                    size: 13,
                                  ),
                                ),
                              ),
                              PettoPill(
                                label: entry.value,
                                background: entry.color.withOpacity(.10),
                                foreground: entry.color,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      PettoButton(
                        label: "Share ${pet.name}'s Records",
                        onPressed: _shareAssessmentToVet,
                        fullWidth: true,
                        color: PettoColors.terra,
                        icon: Icons.share_rounded,
                      ),
                    ],
                  ),
                ),
              ],
              if (_vetTab == PettoVetTab.appointments) ...[
                Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: PettoColors.sagePale,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: PettoColors.sageBorder,
                      width: 1.4,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.event_rounded,
                        color: PettoColors.sage,
                        size: 44,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Schedule a Visit',
                        style: PettoTextStyles.heading(
                          PettoColors.sage,
                          size: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Book appointments in Calendar to keep every vet visit organised.',
                        textAlign: TextAlign.center,
                        style: PettoTextStyles.body(
                          PettoColors.sage,
                          size: 13,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 22),
                      PettoButton(
                        label: 'Open Calendar',
                        onPressed: () =>
                            setState(() => _tab = PettoAppTab.calendar),
                        fullWidth: true,
                        color: PettoColors.sage,
                        icon: Icons.event_rounded,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
