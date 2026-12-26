class ExerciseModel {
  final int id;
  final String name;
  final String arabicName;
  final String description;
  final List<String> muscles;
  final List<String> equipment;
  final String? imageUrl;
  final List<String> galleryImages;
  final String? benchAngle;
  final String? grip;
  final String? targetPart;
  final List<String> formTips;
  final List<String> commonMistakes;
  final String? recommendedSetsReps;
  final String? difficulty;
  final bool isCurated;

  const ExerciseModel({
    required this.id,
    required this.name,
    this.arabicName = '',
    required this.description,
    required this.muscles,
    required this.equipment,
    this.imageUrl,
    this.galleryImages = const [],
    this.benchAngle,
    this.grip,
    this.targetPart,
    this.formTips = const [],
    this.commonMistakes = const [],
    this.recommendedSetsReps,
    this.difficulty,
    this.isCurated = false,
  });

  static String stripHtml(String input) {
    return input
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String get cleanDescription => stripHtml(description);

  String get displaySubtitle {
    if (arabicName.isNotEmpty) return arabicName;
    if (targetPart != null && targetPart!.isNotEmpty) return targetPart!;
    return muscles.join(' • ');
  }

  String get primaryMuscle => muscles.isNotEmpty ? muscles.first : 'Full Body';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'arabicName': arabicName,
      'description': cleanDescription,
      'muscles': muscles,
      'equipment': equipment,
      'imageUrl': imageUrl ?? '',
      'galleryImages': galleryImages,
      'benchAngle': benchAngle ?? '',
      'grip': grip ?? '',
      'targetPart': targetPart ?? '',
      'formTips': formTips,
      'commonMistakes': commonMistakes,
      'recommendedSetsReps': recommendedSetsReps ?? '',
      'difficulty': difficulty ?? '',
    };
  }

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    List<String> toStringList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
      }
      if (value is String && value.isNotEmpty) {
        return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      }
      return [];
    }

    final img = map['imageUrl']?.toString();
    return ExerciseModel(
      id: (map['id'] is num)
          ? (map['id'] as num).toInt()
          : int.tryParse(map['id']?.toString() ?? '0') ?? 0,
      name: map['name']?.toString() ?? 'Exercise',
      arabicName: map['arabicName']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      muscles: toStringList(map['muscles']),
      equipment: toStringList(map['equipment']),
      imageUrl: (img != null && img.isNotEmpty) ? img : null,
      galleryImages: toStringList(map['galleryImages']),
      benchAngle: (map['benchAngle']?.toString().isNotEmpty == true)
          ? map['benchAngle'].toString()
          : null,
      grip: (map['grip']?.toString().isNotEmpty == true)
          ? map['grip'].toString()
          : null,
      targetPart: (map['targetPart']?.toString().isNotEmpty == true)
          ? map['targetPart'].toString()
          : null,
      formTips: toStringList(map['formTips']),
      commonMistakes: toStringList(map['commonMistakes']),
      recommendedSetsReps:
          (map['recommendedSetsReps']?.toString().isNotEmpty == true)
              ? map['recommendedSetsReps'].toString()
              : null,
      difficulty: (map['difficulty']?.toString().isNotEmpty == true)
          ? map['difficulty'].toString()
          : null,
    );
  }

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    final translations = json['translations'] as List? ?? [];

    Map<String, dynamic>? selectedTranslation;

    for (final item in translations) {
      if (item is! Map) continue;

      final language = item['language'];

      final isEnglish = language == 2 ||
          (language is Map &&
              (language['short_name'] == 'en' || language['id'] == 2));

      if (isEnglish) {
        selectedTranslation = Map<String, dynamic>.from(item);
        break;
      }
    }

    if (selectedTranslation == null && translations.isNotEmpty) {
      final first = translations.first;
      if (first is Map) {
        selectedTranslation = Map<String, dynamic>.from(first);
      }
    }

    String readName(dynamic item) {
      if (item is! Map) return '';
      return (item['name_en'] ?? item['name'] ?? '').toString();
    }

    final musclesData = json['muscles'] as List? ?? [];
    final equipmentData = json['equipment'] as List? ?? [];
    final imagesData = json['images'] as List? ?? [];

    final gallery = <String>[];
    for (final img in imagesData) {
      if (img is Map && img['image'] != null) {
        final url = img['image'].toString();
        if (url.isNotEmpty) {
          gallery.add(url);
        }
      }
    }

    return ExerciseModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: selectedTranslation?['name']?.toString() ?? 'Unnamed Exercise',
      description: stripHtml(
        selectedTranslation?['description']?.toString() ?? '',
      ),
      muscles: musclesData
          .map(readName)
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList(),
      equipment: equipmentData
          .map(readName)
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList(),
      imageUrl: gallery.isNotEmpty ? gallery.first : null,
      galleryImages: gallery,
    );
  }
}
