
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/train_trip.dart';
import '../services/database_service.dart';
import '../services/network_service.dart';
import 'dart:developer' as developer;

// Fournisseur pour le NetworkService
final networkServiceProvider = Provider<NetworkService>((ref) => NetworkService());

// Fournisseur pour le DatabaseService
final databaseServiceProvider = Provider<DatabaseService>((ref) => DatabaseService.instance);

// Fournisseur d'état pour la liste des trajets
final trainListProvider = StateNotifierProvider<TrainListNotifier, AsyncValue<List<TrainTrip>>>((ref) {
  return TrainListNotifier(ref);
});

class TrainListNotifier extends StateNotifier<AsyncValue<List<TrainTrip>>> {
  final Ref _ref;

  TrainListNotifier(this._ref) : super(const AsyncValue.data([]));

  Future<void> fetchAndSave(String departure, String arrival, String dateTime) async {
    state = const AsyncValue.loading();
    try {
      final networkService = _ref.read(networkServiceProvider);
      final databaseService = _ref.read(databaseServiceProvider);

      final trips = await networkService.fetchFromONCF(departure, arrival, dateTime);
      
      if (trips.isNotEmpty) {
        await databaseService.saveTrainTrips(departure, arrival, trips);
      }
      
      state = AsyncValue.data(trips);
      developer.log('Synced ${trips.length} items');
    } catch (e, stacktrace) {
       developer.log('Error fetching and saving data', error: e, stackTrace: stacktrace);
      state = AsyncValue.error(e, stacktrace);
    }
  }

  Future<void> loadFromTable(String tableName) async {
    state = const AsyncValue.loading();
    try {
      final databaseService = _ref.read(databaseServiceProvider);
      final trips = await databaseService.getTripsFromTable(tableName);
      state = AsyncValue.data(trips);
      developer.log('Loaded ${trips.length} items from $tableName');
    } catch (e, stacktrace) {
      developer.log('Error loading from table', error: e, stackTrace: stacktrace);
      state = AsyncValue.error(e, stacktrace);
    }
  }
}

// Fournisseur pour la liste des tables de base de données sauvegardées
final savedTablesProvider = FutureProvider<List<String>>((ref) async {
  final databaseService = ref.read(databaseServiceProvider);
  return databaseService.getSavedTables();
});
