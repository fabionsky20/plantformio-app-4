import 'package:equatable/equatable.dart';

/// Represents ideal growing conditions for a plant type
class PlantThresholds extends Equatable {
  final double tempMin;
  final double tempMax;
  final double humidityMin;
  final double humidityMax;
  final double moistureMin;
  final double moistureMax;
  final double lightHoursMin;

  const PlantThresholds({
    required this.tempMin,
    required this.tempMax,
    required this.humidityMin,
    required this.humidityMax,
    required this.moistureMin,
    required this.moistureMax,
    required this.lightHoursMin,
  });

  /// Creates default thresholds for generic plants
  factory PlantThresholds.defaults() {
    return const PlantThresholds(
      tempMin: 15,
      tempMax: 30,
      humidityMin: 40,
      humidityMax: 70,
      moistureMin: 30,
      moistureMax: 70,
      lightHoursMin: 6,
    );
  }

  /// Creates a copy with optional new values
  PlantThresholds copyWith({
    double? tempMin,
    double? tempMax,
    double? humidityMin,
    double? humidityMax,
    double? moistureMin,
    double? moistureMax,
    double? lightHoursMin,
  }) {
    return PlantThresholds(
      tempMin: tempMin ?? this.tempMin,
      tempMax: tempMax ?? this.tempMax,
      humidityMin: humidityMin ?? this.humidityMin,
      humidityMax: humidityMax ?? this.humidityMax,
      moistureMin: moistureMin ?? this.moistureMin,
      moistureMax: moistureMax ?? this.moistureMax,
      lightHoursMin: lightHoursMin ?? this.lightHoursMin,
    );
  }

  /// Converts thresholds to a list of floats for BLE transmission
  /// Order must match BleConfigParamIndex
  List<double> toParamsList() {
    return [
      tempMin,
      tempMax,
      humidityMin,
      humidityMax,
      moistureMin,
      moistureMax,
      lightHoursMin,
    ];
  }

  @override
  List<Object?> get props => [
    tempMin,
    tempMax,
    humidityMin,
    humidityMax,
    moistureMin,
    moistureMax,
    lightHoursMin,
  ];
}

/// Represents a type of plant with its care requirements
class PlantType extends Equatable {
  /// Unique identifier for the plant type
  final int id;
  
  /// Display name (e.g., "Basilico", "Pomodoro")
  final String name;
  
  /// Scientific name (optional)
  final String? scientificName;
  
  /// Icon identifier or URL
  final String icon;
  
  /// Emoji representation for quick display
  final String emoji;
  
  /// Default growing thresholds for this plant type
  final PlantThresholds defaults;
  
  /// Care tips for the user
  final List<String> careTips;
  
  /// Typical watering frequency description
  final String wateringFrequency;
  
  /// Brief description of the plant
  final String? description;
  
  /// Difficulty level (1-5, 1 = easy)
  final int difficultyLevel;

  const PlantType({
    required this.id,
    required this.name,
    this.scientificName,
    required this.icon,
    required this.emoji,
    required this.defaults,
    required this.careTips,
    required this.wateringFrequency,
    this.description,
    this.difficultyLevel = 3,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    scientificName,
    icon,
    emoji,
    defaults,
    careTips,
    wateringFrequency,
    description,
    difficultyLevel,
  ];
}

/// Predefined plant types (can be extended via backend)
class PredefinedPlantTypes {
  PredefinedPlantTypes._();

  static const PlantType basil = PlantType(
    id: 1,
    name: 'Basilico',
    scientificName: 'Ocimum basilicum',
    icon: 'basil',
    emoji: '🌿',
    defaults: PlantThresholds(
      tempMin: 18,
      tempMax: 28,
      humidityMin: 50,
      humidityMax: 70,
      moistureMin: 40,
      moistureMax: 60,
      lightHoursMin: 6,
    ),
    careTips: [
      'Mantieni il terreno umido ma non troppo bagnato',
      'Posiziona in un luogo con luce indiretta',
      'Raccogli le foglie dall\'alto per favorire la crescita',
      'Evita temperature sotto i 10°C',
    ],
    wateringFrequency: 'Ogni 2-3 giorni',
    description: 'Pianta aromatica perfetta per la cucina italiana',
    difficultyLevel: 2,
  );

  static const PlantType tomato = PlantType(
    id: 2,
    name: 'Pomodoro',
    scientificName: 'Solanum lycopersicum',
    icon: 'tomato',
    emoji: '🍅',
    defaults: PlantThresholds(
      tempMin: 18,
      tempMax: 30,
      humidityMin: 60,
      humidityMax: 80,
      moistureMin: 50,
      moistureMax: 70,
      lightHoursMin: 8,
    ),
    careTips: [
      'Richiede molta luce solare diretta',
      'Annaffia regolarmente ma evita ristagni',
      'Supporta la pianta con tutori',
      'Rimuovi i germogli laterali (femminelle)',
    ],
    wateringFrequency: 'Ogni 1-2 giorni in estate',
    description: 'Ortaggio versatile, perfetto per balconi e giardini',
    difficultyLevel: 3,
  );

  static const PlantType mint = PlantType(
    id: 3,
    name: 'Menta',
    scientificName: 'Mentha',
    icon: 'mint',
    emoji: '🌱',
    defaults: PlantThresholds(
      tempMin: 15,
      tempMax: 25,
      humidityMin: 50,
      humidityMax: 70,
      moistureMin: 50,
      moistureMax: 70,
      lightHoursMin: 4,
    ),
    careTips: [
      'Cresce bene anche in ombra parziale',
      'Mantieni il terreno sempre umido',
      'Pota regolarmente per evitare che diventi invasiva',
      'Può crescere anche in acqua',
    ],
    wateringFrequency: 'Ogni 1-2 giorni',
    description: 'Pianta aromatica resistente e profumata',
    difficultyLevel: 1,
  );

  static const PlantType rosemary = PlantType(
    id: 4,
    name: 'Rosmarino',
    scientificName: 'Salvia rosmarinus',
    icon: 'rosemary',
    emoji: '🌿',
    defaults: PlantThresholds(
      tempMin: 10,
      tempMax: 30,
      humidityMin: 30,
      humidityMax: 60,
      moistureMin: 20,
      moistureMax: 40,
      lightHoursMin: 6,
    ),
    careTips: [
      'Preferisce terreno asciutto tra le annaffiature',
      'Richiede pieno sole',
      'Molto resistente alla siccità',
      'Pota dopo la fioritura per mantenere la forma',
    ],
    wateringFrequency: 'Ogni 5-7 giorni',
    description: 'Arbusto aromatico mediterraneo molto resistente',
    difficultyLevel: 1,
  );

  static const PlantType pepper = PlantType(
    id: 5,
    name: 'Peperoncino',
    scientificName: 'Capsicum',
    icon: 'pepper',
    emoji: '🌶️',
    defaults: PlantThresholds(
      tempMin: 20,
      tempMax: 32,
      humidityMin: 50,
      humidityMax: 70,
      moistureMin: 40,
      moistureMax: 60,
      lightHoursMin: 8,
    ),
    careTips: [
      'Ama il caldo e la luce diretta',
      'Mantieni il terreno umido ma ben drenato',
      'Concima ogni 2 settimane durante la crescita',
      'Proteggi dal freddo sotto i 15°C',
    ],
    wateringFrequency: 'Ogni 2-3 giorni',
    description: 'Pianta ornamentale e commestibile',
    difficultyLevel: 2,
  );

  static const PlantType lettuce = PlantType(
    id: 6,
    name: 'Lattuga',
    scientificName: 'Lactuca sativa',
    icon: 'lettuce',
    emoji: '🥬',
    defaults: PlantThresholds(
      tempMin: 10,
      tempMax: 22,
      humidityMin: 60,
      humidityMax: 80,
      moistureMin: 50,
      moistureMax: 70,
      lightHoursMin: 5,
    ),
    careTips: [
      'Preferisce temperature fresche',
      'Mantieni il terreno costantemente umido',
      'Raccogli le foglie esterne per prolungare la produzione',
      'Evita il sole diretto nelle ore più calde',
    ],
    wateringFrequency: 'Ogni giorno in estate',
    description: 'Ortaggio a foglia facile da coltivare',
    difficultyLevel: 1,
  );

  static const PlantType orchid = PlantType(
    id: 7,
    name: 'Orchidea',
    scientificName: 'Orchidaceae',
    icon: 'orchid',
    emoji: '🌸',
    defaults: PlantThresholds(
      tempMin: 18,
      tempMax: 25,
      humidityMin: 60,
      humidityMax: 80,
      moistureMin: 30,
      moistureMax: 50,
      lightHoursMin: 6,
    ),
    careTips: [
      'Evita la luce solare diretta',
      'Annaffia solo quando il substrato è asciutto',
      'Usa acqua a temperatura ambiente',
      'Vaporizza le foglie per aumentare l\'umidità',
    ],
    wateringFrequency: 'Ogni 7-10 giorni',
    description: 'Fiore elegante che richiede cure specifiche',
    difficultyLevel: 4,
  );

  static const PlantType succulent = PlantType(
    id: 8,
    name: 'Succulenta',
    scientificName: 'Crassulaceae',
    icon: 'succulent',
    emoji: '🪴',
    defaults: PlantThresholds(
      tempMin: 10,
      tempMax: 35,
      humidityMin: 20,
      humidityMax: 50,
      moistureMin: 10,
      moistureMax: 30,
      lightHoursMin: 4,
    ),
    careTips: [
      'Annaffia solo quando il terreno è completamente asciutto',
      'Usa un terreno ben drenante',
      'Tollera bene la siccità',
      'Evita ristagni d\'acqua',
    ],
    wateringFrequency: 'Ogni 10-14 giorni',
    description: 'Pianta grassa resistente e decorativa',
    difficultyLevel: 1,
  );

  static const PlantType generic = PlantType(
    id: 0,
    name: 'Pianta Generica',
    icon: 'plant',
    emoji: '🌱',
    defaults: PlantThresholds(
      tempMin: 15,
      tempMax: 30,
      humidityMin: 40,
      humidityMax: 70,
      moistureMin: 30,
      moistureMax: 70,
      lightHoursMin: 6,
    ),
    careTips: [
      'Controlla regolarmente l\'umidità del terreno',
      'Adatta le cure in base alla risposta della pianta',
    ],
    wateringFrequency: 'Variabile',
    description: 'Parametri generici per piante non specificate',
    difficultyLevel: 3,
  );

  /// List of all predefined plant types
  static List<PlantType> get all => [
    generic,
    basil,
    tomato,
    mint,
    rosemary,
    pepper,
    lettuce,
    orchid,
    succulent,
  ];

  /// Get plant type by ID
  static PlantType getById(int id) {
    return all.firstWhere(
      (type) => type.id == id,
      orElse: () => generic,
    );
  }
}
