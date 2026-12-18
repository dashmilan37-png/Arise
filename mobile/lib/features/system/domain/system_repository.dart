enum Source { simulated, live }

class Service {
  const Service(this.name, this.source);
  final String name;
  final Source source;
}

abstract interface class SystemRepository {
  List<Service> get services;
}
