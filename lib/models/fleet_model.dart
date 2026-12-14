
class FleetModel {
  final String plateNumber;
  final String routeName;

  const FleetModel({
    required this.plateNumber,
    required this.routeName,
  });

  Map<String, dynamic> toJson() {
    return {
      'plate_number': plateNumber,
      'route_name': routeName,
    };
  }

  factory FleetModel.fromJson(Map<String, dynamic> json) {
    return FleetModel(
      plateNumber: json['plate_number'] as String,
      routeName: json['route_name'] as String,
    );
  }
}

// Data sementara sebelum integrasi CRUD armada.
const List<FleetModel> availableFleets = [
  FleetModel(
    plateNumber: 'D 1234 ABC',
    routeName: 'Stasiun Hall - Gunung Batu',
  ),
];