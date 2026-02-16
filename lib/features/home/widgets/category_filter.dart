// lib/features/home/widgets/category_filter.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/property_provider.dart';

class CategoryFilter extends StatefulWidget {
  const CategoryFilter({super.key});

  @override
  State<CategoryFilter> createState() => _CategoryFilterState();
}

class _CategoryFilterState extends State<CategoryFilter> {
  final List<Map<String, dynamic>> _categories = [
    {'id': 'all', 'icon': Icons.apps, 'label': 'Tout'},
    {'id': 'apartment', 'icon': Icons.apartment, 'label': 'Appartement'},
    {'id': 'house', 'icon': Icons.house, 'label': 'Maison'},
    {'id': 'villa', 'icon': Icons.villa, 'label': 'Villa'},
    {'id': 'land', 'icon': Icons.landscape, 'label': 'Terrain'},
    {'id': 'commercial', 'icon': Icons.store, 'label': 'Commercial'},
  ];

  String _selectedCategory = 'all';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category['id'];

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category['id'];
              });
              _applyFilter(category['id']);
            },
            child: Container(
              width: 70,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue : Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    category['icon'],
                    size: 28,
                    color: isSelected ? Colors.white : Colors.grey[700],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category['label'],
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? Colors.white : Colors.grey[700],
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _applyFilter(String categoryId) {
    final provider = context.read<PropertyProvider>();

    if (categoryId == 'all') {
      provider.clearFilters();
    } else {
      provider.setFilters(
        propertyType: categoryId,
      );
    }
  }
}

