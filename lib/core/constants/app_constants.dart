class AppConstants {
  const AppConstants._();

  static const appName = 'RareGister';
  static const maxPostImages = 6;
  static const maxImageBytes = 7 * 1024 * 1024;
  static const pageSize = 12;
  static const usernamePattern = r'^[a-zA-Z0-9_\.]{3,24}$';
  static const adminUserIds = <String>{
    // Coloque aqui seu UUID do Supabase Auth, se quiser liberar admin pelo app.
    // Ex.: '00000000-0000-0000-0000-000000000000',
    '0d1b7b14-56c3-4d40-b0b8-d4870846c8d3',
  };
  static const adminEmails = <String>{
    // Coloque aqui seu e-mail, se quiser liberar admin pelo app.
    // Ex.: 'voce@email.com',
    'raphael.palhares1006@gmail.com',
  };

  static const carCategories = [
    'Classico',
    'Esportivo',
    'Supercarro',
    'Hipercarro',
    'JDM',
    'Muscle',
    'Luxo',
    'Modificado',
    'Off-road',
    'Prototipo',
    'Outro',
  ];

  static const rarities = [
    'Comum',
    'Incomum',
    'Raro',
    'Muito raro',
    'Lendario',
  ];

  static const highlights = [
    'Top do mês',
    'JDM',
    'Clássicos',
    'Supercarros',
    'Modificados',
    'Eventos',
    'Perto de você',
  ];

  static const boostPlans = [
    BoostPlan.free(),
  ];

  static bool isLocalAdmin({String? userId, String? email}) {
    final normalizedEmail = email?.trim().toLowerCase();
    return (userId != null && adminUserIds.contains(userId)) ||
        (normalizedEmail != null && adminEmails.contains(normalizedEmail));
  }

  static String categoryLabel(String value) => switch (value) {
        'Classico' => 'Clássico',
        'Prototipo' => 'Protótipo',
        _ => value,
      };

  static String rarityLabel(String value) => switch (value) {
        'Lendario' => 'Lendário',
        _ => value,
      };
}

class BoostPlan {
  const BoostPlan({
    required this.amount,
    required this.visibilityWeight,
    required this.label,
  });

  const BoostPlan.free()
      : amount = 0,
        visibilityWeight = 0,
        label = 'Gratuito';

  const BoostPlan.paid(this.amount, this.visibilityWeight) : label = 'Pago';

  final int amount;
  final int visibilityWeight;
  final String label;

  String get displayLabel => amount == 0 ? label : 'R\$ $amount';
}
