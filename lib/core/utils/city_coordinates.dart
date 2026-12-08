import 'safe_location.dart';

class CityCoordinates {
  const CityCoordinates._();

  static const _points = <String, ({double lat, double lng})>{
    'curitiba_pr': (lat: -25.4284, lng: -49.2733),
    'sao paulo_sp': (lat: -23.5505, lng: -46.6333),
    'rio de janeiro_rj': (lat: -22.9068, lng: -43.1729),
    'belo horizonte_mg': (lat: -19.9167, lng: -43.9345),
    'brasilia_df': (lat: -15.7939, lng: -47.8828),
    'porto alegre_rs': (lat: -30.0346, lng: -51.2177),
    'florianopolis_sc': (lat: -27.5954, lng: -48.5480),
    'vitoria_es': (lat: -20.3155, lng: -40.3128),
    'goiania_go': (lat: -16.6869, lng: -49.2648),
    'campo grande_ms': (lat: -20.4697, lng: -54.6201),
    'cuiaba_mt': (lat: -15.6014, lng: -56.0979),
    'salvador_ba': (lat: -12.9777, lng: -38.5016),
    'recife_pe': (lat: -8.0476, lng: -34.8770),
    'fortaleza_ce': (lat: -3.7319, lng: -38.5267),
    'natal_rn': (lat: -5.7793, lng: -35.2009),
    'joao pessoa_pb': (lat: -7.1195, lng: -34.8450),
    'maceio_al': (lat: -9.6498, lng: -35.7089),
    'aracaju_se': (lat: -10.9472, lng: -37.0731),
    'teresina_pi': (lat: -5.0919, lng: -42.8034),
    'sao luis_ma': (lat: -2.5307, lng: -44.3068),
    'belem_pa': (lat: -1.4558, lng: -48.4902),
    'macapa_ap': (lat: 0.0349, lng: -51.0694),
    'manaus_am': (lat: -3.1190, lng: -60.0217),
    'boa vista_rr': (lat: 2.8235, lng: -60.6758),
    'rio branco_ac': (lat: -9.9754, lng: -67.8243),
    'porto velho_ro': (lat: -8.7608, lng: -63.8999),
    'palmas_to': (lat: -10.1840, lng: -48.3336),
  };

  static ApproximateLocation? approximateFor({
    required String city,
    required String state,
  }) {
    final point = _points['${_normalize(city)}_${state.trim().toLowerCase()}'];
    if (point == null) return null;
    return SafeLocation.approximate(
      latitude: point.lat,
      longitude: point.lng,
    );
  }

  static String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[áàãâä]'), 'a')
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[íìîï]'), 'i')
        .replaceAll(RegExp(r'[óòõôö]'), 'o')
        .replaceAll(RegExp(r'[úùûü]'), 'u')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'\s+'), ' ');
  }
}
