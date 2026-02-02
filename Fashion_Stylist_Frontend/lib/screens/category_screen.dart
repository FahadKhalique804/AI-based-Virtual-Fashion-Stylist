import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<dynamic> _outfits = [];
  dynamic _selectedOutfit;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchOutfits();
  }

  Future<void> _fetchOutfits() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final wardrobeId = args?['wardrobe_id']?.toString();
    final categoryName = args?['category_name']?.toString()?.toLowerCase();

    if (wardrobeId == null || categoryName == null) {
      setState(() {
        _errorMessage = 'Missing wardrobe or category information';
        _isLoading = false;
      });
      return;
    }

    try {
      final url = Api.getOutfitsByWardrobeAndCategory(wardrobeId, categoryName);
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _outfits = (data is List) ? data : [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load items';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error. Please try again.';
        _isLoading = false;
      });
    }
  }

  void _handleTryOn() {
    if (_selectedOutfit == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an item first')),
      );
      return;
    }

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final wardrobeId = args?['wardrobe_id'];
    final wardrobeName = args?['wardrobe_name'];
    final user = args?['user'];
    final categoryName = args?['category_name'];

    final colorName = _selectedOutfit['color_name']?.toString() ?? '';

    Navigator.pushNamed(
      context,
      '/what-needs-match',
      arguments: {
        'selected_image': _selectedOutfit['Outfit_image_url'],
        'wardrobe_id': wardrobeId,
        'wardrobe_name': wardrobeName,
        'user': user,
        'color_name': colorName,
        'category_name': categoryName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final wardrobeName = args?['wardrobe_name']?.toString() ?? 'My Wardrobe';
    final categoryName = args?['category_name']?.toString()?.toUpperCase() ?? 'Items';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFB00000),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              categoryName,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              wardrobeName,
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : _outfits.isEmpty
                        ? const Center(
                            child: Text(
                              'No items in this category',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(12),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 0.75,
                            ),
                            itemCount: _outfits.length,
                            itemBuilder: (context, index) {
                              final item = _outfits[index];
                              final isSelected = _selectedOutfit?['Outfit_id'] == item['Outfit_id'];
                              final imageUrl = item['Outfit_image_url']?.toString() ?? '';

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedOutfit = item;
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected ? const Color(0xFFB00000) : Colors.transparent,
                                      width: 3,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(9),
                                    child: Image.network(
                                      imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(
                                        Icons.broken_image,
                                        size: 60,
                                        color: Colors.grey,
                                      ),
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                                      },
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
          ),

          // Bottom Try On button + simple nav bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _selectedOutfit == null ? null : _handleTryOn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF555555),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text(
                      'Try On',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Simple bottom nav (Wardrobe + Profile)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: Colors.grey.shade300)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(
                        icon: Icons.checkroom_outlined,
                        label: 'Wardrobe',
                        onTap: () {
                          // Go back to wardrobe collection
                          Navigator.pop(context);
                        },
                      ),
                      _buildNavItem(
                        icon: Icons.person_outline,
                        label: 'Profile',
                        onTap: () {
                          Navigator.pushNamed(context, '/profile');
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: Colors.black87),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}