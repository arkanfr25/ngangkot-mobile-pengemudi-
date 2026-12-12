class RouteModel {
  final String name;
  final String description;

  const RouteModel(this.name, this.description);
}

const availableRoutes = <RouteModel>[
  RouteModel('Cicaheum – Ledeng', 'Trayek utama'),
  RouteModel('Stasiun Hall – Dago', 'Trayek alternatif'),
  RouteModel('Ciroyom – Antapani', 'Trayek alternatif'),
];
