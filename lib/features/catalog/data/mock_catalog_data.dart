import '../domain/models/dish_model.dart';
import '../domain/models/learning_model.dart';
import '../domain/models/library_model.dart';
import '../domain/models/wine_model.dart';

abstract final class MockCatalogData {
  static const DishTag richTag =
      DishTag(id: 't_rich', label: 'Rich', type: DishTagType.flavor);
  static const DishTag umamiTag =
      DishTag(id: 't_umami', label: 'Umami', type: DishTagType.flavor);
  static const DishTag citrusTag =
      DishTag(id: 't_citrus', label: 'Citrus', type: DishTagType.flavor);
  static const DishTag sweetTag =
      DishTag(id: 't_sweet', label: 'Sweet', type: DishTagType.flavor);
  static const DishTag gfTag =
      DishTag(id: 't_gf', label: 'Gluten Free', type: DishTagType.diet);
  static const DishTag lfTag =
      DishTag(id: 't_lf', label: 'Lactose Free', type: DishTagType.diet);
  static const DishTag veganTag =
      DishTag(id: 't_vegan', label: 'Vegan', type: DishTagType.diet);

  static const List<Wine> wines = [
    Wine(
      id: 'w1',
      name: 'Baron de Lior Reserva',
      producer: 'Bodegas Lior',
      producerDescription:
          'Bodegas Lior is a 5th generation family estate in Rioja. Famous for high-altitude vineyards that bring vibrant freshness to the traditional oak-aged Rioja Reserva style.',
      producerImage:
          'https://images.unsplash.com/photo-1560493676-04071c5f467b?auto=format&fit=crop&q=80&w=800',
      region: 'Rioja',
      country: 'Spain',
      grapes: ['Tempranillo', 'Graciano'],
      vintage: '2015',
      color: WineColor.red,
      style: WineStyle.bold,
      priceGlass: 12.5,
      priceBottle: 65,
      description:
          'Deep ruby color with complex aromas of ripe black fruit, mocha, and toasted oak. Silky tannin structure with a persistent, velvety finish.',
      pairingPitch:
          'The maturity and subtle oak structure harmonize effortlessly with marbled beef and earthy mushrooms.',
      image:
          'https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?auto=format&fit=crop&q=80&w=600',
      bodyScore: 85,
      acidityScore: 50,
      tags: ['Reserva', 'Oak Aged'],
    ),
    Wine(
      id: 'w2',
      name: 'Vino di Fiori Rosato',
      producer: 'Tenuta Fiori',
      producerDescription:
          'Tenuta Fiori is a 100% organic and sustainable winery located near Treviso, practicing minimal-intervention viticulture to preserve delicate aromatics.',
      producerImage:
          'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?auto=format&fit=crop&q=80&w=800',
      region: 'Veneto',
      country: 'Italy',
      grapes: ['Glera', 'Pinot Nero'],
      vintage: '2022',
      color: WineColor.rose,
      style: WineStyle.fruity,
      priceGlass: 9.5,
      priceBottle: 48,
      description:
          'Organic pale rosé with lifted notes of wild strawberries, white peach, and acacia blossoms. Crisp, refreshing, and delicately dry.',
      pairingPitch:
          'Bright red berry acidity lifts the palate and pairs effortlessly with delicate seafood.',
      image:
          'https://images.unsplash.com/photo-1585553616435-2dc0a54e271d?auto=format&fit=crop&q=80&w=600',
      bodyScore: 35,
      acidityScore: 75,
      tags: ['Organic', 'Vegan'],
    ),
    Wine(
      id: 'w3',
      name: 'Château Lumière Brut',
      producer: 'Maison Lumière',
      producerDescription:
          'Based in Épernay, Maison Lumière crafts terroir-driven Champagnes with low dosage to celebrate mineral precision and fine mousse.',
      producerImage:
          'https://images.unsplash.com/photo-1598153346810-860daa0d6cad?auto=format&fit=crop&q=80&w=800',
      region: 'Champagne',
      country: 'France',
      grapes: ['Pinot Noir', 'Chardonnay', 'Meunier'],
      vintage: 'NV',
      color: WineColor.sparkling,
      style: WineStyle.mineral,
      priceBottle: 110,
      description:
          'Extra Brut Champagne offering razor-sharp acidity, persistent pin-point bubbles, brioche, toasted hazelnut, and candied citrus zest.',
      pairingPitch:
          'Ultimate luxury pairing. Crisp acidity and fine mousse cut cleanly through rich sauces.',
      image:
          'https://images.unsplash.com/photo-1594406357463-b6574f260341?auto=format&fit=crop&q=80&w=600',
      bodyScore: 55,
      acidityScore: 92,
      tags: ['Premier Cru'],
    ),
    Wine(
      id: 'w4',
      name: 'Cape Sun Chenin',
      producer: 'Sunny Vineyards',
      producerDescription:
          'Sunny Vineyards crafts minimal-intervention wines from bush-vine Chenin Blanc blocks in Paarl, fermenting in neutral French oak.',
      producerImage:
          'https://images.unsplash.com/photo-1528823872056-8c0316be25b9?auto=format&fit=crop&q=80&w=800',
      region: 'Paarl',
      country: 'South Africa',
      grapes: ['Chenin Blanc'],
      vintage: '2024',
      color: WineColor.white,
      style: WineStyle.fruity,
      priceGlass: 10.5,
      priceBottle: 52,
      description:
          'Vibrant and textured white wine showing yellow apple, beeswax, quince, and subtle warming spice from lees aging.',
      pairingPitch:
          'Generous enough for butter-poached fish while bright enough to keep every bite fresh.',
      image:
          'https://images.unsplash.com/photo-1606758696839-a6813358043c?auto=format&fit=crop&q=80&w=600',
      bodyScore: 60,
      acidityScore: 78,
      tags: ['Sustainable'],
    ),
    Wine(
      id: 'w5',
      name: 'Sierra Blanca',
      producer: 'Montaña Alta',
      producerDescription:
          'Montaña Alta is a boutique hillside collective in Rioja dedicated to rare indigenous white mutations grown at 700 meters elevation.',
      producerImage:
          'https://images.unsplash.com/photo-1504279577054-acfeccf8ac52?auto=format&fit=crop&q=80&w=800',
      region: 'Rioja',
      country: 'Spain',
      grapes: ['Tempranillo Blanco'],
      vintage: '2023',
      color: WineColor.white,
      style: WineStyle.dry,
      priceGlass: 8.5,
      priceBottle: 42,
      description:
          'A rare white mutation of Tempranillo. Expressive aromas of white nectarine, lime blossom, and crisp orchard pear.',
      pairingPitch:
          'An intriguing tableside conversation starter with vibrant citrus lift for delicate fish.',
      image:
          'https://images.unsplash.com/photo-1572569022788-e29f1d9326d9?auto=format&fit=crop&q=80&w=600',
      bodyScore: 45,
      acidityScore: 84,
      tags: ['Rare Grape'],
    ),
    Wine(
      id: 'w6',
      name: 'Oro Viejo Viura',
      producer: 'Bodegas Lior',
      producerDescription:
          'Bodegas Lior is a 5th generation family estate in Rioja. Famous for high-altitude vineyards that bring vibrant freshness to the traditional oak-aged Rioja Reserva style.',
      producerImage:
          'https://images.unsplash.com/photo-1560493676-04071c5f467b?auto=format&fit=crop&q=80&w=800',
      region: 'Rioja',
      country: 'Spain',
      grapes: ['Viura'],
      vintage: '2021',
      color: WineColor.white,
      style: WineStyle.bold,
      priceBottle: 58,
      description:
          'Barrel-fermented white Rioja with creamy texture, roasted almond, vanilla bean, baked pear, and long savory finish.',
      pairingPitch:
          'Drinks with the breadth of a light red—ideal alongside truffle foam or wild mushroom risotto.',
      image:
          'https://images.unsplash.com/photo-1559563362-c667ba5f5480?auto=format&fit=crop&q=80&w=600',
      bodyScore: 80,
      acidityScore: 68,
      tags: ['Barrel Aged'],
    ),
    Wine(
      id: 'w7',
      name: 'Preiner Welschriesling',
      producer: 'Weingut Preiner',
      producerDescription:
          'A family-run Austrian estate in Burgenland specializing in mineral-driven, bone-dry white wines.',
      producerImage:
          'https://images.unsplash.com/photo-1533090631333-e64da747d4cf?auto=format&fit=crop&q=80&w=800',
      region: 'Burgenland',
      country: 'Austria',
      grapes: ['Welschriesling'],
      vintage: '2023',
      color: WineColor.white,
      style: WineStyle.light,
      priceGlass: 9.0,
      priceBottle: 45,
      description:
          'Zippy, crystalline Austrian white with green apple, white pepper, and stony minerality.',
      pairingPitch:
          'The ultimate palate cleanser for creamy purées and seared shellfish.',
      image:
          'https://images.unsplash.com/photo-1506377247377-2a5b3b417ebb?auto=format&fit=crop&q=80&w=600',
      bodyScore: 30,
      acidityScore: 90,
      tags: ['Mineral'],
    ),
  ];

  static const List<Dish> dishes = [
    Dish(
      id: 'd1',
      name: 'Pan-Seared Scallops',
      price: 24,
      description:
          'Hand-dived scallops served with silky cauliflower purée and black truffle foam.',
      category: DishCategory.starter,
      image:
          'https://images.unsplash.com/photo-1626645738196-c2a7c87a8f58?auto=format&fit=crop&q=80&w=800',
      allergens: ['Molluscs', 'Dairy'],
      tags: [richTag, umamiTag, gfTag],
      pairingWineIds: ['w7', 'w3', 'w6'],
    ),
    Dish(
      id: 'd2',
      name: 'Wagyu Beef Carpaccio',
      price: 28,
      description:
          'Thinly sliced A5 Wagyu with aged parmesan shavings, capers, and cold-pressed olive oil.',
      category: DishCategory.starter,
      image:
          'https://images.unsplash.com/photo-1544025162-d76690b67f61?auto=format&fit=crop&q=80&w=800',
      allergens: ['Dairy'],
      tags: [richTag, gfTag],
      pairingWineIds: ['w1', 'w3', 'w6'],
    ),
    Dish(
      id: 'd3',
      name: 'Roasted Seabass',
      price: 32,
      description:
          'Whole wild fillet finished with lemon butter emulsion and charred seasonal greens.',
      category: DishCategory.main,
      image:
          'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&q=80&w=800',
      allergens: ['Fish', 'Dairy'],
      tags: [citrusTag, lfTag],
      pairingWineIds: ['w5', 'w4', 'w2'],
    ),
    Dish(
      id: 'd4',
      name: 'Wild Mushroom Risotto',
      price: 26,
      description:
          'Slow-simmered Arborio rice with roasted porcini mushrooms and crisp aged parmesan.',
      category: DishCategory.main,
      image:
          'https://images.unsplash.com/photo-1476124369491-e7addf5db371?auto=format&fit=crop&q=80&w=800',
      allergens: ['Dairy'],
      tags: [richTag, umamiTag, gfTag],
      pairingWineIds: ['w6', 'w1', 'w4'],
    ),
    Dish(
      id: 'd5',
      name: 'Dark Chocolate Ganache',
      price: 15,
      description:
          '70% single-origin dark chocolate tart with sea salt flakes and hazelnut praline.',
      category: DishCategory.dessert,
      image:
          'https://images.unsplash.com/photo-1578985545062-69928b1d9587?auto=format&fit=crop&q=80&w=800',
      allergens: ['Dairy', 'Nuts'],
      tags: [sweetTag, richTag],
      pairingWineIds: ['w1', 'w3'],
    ),
    Dish(
      id: 'd6',
      name: 'Truffle Pommes Purée',
      price: 11,
      description:
          'Whipped Yukon Gold potatoes infused with cultured butter and winter truffle.',
      category: DishCategory.side,
      image:
          'https://images.unsplash.com/photo-1518013431117-eb1465fa5752?auto=format&fit=crop&q=80&w=800',
      allergens: ['Dairy'],
      tags: [richTag, gfTag],
      pairingWineIds: ['w6', 'w4'],
    ),
    Dish(
      id: 'd7',
      name: 'Chef Tasting Oyster Trio',
      price: 29,
      description:
          'Three freshly shucked Gillardeau oysters with champagne mignonette and finger lime.',
      category: DishCategory.special,
      image:
          'https://images.unsplash.com/photo-1551248429-40975aa4de74?auto=format&fit=crop&q=80&w=800',
      allergens: ['Molluscs'],
      tags: [citrusTag, lfTag, gfTag],
      pairingWineIds: ['w3', 'w7', 'w5'],
    ),
  ];

  static const List<LearningTrack> learningTracks = [
    LearningTrack(
      id: 'track1',
      title: 'Wine Fundamentals',
      subtitle: 'Flashcard Trainer: Grapes & Regions',
      bannerImage:
          'https://images.unsplash.com/photo-1506377247377-2a5b3b417ebb?auto=format&fit=crop&q=80&w=800',
      modules: [
        LearningModule(
          id: 'm1-1',
          title: 'Noble Grapes Flashcards',
          description:
              'Flip through key tasting notes, tannin levels, and regions for classic grape varieties.',
          format: ModuleFormat.flashcard,
          durationLabel: '4 Cards',
          xp: 50,
          thumbnailUrl:
              'https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?auto=format&fit=crop&q=80&w=600',
          flashcards: [
            FlashcardItem(
              front: 'Tempranillo',
              back: 'Red • Spain (Rioja). Medium-high tannin, black cherry, leather, and vanilla oak.',
              hint: 'Signature grape of Baron de Lior Reserva',
            ),
            FlashcardItem(
              front: 'Chenin Blanc',
              back: 'White • Loire & South Africa. High acidity with yellow apple, quince, and beeswax.',
              hint: 'Used in Cape Sun Chenin',
            ),
            FlashcardItem(
              front: 'Viura (Macabeo)',
              back: 'White • Rioja. Takes beautifully to barrel aging with creamy pear and toasted almond notes.',
              hint: 'Used in Oro Viejo Viura',
            ),
            FlashcardItem(
              front: 'Welschriesling',
              back: 'White • Austria (Burgenland). Unrelated to Rhine Riesling; crisp green apple and white pepper.',
              hint: 'Ultimate palate cleanser',
            ),
          ],
        ),
        LearningModule(
          id: 'm1-2',
          title: 'Chardonnay vs. Chenin Blanc',
          description:
              'Understand how winemaking choices like lees stirring and oak aging shape white wine texture.',
          format: ModuleFormat.video,
          durationLabel: '2 min',
          xp: 40,
          thumbnailUrl:
              'https://images.unsplash.com/photo-1572569022788-e29f1d9326d9?auto=format&fit=crop&q=80&w=600',
          articleParagraphs: [
            'Both Chardonnay and Chenin Blanc respond strongly to terroir and cellar decisions.',
            'Neutral oak fermentation adds roundness and toasted spice without masking orchard fruit.',
            'Tableside tip: Suggest barrel-aged whites to guests who usually drink light reds with seafood or mushrooms.',
          ],
        ),
        LearningModule(
          id: 'm1-3',
          title: 'Palate & Tannin Quiz',
          description: 'Test your knowledge of structure and acidity.',
          format: ModuleFormat.quiz,
          durationLabel: '1 min',
          xp: 100,
          thumbnailUrl:
              'https://images.unsplash.com/photo-1560493676-04071c5f467b?auto=format&fit=crop&q=80&w=600',
          quizData: QuizQuestion(
            question:
                'Which pairing principle best explains why Brut Champagne works with Pan-Seared Scallops in truffle foam?',
            options: [
              'High tannin softens seafood',
              'Crisp acidity and bubbles cleanse rich fats',
              'Residual sugar masks umami',
              'Warm alcohol enhances cold dishes',
            ],
            correctIndex: 1,
          ),
        ),
      ],
    ),
    LearningTrack(
      id: 'track2',
      title: 'Service Excellence',
      subtitle: 'Service Protocols & Smart Upselling',
      bannerImage:
          'https://images.unsplash.com/photo-1556910103-1c02745a30bf?auto=format&fit=crop&q=80&w=800',
      modules: [
        LearningModule(
          id: 'm2-1',
          title: 'The Bridge Upsell Method',
          description:
              'Elevate guest experience by connecting familiar preferences to higher-character bottles.',
          format: ModuleFormat.article,
          durationLabel: '3 min',
          xp: 60,
          thumbnailUrl:
              'https://images.unsplash.com/photo-1559339352-11d035aa65de?auto=format&fit=crop&q=80&w=600',
          articleParagraphs: [
            'Upselling is about enhancing the guest experience—never pushing price for its own sake.',
            'Use what the guest already enjoys as a bridge: "If you normally enjoy Pinot Grigio, you will love Sierra Blanca for its crisp citrus and unique Rioja character."',
            'Sell the dish match, not just the bottle: describe how acidity or texture unlocks the flavors on their plate.',
          ],
        ),
        LearningModule(
          id: 'm2-2',
          title: 'Decanting Mature Vintages',
          description: 'When to decant for sediment vs. aeration.',
          format: ModuleFormat.article,
          durationLabel: '2 min',
          xp: 45,
          thumbnailUrl:
              'https://images.unsplash.com/photo-1598153346810-860daa0d6cad?auto=format&fit=crop&q=80&w=600',
          articleParagraphs: [
            'For wines older than 10 years, decant immediately before service solely to separate fine sediment.',
            'Avoid leaving mature vintages in a wide decanter for hours—delicate tertiary aromas can fade quickly.',
            'Young bold reds (like young Tempranillo or Cabernet) benefit from 30–60 minutes of aeration.',
          ],
        ),
      ],
    ),
  ];

  static const List<LibraryArticle> libraryArticles = [
    LibraryArticle(
      id: 'lib1',
      title: 'Tempranillo',
      excerpt: 'Spain’s flagship red grape balancing dark cherry fruit with savory oak.',
      category: LibraryCategory.grape,
      imageUrl:
          'https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?auto=format&fit=crop&q=80&w=600',
      readTime: '3 min read',
      body: [
        'Tempranillo derives its name from "temprano" (early), as it ripens earlier than most Spanish red varietals.',
        'In Rioja, long aging in American and French oak yields classic Reserva and Gran Reserva expressions layered with leather, dill, cedar, and dried fig.',
      ],
    ),
    LibraryArticle(
      id: 'lib2',
      title: 'Rioja Alta & Alavesa',
      excerpt: 'High-elevation calcareous clay soils delivering elegance and longevity.',
      category: LibraryCategory.region,
      imageUrl:
          'https://images.unsplash.com/photo-1560493676-04071c5f467b?auto=format&fit=crop&q=80&w=600',
      readTime: '4 min read',
      body: [
        'Sheltered by the Sierra Cantabria mountains, Rioja’s elevated vineyards enjoy cool nights that preserve natural acidity.',
        'Understanding Crianza, Reserva, and Gran Reserva aging tiers helps staff communicate value effortlessly tableside.',
      ],
    ),
    LibraryArticle(
      id: 'lib3',
      title: 'Two-Step Waiter’s Key',
      excerpt: 'Clean capsule removal and effortless double-hinge cork extraction.',
      category: LibraryCategory.tool,
      imageUrl:
          'https://images.unsplash.com/photo-1559563362-c667ba5f5480?auto=format&fit=crop&q=80&w=600',
      readTime: '2 min read',
      body: [
        'Cut cleanly beneath the second lip of the bottle neck to avoid foil contact during pouring.',
        'Insert the worm slightly off-center, engage the first notch to lift halfway, then finish smoothly with the second hinge.',
      ],
    ),
    LibraryArticle(
      id: 'lib4',
      title: 'Champagne Dosage Tiers',
      excerpt: 'From Brut Nature to Demi-Sec: decoding sweetness on the label.',
      category: LibraryCategory.region,
      imageUrl:
          'https://images.unsplash.com/photo-1594406357463-b6574f260341?auto=format&fit=crop&q=80&w=600',
      readTime: '3 min read',
      body: [
        'Extra Brut contains 0–6 g/L of residual sugar, highlighting chalky minerality and razor-sharp citrus tension.',
        'Brut allows up to 12 g/L, offering versatile balance across appetizers and rich seafood dishes.',
      ],
    ),
  ];
}
