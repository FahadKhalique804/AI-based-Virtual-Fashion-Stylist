import 'package:flutter/material.dart';

class WardrobeCollectionScreen extends StatelessWidget {
  const WardrobeCollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final String wardrobeId = args?['wardrobe_id']?.toString() ?? '';
    final String wardrobeName = args?['wardrobe_name']?.toString() ?? 'My Wardrobe';
    final user = args?['user'] as Map<String, dynamic>?;

    // You can expand this list later with more categories
    final categories = [
      {'name': 'Shirt', 'icon': Icons.checkroom},
      {'name': 'Pants', 'icon': Icons.straighten},
      {'name': 'Shoes', 'icon': Icons.dry_cleaning},
      {'name': 'Coat', 'icon': Icons.coat},
      {'name': 'Hoodie', 'icon': Icons.hood},
      {'name': 'Trouser', 'icon': Icons.straighten},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFC0B6B6),
      body: SafeArea(
        child: Column(
          children: [
            // Top title
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Wardrobe: $wardrobeName',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 24,
                  childAspectRatio: 0.85,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final categoryName = (cat['name'] as String).toLowerCase();

                  return GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/category',
                        arguments: {
                          'wardrobe_id': wardrobeId,
                          'wardrobe_name': wardrobeName,
                          'category_name': categoryName,
                          'user': user,
                        },
                      );
                    },
                    child: Column(
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(
                            cat['icon'] as IconData,
                            size: 50,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF454343),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            categoryName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom action buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/upload-dress',
                          arguments: {
                            'wardrobe_id': wardrobeId,
                            'wardrobe_name': wardrobeName,
                            'user': user,
                          },
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF141010),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Add dress items',
                        style: TextStyle(color: Colors.white, fontSize: 15),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Navigate to the "What needs match" or recommendation flow
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Try On feature – coming soon')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF141010),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Try on',
                        style: TextStyle(color: Colors.white, fontSize: 15),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}