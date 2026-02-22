
// Modèle de données pour un trajet de train.
import 'dart:convert';

class TrainTrip {
  final int? apiId;
  final String gareDepart;
  final String gareArrivee;
  final String codeGareDepart;
  final String codeGareArrivee;
  final String dateDepart;
  final String dateArrivee;
  final String heureDepart;
  final String heureArrivee;
  final int retardMinutes;
  final int tracked;
  final String? dateDepartReel;
  final String? dateArriveeReel;
  final String jsonBlob;
  final String lastUpdated;

  TrainTrip({
    this.apiId,
    required this.gareDepart,
    required this.gareArrivee,
    required this.codeGareDepart,
    required this.codeGareArrivee,
    required this.dateDepart,
    required this.dateArrivee,
    required this.heureDepart,
    required this.heureArrivee,
    required this.retardMinutes,
    required this.tracked,
    this.dateDepartReel,
    this.dateArriveeReel,
    required this.jsonBlob,
    required this.lastUpdated,
  });

  // Convertit un objet TrainTrip en Map pour la base de données.
  Map<String, dynamic> toMap() {
    return {
      'api_id': apiId,
      'gare_depart': gareDepart,
      'gare_arrivee': gareArrivee,
      'code_gare_depart': codeGareDepart,
      'code_gare_arrivee': codeGareArrivee,
      'date_depart': dateDepart,
      'date_arrivee': dateArrivee,
      'heure_depart': heureDepart,
      'heure_arrivee': heureArrivee,
      'retard_minutes': retardMinutes,
      'tracked': tracked,
      'date_depart_reel': dateDepartReel,
      'date_arrivee_reel': dateArriveeReel,
      'json_blob': jsonBlob,
      'last_updated': lastUpdated,
    };
  }

  // Convertit une Map de la base de données en objet TrainTrip.
  factory TrainTrip.fromMap(Map<String, dynamic> map) {
    return TrainTrip(
      apiId: map['api_id'],
      gareDepart: map['gare_depart'],
      gareArrivee: map['gare_arrivee'],
      codeGareDepart: map['code_gare_depart'],
      codeGareArrivee: map['code_gare_arrivee'],
      dateDepart: map['date_depart'],
      dateArrivee: map['date_arrivee'],
      heureDepart: map['heure_depart'],
      heureArrivee: map['heure_arrivee'],
      retardMinutes: map['retard_minutes'],
      tracked: map['tracked'],
      dateDepartReel: map['date_depart_reel'],
      dateArriveeReel: map['date_arrivee_reel'],
      jsonBlob: map['json_blob'],
      lastUpdated: map['last_updated'],
    );
  }
}
