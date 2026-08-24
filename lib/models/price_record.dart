// class PriceRecord {
//   final int id;
//   final String spice;
//   final String priceType;
//   final DateTime priceDate;
//   final double avgPrice;
//   final double? minPrice;
//   final double? maxPrice;
//   final String? market;
//   final String? grade;

//   const PriceRecord({
//     required this.id,
//     required this.spice,
//     required this.priceType,
//     required this.priceDate,
//     required this.avgPrice,
//     this.minPrice,
//     this.maxPrice,
//     this.market,
//     this.grade,
//   });

//   factory PriceRecord.fromJson(Map<String, dynamic> json) {
//     return PriceRecord(
//       id: _toInt(json['id']),
//       spice: _string(
//         json['spice'] ?? json['spiceName'] ?? json['name'] ?? '',
//       ),
//       priceType: _string(json['priceType'] ?? json['type'] ?? ''),
//       priceDate: _toDate(json['priceDate'] ?? json['date']),
//       avgPrice: _toDouble(
//         json['avgPrice'] ?? json['averagePrice'] ?? json['price'] ?? 0,
//       ),
//       minPrice: _nullableDouble(
//         json['minPrice'] ?? json['minimumPrice'],
//       ),
//       maxPrice: _nullableDouble(
//         json['maxPrice'] ?? json['maximumPrice'],
//       ),
//       market: _nullableString(json['market']),
//       grade: _nullableString(json['grade']),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         'id': id,
//         'spice': spice,
//         'priceType': priceType,
//         'priceDate': priceDate.toIso8601String(),
//         'avgPrice': avgPrice,
//         'minPrice': minPrice,
//         'maxPrice': maxPrice,
//         'market': market,
//         'grade': grade,
//       };

//   static int _toInt(dynamic value) {
//     if (value is int) return value;
//     return int.tryParse('$value') ?? 0;
//   }

//   static double _toDouble(dynamic value) {
//     if (value is num) return value.toDouble();
//     return double.tryParse('$value') ?? 0;
//   }

//   static double? _nullableDouble(dynamic value) {
//     if (value == null) return null;
//     if (value is num) return value.toDouble();
//     return double.tryParse('$value');
//   }

//   static String _string(dynamic value) => value?.toString() ?? '';

//   static String? _nullableString(dynamic value) {
//     if (value == null) return null;
//     final result = value.toString().trim();
//     if (result.isEmpty || result == '-') return null;
//     return result;
//   }

//   static DateTime _toDate(dynamic value) {
//     if (value is DateTime) return value;
//     return DateTime.tryParse('$value') ?? DateTime.now();
//   }
// }

class PriceRecord {
  final int id;
  final String spice;
  final String priceType;
  final DateTime priceDate;
  final double avgPrice;
  final double? minPrice;
  final double? maxPrice;
  final String? market;
  final String? grade;

  const PriceRecord({
    required this.id,
    required this.spice,
    required this.priceType,
    required this.priceDate,
    required this.avgPrice,
    this.minPrice,
    this.maxPrice,
    this.market,
    this.grade,
  });

  factory PriceRecord.fromJson(Map<String, dynamic> json) {
    return PriceRecord(
      id: _toInt(json['id']),

      // IMPORTANT:
      // The API returns spice as an object.
      spice: _extractSpiceName(json['spice']),

      priceType: _string(
        json['priceType'] ?? json['type'] ?? json['price_type'] ?? '',
      ),

      priceDate: _toDate(
        json['priceDate'] ?? json['date'] ?? json['price_date'],
      ),

      avgPrice: _toDouble(
        json['avgPrice'] ??
            json['averagePrice'] ??
            json['price'] ??
            json['avg_price'] ??
            0,
      ),

      minPrice: _nullableDouble(
        json['minPrice'] ?? json['minimumPrice'] ?? json['min_price'],
      ),

      maxPrice: _nullableDouble(
        json['maxPrice'] ?? json['maximumPrice'] ?? json['max_price'],
      ),

      market: _extractText(json['market']),
      grade: _extractText(json['grade']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'spice': spice,
      'priceType': priceType,
      'priceDate': priceDate.toIso8601String(),
      'avgPrice': avgPrice,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'market': market,
      'grade': grade,
    };
  }

  /// Extracts the human-readable spice name.
  ///
  /// API can return:
  ///
  /// "Small Cardamom"
  ///
  /// OR:
  ///
  /// {
  ///   "id": 1,
  ///   "name": "Small Cardamom",
  ///   "slug": "small-cardamom",
  ///   "category": "Cardamom"
  /// }
  static String _extractSpiceName(dynamic value) {
    if (value == null) {
      return 'Unknown Spice';
    }

    // Already a simple string.
    if (value is String) {
      return value.trim().isEmpty ? 'Unknown Spice' : value.trim();
    }

    // API returned a spice object.
    if (value is Map) {
      final name = value['name'];

      if (name != null && name.toString().trim().isNotEmpty) {
        return name.toString().trim();
      }

      // Fallbacks in case the API changes.
      final title = value['title'];

      if (title != null && title.toString().trim().isNotEmpty) {
        return title.toString().trim();
      }

      final slug = value['slug'];

      if (slug != null && slug.toString().trim().isNotEmpty) {
        return slug.toString().trim();
      }
    }

    return 'Unknown Spice';
  }

  /// Converts an API value into readable text.
  static String? _extractText(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is String) {
      final text = value.trim();

      if (text.isEmpty || text == '-') {
        return null;
      }

      return text;
    }

    if (value is Map) {
      final name = value['name'];

      if (name != null && name.toString().trim().isNotEmpty) {
        return name.toString().trim();
      }

      final title = value['title'];

      if (title != null && title.toString().trim().isNotEmpty) {
        return title.toString().trim();
      }
    }

    return value.toString();
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse('$value') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse('$value') ?? 0;
  }

  static double? _nullableDouble(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse('$value');
  }

  static String _string(dynamic value) {
    if (value == null) {
      return '';
    }

    return value.toString().trim();
  }

  static DateTime _toDate(dynamic value) {
    if (value is DateTime) {
      return value;
    }

    return DateTime.tryParse('$value') ?? DateTime.now();
  }
}
