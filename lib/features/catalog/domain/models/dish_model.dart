enum DishTagType { diet, flavor }

class DishTag {
  final String id;
  final String label;
  final DishTagType type;

  const DishTag({
    required this.id,
    required this.label,
    required this.type,
  });
}

enum DishCategory {
  starter('Starter'),
  main('Main'),
  dessert('Dessert'),
  side('Side'),
  special('Special');

  final String label;
  const DishCategory(this.label);
}

class Dish {
  final String id;
  final String name;
  final double price;
  final String description;
  final DishCategory category;
  final String image;
  final List<String> allergens;
  final List<DishTag> tags;
  final List<String> pairingWineIds;

  const Dish({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.allergens,
    required this.tags,
    required this.pairingWineIds,
  });
}
