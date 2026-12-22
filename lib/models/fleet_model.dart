class FleetModel {
  final int id;
  final int? trayekId;
  final String plateNumber;
  final String routeName;

  const FleetModel({
    required this.id,
    required this.plateNumber,
    required this.routeName,
    this.trayekId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'trayek_id': trayekId,
        'plate_number': plateNumber,
        'route_name': routeName,
      };

  factory FleetModel.fromJson(Map<String, dynamic> json) => FleetModel(
        id: json['id'] as int,
        trayekId: int.tryParse('${json['trayek_id']}'),
        plateNumber: json['plate_number'] as String,
        routeName: json['route_name'] as String,
      );
}