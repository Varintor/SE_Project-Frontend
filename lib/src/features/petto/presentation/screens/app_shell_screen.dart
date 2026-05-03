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
  final ScrollController _chatScrollController = ScrollController();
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollChatToLatest());
  }

  @override
  void dispose() {
    _chatController.dispose();
    _chatScrollController.dispose();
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
          timeLabel: _nowTimeLabel(),
        ),
      ];
    });
    _scrollChatToLatest();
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

  void _scrollChatToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_chatScrollController.hasClients) {
        return;
      }
      _chatScrollController.animateTo(
        _chatScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  String _formatTimeOfDay(DateTime value) {
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final suffix = value.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  String _nowTimeLabel() => _formatTimeOfDay(DateTime.now());

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _chatController.text).trim();
    if (text.isEmpty || _sending) {
      return;
    }

    setState(() {
      _messages = [
        ..._messages,
        ChatMessage(
          role: ChatRole.user,
          text: text,
          timeLabel: _nowTimeLabel(),
        ),
      ];
      _chatController.clear();
      _sending = true;
    });
    _scrollChatToLatest();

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
          timeLabel: _nowTimeLabel(),
        ),
      ];
      _sending = false;
    });
    _scrollChatToLatest();
  }

  void _openVetChatSheet(VetProfile vet) {
    final assessment = _selectedAssessment;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FractionallySizedBox(
          heightFactor: .965,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: _VetConsultSheet(
              vet: vet,
              pet: _selectedPet,
              assessment: assessment,
              onShareAssessment: assessment == null
                  ? null
                  : () => _saveAssessment(
                      assessment.copyWith(sharedWithVet: true),
                    ),
            ),
          ),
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
                  separatorBuilder: (context, _) => const SizedBox(width: 14),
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
                              color: mission.color.withValues(alpha: .12),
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
                                    color: activity.color.withValues(
                                      alpha: .12,
                                    ),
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
                        color: PettoColors.sage.withValues(alpha: .14),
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
                                    color: alert.color.withValues(alpha: .12),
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
                                        color: alert.color.withValues(
                                          alpha: .36,
                                        ),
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
    final hasPhoto = _selectedImageLabel != 'No photo selected yet';
    final accent = assessment == null
        ? PettoColors.rose
        : assessmentRiskColor(assessment.risk);

    void primePrompt(String prompt) {
      _chatController.text = prompt;
      _chatController.selection = TextSelection.collapsed(
        offset: _chatController.text.length,
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(horizontalInset, 12, horizontalInset, 0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Align(
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: _pets
                          .asMap()
                          .entries
                          .map(
                            (entry) => Padding(
                              padding: EdgeInsets.only(
                                right: entry.key == _pets.length - 1 ? 0 : 8,
                              ),
                              child: PetSelectorChip(
                                pet: entry.value,
                                selected: entry.value.id == _selectedPetId,
                                onTap: () => setState(
                                  () => _selectedPetId = entry.value.id,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(horizontalInset, 16, horizontalInset, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PettoReveal(
                delay: const Duration(milliseconds: 80),
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        PettoColors.cream1,
                        PettoColors.white,
                        accent.withValues(alpha: .03),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(34),
                    border: Border.all(
                      color: PettoColors.cream3.withValues(alpha: .45),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: PettoColors.ink0.withValues(alpha: .05),
                        blurRadius: 26,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -14,
                        right: -10,
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: .10),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -22,
                        left: -12,
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: PettoColors.amberPale.withValues(alpha: .72),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: PettoColors.white.withValues(
                                      alpha: .86,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: PettoColors.cream3.withValues(
                                        alpha: .42,
                                      ),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const _StatusPulseDot(
                                        color: PettoColors.sage,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'AI CARE',
                                        style: PettoTextStyles.label(
                                          PettoColors.ink2,
                                          size: 10,
                                          spacing: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: assessment == null
                                        ? PettoColors.rosePale.withValues(
                                            alpha: .72,
                                          )
                                        : assessmentRiskSurface(
                                            assessment.risk,
                                          ).withValues(alpha: .82),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: accent.withValues(alpha: .18),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    assessment == null
                                        ? 'Soft check-in'
                                        : assessmentRiskLabel(assessment.risk),
                                    style: PettoTextStyles.body(
                                      accent,
                                      size: 11,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'A calmer care space for ${pet.name}',
                              style: PettoTextStyles.display(
                                PettoColors.ink0,
                                size: compact ? 27 : 31,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Photo check-ins, gentle guidance, and follow-up chat in one flow.',
                              style: PettoTextStyles.body(
                                PettoColors.ink2,
                                size: 13,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                PettoBob(
                                  offset: 10,
                                  duration: const Duration(milliseconds: 700),
                                  child: Container(
                                    width: compact ? 72 : 82,
                                    height: compact ? 76 : 86,
                                    decoration: BoxDecoration(
                                      color: PettoColors.white.withValues(
                                        alpha: .9,
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: [
                                        BoxShadow(
                                          color: PettoColors.ink0.withValues(
                                            alpha: .05,
                                          ),
                                          blurRadius: 18,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: PetAvatar(pet: pet, size: 54),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _AiStatBadge(
                                        label: 'Heart',
                                        value: '${pet.heartRate}',
                                        suffix: 'bpm',
                                        color: PettoColors.terra,
                                        background: PettoColors.white,
                                        borderColor: PettoColors.cream2,
                                      ),
                                      _AiStatBadge(
                                        label: 'Temp',
                                        value: pet.temperature.toStringAsFixed(
                                          1,
                                        ),
                                        suffix: '°C',
                                        color: PettoColors.amber,
                                        background: PettoColors.white,
                                        borderColor: PettoColors.cream2,
                                      ),
                                      _AiStatBadge(
                                        label: 'Mood',
                                        value: pet.status == PetStatus.healthy
                                            ? 'Bright'
                                            : 'Care',
                                        color: accent,
                                        background: PettoColors.white,
                                        borderColor: PettoColors.cream2,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PettoReveal(
                delay: const Duration(milliseconds: 150),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [PettoColors.white, PettoColors.cream0],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: PettoColors.cream3.withValues(alpha: .44),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: PettoColors.ink0.withValues(alpha: .045),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: PettoColors.amberPale.withValues(
                                alpha: .9,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: PettoColors.amber,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Care chat',
                                  style: PettoTextStyles.heading(
                                    PettoColors.ink0,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Check in, scan, and chat in one soft flow.',
                                  style: PettoTextStyles.body(
                                    PettoColors.ink2,
                                    size: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _sending
                                  ? PettoColors.amberPale.withValues(alpha: .82)
                                  : PettoColors.sagePale.withValues(alpha: .82),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: _sending
                                    ? PettoColors.amberLight.withValues(
                                        alpha: .28,
                                      )
                                    : PettoColors.sageBorder.withValues(
                                        alpha: .4,
                                      ),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _StatusPulseDot(
                                  color: _sending
                                      ? PettoColors.amber
                                      : PettoColors.sage,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _sending ? 'Thinking' : 'Ready',
                                  style: PettoTextStyles.body(
                                    _sending
                                        ? PettoColors.amber
                                        : PettoColors.sage,
                                    size: 11,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _AiHeroBanner(pet: pet, assessment: assessment),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: hasPhoto
                                ? [
                                    PettoColors.sagePale.withValues(alpha: .82),
                                    PettoColors.white,
                                  ]
                                : [
                                    PettoColors.cream1.withValues(alpha: .96),
                                    PettoColors.white,
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: hasPhoto
                                ? PettoColors.sageBorder.withValues(alpha: .75)
                                : PettoColors.cream3.withValues(alpha: .48),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: Container(
                                    key: ValueKey(hasPhoto),
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: PettoColors.white.withValues(
                                        alpha: .94,
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                      boxShadow: [
                                        BoxShadow(
                                          color: PettoColors.ink0.withValues(
                                            alpha: .05,
                                          ),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: hasPhoto
                                        ? Center(
                                            child: PetAvatar(
                                              pet: pet,
                                              size: 36,
                                              showCameraBadge: true,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.photo_camera_back_rounded,
                                            color: PettoColors.amber,
                                            size: 24,
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              hasPhoto
                                                  ? 'Photo ready'
                                                  : 'Photo check-in',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: PettoTextStyles.body(
                                                PettoColors.ink0,
                                                size: 14,
                                                weight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            child: Container(
                                              key: ValueKey(hasPhoto),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: hasPhoto
                                                    ? PettoColors.sagePale
                                                    : PettoColors.white
                                                          .withValues(
                                                            alpha: .72,
                                                          ),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                border: Border.all(
                                                  color: hasPhoto
                                                      ? PettoColors.sageBorder
                                                            .withValues(
                                                              alpha: .72,
                                                            )
                                                      : PettoColors.cream3
                                                            .withValues(
                                                              alpha: .52,
                                                            ),
                                                ),
                                              ),
                                              child: Text(
                                                hasPhoto ? 'Ready' : 'Add',
                                                style: PettoTextStyles.body(
                                                  hasPhoto
                                                      ? PettoColors.sage
                                                      : PettoColors.ink2,
                                                  size: 11,
                                                  weight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        hasPhoto
                                            ? _selectedImageLabel
                                            : 'Add a photo, a short note, then ask PETTO.',
                                        style: PettoTextStyles.body(
                                          PettoColors.ink2,
                                          size: 12,
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _selectedImageLabel =
                                          'Camera capture for ${pet.name}';
                                    });
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: PettoColors.amber,
                                    side: const BorderSide(
                                      color: PettoColors.cream3,
                                      width: 1,
                                    ),
                                    backgroundColor: PettoColors.white
                                        .withValues(alpha: .92),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    textStyle: PettoTextStyles.body(
                                      PettoColors.amber,
                                      size: 12,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Take'),
                                ),
                                FilledButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _selectedImageLabel =
                                          'Gallery photo for ${pet.name}';
                                    });
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: PettoColors.sageLight,
                                    foregroundColor: PettoColors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    textStyle: PettoTextStyles.body(
                                      PettoColors.white,
                                      size: 12,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.photo_library_rounded,
                                    size: 16,
                                  ),
                                  label: Text(hasPhoto ? 'Change' : 'Select'),
                                ),
                                if (assessment != null)
                                  OutlinedButton.icon(
                                    onPressed: _shareAssessmentToVet,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: PettoColors.ink2,
                                      side: const BorderSide(
                                        color: PettoColors.cream3,
                                        width: 1,
                                      ),
                                      backgroundColor: PettoColors.white
                                          .withValues(alpha: .82),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      textStyle: PettoTextStyles.body(
                                        PettoColors.ink2,
                                        size: 12,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.forward_to_inbox_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Send'),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: PettoColors.cream0.withValues(
                                  alpha: .84,
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: PettoColors.cream3.withValues(
                                    alpha: .42,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: PettoColors.white.withValues(
                                        alpha: .72,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.edit_note_rounded,
                                      size: 18,
                                      color: PettoColors.ink3,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: _symptomController,
                                      minLines: 1,
                                      maxLines: 1,
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      style: PettoTextStyles.body(
                                        PettoColors.ink1,
                                        size: 13,
                                        weight: FontWeight.w600,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Quick notes for PETTO...',
                                        fillColor: Colors.transparent,
                                        hintStyle: PettoTextStyles.body(
                                          PettoColors.ink3,
                                          size: 12,
                                          weight: FontWeight.w600,
                                        ),
                                        isCollapsed: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              vertical: 10,
                                            ),
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    onPressed: () => _symptomController.clear(),
                                    splashRadius: 18,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (assessment == null)
                              PettoButton(
                                label: _analyzingAssessment
                                    ? 'Analyzing...'
                                    : 'Analyze',
                                onPressed: _analyzingAssessment
                                    ? null
                                    : _runAssessment,
                                icon: Icons.psychology_alt_rounded,
                                fullWidth: true,
                              )
                            else
                              Row(
                                children: [
                                  Expanded(
                                    child: PettoButton(
                                      label: _analyzingAssessment
                                          ? 'Analyzing...'
                                          : 'Analyze',
                                      onPressed: _analyzingAssessment
                                          ? null
                                          : _runAssessment,
                                      icon: Icons.psychology_alt_rounded,
                                      fullWidth: true,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      if (assessment != null) ...[
                        const SizedBox(height: 14),
                        _AiAssessmentPeekCard(assessment: assessment),
                      ],
                      const SizedBox(height: 14),
                      Container(
                        height: compact ? 338 : 362,
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                        decoration: BoxDecoration(
                          color: PettoColors.white.withValues(alpha: .64),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: PettoColors.cream3.withValues(alpha: .4),
                          ),
                        ),
                        child: Column(
                          children: [
                            Center(
                              child: Container(
                                width: 52,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: PettoColors.cream2,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Expanded(
                              child: ListView.separated(
                                controller: _chatScrollController,
                                physics: const BouncingScrollPhysics(),
                                itemBuilder: (context, index) {
                                  if (_sending && index == _messages.length) {
                                    return const _AiTypingBubble();
                                  }
                                  return _AiChatBubble(
                                    message: _messages[index],
                                  );
                                },
                                separatorBuilder: (context, _) =>
                                    const SizedBox(height: 12),
                                itemCount:
                                    _messages.length + (_sending ? 1 : 0),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (!_sending)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _AiSuggestionPill(
                              label: 'Heart',
                              emoji: '💓',
                              onTap: () => primePrompt('Heart rate ok?'),
                            ),
                            _AiSuggestionPill(
                              label: 'Food',
                              emoji: '🍽️',
                              onTap: () => primePrompt('Diet tips'),
                            ),
                            _AiSuggestionPill(
                              label: 'Vet',
                              emoji: '🩺',
                              onTap: () => primePrompt('Vet needed?'),
                            ),
                            _AiSuggestionPill(
                              label: 'Summary',
                              emoji: '✨',
                              onTap: () => primePrompt('Quick summary'),
                            ),
                          ],
                        ),
                      if (!_sending) const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: PettoColors.white.withValues(alpha: .88),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: _sending
                                ? PettoColors.amberLight.withValues(alpha: .6)
                                : PettoColors.cream3.withValues(alpha: .42),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: PettoColors.amberPale,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.auto_awesome_rounded,
                                size: 18,
                                color: PettoColors.amber,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _chatController,
                                onSubmitted: (_) => _sendMessage(),
                                minLines: 1,
                                maxLines: 3,
                                textInputAction: TextInputAction.send,
                                decoration: const InputDecoration(
                                  hintText: 'Ask PETTO...',
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 0,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOut,
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: _sending
                                      ? [PettoColors.cream2, PettoColors.cream1]
                                      : [
                                          PettoColors.amber,
                                          PettoColors.amberLight,
                                        ],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: _sending
                                    ? null
                                    : [
                                        BoxShadow(
                                          color: PettoColors.amber.withValues(
                                            alpha: .24,
                                          ),
                                          blurRadius: 12,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                              ),
                              child: IconButton(
                                onPressed: _sending ? null : _sendMessage,
                                icon: _sending
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.1,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                PettoColors.ink3,
                                              ),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.send_rounded,
                                        color: PettoColors.white,
                                      ),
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
                                ? () => _openVetChatSheet(vet)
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
                                background: entry.color.withValues(alpha: .10),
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

class _AiHeroBanner extends StatelessWidget {
  const _AiHeroBanner({required this.pet, this.assessment});

  final PetProfile pet;
  final AiAssessment? assessment;

  @override
  Widget build(BuildContext context) {
    final accent = assessment == null
        ? PettoColors.rose
        : assessmentRiskColor(assessment!.risk);
    final moodLabel = switch (assessment?.risk) {
      AssessmentRisk.high => 'Watch closely',
      AssessmentRisk.moderate => 'Gentle care',
      _ => pet.status == PetStatus.healthy ? 'Bright mood' : 'Check-in',
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PettoColors.cream1,
            PettoColors.white,
            accent.withValues(alpha: .03),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: PettoColors.cream3.withValues(alpha: .4),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: PettoColors.white.withValues(alpha: .92),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: PettoColors.ink0.withValues(alpha: .04),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(child: PetAvatar(pet: pet, size: 34)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${pet.name} context',
                  style: PettoTextStyles.heading(PettoColors.ink0, size: 17),
                ),
                const SizedBox(height: 3),
                Text(
                  assessment == null
                      ? 'Ask anything about today\'s care.'
                      : assessment!.recommendation,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PettoTextStyles.body(
                    PettoColors.ink2,
                    size: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: assessment == null
                  ? PettoColors.rosePale.withValues(alpha: .72)
                  : assessmentRiskSurface(
                      assessment!.risk,
                    ).withValues(alpha: .82),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mood',
                  style: PettoTextStyles.body(
                    PettoColors.ink3,
                    size: 9,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  moodLabel,
                  style: PettoTextStyles.body(
                    accent,
                    size: 11,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AiAssessmentPeekCard extends StatelessWidget {
  const _AiAssessmentPeekCard({required this.assessment});

  final AiAssessment assessment;

  @override
  Widget build(BuildContext context) {
    final accent = assessmentRiskColor(assessment.risk);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            assessmentRiskSurface(assessment.risk).withValues(alpha: .84),
            PettoColors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: .16)),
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
                  color: PettoColors.white.withValues(alpha: .92),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: PettoColors.ink0.withValues(alpha: .04),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(Icons.favorite_rounded, size: 18, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Latest read',
                      style: PettoTextStyles.body(
                        PettoColors.ink3,
                        size: 10,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      assessmentRiskLabel(assessment.risk),
                      style: PettoTextStyles.heading(accent, size: 18),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: PettoColors.white.withValues(alpha: .86),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  assessment.sharedWithVet ? 'Shared' : 'Private',
                  style: PettoTextStyles.body(
                    assessment.sharedWithVet
                        ? PettoColors.sage
                        : PettoColors.ink2,
                    size: 11,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            assessment.observation,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: PettoTextStyles.body(
              PettoColors.ink1,
              size: 13,
              weight: FontWeight.w600,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _AiMetaChip(
                icon: Icons.schedule_rounded,
                label: formatRelativeDay(assessment.analyzedAt),
              ),
              _AiMetaChip(
                icon: Icons.photo_outlined,
                label: assessment.imageLabel,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AiStatBadge extends StatelessWidget {
  const _AiStatBadge({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
    required this.borderColor,
    this.suffix,
  });

  final String label;
  final String value;
  final Color color;
  final Color background;
  final Color borderColor;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final icon = switch (label) {
      'Heart' => Icons.favorite_rounded,
      'Temp' => Icons.thermostat_rounded,
      'Mood' => Icons.wb_twilight_rounded,
      _ => Icons.auto_awesome_rounded,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            background.withValues(alpha: .98),
            Color.lerp(background, color, .06)?.withValues(alpha: .94) ??
                background.withValues(alpha: .94),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor.withValues(alpha: .58), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(icon, size: 11, color: color),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: PettoTextStyles.body(
                  PettoColors.ink2,
                  size: 9,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            suffix == null ? value : '$value ${suffix!}',
            style: PettoTextStyles.body(
              color,
              size: 13,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiMetaChip extends StatelessWidget {
  const _AiMetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: PettoColors.white.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: PettoColors.cream3.withValues(alpha: .52),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: PettoColors.ink3),
          const SizedBox(width: 7),
          Text(
            label,
            style: PettoTextStyles.body(
              PettoColors.ink1,
              size: 11,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiSuggestionPill extends StatelessWidget {
  const _AiSuggestionPill({
    required this.label,
    required this.emoji,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                PettoColors.white.withValues(alpha: .94),
                PettoColors.cream1.withValues(alpha: .86),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: PettoColors.cream3.withValues(alpha: .56),
              width: 1,
            ),
          ),
          child: Text(
            '$emoji  $label',
            style: PettoTextStyles.body(
              PettoColors.ink2,
              size: 12,
              weight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _AiChatBubble extends StatelessWidget {
  const _AiChatBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final user = message.role == ChatRole.user;

    return Row(
      mainAxisAlignment: user ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!user) ...[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  PettoColors.amberLight,
                  PettoColors.amberLight.withValues(alpha: .76),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: PettoColors.amber.withValues(alpha: .14),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.pets_rounded,
              color: PettoColors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: user
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  gradient: user
                      ? LinearGradient(
                          colors: [
                            PettoColors.amberLight,
                            PettoColors.amber.withValues(alpha: .88),
                          ],
                        )
                      : null,
                  color: user ? null : PettoColors.white.withValues(alpha: .9),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(user ? 20 : 4),
                    bottomRight: Radius.circular(user ? 4 : 20),
                  ),
                  border: user
                      ? null
                      : Border.all(
                          color: PettoColors.cream3.withValues(alpha: .36),
                          width: 1,
                        ),
                  boxShadow: [
                    BoxShadow(
                      color: user
                          ? PettoColors.amber.withValues(alpha: .16)
                          : PettoColors.ink0.withValues(alpha: .04),
                      blurRadius: user ? 16 : 10,
                      offset: Offset(0, user ? 6 : 4),
                    ),
                  ],
                ),
                child: Text(
                  message.text,
                  style: PettoTextStyles.body(
                    user ? PettoColors.white : PettoColors.ink0,
                    size: 14,
                    height: 1.7,
                  ),
                ),
              ),
              if (user && message.timeLabel != null) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    message.timeLabel!,
                    style: PettoTextStyles.body(
                      PettoColors.ink3,
                      size: 11,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (user) ...[
          const SizedBox(width: 10),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: PettoColors.cream1.withValues(alpha: .74),
              shape: BoxShape.circle,
              border: Border.all(
                color: PettoColors.cream3.withValues(alpha: .36),
                width: 1.4,
              ),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: PettoColors.ink2,
              size: 18,
            ),
          ),
        ],
      ],
    );
  }
}

class _AiTypingBubble extends StatelessWidget {
  const _AiTypingBubble();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                PettoColors.amberLight,
                PettoColors.amberLight.withValues(alpha: .76),
              ],
            ),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.pets_rounded,
            color: PettoColors.white,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: PettoColors.white.withValues(alpha: .9),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(20),
            ),
            border: Border.all(
              color: PettoColors.cream3.withValues(alpha: .36),
              width: 1,
            ),
          ),
          child: const _TypingDots(color: PettoColors.amber),
        ),
      ],
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots({required this.color});

  final Color color;

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final t = ((_controller.value + (index * .18)) % 1);
            final scale = 0.78 + ((1 - ((t - .5).abs() * 2)) * .32);
            return Padding(
              padding: EdgeInsets.only(right: index == 2 ? 0 : 5),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: .42 + (scale * .35)),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _StatusPulseDot extends StatefulWidget {
  const _StatusPulseDot({required this.color});

  final Color color;

  @override
  State<_StatusPulseDot> createState() => _StatusPulseDotState();
}

class _StatusPulseDotState extends State<_StatusPulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1 + (_controller.value * .18);
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: .22),
                  blurRadius: 10,
                  spreadRadius: 1.5,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VetChatMessage {
  const _VetChatMessage({
    required this.role,
    required this.text,
    required this.timeLabel,
    this.read = false,
    this.attachmentTitle,
    this.attachmentDescription,
  });

  final String role;
  final String text;
  final String timeLabel;
  final bool read;
  final String? attachmentTitle;
  final String? attachmentDescription;

  bool get isUser => role == 'user';
}

class _VetDoctorAvatar extends StatelessWidget {
  const _VetDoctorAvatar({required this.vet, this.size = 48});

  final VetProfile vet;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = vet.name
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0])
        .join()
        .toUpperCase();
    final gradients = <List<Color>>[
      const [PettoColors.amber, PettoColors.amberLight],
      const [PettoColors.sage, PettoColors.sageLight],
      const [PettoColors.dusk, Color(0xFF7E6AA9)],
      const [PettoColors.terra, PettoColors.terraLight],
    ];
    final colors = gradients[vet.id % gradients.length];

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                color: PettoColors.shadow,
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            initials,
            style: PettoTextStyles.heading(PettoColors.white, size: size * .34),
          ),
        ),
        if (vet.available)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * .26,
              height: size * .26,
              decoration: BoxDecoration(
                color: PettoColors.sage,
                shape: BoxShape.circle,
                border: Border.all(color: PettoColors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _VetConsultSheet extends StatefulWidget {
  const _VetConsultSheet({
    required this.vet,
    required this.pet,
    required this.assessment,
    required this.onShareAssessment,
  });

  final VetProfile vet;
  final PetProfile pet;
  final AiAssessment? assessment;
  final VoidCallback? onShareAssessment;

  @override
  State<_VetConsultSheet> createState() => _VetConsultSheetState();
}

class _VetConsultSheetState extends State<_VetConsultSheet> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final List<_VetChatMessage> _messages;
  bool _typing = false;
  bool _shareOpen = false;
  late bool _shared;

  @override
  void initState() {
    super.initState();
    _shared = widget.assessment?.sharedWithVet ?? false;
    _messages = [
      _VetChatMessage(
        role: 'vet',
        text:
            'Hi, I checked ${widget.pet.name}\'s latest update. What feels off today?',
        timeLabel: '10:02 AM',
      ),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToLatest());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String get _vetShortName {
    final parts = widget.vet.name.split(' ').where((part) => part.isNotEmpty);
    return parts.length > 1 ? parts.elementAt(1) : widget.vet.name;
  }

  String _timeLabel() {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final suffix = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _typing) {
      return;
    }

    setState(() {
      _messages.add(
        _VetChatMessage(
          role: 'user',
          text: text,
          timeLabel: _timeLabel(),
          read: true,
        ),
      );
      _controller.clear();
      _typing = true;
    });
    _scrollToLatest();

    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) {
      return;
    }

    final replies = <String>[
      'Thanks. Keep an eye on appetite, breathing, and energy today.',
      'Not urgent from the vitals alone, but keep tracking and book a check-up if it repeats.',
      'That helps. Send updates if anything changes.',
    ];

    setState(() {
      _typing = false;
      _messages.add(
        _VetChatMessage(
          role: 'vet',
          text: replies[_messages.length % replies.length],
          timeLabel: _timeLabel(),
        ),
      );
    });
    _scrollToLatest();
  }

  Future<void> _shareRecords() async {
    if (_shared) {
      return;
    }
    widget.onShareAssessment?.call();
    setState(() {
      _shared = true;
      _shareOpen = false;
      _messages.add(
        _VetChatMessage(
          role: 'user',
          text: 'Sharing ${widget.pet.name}\'s records.',
          timeLabel: _timeLabel(),
          read: true,
          attachmentTitle: '${widget.pet.name}\'s Health Summary',
          attachmentDescription:
              'HR ${widget.pet.heartRate} bpm · ${widget.pet.temperature.toStringAsFixed(1)}°C · ${widget.pet.weight.toStringAsFixed(1)} kg',
        ),
      );
    });
    _scrollToLatest();

    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) {
      return;
    }

    setState(() {
      _messages.add(
        _VetChatMessage(
          role: 'vet',
          text: 'Received. This helps a lot.',
          timeLabel: _timeLabel(),
        ),
      );
    });
    _scrollToLatest();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PettoColors.cream0,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              decoration: BoxDecoration(
                color: PettoColors.white,
                border: Border(bottom: BorderSide(color: PettoColors.cream2)),
              ),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      width: 54,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: PettoColors.cream3,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: PettoColors.cream1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _VetDoctorAvatar(vet: widget.vet, size: 46),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.vet.name,
                              style: PettoTextStyles.heading(
                                PettoColors.ink0,
                                size: 17,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (widget.vet.available)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const _StatusPulseDot(
                                        color: PettoColors.sage,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Online now',
                                        style: PettoTextStyles.body(
                                          PettoColors.sage,
                                          size: 11,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                Text(
                                  widget.vet.specialty,
                                  style: PettoTextStyles.body(
                                    PettoColors.ink3,
                                    size: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: PettoColors.cream1,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: PettoColors.cream2, width: 1),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: PettoColors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.favorite_rounded,
                                size: 16,
                                color: PettoColors.terra,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.pet.name,
                                    style: PettoTextStyles.body(
                                      PettoColors.ink0,
                                      size: 12,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'HR ${widget.pet.heartRate} bpm · ${widget.pet.temperature.toStringAsFixed(1)}°C · ${widget.pet.weight.toStringAsFixed(1)} kg',
                                    style: PettoTextStyles.body(
                                      PettoColors.ink2,
                                      size: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!_shared)
                              InkWell(
                                onTap: () =>
                                    setState(() => _shareOpen = !_shareOpen),
                                borderRadius: BorderRadius.circular(18),
                                child: Ink(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: PettoColors.amber,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Text(
                                    'Share',
                                    style: PettoTextStyles.body(
                                      PettoColors.white,
                                      size: 11,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: PettoColors.sage,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Shared',
                                    style: PettoTextStyles.body(
                                      PettoColors.sage,
                                      size: 11,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        if (_shareOpen && !_shared) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: PettoColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: PettoColors.cream2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Share with Dr. $_vetShortName',
                                  style: PettoTextStyles.body(
                                    PettoColors.ink0,
                                    size: 12,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _ShareRow(
                                  label: 'Heart Rate',
                                  value: '${widget.pet.heartRate} bpm',
                                  color: PettoColors.terra,
                                ),
                                _ShareRow(
                                  label: 'Temperature',
                                  value:
                                      '${widget.pet.temperature.toStringAsFixed(1)}°C',
                                  color: PettoColors.amber,
                                ),
                                _ShareRow(
                                  label: 'Weight',
                                  value:
                                      '${widget.pet.weight.toStringAsFixed(1)} kg',
                                  color: PettoColors.sage,
                                ),
                                _ShareRow(
                                  label: '7-day history',
                                  value: 'Included',
                                  color: PettoColors.dusk,
                                ),
                                if (widget.assessment != null)
                                  _ShareRow(
                                    label: 'AI assessment',
                                    value: assessmentRiskLabel(
                                      widget.assessment!.risk,
                                    ),
                                    color: assessmentRiskColor(
                                      widget.assessment!.risk,
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                PettoButton(
                                  label: "Share ${widget.pet.name}'s Records",
                                  onPressed: _shareRecords,
                                  fullWidth: true,
                                  compact: true,
                                  icon: Icons.share_rounded,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(height: 1, color: PettoColors.cream2),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: PettoColors.cream1,
                            shape: BoxShape.circle,
                            border: Border.all(color: PettoColors.cream2),
                          ),
                          child: const Icon(
                            Icons.favorite_rounded,
                            size: 14,
                            color: PettoColors.rose,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(height: 1, color: PettoColors.cream2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ..._messages.asMap().entries.map(
                    (entry) => Padding(
                      padding: EdgeInsets.only(
                        bottom: entry.key == _messages.length - 1 ? 0 : 12,
                      ),
                      child: _VetMessageBubble(
                        message: entry.value,
                        vet: widget.vet,
                        showVetName: entry.key == 0 && !entry.value.isUser,
                      ),
                    ),
                  ),
                  if (_typing) ...[
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _VetDoctorAvatar(vet: widget.vet, size: 34),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: PettoColors.white,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(20),
                              topRight: Radius.circular(20),
                              bottomLeft: Radius.circular(4),
                              bottomRight: Radius.circular(20),
                            ),
                            border: Border.all(
                              color: PettoColors.cream2,
                              width: 1.2,
                            ),
                          ),
                          child: const _TypingDots(color: PettoColors.dusk),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: PettoColors.white,
                border: Border(top: BorderSide(color: PettoColors.cream2)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: PettoColors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: _typing
                            ? PettoColors.duskBorder
                            : PettoColors.cream2,
                        width: 1.3,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            minLines: 1,
                            maxLines: 3,
                            onSubmitted: (_) => _sendMessage(),
                            decoration: InputDecoration(
                              hintText: 'Message Dr. $_vetShortName...',
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _typing
                                  ? [PettoColors.cream2, PettoColors.cream1]
                                  : const [PettoColors.dusk, Color(0xFF7060A0)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: _typing ? null : _sendMessage,
                            icon: _typing
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        PettoColors.ink3,
                                      ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.send_rounded,
                                    color: PettoColors.white,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Usually replies in ~30 min',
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
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: PettoTextStyles.body(PettoColors.ink2, size: 12),
            ),
          ),
          Text(
            value,
            style: PettoTextStyles.body(
              color,
              size: 12,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _VetMessageBubble extends StatelessWidget {
  const _VetMessageBubble({
    required this.message,
    required this.vet,
    required this.showVetName,
  });

  final _VetChatMessage message;
  final VetProfile vet;
  final bool showVetName;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: message.isUser
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!message.isUser) ...[
          _VetDoctorAvatar(vet: vet, size: 34),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: message.isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (showVetName) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    vet.name.split(' ').take(2).join(' '),
                    style: PettoTextStyles.body(
                      PettoColors.ink3,
                      size: 11,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  gradient: message.isUser
                      ? const LinearGradient(
                          colors: [PettoColors.dusk, Color(0xFF7060A0)],
                        )
                      : null,
                  color: message.isUser ? null : PettoColors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(message.isUser ? 20 : 4),
                    bottomRight: Radius.circular(message.isUser ? 4 : 20),
                  ),
                  border: message.isUser
                      ? null
                      : Border.all(color: PettoColors.cream2, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: message.isUser
                          ? PettoColors.dusk.withValues(alpha: .24)
                          : PettoColors.shadow,
                      blurRadius: message.isUser ? 18 : 8,
                      offset: Offset(0, message.isUser ? 6 : 2),
                    ),
                  ],
                ),
                child: Text(
                  message.text,
                  style: PettoTextStyles.body(
                    message.isUser ? PettoColors.white : PettoColors.ink0,
                    size: 14,
                    height: 1.7,
                  ),
                ),
              ),
              if (message.attachmentTitle != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PettoColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: PettoColors.cream2, width: 1.1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: PettoColors.terraPale,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 18,
                          color: PettoColors.terra,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message.attachmentTitle!,
                              style: PettoTextStyles.body(
                                PettoColors.ink0,
                                size: 12,
                                weight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              message.attachmentDescription ?? '',
                              style: PettoTextStyles.body(
                                PettoColors.ink3,
                                size: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (message.isUser) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message.timeLabel,
                      style: PettoTextStyles.body(
                        PettoColors.ink3,
                        size: 11,
                        weight: FontWeight.w600,
                      ),
                    ),
                    if (message.read) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: PettoColors.sage,
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
        if (message.isUser) ...[
          const SizedBox(width: 10),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: PettoColors.cream1,
              shape: BoxShape.circle,
              border: Border.all(color: PettoColors.cream2, width: 1.8),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 17,
              color: PettoColors.ink2,
            ),
          ),
        ],
      ],
    );
  }
}
