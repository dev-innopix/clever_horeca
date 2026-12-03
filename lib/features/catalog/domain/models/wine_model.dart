enum WineColor {
  red('Red'),
  white('White'),
  rose('Rosé'),
  sparkling('Sparkling');

  final String label;
  const WineColor(this.label);
}

enum WineStyle {
  light('Light'),
  bold('Bold'),
  fruity('Fruity'),
  dry('Dry'),
  sweet('Sweet'),
  mineral('Mineral');

  final String label;
  const WineStyle(this.label);
}

class Wine {
  final String id;
  final String name;
  final String producer;
  final String producerDescription;
  final String producerImage;
  final String region;
  final String country;
  final List<String> grapes;
  final String vintage;
  final WineColor color;
  final WineStyle style;
  final double? priceGlass;
  final double priceBottle;
  final String description;
  final String pairingPitch;
  final String image;
  final int bodyScore; // 0..100
  final int acidityScore; // 0..100
  final List<String> tags;

  const Wine({
    required this.id,
    required this.name,
    required this.producer,
    required this.producerDescription,
    required this.producerImage,
    required this.region,
    required this.country,
    required this.grapes,
    required this.vintage,
    required this.color,
    required this.style,
    this.priceGlass,
    required this.priceBottle,
    required this.description,
    required this.pairingPitch,
    required this.image,
    required this.bodyScore,
    required this.acidityScore,
    this.tags = const [],
  });
}
