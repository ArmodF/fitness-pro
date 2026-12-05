
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color bgColor = Color(0xFF101114);
const Color cardColor = Color(0xFF22252A);
const Color accentColor = Color(0xFFB7F36B);

void main() {
  runApp(const FitnessProApp());
}

class FitnessProApp extends StatelessWidget {
  const FitnessProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgColor,
        colorScheme: const ColorScheme.dark(
          primary: accentColor,
          surface: cardColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bgColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// ============================================================
// STARTSEITE
// ============================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> plans = [];
  List<Map<String, dynamic>> history = [];
  Map<String, dynamic>? activeWorkout;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final plansJson = prefs.getString('fitness_plans');
    final historyJson = prefs.getString('fitness_history');
    final activeJson = prefs.getString('fitness_active_workout');

    if (!mounted) return;

    setState(() {
      if (plansJson != null) {
        plans = (jsonDecode(plansJson) as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      if (historyJson != null) {
        history = (jsonDecode(historyJson) as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      if (activeJson != null) {
        activeWorkout =
            Map<String, dynamic>.from(jsonDecode(activeJson));
      }

      loading = false;
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('fitness_plans', jsonEncode(plans));
    await prefs.setString('fitness_history', jsonEncode(history));

    if (activeWorkout != null) {
      await prefs.setString(
        'fitness_active_workout',
        jsonEncode(activeWorkout),
      );
    } else {
      await prefs.remove('fitness_active_workout');
    }
  }

  Future<void> saveDraft(Map<String, dynamic> workout) async {
    activeWorkout = Map<String, dynamic>.from(workout);
    await saveData();
  }

  Future<void> addPlan() async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('Neuen Trainingsplan erstellen'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Name, z.B. Push Day',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context, controller.text.trim());
            },
            child: const Text('Erstellen'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (name == null || name.isEmpty) return;

    setState(() {
      plans.add({
        'name': name,
        'exercises': <String>[],
      });
    });

    await saveData();
  }

  Future<void> addExercise(int planIndex) async {
    final controller = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('Übung hinzufügen'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'z.B. Bankdrücken',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context, controller.text.trim());
            },
            child: const Text('Hinzufügen'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (name == null || name.isEmpty) return;

    setState(() {
      plans[planIndex]['exercises'].add(name);
    });

    await saveData();
  }

  Future<void> deletePlan(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('Trainingsplan löschen?'),
        content: const Text(
          'Der Trainingsplan wird entfernt. Bereits gespeicherte '
          'Trainingseinheiten in der Historie bleiben erhalten.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      plans.removeAt(index);
    });

    await saveData();
  }

  Future<void> startWorkout(Map<String, dynamic> plan) async {
    if (activeWorkout != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Du hast noch ein pausiertes Training. '
            'Setze dieses zuerst fort.',
          ),
        ),
      );
      return;
    }

    final exercises = List<String>.from(plan['exercises'] ?? []);

    if (exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Füge zuerst Übungen hinzu.')),
      );
      return;
    }

    final draft = {
      'date': DateTime.now().toIso8601String(),
      'planName': plan['name'],
      'exercises': exercises.map((name) {
        return {
          'name': name,
          'sets': List.generate(3, (_) {
            return {
              'weight': '',
              'reps': '',
              'completed': false,
            };
          }),
        };
      }).toList(),
    };

    await saveDraft(draft);

    if (!mounted) return;

    await openWorkout(draft);
  }

  Future<void> resumeWorkout() async {
    if (activeWorkout == null) return;
    await openWorkout(activeWorkout!);
  }

  Future<void> openWorkout(Map<String, dynamic> workout) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutScreen(
          initialWorkout: workout,
          previousHistory: history,
          onSave: (completedWorkout) async {
            setState(() {
              history.add(completedWorkout);
              activeWorkout = null;
            });
            await saveData();
          },
          onDraftChanged: saveDraft,
        ),
      ),
    );

    if (mounted) setState(() {});
  }

  Future<void> openHistory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HistoryScreen(
          history: history,
          onDelete: (index) async {
            setState(() {
              history.removeAt(index);
            });
            await saveData();
          },
        ),
      ),
    );

    if (mounted) setState(() {});
  }

  Future<void> openProgress() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProgressScreen(history: history),
      ),
    );

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FITNESS PRO',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Fortschritt',
            onPressed: openProgress,
            icon: const Icon(Icons.insights),
          ),
          IconButton(
            tooltip: 'Trainingshistorie',
            onPressed: openHistory,
            icon: const Icon(Icons.history),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Meine Trainingspläne',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${plans.length} Trainingspläne',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                  if (activeWorkout != null) ...[
                    const SizedBox(height: 18),
                    Card(
                      color: cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.pause_circle,
                                  color: accentColor,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'PAUSIERTES TRAINING',
                                  style: TextStyle(
                                    color: accentColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              activeWorkout!['planName'] ?? 'Training',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: resumeWorkout,
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Training fortsetzen'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Expanded(
                    child: plans.isEmpty
                        ? Center(
                            child: Text(
                              'Du hast noch keine Trainingspläne erstellt.',
                              style: TextStyle(color: Colors.grey[400]),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: plans.length,
                            itemBuilder: (context, index) {
                              final plan = plans[index];
                              final exercises =
                                  List<String>.from(plan['exercises'] ?? []);

                              return Card(
                                color: cardColor,
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ExpansionTile(
                                  title: Text(
                                    plan['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${exercises.length} Übungen',
                                  ),
                                  children: [
                                    if (exercises.isEmpty)
                                      const Padding(
                                        padding: EdgeInsets.all(12),
                                        child: Text('Noch keine Übungen'),
                                      ),
                                    ...exercises.map(
                                      (exercise) => ListTile(
                                        dense: true,
                                        leading: const Icon(
                                          Icons.fitness_center,
                                          color: accentColor,
                                        ),
                                        title: Text(exercise),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        children: [
                                          SizedBox(
                                            width: double.infinity,
                                            child: OutlinedButton.icon(
                                              onPressed: () =>
                                                  addExercise(index),
                                              icon: const Icon(Icons.add),
                                              label: const Text(
                                                'Übung hinzufügen',
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          SizedBox(
                                            width: double.infinity,
                                            child: FilledButton.icon(
                                              onPressed: activeWorkout == null
                                                  ? () => startWorkout(plan)
                                                  : null,
                                              icon: const Icon(
                                                Icons.play_arrow,
                                              ),
                                              label: const Text(
                                                'Training starten',
                                              ),
                                            ),
                                          ),
                                          TextButton.icon(
                                            onPressed: () =>
                                                deletePlan(index),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.redAccent,
                                            ),
                                            label: const Text(
                                              'Trainingsplan löschen',
                                              style: TextStyle(
                                                color: Colors.redAccent,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: addPlan,
                      icon: const Icon(Icons.add),
                      label: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text('Trainingsplan erstellen'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ============================================================
// TRAINING
// ============================================================

class WorkoutScreen extends StatefulWidget {
  final Map<String, dynamic> initialWorkout;
  final List<Map<String, dynamic>> previousHistory;
  final Future<void> Function(Map<String, dynamic>) onSave;
  final Future<void> Function(Map<String, dynamic>) onDraftChanged;

  const WorkoutScreen({
    super.key,
    required this.initialWorkout,
    required this.previousHistory,
    required this.onSave,
    required this.onDraftChanged,
  });

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late List<String> exerciseNames;
  late List<List<Map<String, dynamic>>> exerciseSets;
  late List<Map<String, dynamic>?> previousExercises;

  @override
  void initState() {
    super.initState();

    final savedExercises = List<Map<String, dynamic>>.from(
      widget.initialWorkout['exercises'] ?? [],
    );

    exerciseNames = savedExercises
        .map((exercise) => exercise['name'].toString())
        .toList();

    exerciseSets = savedExercises.map((exercise) {
      final sets = List<Map<String, dynamic>>.from(
        exercise['sets'] ?? [],
      );

      return sets.map((set) {
        return {
          'weight': set['weight']?.toString() ?? '',
          'reps': set['reps']?.toString() ?? '',
          'completed': set['completed'] == true,
        };
      }).toList();
    }).toList();

    previousExercises = exerciseNames
        .map((name) => findPreviousExercise(name))
        .toList();
  }

  Map<String, dynamic>? findPreviousExercise(String exerciseName) {
    for (final workout in widget.previousHistory.reversed) {
      if (workout['planName'] != widget.initialWorkout['planName']) {
        continue;
      }

      final exercises = List<Map<String, dynamic>>.from(
        workout['exercises'] ?? [],
      );

      for (final exercise in exercises) {
        if (exercise['name'] == exerciseName) {
          return exercise;
        }
      }
    }

    return null;
  }

  Map<String, dynamic> createWorkoutData() {
    return {
      'date': widget.initialWorkout['date'],
      'planName': widget.initialWorkout['planName'],
      'exercises': List.generate(exerciseNames.length, (i) {
        return {
          'name': exerciseNames[i],
          'sets': exerciseSets[i].map((set) {
            return {
              'weight': set['weight'],
              'reps': set['reps'],
              'completed': set['completed'] == true,
            };
          }).toList(),
        };
      }),
    };
  }

  Future<void> persistDraft() async {
    await widget.onDraftChanged(createWorkoutData());
  }

  Future<void> addSet(int exerciseIndex) async {
    setState(() {
      exerciseSets[exerciseIndex].add({
        'weight': '',
        'reps': '',
        'completed': false,
      });
    });

    await persistDraft();
  }

  Future<void> finishWorkout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('Training wirklich beenden?'),
        content: const Text(
          'Möchtest du das Training endgültig abschließen und '
          'in deiner Trainingshistorie speichern?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Weiter trainieren'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Endgültig beenden'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final workout = createWorkoutData();
    final savedExercises =
        List<Map<String, dynamic>>.from(workout['exercises']);

    for (final exercise in savedExercises) {
      final sets = List<Map<String, dynamic>>.from(
        exercise['sets'] ?? [],
      );

      for (final set in sets) {
        final weightText = set['weight']
            .toString()
            .trim()
            .replaceAll(',', '.');
        final repsText = set['reps'].toString().trim();

        final weight = double.tryParse(weightText);
        final reps = int.tryParse(repsText);

        if (weight == null || reps == null || reps <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Bitte trage für jeden Satz Gewicht und '
                'Wiederholungen ein.',
              ),
            ),
          );
          return;
        }

        set['weight'] = weight;
        set['reps'] = reps;
      }

      exercise['sets'] = sets;
    }

    workout['exercises'] = savedExercises;

    await widget.onSave(workout);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Training wurde endgültig gespeichert!'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialWorkout['planName'] ?? 'Training'),
        actions: [
          IconButton(
            tooltip: 'Training pausieren',
            onPressed: () async {
              await persistDraft();
              if (mounted) Navigator.pop(context);
            },
            icon: const Icon(Icons.pause),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'DEIN TRAINING',
            style: TextStyle(
              color: accentColor,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(exerciseNames.length, (exerciseIndex) {
            final exercise = exerciseNames[exerciseIndex];
            final previous = previousExercises[exerciseIndex];

            final previousSets = previous == null
                ? <Map<String, dynamic>>[]
                : List<Map<String, dynamic>>.from(
                    previous['sets'] ?? [],
                  );

            return Card(
              color: cardColor,
              margin: const EdgeInsets.only(bottom: 18),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (previousSets.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'LETZTES TRAINING',
                        style: TextStyle(
                          color: accentColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...List.generate(previousSets.length, (setIndex) {
                        final set = previousSets[setIndex];

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Text(
                            'Satz ${setIndex + 1}: '
                            '${set['weight']} kg × ${set['reps']} Wdh.',
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                        );
                      }),
                    ],
                    const SizedBox(height: 16),
                    const Text(
                      'HEUTE',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(
                      exerciseSets[exerciseIndex].length,
                      (setIndex) {
                        final set = exerciseSets[exerciseIndex][setIndex];

                        final oldSet = setIndex < previousSets.length
                            ? previousSets[setIndex]
                            : null;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 48,
                                child: Text(
                                  'Satz ${setIndex + 1}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              Expanded(
                                child: TextFormField(
                                  key: ValueKey(
                                    'weight-$exerciseIndex-$setIndex',
                                  ),
                                  initialValue: set['weight'].toString(),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: oldSet == null
                                        ? 'kg'
                                        : '${oldSet['weight']} kg',
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 12,
                                    ),
                                  ),
                                  onChanged: (value) {
                                    set['weight'] = value;
                                    persistDraft();
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  key: ValueKey(
                                    'reps-$exerciseIndex-$setIndex',
                                  ),
                                  initialValue: set['reps'].toString(),
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: oldSet == null
                                        ? 'Wdh.'
                                        : '${oldSet['reps']} Wdh.',
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 12,
                                    ),
                                  ),
                                  onChanged: (value) {
                                    set['reps'] = value;
                                    persistDraft();
                                  },
                                ),
                              ),
                              const SizedBox(width: 4),
                              Checkbox(
                                value: set['completed'] == true,
                                activeColor: accentColor,
                                onChanged: (value) async {
                                  setState(() {
                                    set['completed'] = value ?? false;
                                  });
                                  await persistDraft();
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    TextButton.icon(
                      onPressed: () => addSet(exerciseIndex),
                      icon: const Icon(Icons.add),
                      label: const Text('Satz hinzufügen'),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await persistDraft();
                if (mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.pause),
              label: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Training pausieren'),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: finishWorkout,
              icon: const Icon(Icons.check),
              label: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Training beenden und speichern'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TRAININGSHISTORIE
// ============================================================

class HistoryScreen extends StatelessWidget {
  final List<Map<String, dynamic>> history;
  final Future<void> Function(int) onDelete;

  const HistoryScreen({
    super.key,
    required this.history,
    required this.onDelete,
  });

  String formatDate(dynamic value) {
    final date = DateTime.tryParse(value.toString());

    if (date == null) return 'Unbekanntes Datum';

    final local = date.toLocal();

    return '${local.day.toString().padLeft(2, '0')}.'
        '${local.month.toString().padLeft(2, '0')}.'
        '${local.year} – '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')} Uhr';
  }

  Future<void> confirmDelete(BuildContext context, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('Training löschen?'),
        content: const Text(
          'Diese Trainingseinheit wird endgültig aus deiner Historie entfernt.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await onDelete(index);
    }
  }

  void openWorkout(BuildContext context, int index) {
    final workout = history[index];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HistoryDetailScreen(
          workout: workout,
          dateText: formatDate(workout['date']),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sortedHistory = history.asMap().entries.toList()
      ..sort((a, b) {
        final dateA = DateTime.tryParse(
          a.value['date']?.toString() ?? '',
        );
        final dateB = DateTime.tryParse(
          b.value['date']?.toString() ?? '',
        );

        return (dateB ?? DateTime(2000))
            .compareTo(dateA ?? DateTime(2000));
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trainingshistorie'),
      ),
      body: history.isEmpty
          ? Center(
              child: Text(
                'Noch keine abgeschlossenen Trainings.\n'
                'Starte dein erstes Training!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[400]),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedHistory.length,
              itemBuilder: (context, listIndex) {
                final entry = sortedHistory[listIndex];
                final originalIndex = entry.key;
                final workout = entry.value;
                final exercises = List<Map<String, dynamic>>.from(
                  workout['exercises'] ?? [],
                );

                final setCount = exercises.fold<int>(
                  0,
                  (sum, exercise) =>
                      sum +
                      List<Map<String, dynamic>>.from(
                        exercise['sets'] ?? [],
                      ).length,
                );

                return Card(
                  color: cardColor,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: const CircleAvatar(
                      backgroundColor: accentColor,
                      child: Icon(
                        Icons.fitness_center,
                        color: bgColor,
                      ),
                    ),
                    title: Text(
                      workout['planName'] ?? 'Training',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${formatDate(workout['date'])}\n'
                        '${exercises.length} Übungen · $setCount Sätze',
                      ),
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') {
                          confirmDelete(context, originalIndex);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Training löschen'),
                        ),
                      ],
                    ),
                    onTap: () => openWorkout(context, originalIndex),
                  ),
                );
              },
            ),
    );
  }
}

class HistoryDetailScreen extends StatelessWidget {
  final Map<String, dynamic> workout;
  final String dateText;

  const HistoryDetailScreen({
    super.key,
    required this.workout,
    required this.dateText,
  });

  @override
  Widget build(BuildContext context) {
    final exercises = List<Map<String, dynamic>>.from(
      workout['exercises'] ?? [],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Training ansehen'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            workout['planName'] ?? 'Training',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            dateText,
            style: TextStyle(color: Colors.grey[400]),
          ),
          const SizedBox(height: 20),
          ...exercises.map((exercise) {
            final sets = List<Map<String, dynamic>>.from(
              exercise['sets'] ?? [],
            );

            return Card(
              color: cardColor,
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise['name'] ?? 'Übung',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(sets.length, (index) {
                      final set = sets[index];
                      final completed = set['completed'] == true;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Satz ${index + 1}: '
                                '${set['weight']} kg × ${set['reps']} Wdh.',
                              ),
                            ),
                            Icon(
                              completed
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: completed
                                  ? accentColor
                                  : Colors.grey,
                              size: 20,
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ============================================================
// FORTSCHRITTSÜBERSICHT
// ============================================================

double _toDouble(dynamic value) {
  if (value == null) return 0;

  return double.tryParse(
        value.toString().trim().replaceAll(',', '.'),
      ) ??
      0;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  return int.tryParse(value.toString()) ?? 0;
}

class _WorkoutPoint {
  final DateTime date;
  final double weight;

  const _WorkoutPoint({
    required this.date,
    required this.weight,
  });
}

class ProgressScreen extends StatefulWidget {
  final List<Map<String, dynamic>> history;

  const ProgressScreen({
    super.key,
    required this.history,
  });

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String? selectedExercise;

  Map<String, List<_WorkoutPoint>> get progressData {
    final result = <String, List<_WorkoutPoint>>{};

    final sortedHistory = [...widget.history]
      ..sort((a, b) {
        final dateA = DateTime.tryParse(a['date']?.toString() ?? '');
        final dateB = DateTime.tryParse(b['date']?.toString() ?? '');

        return (dateA ?? DateTime(2000))
            .compareTo(dateB ?? DateTime(2000));
      });

    for (final workout in sortedHistory) {
      final date = DateTime.tryParse(
        workout['date']?.toString() ?? '',
      );

      if (date == null) continue;

      final exercises = List<Map<String, dynamic>>.from(
        workout['exercises'] ?? [],
      );

      for (final exercise in exercises) {
        final name = exercise['name']?.toString() ?? 'Übung';
        final sets = List<Map<String, dynamic>>.from(
          exercise['sets'] ?? [],
        );

        double bestWeight = 0;

        for (final set in sets) {
          if (set['completed'] != true) continue;

          final weight = _toDouble(set['weight']);
          final reps = _toInt(set['reps']);

          if (weight > bestWeight && reps > 0) {
            bestWeight = weight;
          }
        }

        if (bestWeight > 0) {
          result.putIfAbsent(name, () => []);
          result[name]!.add(
            _WorkoutPoint(
              date: date,
              weight: bestWeight,
            ),
          );
        }
      }
    }

    return result;
  }

  Map<String, double> get personalRecords {
    double maxWeight = 0;
    int maxReps = 0;
    double maxVolume = 0;

    for (final workout in widget.history) {
      final exercises = List<Map<String, dynamic>>.from(
        workout['exercises'] ?? [],
      );

      for (final exercise in exercises) {
        final sets = List<Map<String, dynamic>>.from(
          exercise['sets'] ?? [],
        );

        for (final set in sets) {
          if (set['completed'] != true) continue;

          final weight = _toDouble(set['weight']);
          final reps = _toInt(set['reps']);

          if (reps <= 0) continue;

          if (weight > maxWeight) {
            maxWeight = weight;
          }

          if (reps > maxReps) {
            maxReps = reps;
          }

          final volume = weight * reps;

          if (volume > maxVolume) {
            maxVolume = volume;
          }
        }
      }
    }

    return {
      'weight': maxWeight,
      'reps': maxReps.toDouble(),
      'volume': maxVolume,
    };
  }

  @override
  Widget build(BuildContext context) {
    final data = progressData;
    final exerciseNames = data.keys.toList()..sort();

    if (selectedExercise == null ||
        !data.containsKey(selectedExercise)) {
      selectedExercise =
          exerciseNames.isEmpty ? null : exerciseNames.first;
    }

    final points = selectedExercise == null
        ? <_WorkoutPoint>[]
        : data[selectedExercise] ?? [];

    final records = personalRecords;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mein Fortschritt'),
      ),
      body: widget.history.isEmpty
          ? _emptyProgress()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'DEINE STATISTIK',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.fitness_center,
                        title: 'Trainings',
                        value: '${widget.history.length}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.sports_gymnastics,
                        title: 'Übungen',
                        value: '${data.length}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'KRAFTENTWICKLUNG',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  color: cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (exerciseNames.isNotEmpty)
                          DropdownButtonFormField<String>(
                            value: selectedExercise,
                            decoration: const InputDecoration(
                              labelText: 'Übung auswählen',
                            ),
                            dropdownColor: cardColor,
                            items: exerciseNames.map((name) {
                              return DropdownMenuItem<String>(
                                value: name,
                                child: Text(name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedExercise = value;
                              });
                            },
                          ),
                        const SizedBox(height: 18),
                        if (points.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'Noch keine abgeschlossenen Sätze mit '
                              'Gewichtsangaben vorhanden. Markiere deine '
                              'Sätze beim Training als erledigt.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey[400],
                              ),
                            ),
                          )
                        else ...[
                          Text(
                            'Bestes Gewicht pro Training',
                            style: TextStyle(
                              color: Colors.grey[400],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${points.last.weight.toStringAsFixed(1)} kg',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 210,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _ProgressChartPainter(
                                points: points,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${points.length} Trainings mit '
                            'abgeschlossenen Sätzen',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'PERSÖNLICHE REKORDE',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                _RecordCard(
                  icon: Icons.fitness_center,
                  title: 'Höchstes Gewicht',
                  value: '${records['weight']!.toStringAsFixed(1)} kg',
                ),
                _RecordCard(
                  icon: Icons.repeat,
                  title: 'Meiste Wiederholungen in einem Satz',
                  value: '${records['reps']!.toInt()} Wdh.',
                ),
                _RecordCard(
                  icon: Icons.bolt,
                  title: 'Größtes Satzvolumen',
                  value: '${records['volume']!.toStringAsFixed(0)} kg',
                  subtitle: 'Gewicht × Wiederholungen',
                ),
                const SizedBox(height: 20),
                Text(
                  'Die Auswertung berücksichtigt nur Sätze, die du '
                  'beim Training als erledigt markiert hast.',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _emptyProgress() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.insights,
              size: 60,
              color: accentColor,
            ),
            const SizedBox(height: 16),
            const Text(
              'Noch keine Daten vorhanden',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Schließe dein erstes Training ab, '
              'damit wir deinen Fortschritt anzeigen können.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[400]),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// STATISTIK-KARTEN
// ============================================================

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accentColor, size: 25),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(color: Colors.grey[400]),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;

  const _RecordCard({
    required this.icon,
    required this.title,
    required this.value,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: accentColor),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: Text(
          value,
          style: const TextStyle(
            color: accentColor,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// DIAGRAMM
// ============================================================

class _ProgressChartPainter extends CustomPainter {
  final List<_WorkoutPoint> points;

  _ProgressChartPainter({
    required this.points,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const left = 42.0;
    const right = 12.0;
    const top = 12.0;
    const bottom = 30.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;

    final values = points.map((p) => p.weight).toList();

    double minValue = values.reduce((a, b) => a < b ? a : b);
    double maxValue = values.reduce((a, b) => a > b ? a : b);

    if (minValue == maxValue) {
      minValue = minValue > 5 ? minValue - 5 : 0;
      maxValue += 5;
    } else {
      final padding = (maxValue - minValue) * 0.2;
      minValue = (minValue - padding).clamp(0.0, double.infinity);
      maxValue += padding;
    }

    final gridPaint = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1;

    final linePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    final textStyle = TextStyle(
      color: Colors.grey[400],
      fontSize: 10,
    );

    for (int i = 0; i <= 4; i++) {
      final y = top + chartHeight * i / 4;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );

      final value = maxValue - (maxValue - minValue) * i / 4;

      final text = TextPainter(
        text: TextSpan(
          text: value.toStringAsFixed(0),
          style: textStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      text.paint(
        canvas,
        Offset(0, y - text.height / 2),
      );
    }

    final positions = <Offset>[];

    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? left + chartWidth / 2
          : left + chartWidth * i / (points.length - 1);

      final normalized =
          (points[i].weight - minValue) / (maxValue - minValue);

      final y = top + chartHeight * (1 - normalized);

      positions.add(Offset(x, y));
    }

    if (positions.length > 1) {
      final path = Path()
        ..moveTo(positions.first.dx, positions.first.dy);

      for (final position in positions.skip(1)) {
        path.lineTo(position.dx, position.dy);
      }

      canvas.drawPath(path, linePaint);
    }

    for (int i = 0; i < positions.length; i++) {
      canvas.drawCircle(positions[i], 5, dotPaint);

      final date = points[i].date;
      final dateText =
          '${date.day.toString().padLeft(2, '0')}.'
          '${date.month.toString().padLeft(2, '0')}.';

      final text = TextPainter(
        text: TextSpan(
          text: dateText,
          style: textStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      text.paint(
        canvas,
        Offset(
          positions[i].dx - text.width / 2,
          size.height - text.height,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressChartPainter oldDelegate) {
    return true;
  }
}
