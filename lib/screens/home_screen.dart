import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/compare_bottom_navigation.dart';

const _canvas = Color(0xFFF1F0E8);
const _paper = Color(0xFFFCFCF6);
const _ink = Color(0xFF22231F);
const _muted = Color(0xFF6A6B61);
const _line = Color(0xFFD5D4C9);
const _yellow = Color(0xFFFFD154);
const _purple = Color(0xFF6949ED);
const _green = Color(0xFFCADF8B);

class CompareHomeScreen extends StatefulWidget {
  const CompareHomeScreen({super.key});

  @override
  State<CompareHomeScreen> createState() => _CompareHomeScreenState();
}

class _CompareHomeScreenState extends State<CompareHomeScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All food';
  int _selectedDestination = 0;

  static const _categories = ['All food', 'Burgers', 'Pizza', 'Biryani'];
  static const _recommendations = [
    _Dish(
      name: 'Paneer tikka bowl',
      restaurant: 'The Bowl Company',
      price: 'From ₹189',
      badge: 'Save ₹40',
      category: 'All food',
      color: Color(0xFFFFECAB),
      icon: Icons.rice_bowl_rounded,
    ),
    _Dish(
      name: 'Margherita pizza',
      restaurant: 'Oven Story',
      price: '₹249',
      badge: '★ 4.4',
      category: 'Pizza',
      color: Color(0xFFF8D6C6),
      icon: Icons.local_pizza_rounded,
    ),
    _Dish(
      name: 'Classic smash',
      restaurant: 'Burger Theory',
      price: 'From ₹199',
      badge: '★ 4.5',
      category: 'Burgers',
      color: Color(0xFFE7D7B5),
      icon: Icons.lunch_dining_rounded,
    ),
    _Dish(
      name: 'Dum biryani',
      restaurant: 'Namma Kitchen',
      price: 'From ₹229',
      badge: 'Save ₹35',
      category: 'Biryani',
      color: Color(0xFFDCE6BF),
      icon: Icons.dinner_dining_rounded,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<_Dish> get _visibleRecommendations {
    final query = _searchController.text.trim().toLowerCase();
    return _recommendations.where((dish) {
      final matchesCategory =
          _selectedCategory == 'All food' ||
          dish.category == 'All food' ||
          dish.category == _selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          dish.name.toLowerCase().contains(query) ||
          dish.restaurant.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvas,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ONE CRAVING.\nTHREE PRICES.',
                      style: GoogleFonts.roboto(
                        color: _ink,
                        fontSize: 44,
                        fontWeight: FontWeight.w700,
                        height: 0.99,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Compare delivery apps. Order right here.',
                      style: GoogleFonts.inter(color: _muted, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    _buildSearchField(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _PriceShortcut(
                            title: 'MEALS AT',
                            price: '₹99',
                            color: _yellow,
                            onTap: () => _showMessage('Meals under ₹99'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PriceShortcut(
                            title: 'BIG MEALS UNDER',
                            price: '₹249',
                            color: _purple,
                            lightText: true,
                            onTap: () => _showMessage('Big meals under ₹249'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildCategories(),
                    const SizedBox(height: 32),
                    _buildDealHeading(),
                    const SizedBox(height: 14),
                    _buildDishSummary(),
                    const SizedBox(height: 20),
                    _buildPriceComparison(),
                    const SizedBox(height: 32),
                    _buildRecommendations(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CompareBottomNavigation(
        selectedIndex: _selectedDestination,
        onSelected: (index) {
          setState(() => _selectedDestination = index);
          if (index != 0) {
            _showMessage(
              '${CompareBottomNavigation.destinationLabels[index]} selected',
            );
          }
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Compare',
                  style: GoogleFonts.inter(
                    color: _ink,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: _muted,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Home · Indiranagar, Bengaluru',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(color: _muted, fontSize: 11),
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 15,
                      color: _muted,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => _showMessage('Your profile'),
              customBorder: const CircleBorder(),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  border: Border.all(color: _line),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_outline_rounded, color: _ink),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: _paper,
        border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 21, color: _muted),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              style: GoogleFonts.inter(color: _ink, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Find a dish or restaurant',
                hintStyle: GoogleFonts.inter(color: _muted, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          Container(width: 1, height: 22, color: _line),
          IconButton(
            tooltip: 'Filters',
            onPressed: () => _showMessage('Filters'),
            icon: const Icon(Icons.tune_rounded, size: 20, color: _ink),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var index = 0; index < _categories.length; index++) ...[
            if (index > 0) const SizedBox(width: 8),
            ChoiceChip(
              label: Text(_categories[index]),
              selected: _categories[index] == _selectedCategory,
              onSelected: (_) =>
                  setState(() => _selectedCategory = _categories[index]),
              showCheckmark: false,
              labelStyle: GoogleFonts.inter(
                color: _categories[index] == _selectedCategory ? _paper : _ink,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              backgroundColor: Colors.transparent,
              selectedColor: _ink,
              side: BorderSide(
                color: _categories[index] == _selectedCategory ? _ink : _line,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDealHeading() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Your next bite, for less',
            style: GoogleFonts.inter(
              color: _ink,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextButton(
          onPressed: () => _showMessage('Showing all deals'),
          style: TextButton.styleFrom(
            foregroundColor: _muted,
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text('View all ↗', style: GoogleFonts.inter(fontSize: 11)),
        ),
      ],
    );
  }

  Widget _buildDishSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Burger Theory',
                  style: GoogleFonts.inter(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'OG Smash Burger',
                  style: GoogleFonts.inter(
                    color: _ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '★ 4.5   ·   1 burger',
                  style: GoogleFonts.inter(color: _muted, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  'Final totals below include taxes & delivery',
                  style: GoogleFonts.inter(color: _muted, fontSize: 9),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const _FoodArtwork(
            color: Color(0xFFE7D7B5),
            icon: Icons.lunch_dining_rounded,
            width: 96,
            height: 88,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceComparison() {
    return Column(
      children: [
        _PlatformPriceCard(
          name: 'Swiggy',
          deliveryTime: '25–30 min',
          price: '₹249',
          color: _purple,
          textColor: _paper,
          onTap: () => _showMessage('Swiggy selected'),
        ),
        Transform.translate(
          offset: const Offset(0, -12),
          child: _PlatformPriceCard(
            name: 'Zomato',
            deliveryTime: '30–35 min',
            price: '₹269',
            color: _yellow,
            textColor: _ink,
            onTap: () => _showMessage('Zomato selected'),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -24),
          child: _BestPriceCard(
            onOrder: () => _showMessage('Ordering with Toing'),
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendations() {
    final dishes = _visibleRecommendations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Worth a bite',
                style: GoogleFonts.inter(
                  color: _ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () => _showMessage('Showing all dishes'),
              style: TextButton.styleFrom(
                foregroundColor: _muted,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text('See all ↗', style: GoogleFonts.inter(fontSize: 11)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (dishes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Text(
                'No dishes found',
                style: GoogleFonts.inter(color: _muted),
              ),
            ),
          )
        else
          SizedBox(
            height: 148,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: dishes.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _RecommendationCard(
                dish: dishes[index],
                onTap: () => _showMessage('${dishes[index].name} selected'),
              ),
            ),
          ),
      ],
    );
  }
}

class _PriceShortcut extends StatelessWidget {
  const _PriceShortcut({
    required this.title,
    required this.price,
    required this.color,
    required this.onTap,
    this.lightText = false,
  });

  final String title;
  final String price;
  final Color color;
  final VoidCallback onTap;
  final bool lightText;

  @override
  Widget build(BuildContext context) {
    final foreground = lightText ? _paper : _ink;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(19),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 86,
          child: Stack(
            children: [
              Positioned(
                left: 16,
                top: 13,
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    color: foreground,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Positioned(
                left: 16,
                top: 31,
                child: Text(
                  price,
                  style: GoogleFonts.inter(
                    color: foreground,
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: _paper,
                  child: Icon(
                    Icons.arrow_outward_rounded,
                    size: 15,
                    color: _ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlatformPriceCard extends StatelessWidget {
  const _PlatformPriceCard({
    required this.name,
    required this.deliveryTime,
    required this.price,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  final String name;
  final String deliveryTime;
  final String price;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          height: 86,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.inter(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        deliveryTime,
                        style: GoogleFonts.inter(
                          color: textColor,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  price,
                  style: GoogleFonts.inter(
                    color: textColor,
                    fontSize: 23,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 16),
                CircleAvatar(
                  radius: 15,
                  backgroundColor: _paper,
                  child: Icon(
                    Icons.arrow_outward_rounded,
                    size: 15,
                    color: _ink,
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

class _BestPriceCard extends StatelessWidget {
  const _BestPriceCard({required this.onOrder});

  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      decoration: BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Toing',
                style: GoogleFonts.inter(
                  color: _ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _ink,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'BEST PRICE',
                  style: GoogleFonts.inter(
                    color: _paper,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '₹219',
                style: GoogleFonts.inter(
                  color: _ink,
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '35–40 min',
            style: GoogleFonts.inter(color: _ink, fontSize: 11),
          ),
          const SizedBox(height: 12),
          Text(
            'Meal ₹179  +  fees & taxes ₹40',
            style: GoogleFonts.inter(color: _ink, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            'You save ₹50 vs. the highest total',
            style: GoogleFonts.inter(
              color: _ink,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              onPressed: onOrder,
              style: FilledButton.styleFrom(
                backgroundColor: _ink,
                foregroundColor: _paper,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(23),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Order with Toing · ₹219',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Order here. No app switching.',
              style: GoogleFonts.inter(color: _ink, fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.dish, required this.onTap});

  final _Dish dish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: dish.color,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 190,
          child: Stack(
            children: [
              Positioned(
                left: 14,
                top: 14,
                right: 86,
                child: Text(
                  dish.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: _ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: _FoodArtwork(
                  color: dish.color.withValues(alpha: 0.7),
                  icon: dish.icon,
                  width: 66,
                  height: 62,
                ),
              ),
              Positioned(
                left: 14,
                top: 65,
                child: Text(
                  dish.price,
                  style: GoogleFonts.inter(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Positioned(
                left: 14,
                top: 91,
                right: 8,
                child: Text(
                  dish.restaurant,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(color: _muted, fontSize: 10),
                ),
              ),
              Positioned(
                left: 14,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _paper,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    dish.badge,
                    style: GoogleFonts.inter(
                      color: _ink,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const Positioned(
                right: 14,
                bottom: 12,
                child: CircleAvatar(
                  radius: 13,
                  backgroundColor: _ink,
                  child: Icon(
                    Icons.arrow_outward_rounded,
                    size: 13,
                    color: _paper,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoodArtwork extends StatelessWidget {
  const _FoodArtwork({
    required this.color,
    required this.icon,
    required this.width,
    required this.height,
  });

  final Color color;
  final IconData icon;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        icon,
        size: height * 0.55,
        color: _ink.withValues(alpha: 0.75),
      ),
    );
  }
}

class _Dish {
  const _Dish({
    required this.name,
    required this.restaurant,
    required this.price,
    required this.badge,
    required this.category,
    required this.color,
    required this.icon,
  });

  final String name;
  final String restaurant;
  final String price;
  final String badge;
  final String category;
  final Color color;
  final IconData icon;
}
