import '../../../core/data/child.dart';
import '../../../core/utils/json.dart';

class LatLngValue {
  const LatLngValue(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  static LatLngValue? tryParse(J? j) {
    if (j == null) return null;
    final lat = j.dbl('latitude');
    final lng = j.dbl('longitude');
    if (lat == null || lng == null || (lat == 0 && lng == 0)) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return LatLngValue(lat, lng);
  }
}

class HomeLocationData {
  const HomeLocationData({
    this.isSet = false,
    this.home,
    this.address,
    this.area,
    this.street,
    this.tuition,
    this.distanceFromTuitionM,
    this.siblings = const [],
    this.maxAccuracyM = 100,
    this.minDistanceFromTuitionM = 150,
  });

  final bool isSet;
  final LatLngValue? home;
  final String? address;
  final String? area;
  final String? street;
  final LatLngValue? tuition;
  final int? distanceFromTuitionM;
  final List<Child> siblings;
  final double maxAccuracyM;
  final double minDistanceFromTuitionM;

  String get addressLine => [address, street, area].whereType<String>().join(', ');

  factory HomeLocationData.fromJson(J j) {
    final home = j.obj('home');
    final rules = j.obj('rules');
    final point = LatLngValue.tryParse(home);
    return HomeLocationData(
      isSet: home.boolean('is_set') && point != null,
      home: point,
      address: home.str('address'),
      area: home.str('area'),
      street: home.str('street'),
      tuition: LatLngValue.tryParse(j.objOrNull('tuition')),
      distanceFromTuitionM: j.integer('distance_from_tuition_m'),
      siblings: Child.listFrom(j, 'siblings'),
      maxAccuracyM: rules.dbl('max_accuracy_m') ?? 100,
      minDistanceFromTuitionM: rules.dbl('min_distance_from_tuition_m') ?? 150,
    );
  }
}
