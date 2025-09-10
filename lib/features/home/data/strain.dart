// =========================
// lib/features/home/data/strain.dart
// =========================
class Strain {
  final String name;
  final String type;            // Hybrid | Sativa | Indica (maps from plantType)
  final String genetics;

  // Potency
  final double? thc;            // %
  final double? cbd;            // %

  // Image (local PNG path, e.g. images/strain_blue_dream.png)
  final String? image;

  // Yields
  final String? yieldLabel;     // e.g., "High"
  final String? indoorYield;    // e.g., "400-600 g/m²"
  final String? outdoorYield;   // e.g., "600-900 g/plant"

  // Growth info
  final String? growingDifficulty; // maps from "growingDifficulty"
  final String? floweringTime;     // maps from "floweringTime"
  final String? harvestingWindow;  // maps from "harvestingWindow"
  final String? height;            // "Tall" | "Medium" | ...

  // Descriptive lists
  final List<String>? effects;         // maps from "effects"
  final List<String>? negativeEffects; // maps from "negativeEffects"
  final List<String>? medicalUses;     // maps from "medicalUses"
  final List<String>? medicalConditions; // maps from "medicalConditions"

  // Flavor & description
  final String? flavor;        // maps from "flavor"
  final String? description;   // maps from "description"

  Strain({
    required this.name,
    required this.type,
    required this.genetics,
    this.thc,
    this.cbd,
    this.image,
    this.yieldLabel,
    this.indoorYield,
    this.outdoorYield,
    this.growingDifficulty,
    this.floweringTime,
    this.harvestingWindow,
    this.height,
    this.effects,
    this.negativeEffects,
    this.medicalUses,
    this.medicalConditions,
    this.flavor,
    this.description,
  });

  factory Strain.fromJson(Map<String, dynamic> j) {
    double? _toDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      final s = v.toString().replaceAll('%', '').trim();
      return double.tryParse(s);
    }

    List<String>? _list(dynamic v) {
      if (v is List) return v.map((e) => e.toString()).toList();
      return null;
    }

    // Force local PNG path under images/
    String? _resolveImage() {
      final base = (j['imageName'] ?? j['name'])?.toString().trim();
      if (base == null || base.isEmpty) return null;
      final last = base.split('/').last.split('\\').last;
      final name = last.contains('.') ? last.substring(0, last.lastIndexOf('.')) : last;
      final safe = name.replaceAll(' ', '_');
      return 'images/$safe.png';
    }

    return Strain(
      name: (j['name'] ?? 'Unknown').toString(),
      type: (j['type'] ?? j['plantType'] ?? 'Unknown').toString(),
      genetics: (j['genetics'] ?? 'Unknown').toString(),
      thc: _toDouble(j['thc'] ?? j['thcPercentage'] ?? j['thc_percent']),
      cbd: _toDouble(j['cbd'] ?? j['cbdPercentage'] ?? j['cbd_percent']),
      image: _resolveImage(),
      yieldLabel: j['yield']?.toString(),
      indoorYield: j['indoorYield']?.toString(),
      outdoorYield: j['outdoorYield']?.toString(),
      growingDifficulty: j['growingDifficulty']?.toString(),
      floweringTime: j['floweringTime']?.toString(),
      harvestingWindow: j['harvestingWindow']?.toString(),
      height: j['height']?.toString(),
      effects: _list(j['effects']),
      negativeEffects: _list(j['negativeEffects']),
      medicalUses: _list(j['medicalUses']),
      medicalConditions: _list(j['medicalConditions']),
      flavor: j['flavor']?.toString(),
      description: j['description']?.toString(),
    );
  }

  // Numeric score used for sorting by yield when no numeric values are available.
  double get yieldScore {
    double? _firstNumber(String? s) {
      if (s == null) return null;
      final m = RegExp(r'([0-9]+(?:\\.[0-9]+)?)').allMatches(s);
      if (m.isEmpty) return null;
      if (m.length >= 2) {
        final a = double.tryParse(m.elementAt(0).group(1)!);
        final b = double.tryParse(m.elementAt(1).group(1)!);
        if (a != null && b != null) return (a + b) / 2.0;
      }
      return double.tryParse(m.first.group(1)!);
    }

    final indoor = _firstNumber(indoorYield);
    final outdoor = _firstNumber(outdoorYield);
    final nums = [indoor, outdoor].whereType<double>();
    if (nums.isNotEmpty) return nums.reduce((a, b) => a > b ? a : b);

    switch ((yieldLabel ?? '').toLowerCase()) {
      case 'very high':
      case 'xl':
      case 'high':
        return 3;
      case 'medium':
      case 'moderate':
        return 2;
      case 'low':
        return 1;
      default:
        return 0;
    }
  }
}