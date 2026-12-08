import '../models/delivery_order.dart';

/// Well-known Dawei locations — used for instant local search suggestions
/// (alongside geocoding and the user's saved places / recents).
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
  DaweiPlace('Dawei Airport', 'ထားဝယ်လေဆိပ်', 14.1039, 98.2036),
  DaweiPlace('Dawei Bus Station', 'ထားဝယ်ကားဂိတ်', 14.0930, 98.1960),
  DaweiPlace('Dawei Railway Station', 'ထားဝယ်ဘူတာ', 14.0995, 98.1920),
  DaweiPlace('Hotel Dawei', 'ဟိုတယ်ထားဝယ်', 14.0848, 98.1972),
  DaweiPlace('Maungmagan Beach', 'မောင်းမကန်ကမ်းခြေ', 14.0840, 98.1200),
  DaweiPlace('City Hall', 'မြို့တော်ခန်းမ', 14.0835, 98.1955),
  DaweiPlace('Payar Gyi Pagoda', 'ဘုရားကြီး', 14.0790, 98.1930),
  DaweiPlace(' Zay Gyi (Central Market)', 'ဈေးကြီး', 14.0818, 98.1958),
  DaweiPlace('Technological University', 'နည်းပညာတက္ကသိုလ်', 14.0700, 98.1700),
  DaweiPlace('Dawei Stadium', 'အားကစားကွင်း', 14.0880, 98.1990),
];

/// Rough centre of Dawei town for initial map camera.
const daweiCenterLat = 14.0830;
const daweiCenterLng = 98.1970;
