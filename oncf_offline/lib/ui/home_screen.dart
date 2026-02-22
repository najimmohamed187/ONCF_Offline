
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oncf_offline/providers/theme_provider.dart';
import '../providers/train_provider.dart';
import '../utils/constants.dart';
import 'dart:developer' as developer;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _selectedDeparture = stationCodes.keys.first;
  String? _selectedArrival = stationCodes.keys.last;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _selectedTable;
  String _status = '';

  List<TimeOfDay> _getValidTimes() {
    final now = DateTime.now();
    final isToday = _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;

    final List<TimeOfDay> times = [];
    for (int h = 0; h < 24; h++) {
      for (int m = 0; m < 60; m += 15) {
        final time = TimeOfDay(hour: h, minute: m);
        if (isToday) {
          final currentTime = TimeOfDay.fromDateTime(now);
          // Si l'heure est passée, on ne l'ajoute pas
          if (h < currentTime.hour || (h == currentTime.hour && m < currentTime.minute)) {
            continue;
          }
        }
        times.add(time);
      }
    }
    return times;
  }

  @override
  Widget build(BuildContext context) {
    final trainList = ref.watch(trainListProvider);
    final savedTables = ref.watch(savedTablesProvider);
    final themeMode = ref.watch(themeNotifierProvider);
    final validTimes = _getValidTimes();

    // Si l'heure sélectionnée n'est plus valide, on prend la première heure valide
    if (!validTimes.contains(_selectedTime)) {
      _selectedTime = validTimes.isNotEmpty ? validTimes.first : TimeOfDay.now();
    }

    // Rafraîchir la liste des tables après une synchronisation réussie
    ref.listen(trainListProvider, (_, state) {
      if (!state.isLoading && !state.hasError) {
        ref.invalidate(savedTablesProvider);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('ONCF Offline'),
        actions: [
          IconButton(
            icon: Icon(themeMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode),
            onPressed: () {
              ref.read(themeNotifierProvider.notifier).toggleTheme();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Dropdowns pour les gares
            Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedDeparture,
                    onChanged: (value) => setState(() => _selectedDeparture = value),
                    items: stationCodes.keys.map((station) {
                      return DropdownMenuItem(value: station, child: Text(station));
                    }).toList(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedArrival,
                    onChanged: (value) => setState(() => _selectedArrival = value),
                    items: stationCodes.keys.map((station) {
                      return DropdownMenuItem(value: station, child: Text(station));
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Sélecteur de date et heure
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final now = DateTime.now();
                      final initialPickerDate = _selectedDate.isBefore(now) ? now : _selectedDate;

                      final date = await showDatePicker(
                        context: context,
                        initialDate: initialPickerDate,
                        firstDate: now,
                        lastDate: DateTime(now.year + 5),
                      );
                      if (date != null) {
                        setState(() => _selectedDate = date);
                      }
                    },
                    icon: const Icon(Icons.calendar_today),
                    label: Text('${_selectedDate.toLocal()}'.split(' ')[0]),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButton<TimeOfDay>(
                    isExpanded: true,
                    value: _selectedTime,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedTime = value);
                      }
                    },
                    items: validTimes.map((time) {
                      return DropdownMenuItem(value: time, child: Text(time.format(context)));
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Dropdown pour les tables sauvegardées
            savedTables.when(
              data: (tables) => DropdownButton<String>(
                hint: const Text('Consulter les trajets sauvegardés'),
                isExpanded: true,
                value: _selectedTable,
                onChanged: (value) {
                  if(value != null) {
                    setState(() => _selectedTable = value);
                    ref.read(trainListProvider.notifier).loadFromTable(value);
                  }
                },
                items: tables.map((table) {
                  return DropdownMenuItem(value: table, child: Text(table.replaceAll('trains_', '').replaceAll('_', ' ')));
                }).toList(),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Erreur: $err'),
            ),

            const SizedBox(height: 16),

            // Bouton de synchronisation
            ElevatedButton.icon(
              onPressed: () {
                final formattedDate = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
                final formattedTime = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
                final dateTime = '${formattedDate}T$formattedTime';
                
                developer.log('Syncing for $dateTime');

                ref.read(trainListProvider.notifier).fetchAndSave(
                  _selectedDeparture!,
                  _selectedArrival!,
                  dateTime,
                );
              },
              icon: const Icon(Icons.sync),
              label: const Text('Sync Data'),
            ),
            const SizedBox(height: 8),
            Text(_status, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 16),

            // Affichage des résultats
            Expanded(
              child: trainList.when(
                data: (trips) {
                   WidgetsBinding.instance.addPostFrameCallback((_) {
                     if (mounted) {
                        setState(() {
                          if (_selectedTable != null) {
                            _status = 'Showing ${trips.length} items from $_selectedTable';
                          } else {
                            _status = 'Synced ${trips.length} items';
                          }
                        });
                     }
                   });
                  if (trips.isEmpty) {
                    return const Center(child: Text('Aucun trajet trouvé.'));
                  }
                  return ListView.builder(
                    itemCount: trips.length,
                    itemBuilder: (context, index) {
                      final trip = trips[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          title: Text('${trip.heureDepart} ${trip.gareDepart} → ${trip.heureArrivee} ${trip.gareArrivee}', style: const TextStyle(fontWeight: FontWeight.bold)),
                           subtitle: Text(trip.retardMinutes > 0 ? 'Retard: ${trip.retardMinutes}m' : 'À l\'heure',
                             style: TextStyle(color: trip.retardMinutes > 0 ? Colors.red : Colors.green, fontWeight: FontWeight.bold),
                           ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                     if (mounted) {
                        setState(() {
                          _status = 'Error: $err';
                        });
                     }
                  });
                  return Center(child: Text('Une erreur est survenue: $err', style: const TextStyle(color: Colors.red)));
                }
              ),
            ),
          ],
        ),
      ),
    );
  }
}
