import 'package:flutter/material.dart';

class PerfectSuggestionScreen extends StatelessWidget {
  const PerfectSuggestionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final String? selectedImage = args?['selected_image'] as String?;
    final List<dynamic> outfits = args?['outfits'] as List<dynamic>? ?? [];
    final String preferredItem = args?['preferredItem'] as String? ?? 'item';
    final String recommendedColor = args?['Recommended_color'] as String? ?? '';
    final String? fittedOutfitUrl = args?['fitted_outfit'] as String?;

    final bool hasRecommendations = outfits.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFB00000),
        foregroundColor: Colors.white,
        title: const Text('Suggestions', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selected Item
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                'Selected Item',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: selectedImage == null || selectedImage.isEmpty
                    ? const Center(child: Text('No image'))
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: selectedImage.startsWith('http')
                            ? Image.network(
                                selectedImage,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: double.infinity,
                              )
                            : Image.file(
                                // If you saved local path earlier – adjust if needed
                                // For simplicity assuming network URL from previous screens
                                // If local: use Image.file(File(selectedImage))
                                selectedImage,
                                fit: BoxFit.contain,
                              ),
                      ),
              ),
            ),

            const SizedBox(height: 24),

            // Recommendations Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Recommended $preferredItem',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: hasRecommendations
                  ? GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: outfits.length,
                      itemBuilder: (context, index) {
                        final outfit = outfits[index];
                        final imageUrl = outfit['Outfit_image_url']?.toString() ?? '';

                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(
                                Icons.broken_image,
                                size: 50,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        );
                      },
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 60),
                      child: Center(
                        child: Text(
                          'Recommended $preferredItem color $recommendedColor not in your wardrobe',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF706C6C),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
            ),

            const SizedBox(height: 40),

            // Try On Button
            Center(
              child: SizedBox(
                width: 160,
                height: 56,
                child: ElevatedButton(
                  onPressed: fittedOutfitUrl == null || fittedOutfitUrl.isEmpty
                      ? null
                      : () {
                          Navigator.pushNamed(
                            context,
                            '/fitted-outfit',
                            arguments: {
                              // Pass whatever you need from previous screens
                              'fitted_outfit': fittedOutfitUrl,
                              // You can also pass shirtColor, pantColor, bodyType, confidence
                              // if your backend returns them – for now using minimal
                              'shirtColor': 'Unknown',   // ← adjust if available in response
                              'pantColor': 'Unknown',
                              'bodyType': 'average',
                              'confidence': 'N/A',
                            },
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF050404),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                    disabledBackgroundColor: Colors.grey.shade400,
                  ),
                  child: const Text(
                    'Try On',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}