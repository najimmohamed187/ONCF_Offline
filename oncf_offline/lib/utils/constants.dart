
// Fichier pour stocker les constantes de l'application.

// Dictionnaire des gares initiales avec leurs codes.
const Map<String, String> stationCodes = {
  'RABAT VILLE': '2310000',
  'TEMARA': '2270000',
  'KENITRA': '2500000',
  'RABAT AGDAL': '2290000',
};

// Hash fixe obligatoire pour l'API ONCF.
const String apiHash = 'IcCob6BeBzgd1s8ONrZz58Azarhpc5X9PsZVmAgSct8=';

// Endpoint de l'API pour la recherche de trajets.
const String apiEndpoint = 'https://digital-store.oncf.ma/oncftrafic/api/v2/RechercheTrajets';
