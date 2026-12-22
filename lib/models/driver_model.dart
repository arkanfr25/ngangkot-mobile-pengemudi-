class DriverModel {
  final String name, email, phone, city, nomorSim, alamat, status;

  const DriverModel({
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    this.nomorSim = '',
    this.alamat = '',
    this.status = 'pending',
  });

  factory DriverModel.fromJson(Map<String, dynamic> j) => DriverModel(
        name: j['name'] ?? '',
        email: j['email'] ?? '',
        phone: j['phone'] ?? '',
        city: j['city'] ?? '',
        nomorSim: j['nomor_sim'] ?? '',
        alamat: j['alamat'] ?? '',
        status: j['status'] ?? 'pending',
      );
}