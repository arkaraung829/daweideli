import '../models/delivery_order.dart';

/// Well-known Dawei locations. Used as quick-pick presets for the A/B picker
/// (and as preview data before the live Google Map pin-drop is wired).
/// Coordinates are approximate — refine against the real map in the field.
class DaweiPlace {
  final String name;
  final String nameMy;
  final double lat;
  final double lng;
  const DaweiPlace(this.name, this.nameMy, this.lat, this.lng);

  GeoPoint toPoint({String? phone, String? note}) =>
      GeoPoint(lat, lng, label: name, phone: phone, note: note);
}

const daweiPlaces = <DaweiPlace>[
  DaweiPlace('Myoma Market', 'မြို့မဈေး', 14.0820, 98.1960),
  DaweiPlace('Dawei General Hospital', 'ထားဝယ်ဆေးရုံ', 14.0905, 98.2010),
  DaweiPlace('Dawei Jetty', 'ထားဝယ်ဆိပ်ကမ်း', 14.0700, 98.2100),
  DaweiPlace('Shin Mote Htee Pagoda', 'ရှင်မုတ္ထီးဘုရား', 14.0850, 98.1900),
  DaweiPlace('Dawei University', 'ထားဝယ်တက္ကသိုလ်', 14.1010, 98.1790),
  DaweiPlace('Sin Phyu Taung', 'ဆင်ဖြူတောင်', 14.0760, 98.1880),
];

/// Rough centre of Dawei town for initial map camera.
const daweiCenterLat = 14.0830;
const daweiCenterLng = 98.1970;
