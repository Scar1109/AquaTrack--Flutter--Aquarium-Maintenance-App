class WaterTestLogModel {
  final String id;
  final String pondId;
  final String userId;
  final DateTime timestamp;
  final double? nitrate; // ppm
  final double? ph;
  final double? ammonia; // ppm
  final double? temperature; // Celsius
  final String? notes;
  final String? imageUrl;

  WaterTestLogModel({
    required this.id,
    required this.pondId,
    required this.userId,
    required this.timestamp,
    this.nitrate,
    this.ph,
    this.ammonia,
    this.temperature,
    this.notes,
    this.imageUrl,
  });

  WaterTestLogModel copyWith({
    String? id,
    String? pondId,
    String? userId,
    DateTime? timestamp,
    double? nitrate,
    double? ph,
    double? ammonia,
    double? temperature,
    String? notes,
    String? imageUrl,
  }) {
    return WaterTestLogModel(
      id: id ?? this.id,
      pondId: pondId ?? this.pondId,
      userId: userId ?? this.userId,
      timestamp: timestamp ?? this.timestamp,
      nitrate: nitrate ?? this.nitrate,
      ph: ph ?? this.ph,
      ammonia: ammonia ?? this.ammonia,
      temperature: temperature ?? this.temperature,
      notes: notes ?? this.notes,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  factory WaterTestLogModel.fromMap(Map<String, dynamic> map, String id) {
    return WaterTestLogModel(
      id: id,
      pondId: map['pondId'] ?? '',
      userId: map['userId'] ?? '',
      timestamp: map['timestamp'] != null ? DateTime.parse(map['timestamp'].toString()) : DateTime.now(),
      nitrate: map['nitrate']?.toDouble(),
      ph: map['ph']?.toDouble(),
      ammonia: map['ammonia']?.toDouble(),
      temperature: map['temperature']?.toDouble(),
      notes: map['notes'],
      imageUrl: map['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pondId': pondId,
      'userId': userId,
      'timestamp': timestamp.toIso8601String(),
      'nitrate': nitrate,
      'ph': ph,
      'ammonia': ammonia,
      'temperature': temperature,
      'notes': notes,
      'imageUrl': imageUrl,
    };
  }
}
