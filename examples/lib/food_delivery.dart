// FoodDeliveryScreen — example screen built with the premium Flutter design skill.
//
// Recipe: editorial list adapted for a delivery home, plus a sticky cart
// bar borrowed from detail + sticky action. One featured restaurant first,
// the rest as quieter rows; totals visible before commitment.
// Copy/adapt: Replace the drawn dish art with real photos (fixed aspect
// ratio), wire search/categories/cart to your data, and enforce your
// single-restaurant cart rule where _changeQty mutates the cart map.
// Offers are stated once, calmly, in caption text — no discount shouting.
// Self-contained: only package:flutter/material.dart, no assets, no network.
// Sample data is hard-coded; brand, names and copy are invented examples.

import 'package:flutter/material.dart';

/// Design tokens — the only colours, spacing, radii and type sizes used
/// for UI chrome below. Dish-art colours live in [_Palette] as art
/// direction, never as UI colour.
class _T {
  static const ivory = Color(0xFFFAF6EF);
  static const sheet = Color(0xFFFFFCF7);
  static const charcoal = Color(0xFF20241F);
  static const ink = Color(0xFF23201B);
  static const muted = Color(0xFF6E675C);
  static const accent = Color(0xFFA63D22);
  static const accentSoft = Color(0xFFF6E3D8);
  static const hairline = Color(0xFFE7DED2);
  static const success = Color(0xFF2E7D4F);
  static const onAccent = Color(0xFFFFFCF7);

  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s24 = 24.0;

  static const rSmall = 12.0;
  static const rLarge = 24.0;
  static const rSheet = 28.0;

  /// Component sizes, named so no magic numbers drift into layout code.
  static const tap = 48.0;
  static const cta = 56.0;
  static const thumb = 88.0;
  static const heroHeight = 168.0;
  static const addWidth = 96.0;
  static const stepperWidth = 128.0;

  static const headline = TextStyle(
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    color: ink,
  );
  static const title = TextStyle(
    fontSize: 20,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: ink,
  );
  static const subtitle = TextStyle(
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w600,
    color: ink,
  );
  static const body = TextStyle(
    fontSize: 15,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: ink,
  );
  static const caption = TextStyle(
    fontSize: 13,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: muted,
  );
  static const label = TextStyle(
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.4,
    color: accent,
  );
  static const button = TextStyle(
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: onAccent,
  );
}

/// Indian digit grouping: 1100 → ₹1,100, 125000 → ₹1,25,000.
String _inr(int value) {
  final digits = value.toString();
  if (digits.length <= 3) return '₹$digits';
  final tail = digits.substring(digits.length - 3);
  var head = digits.substring(0, digits.length - 3);
  final parts = <String>[];
  while (head.length > 2) {
    parts.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) parts.insert(0, head);
  return '₹${parts.join(',')},$tail';
}

class _Palette {
  const _Palette(this.deep, this.warm, this.food, this.garnish);
  final Color deep;
  final Color warm;
  final Color food;
  final Color garnish;
}

class _Restaurant {
  const _Restaurant({
    required this.id,
    required this.name,
    required this.category,
    required this.cuisine,
    required this.area,
    required this.rating,
    required this.ratings,
    required this.time,
    required this.priceForTwo,
    required this.offer,
    required this.dishName,
    required this.dishPrice,
    required this.veg,
    required this.palette,
    required this.seed,
  });

  final String id;
  final String name;
  final String category;
  final String cuisine;
  final String area;
  final String rating;
  final String ratings;
  final String time;
  final int priceForTwo;
  final String? offer;
  final String dishName;
  final int dishPrice;
  final bool veg;
  final _Palette palette;
  final int seed;
}

const _restaurants = <_Restaurant>[
  _Restaurant(
    id: 'kesar-courtyard',
    name: 'Kesar Courtyard',
    category: 'North Indian',
    cuisine: 'North Indian · Mughlai',
    area: 'Rosewood Enclave',
    rating: '4.8',
    ratings: '2,140',
    time: '25–30 min',
    priceForTwo: 900,
    offer: '₹120 off on orders above ₹499',
    dishName: 'Old Delhi Butter Chicken',
    dishPrice: 449,
    veg: false,
    palette: _Palette(
      Color(0xFF4A3A2C),
      Color(0xFF8A5A33),
      Color(0xFFC2571F),
      Color(0xFFF7E8C9),
    ),
    seed: 0,
  ),
  _Restaurant(
    id: 'filter-kaapi-house',
    name: 'Filter Kaapi House',
    category: 'South Indian',
    cuisine: 'South Indian · Breakfast',
    area: 'Lakeview Road',
    rating: '4.7',
    ratings: '1,860',
    time: '20–25 min',
    priceForTwo: 450,
    offer: 'Free delivery on orders above ₹299',
    dishName: 'Ghee Roast Masala Dosa',
    dishPrice: 179,
    veg: true,
    palette: _Palette(
      Color(0xFF3E4A2E),
      Color(0xFF7A8450),
      Color(0xFFE3B34C),
      Color(0xFF4C6B3C),
    ),
    seed: 1,
  ),
  _Restaurant(
    id: 'veranda-cafe',
    name: 'Veranda Café',
    category: 'Café',
    cuisine: 'Café · Continental',
    area: 'Old Mill Lane',
    rating: '4.6',
    ratings: '940',
    time: '15–20 min',
    priceForTwo: 700,
    offer: '20% off up to ₹100',
    dishName: 'Wild Mushroom Sourdough Toast',
    dishPrice: 329,
    veg: true,
    palette: _Palette(
      Color(0xFF5C4632),
      Color(0xFFA67C52),
      Color(0xFFE8DCC8),
      Color(0xFF6B7F4E),
    ),
    seed: 2,
  ),
  _Restaurant(
    id: 'jade-wok',
    name: 'Jade Wok Kitchen',
    category: 'Chinese',
    cuisine: 'Chinese · Pan-Asian',
    area: 'Station Road',
    rating: '4.5',
    ratings: '1,320',
    time: '30–35 min',
    priceForTwo: 800,
    offer: '₹100 off on orders above ₹599',
    dishName: 'Wok-Tossed Chilli Chicken',
    dishPrice: 349,
    veg: false,
    palette: _Palette(
      Color(0xFF2E4038),
      Color(0xFF4E7263),
      Color(0xFFB84A2B),
      Color(0xFF9DBE8C),
    ),
    seed: 3,
  ),
  _Restaurant(
    id: 'charcoal-chutney',
    name: 'Charcoal & Chutney',
    category: 'North Indian',
    cuisine: 'Biryani · Kebabs',
    area: 'Canal Side',
    rating: '4.4',
    ratings: '2,510',
    time: '35–40 min',
    priceForTwo: 1100,
    offer: 'Complimentary raita with every biryani',
    dishName: 'Subz Dum Biryani',
    dishPrice: 319,
    veg: true,
    palette: _Palette(
      Color(0xFF40342A),
      Color(0xFF7D5A3A),
      Color(0xFFD98E32),
      Color(0xFF5E7A45),
    ),
    seed: 4,
  ),
  _Restaurant(
    id: 'mithaas-by-tara',
    name: 'Mithaas by Tara',
    category: 'Desserts',
    cuisine: 'Desserts · Kulfi',
    area: 'Rosewood Enclave',
    rating: '4.9',
    ratings: '760',
    time: '20–25 min',
    priceForTwo: 500,
    offer: 'Free delivery on orders above ₹399',
    dishName: 'Kesar Kulfi Falooda',
    dishPrice: 229,
    veg: true,
    palette: _Palette(
      Color(0xFF6B4A3A),
      Color(0xFFB07D5A),
      Color(0xFFF2D8A7),
      Color(0xFFC2571F),
    ),
    seed: 5,
  ),
];

class _Category {
  const _Category(this.label, this.icon);
  final String label;
  final IconData icon;
}

const _categories = <_Category>[
  _Category('All', Icons.restaurant_menu_rounded),
  _Category('North Indian', Icons.soup_kitchen_rounded),
  _Category('South Indian', Icons.lunch_dining_rounded),
  _Category('Café', Icons.local_cafe_rounded),
  _Category('Chinese', Icons.ramen_dining_rounded),
  _Category('Desserts', Icons.icecream_rounded),
];

class _Address {
  const _Address(this.label, this.detail, this.icon);
  final String label;
  final String detail;
  final IconData icon;
}

const _addresses = <_Address>[
  _Address('Home', '14 Rosewood Enclave, Sector 9', Icons.home_rounded),
  _Address('Work', '3rd Floor, Mill Road Business Park', Icons.work_rounded),
  _Address(
    "Parents' home",
    '22 Lakeview Road, near the old post office',
    Icons.family_restroom_rounded,
  ),
];

class FoodDeliveryScreen extends StatefulWidget {
  const FoodDeliveryScreen({super.key});

  @override
  State<FoodDeliveryScreen> createState() => _FoodDeliveryScreenState();
}

class _FoodDeliveryScreenState extends State<FoodDeliveryScreen> {
  static const _freeDeliveryAbove = 499;
  static const _deliveryFee = 39;
  static const _maxPerDish = 9;

  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  String _category = 'All';
  bool _vegOnly = false;
  int _addressIndex = 0;

  /// Dish id (restaurant id) → quantity. Sample cart: one signature dish
  /// per restaurant keeps the example legible.
  final _cart = <String, int>{};

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  int get _cartCount => _cart.values.fold(0, (sum, qty) => sum + qty);

  int get _cartSubtotal {
    var total = 0;
    for (final restaurant in _restaurants) {
      total += (_cart[restaurant.id] ?? 0) * restaurant.dishPrice;
    }
    return total;
  }

  int get _deliveryCharge =>
      _cartSubtotal >= _freeDeliveryAbove ? 0 : _deliveryFee;

  List<_Restaurant> get _visible {
    final query = _query.trim().toLowerCase();
    return _restaurants.where((restaurant) {
      if (_category != 'All' && restaurant.category != _category) {
        return false;
      }
      if (_vegOnly && !restaurant.veg) return false;
      if (query.isEmpty) return true;
      final haystack =
          '${restaurant.name} ${restaurant.cuisine} ${restaurant.dishName}'
              .toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  void _changeQty(_Restaurant restaurant, int delta) {
    final next = (_cart[restaurant.id] ?? 0) + delta;
    if (next > _maxPerDish) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Maximum 9 of one dish per order'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }
    setState(() {
      if (next <= 0) {
        _cart.remove(restaurant.id);
      } else {
        _cart[restaurant.id] = next;
      }
    });
  }

  void _clearFilters() {
    setState(() {
      _query = '';
      _category = 'All';
      _vegOnly = false;
    });
    _searchController.clear();
  }

  Future<void> _pickAddress() async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _T.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_T.rSheet)),
      ),
      builder: (sheetContext) => _AddressSheet(selected: _addressIndex),
    );
    if (picked != null && mounted) {
      setState(() => _addressIndex = picked);
    }
  }

  void _openCart() {
    var placed = false;
    var placedTotal = 0;
    var placedCount = 0;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _T.sheet,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_T.rSheet)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            if (placed) {
              return _OrderPlaced(
                count: placedCount,
                total: placedTotal,
                onDone: () => Navigator.of(sheetContext).pop(),
              );
            }
            final lines = _restaurants
                .where((restaurant) => (_cart[restaurant.id] ?? 0) > 0)
                .toList();
            return _CartSheet(
              lines: lines,
              quantityOf: (restaurant) => _cart[restaurant.id] ?? 0,
              subtotal: _cartSubtotal,
              delivery: _deliveryCharge,
              onChangeQty: (restaurant, delta) {
                _changeQty(restaurant, delta);
                setSheetState(() {});
              },
              onPlaceOrder: () {
                placedCount = _cartCount;
                placedTotal = _cartSubtotal + _deliveryCharge;
                setState(_cart.clear);
                setSheetState(() => placed = true);
              },
              onClose: () => Navigator.of(sheetContext).pop(),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final visible = _visible;
    final address = _addresses[_addressIndex];

    return Scaffold(
      backgroundColor: _T.ivory,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: _T.s24),
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      _T.s24,
                      _T.s16,
                      _T.s24,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('RASOI LANE', style: _T.label),
                        const SizedBox(height: _T.s8),
                        _LocationHeader(address: address, onTap: _pickAddress),
                        const SizedBox(height: _T.s16),
                        _SearchField(
                          controller: _searchController,
                          focusNode: _searchFocus,
                          focused: _searchFocus.hasFocus,
                          hasQuery: _query.isNotEmpty,
                          onChanged: (value) => setState(() => _query = value),
                          onClear: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: _T.s16),
                SizedBox(
                  height: _T.tap,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: _T.s24),
                    itemCount: _categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: _T.s8),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      return _CategoryChip(
                        category: category,
                        selected: _category == category.label,
                        onTap: () => setState(() => _category = category.label),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(_T.s24, _T.s24, _T.s24, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Curated near you', style: _T.headline),
                            const SizedBox(height: _T.s4),
                            Text(
                              visible.length == 1
                                  ? '1 kitchen delivering to '
                                        '${address.label.toLowerCase()}'
                                  : '${visible.length} kitchens delivering '
                                        'to ${address.label.toLowerCase()}',
                              style: _T.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: _T.s16),
                      Column(
                        children: [
                          const Text('Veg only', style: _T.caption),
                          Semantics(
                            label: 'Veg only',
                            child: Switch(
                              value: _vegOnly,
                              activeTrackColor: _T.success,
                              activeThumbColor: _T.onAccent,
                              onChanged: (value) =>
                                  setState(() => _vegOnly = value),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: _T.s16),
                if (visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _T.s24),
                    child: _EmptyResults(onClear: _clearFilters),
                  )
                else
                  for (var i = 0; i < visible.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _T.s24),
                      child: _RestaurantCard(
                        restaurant: visible[i],
                        featured: i == 0,
                        quantity: _cart[visible[i].id] ?? 0,
                        reduceMotion: reduceMotion,
                        onChangeQty: (delta) => _changeQty(visible[i], delta),
                      ),
                    ),
                    if (i < visible.length - 1) const SizedBox(height: _T.s16),
                  ],
              ],
            ),
          ),
          _CartBar(
            count: _cartCount,
            subtotal: _cartSubtotal,
            delivery: _deliveryCharge,
            reduceMotion: reduceMotion,
            onViewCart: _openCart,
          ),
        ],
      ),
    );
  }
}

class _LocationHeader extends StatelessWidget {
  const _LocationHeader({required this.address, required this.onTap});

  final _Address address;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label:
          'Deliver to ${address.label}, ${address.detail}. '
          'Tap to change delivery address',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_T.rSmall),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _T.tap),
          child: Row(
            children: [
              Container(
                width: _T.tap,
                height: _T.tap,
                decoration: const BoxDecoration(
                  color: _T.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 22,
                  color: _T.accent,
                ),
              ),
              const SizedBox(width: _T.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Deliver to ${address.label}',
                      style: _T.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: _T.s4),
                    Text(
                      address.detail,
                      style: _T.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: _T.s8),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 24,
                color: _T.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.focused,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool focused;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 160),
      constraints: const BoxConstraints(minHeight: _T.cta),
      decoration: BoxDecoration(
        color: _T.sheet,
        borderRadius: BorderRadius.circular(_T.rSmall),
        border: Border.all(
          color: focused ? _T.accent : _T.hairline,
          width: focused ? 1.5 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        cursorColor: _T.accent,
        style: _T.body,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Search biryani, dosa, cafés',
          hintStyle: _T.caption.copyWith(fontSize: 15),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 22,
            color: focused ? _T.accent : _T.muted,
          ),
          suffixIcon: hasQuery
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: _T.muted,
                  tooltip: 'Clear search',
                  onPressed: onClear,
                  constraints: const BoxConstraints(
                    minWidth: _T.tap,
                    minHeight: _T.tap,
                  ),
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: _T.s16),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final _Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? _T.onAccent : _T.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: '${category.label} category',
      child: Material(
        color: selected ? _T.charcoal : _T.sheet,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? _T.charcoal : _T.hairline,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _T.tap),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: _T.s16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    selected ? Icons.check_rounded : category.icon,
                    size: 18,
                    color: foreground,
                  ),
                  const SizedBox(width: _T.s8),
                  Text(
                    category.label,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.2,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({
    required this.restaurant,
    required this.featured,
    required this.quantity,
    required this.reduceMotion,
    required this.onChangeQty,
  });

  final _Restaurant restaurant;
  final bool featured;
  final int quantity;
  final bool reduceMotion;
  final ValueChanged<int> onChangeQty;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _T.sheet,
        borderRadius: BorderRadius.circular(_T.rLarge),
        border: Border.all(color: _T.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (featured)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(_T.rLarge),
              ),
              child: SizedBox(
                height: _T.heroHeight,
                width: double.infinity,
                child: Stack(
                  children: [
                    Positioned.fill(child: _DishArt(restaurant: restaurant)),
                    Positioned(
                      top: _T.s12,
                      left: _T.s12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _T.s12,
                          vertical: _T.s8,
                        ),
                        decoration: BoxDecoration(
                          color: _T.sheet,
                          borderRadius: BorderRadius.circular(_T.rSmall),
                        ),
                        child: const Text(
                          'Curated first',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _T.accent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(_T.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!featured) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(_T.rSmall),
                        child: SizedBox(
                          width: _T.thumb,
                          height: _T.thumb,
                          child: _DishArt(restaurant: restaurant),
                        ),
                      ),
                      const SizedBox(width: _T.s16),
                    ],
                    Expanded(child: _RestaurantMeta(restaurant: restaurant)),
                  ],
                ),
                const SizedBox(height: _T.s16),
                const Divider(height: 1, color: _T.hairline),
                const SizedBox(height: _T.s12),
                _DishRow(
                  restaurant: restaurant,
                  quantity: quantity,
                  reduceMotion: reduceMotion,
                  onChangeQty: onChangeQty,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RestaurantMeta extends StatelessWidget {
  const _RestaurantMeta({required this.restaurant});

  final _Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          restaurant.name,
          style: _T.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: _T.s4),
        Text(
          '${restaurant.cuisine} · ${restaurant.area}',
          style: _T.caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: _T.s8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: _T.s8,
          runSpacing: _T.s4,
          children: [
            const Icon(Icons.star_rounded, size: 18, color: _T.accent),
            Text(
              '${restaurant.rating} (${restaurant.ratings})',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _T.ink,
              ),
            ),
            const Text('·', style: _T.caption),
            const Icon(Icons.schedule_rounded, size: 16, color: _T.muted),
            Text(restaurant.time, style: _T.caption),
            const Text('·', style: _T.caption),
            Text('${_inr(restaurant.priceForTwo)} for two', style: _T.caption),
          ],
        ),
        if (restaurant.offer != null) ...[
          const SizedBox(height: _T.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.local_offer_outlined,
                  size: 16,
                  color: _T.accent,
                ),
              ),
              const SizedBox(width: _T.s8),
              Expanded(
                child: Text(
                  restaurant.offer!,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: _T.ink,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.restaurant,
    required this.quantity,
    required this.reduceMotion,
    required this.onChangeQty,
  });

  final _Restaurant restaurant;
  final int quantity;
  final bool reduceMotion;
  final ValueChanged<int> onChangeQty;

  @override
  Widget build(BuildContext context) {
    // Name gets the full width; price and Add sit on their own line so
    // the stepper never squeezes the dish name at 360dp / 1.3× text.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: _VegIndicator(veg: restaurant.veg),
            ),
            const SizedBox(width: _T.s12),
            Expanded(child: Text(restaurant.dishName, style: _T.subtitle)),
          ],
        ),
        const SizedBox(height: _T.s8),
        Row(
          children: [
            const SizedBox(width: 32),
            Expanded(
              child: Text(
                _inr(restaurant.dishPrice),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _T.ink,
                ),
              ),
            ),
            const SizedBox(width: _T.s12),
            _AddControl(
              dishName: restaurant.dishName,
              quantity: quantity,
              reduceMotion: reduceMotion,
              onChangeQty: onChangeQty,
            ),
          ],
        ),
      ],
    );
  }
}

/// The familiar square-and-dot mark: green for vegetarian, terracotta
/// triangle for non-vegetarian. Labelled for screen readers, not
/// colour alone.
class _VegIndicator extends StatelessWidget {
  const _VegIndicator({required this.veg});

  final bool veg;

  @override
  Widget build(BuildContext context) {
    final colour = veg ? _T.success : _T.accent;
    return Semantics(
      label: veg ? 'Vegetarian' : 'Non-vegetarian',
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          border: Border.all(color: colour, width: 1.5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Center(
          child: veg
              ? Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: colour,
                    shape: BoxShape.circle,
                  ),
                )
              : CustomPaint(
                  size: const Size(10, 9),
                  painter: _TrianglePainter(colour),
                ),
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter(this.colour);
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = colour);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.colour != colour;
}

/// Add button that becomes a stepper in place — the cart bar below is
/// the running total, so this control only owns quantity.
class _AddControl extends StatelessWidget {
  const _AddControl({
    required this.dishName,
    required this.quantity,
    required this.reduceMotion,
    required this.onChangeQty,
  });

  final String dishName;
  final int quantity;
  final bool reduceMotion;
  final ValueChanged<int> onChangeQty;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 160),
      child: quantity == 0
          ? Semantics(
              key: const ValueKey('add'),
              button: true,
              label: 'Add $dishName to cart',
              child: ExcludeSemantics(
                child: SizedBox(
                  width: _T.addWidth,
                  height: _T.tap,
                  child: OutlinedButton(
                    onPressed: () => onChangeQty(1),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _T.accent,
                      side: const BorderSide(color: _T.accent, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(_T.rSmall),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, size: 18),
                        SizedBox(width: _T.s4),
                        Text(
                          'Add',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _T.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : Container(
              key: const ValueKey('stepper'),
              width: _T.stepperWidth,
              height: _T.tap,
              decoration: BoxDecoration(
                color: _T.accentSoft,
                borderRadius: BorderRadius.circular(_T.rSmall),
                border: Border.all(color: _T.accent, width: 1.5),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_rounded, size: 20),
                    color: _T.accent,
                    tooltip: 'Remove one $dishName',
                    onPressed: () => onChangeQty(-1),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: _T.tap,
                      minHeight: _T.tap,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '$quantity',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _T.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_rounded, size: 20),
                    color: _T.accent,
                    tooltip: 'Add one more $dishName',
                    onPressed: () => onChangeQty(1),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: _T.tap,
                      minHeight: _T.tap,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Drawn dish art: warm gradient table, plate, food mounds, garnish and
/// steam. Replace with a real photo at the same aspect ratio when one
/// exists — never a grey placeholder.
class _DishArt extends StatelessWidget {
  const _DishArt({required this.restaurant});

  final _Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final palette = restaurant.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.35),
          radius: 1.2,
          colors: [palette.warm, palette.deep],
        ),
      ),
      child: CustomPaint(
        painter: _DishPainter(palette: palette, seed: restaurant.seed),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _DishPainter extends CustomPainter {
  const _DishPainter({required this.palette, required this.seed});

  final _Palette palette;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final plateR = (size.width < size.height ? size.width : size.height) / 2;

    // Table glow behind the plate.
    canvas.drawCircle(
      centre,
      plateR * 1.45,
      Paint()..color = const Color(0x22FFFFFF),
    );
    // Plate and rim.
    canvas.drawCircle(
      centre + Offset(0, plateR * 0.08),
      plateR * 0.92,
      Paint()..color = const Color(0x44000000),
    );
    canvas.drawCircle(
      centre,
      plateR * 0.92,
      Paint()..color = const Color(0xFFF3EAD9),
    );
    canvas.drawCircle(
      centre,
      plateR * 0.78,
      Paint()..color = const Color(0xFFE9DCC4),
    );
    // The dish itself, mounded off-centre so it reads as food, not a disc.
    canvas.drawCircle(centre, plateR * 0.68, Paint()..color = palette.food);
    const mounds = [
      Offset(-0.30, -0.22),
      Offset(0.16, -0.36),
      Offset(0.36, 0.08),
      Offset(-0.08, 0.30),
      Offset(-0.42, 0.24),
    ];
    for (var i = 0; i < mounds.length; i++) {
      final offset = mounds[(i + seed) % mounds.length];
      canvas.drawCircle(
        centre + offset * plateR,
        plateR * (0.20 + (i % 3) * 0.045),
        Paint()
          ..color = Color.alphaBlend(const Color(0x33000000), palette.food),
      );
    }
    // Garnish flecks.
    const flecks = [
      Offset(-0.45, -0.05),
      Offset(0.05, -0.52),
      Offset(0.48, -0.28),
      Offset(0.28, 0.42),
      Offset(-0.22, 0.48),
      Offset(0.0, 0.02),
    ];
    for (var i = 0; i < flecks.length; i++) {
      final offset = flecks[(i + seed * 2) % flecks.length];
      canvas.drawCircle(
        centre + offset * plateR,
        plateR * 0.035,
        Paint()..color = palette.garnish,
      );
    }
    // Steam, two quiet arcs above the plate.
    final steam = Paint()
      ..color = const Color(0x66FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = plateR * 0.045
      ..strokeCap = StrokeCap.round;
    for (final dx in [-0.28, 0.22]) {
      canvas.drawArc(
        Rect.fromCircle(
          center: centre + Offset(dx * plateR, -plateR * 0.80),
          radius: plateR * 0.16,
        ),
        3.6,
        2.2,
        false,
        steam,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DishPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.seed != seed;
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_T.s24),
      decoration: BoxDecoration(
        color: _T.sheet,
        borderRadius: BorderRadius.circular(_T.rLarge),
        border: Border.all(color: _T.hairline),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 32, color: _T.muted),
          const SizedBox(height: _T.s12),
          const Text(
            'Nothing matches that yet',
            style: _T.subtitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: _T.s8),
          const Text(
            'Try a dish name, or clear the filters to see every '
            'kitchen near you.',
            style: _T.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: _T.s16),
          SizedBox(
            height: _T.tap,
            child: OutlinedButton(
              onPressed: onClear,
              style: OutlinedButton.styleFrom(
                foregroundColor: _T.accent,
                side: const BorderSide(color: _T.accent, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_T.rSmall),
                ),
                padding: const EdgeInsets.symmetric(horizontal: _T.s24),
              ),
              child: const Text(
                'Clear search and filters',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _T.accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sticky cart bar. Empty is a quiet statement of state; filled carries
/// count, subtotal and the delivery charge before the one primary CTA.
class _CartBar extends StatelessWidget {
  const _CartBar({
    required this.count,
    required this.subtotal,
    required this.delivery,
    required this.reduceMotion,
    required this.onViewCart,
  });

  final int count;
  final int subtotal;
  final int delivery;
  final bool reduceMotion;
  final VoidCallback onViewCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _T.sheet,
        border: Border(top: BorderSide(color: _T.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_T.s24, _T.s12, _T.s24, _T.s12),
          child: AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 200),
            child: count == 0
                ? const Row(
                    key: ValueKey('empty-cart'),
                    children: [
                      _CartIcon(filled: false),
                      SizedBox(width: _T.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Your cart is empty', style: _T.subtitle),
                            SizedBox(height: _T.s4),
                            Text(
                              'Add a dish and the total will '
                              'appear here',
                              style: _T.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : _FilledCartBar(
                    key: const ValueKey('filled-cart'),
                    count: count,
                    subtotal: subtotal,
                    delivery: delivery,
                    onViewCart: onViewCart,
                  ),
          ),
        ),
      ),
    );
  }
}

/// Filled state: count + subtotal + delivery charge beside the CTA on
/// wide screens; stacked above a full-width CTA at 360dp or large text,
/// so the total never squeezes into three lines.
class _FilledCartBar extends StatelessWidget {
  const _FilledCartBar({
    super.key,
    required this.count,
    required this.subtotal,
    required this.delivery,
    required this.onViewCart,
  });

  final int count;
  final int subtotal;
  final int delivery;
  final VoidCallback onViewCart;

  @override
  Widget build(BuildContext context) {
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count == 1
              ? '1 item · ${_inr(subtotal)}'
              : '$count items · ${_inr(subtotal)}',
          style: _T.subtitle,
        ),
        const SizedBox(height: _T.s4),
        Text(
          delivery == 0
              ? 'Free delivery on this order'
              : '+ ${_inr(delivery)} delivery fee',
          style: _T.caption,
        ),
      ],
    );
    final cta = SizedBox(
      height: _T.cta,
      child: FilledButton(
        onPressed: onViewCart,
        style: FilledButton.styleFrom(
          backgroundColor: _T.accent,
          foregroundColor: _T.onAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_T.rSmall),
          ),
          padding: const EdgeInsets.symmetric(horizontal: _T.s16),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('View cart', style: _T.button),
            SizedBox(width: _T.s8),
            Icon(Icons.arrow_forward_rounded, size: 20, color: _T.onAccent),
          ],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final stacked = constraints.maxWidth < 340 || textScale > 1.15;
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const _CartIcon(filled: true),
                  const SizedBox(width: _T.s12),
                  Expanded(child: summary),
                ],
              ),
              const SizedBox(height: _T.s12),
              cta,
            ],
          );
        }
        return Row(
          children: [
            const _CartIcon(filled: true),
            const SizedBox(width: _T.s12),
            Expanded(child: summary),
            const SizedBox(width: _T.s12),
            cta,
          ],
        );
      },
    );
  }
}

class _CartIcon extends StatelessWidget {
  const _CartIcon({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _T.tap,
      height: _T.tap,
      decoration: BoxDecoration(
        color: filled ? _T.accentSoft : _T.ivory,
        shape: BoxShape.circle,
        border: filled ? null : Border.all(color: _T.hairline),
      ),
      child: Icon(
        Icons.shopping_bag_outlined,
        size: 22,
        color: filled ? _T.accent : _T.muted,
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: _T.hairline,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _AddressSheet extends StatelessWidget {
  const _AddressSheet({required this.selected});

  final int selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_T.s24, _T.s12, _T.s24, _T.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetHandle(),
            const SizedBox(height: _T.s16),
            const Text('Deliver to', style: _T.headline),
            const SizedBox(height: _T.s8),
            const Text(
              'Kitchens and delivery times update for the '
              'address you choose.',
              style: _T.caption,
            ),
            const SizedBox(height: _T.s16),
            for (var i = 0; i < _addresses.length; i++) ...[
              _AddressRow(
                address: _addresses[i],
                selected: i == selected,
                onTap: () => Navigator.of(context).pop(i),
              ),
              if (i < _addresses.length - 1)
                const Divider(height: 1, color: _T.hairline),
            ],
          ],
        ),
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({
    required this.address,
    required this.selected,
    required this.onTap,
  });

  final _Address address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Deliver to ${address.label}, ${address.detail}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_T.rSmall),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: _T.s12),
            child: Row(
              children: [
                Icon(
                  address.icon,
                  size: 22,
                  color: selected ? _T.accent : _T.muted,
                ),
                const SizedBox(width: _T.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(address.label, style: _T.subtitle),
                      const SizedBox(height: _T.s4),
                      Text(address.detail, style: _T.caption),
                    ],
                  ),
                ),
                const SizedBox(width: _T.s12),
                if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 24,
                    color: _T.accent,
                  )
                else
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _T.hairline, width: 1.5),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartSheet extends StatelessWidget {
  const _CartSheet({
    required this.lines,
    required this.quantityOf,
    required this.subtotal,
    required this.delivery,
    required this.onChangeQty,
    required this.onPlaceOrder,
    required this.onClose,
  });

  final List<_Restaurant> lines;
  final int Function(_Restaurant) quantityOf;
  final int subtotal;
  final int delivery;
  final void Function(_Restaurant, int) onChangeQty;
  final VoidCallback onPlaceOrder;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(_T.s24, _T.s12, _T.s24, _T.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetHandle(),
            const SizedBox(height: _T.s16),
            const Text('Your cart', style: _T.headline),
            const SizedBox(height: _T.s16),
            if (lines.isEmpty) ...[
              const Text(
                'Your cart is empty. Add a dish and it will '
                'show up here with the full total.',
                style: _T.body,
              ),
              const SizedBox(height: _T.s24),
              SizedBox(
                width: double.infinity,
                height: _T.cta,
                child: OutlinedButton(
                  onPressed: onClose,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _T.accent,
                    side: const BorderSide(color: _T.accent, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_T.rSmall),
                    ),
                  ),
                  child: const Text(
                    'Browse kitchens',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _T.accent,
                    ),
                  ),
                ),
              ),
            ] else ...[
              for (var i = 0; i < lines.length; i++) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _VegIndicator(veg: lines[i].veg),
                    const SizedBox(width: _T.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(lines[i].dishName, style: _T.subtitle),
                          const SizedBox(height: _T.s4),
                          Text(
                            '${lines[i].name} · '
                            '${_inr(lines[i].dishPrice * quantityOf(lines[i]))}',
                            style: _T.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: _T.s12),
                    _AddControl(
                      dishName: lines[i].dishName,
                      quantity: quantityOf(lines[i]),
                      reduceMotion: reduceMotion,
                      onChangeQty: (delta) => onChangeQty(lines[i], delta),
                    ),
                  ],
                ),
                if (i < lines.length - 1) ...[
                  const SizedBox(height: _T.s16),
                  const Divider(height: 1, color: _T.hairline),
                  const SizedBox(height: _T.s16),
                ],
              ],
              const SizedBox(height: _T.s24),
              _SummaryRow(label: 'Subtotal', value: _inr(subtotal)),
              const SizedBox(height: _T.s8),
              _SummaryRow(
                label: 'Delivery fee',
                value: delivery == 0 ? 'Free' : _inr(delivery),
              ),
              const SizedBox(height: _T.s12),
              const Divider(height: 1, color: _T.hairline),
              const SizedBox(height: _T.s12),
              _SummaryRow(
                label: 'Total to pay',
                value: _inr(subtotal + delivery),
                emphasised: true,
              ),
              const SizedBox(height: _T.s24),
              SizedBox(
                width: double.infinity,
                height: _T.cta,
                child: FilledButton(
                  onPressed: onPlaceOrder,
                  style: FilledButton.styleFrom(
                    backgroundColor: _T.accent,
                    foregroundColor: _T.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_T.rSmall),
                    ),
                  ),
                  child: Text(
                    'Place order · ${_inr(subtotal + delivery)}',
                    style: _T.button,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasised = false,
  });

  final String label;
  final String value;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final style = emphasised ? _T.subtitle : _T.body;
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        const SizedBox(width: _T.s16),
        Text(value, style: style),
      ],
    );
  }
}

class _OrderPlaced extends StatelessWidget {
  const _OrderPlaced({
    required this.count,
    required this.total,
    required this.onDone,
  });

  final int count;
  final int total;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_T.s24, _T.s12, _T.s24, _T.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SheetHandle(),
            const SizedBox(height: _T.s24),
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: _T.accentSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 32,
                color: _T.success,
              ),
            ),
            const SizedBox(height: _T.s16),
            const Text(
              'Order placed',
              style: _T.headline,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: _T.s8),
            Text(
              count == 1
                  ? '1 item · ${_inr(total)} paid · arriving in '
                        'about 30 minutes.'
                  : '$count items · ${_inr(total)} paid · arriving '
                        'in about 30 minutes.',
              style: _T.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: _T.s24),
            SizedBox(
              width: double.infinity,
              height: _T.cta,
              child: FilledButton(
                onPressed: onDone,
                style: FilledButton.styleFrom(
                  backgroundColor: _T.accent,
                  foregroundColor: _T.onAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(_T.rSmall),
                  ),
                ),
                child: const Text('Done', style: _T.button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
