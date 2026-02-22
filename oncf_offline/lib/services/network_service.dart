
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../models/train_trip.dart';
import '../utils/constants.dart';
import 'dart:developer' as developer;

class NetworkService {
  final Dio _dio = Dio();

  Future<List<TrainTrip>> fetchFromONCF(
      String departure, String arrival, String dateTime) async {
    final url = '$apiEndpoint?date=$dateTime&gareDepart=${stationCodes[departure]}&gareArrive=${stationCodes[arrival]}&hash=$apiHash';
    developer.log('Requesting URL: $url'); // Log l'URL pour le débogage
    try {
      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        // L'API ONCF peut retourner une chaîne vide si aucun train n'est trouvé
        if (response.data is String && (response.data as String).isEmpty) {
          return [];
        }
        
        // Le parsing JSON doit être fait dans un isolate pour ne pas bloquer l'UI
        return await compute(parseTrainTrips, jsonEncode(response.data));
      } else {
        throw Exception('Failed to load train trips: Status code ${response.statusCode}');
      }
    } on DioError catch (e) {
      // Gestion des erreurs réseau (timeout, etc.)
      throw Exception('Failed to load train trips: $e');
    }
  }
}

// Fonction exécutée dans un isolate pour le parsing du JSON
List<TrainTrip> parseTrainTrips(String responseBody) {
  final parsed = json.decode(responseBody).cast<Map<String, dynamic>>();
  final List<TrainTrip> trips = parsed.map<TrainTrip>((json) {
    return TrainTrip(
      apiId: json['Id'] as int?,
      gareDepart: json['GareDepart'],
      gareArrivee: json['GareArrivee'],
      codeGareDepart: json['CodeGareDepart'],
      codeGareArrivee: json['CodeGareArrivee'],
      dateDepart: json['DateDepart'],
      dateArrivee: json['DateArrivee'],
      heureDepart: json['HeureDepart'],
      heureArrivee: json['HeureArrive'],
      retardMinutes: json['RetardMinutes'] ?? 0,
      tracked: (json['Tracked'] as bool? ?? false) ? 1 : 0,
      dateDepartReel: json['DateDepartReel'],
      dateArriveeReel: json['DateArriveeReel'],
      jsonBlob: jsonEncode(json),
      lastUpdated: DateTime.now().toIso8601String(),
    );
  }).toList();
  return trips;
}
