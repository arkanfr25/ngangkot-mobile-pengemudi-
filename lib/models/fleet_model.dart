
class FleetModel {
  final int id;
  final String plateNumber;
  final String routeName;

  const FleetModel({
    required this.id,
    required this.plateNumber,
    required this.routeName,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plate_number': plateNumber,
      'route_name': routeName,
    };
  }

  factory FleetModel.fromJson(Map<String, dynamic> json) {
    final plateNumber = json['plate_number'] as String;

    // Kompatibilitas dengan data armada lama
    // yang belum memiliki ID.
    final id = json['id'] as int? ??
        (plateNumber == 'D 1234 ABC' ? 1 : null);

    if (id == null) {
      throw const FormatException('ID armada tidak tersedia.');
    }

    return FleetModel(
      id: id,
      plateNumber: plateNumber,
      routeName: json['route_name'] as String,
    );
  }
}

// Data sementara sebelum integrasi CRUD armada.
const List<FleetModel> availableFleets = [
  FleetModel(
    id: 1,
    plateNumber: 'D 1234 ABC',
    routeName: 'Stasiun Hall - Gunung Batu',
  ),
];
