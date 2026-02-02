import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../services/api.dart';

class WhatNeedsMatchScreen extends StatefulWidget {
  const WhatNeedsMatchScreen({super.key});

  @override
  State<WhatNeedsMatchScreen> createState() => _WhatNeedsMatchScreenState();
}

class _WhatNeedsMatchScreenState extends State<WhatNeedsMatchScreen> {
  String? _imagePath;
  String _preferredItem = 'pants';
  String _bodyType = 'average';
  bool _isLoading = false;
  String? _errorMessage;

  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final selectedImage = args?['selected_image'] as String?;
    if (selectedImage != null && selectedImage.isNotEmpty) {
      // For now we assume it's a network URL — if local path needed, adjust
      setState(() {
        _imagePath = selectedImage;
      });
    }
  }

  Future<void> _pickFromGallery() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  Future<void> _handleDone() async {
    if (_imagePath == null) {
      setState(() {
        _errorMessage = 'Please select an image';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final wardrobeId = args?['wardrobe_id']?.toString();
    final colorName = args?['color_name']?.toString();

    if (wardrobeId == null) {
      setState(() {
        _errorMessage = 'Wardrobe information missing';
        _isLoading = false;
      });
      return;
    }

    try {
      var request = http.MultipartRequest('POST', Uri.parse(Api.recommend));

      // Add image (local file or remote — here assuming local from picker or previous)
      if (_imagePath!.startsWith('http')) {
        // If it's still a network URL, download or handle differently (simplified: skip or use bytes)
        // For real app → better to download first or pass URL if backend supports
        // Here we assume user re-picked local file
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          _imagePath!,
          filename: 'upload_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ));
      } else {
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          _imagePath!,
          filename: 'upload.jpg',
        ));
      }

      request.fields.addAll({
        'preferredItem': _preferredItem,
        'wardrobe_id': wardrobeId,
        'selected_color_name': colorName ?? '',
        'body_type': _bodyType,
      });

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody);

        if (!mounted) return;

        Navigator.pushNamed(
          context,
          '/perfect-suggestion',
          arguments: {
            'selected_image': _imagePath,
            'outfits': data['outfits'] ?? [],
            'preferredItem': _preferredItem,
            'Recommended_color': data['recommended_color'] ?? '',
            'fitted_outfit': data['fitted_outfit_image'] ?? '',
            'wardrobe_id': wardrobeId,
            // 'user': args?['user'],
          },
        );
      } else {
        setState(() {
          _errorMessage = 'Recommendation failed: ${response.reasonPhrase}';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final initialImage = args?['selected_image'] as String?;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFB00000),
        foregroundColor: Colors.white,
        title: const Text('What Needs a Match?', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gallery button
            Center(
              child: ElevatedButton.icon(
                onPressed: _pickFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Gallery'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.black87,
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Selected item:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFFAA2020),
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 3),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade100,
              ),
              child: _imagePath == null
                  ? const Center(child: Text('No image selected'))
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: _imagePath!.startsWith('http')
                          ? Image.network(
                              _imagePath!,
                              fit: BoxFit.contain,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 80),
                            )
                          : Image.file(
                              File(_imagePath!),
                              fit: BoxFit.contain,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                    ),
            ),

            const SizedBox(height: 32),

            const Text(
              'Select Preferred Item:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFFAA2020),
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 12),

            ...['pants', 'shirt'].map((item) => RadioListTile<String>(
                  title: Text(item.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700)),
                  value: item,
                  groupValue: _preferredItem,
                  onChanged: (val) => setState(() => _preferredItem = val!),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                )),

            const SizedBox(height: 32),

            const Text(
              'Select Body Type:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFFAA2020),
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 12),

            ...['slim', 'average', 'fat'].map((type) => RadioListTile<String>(
                  title: Text(type.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700)),
                  value: type,
                  groupValue: _bodyType,
                  onChanged: (val) => setState(() => _bodyType = val!),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                )),

            if (_errorMessage != null) ...[
              const SizedBox(height: 24),
              Center(
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
              ),
            ],

            const SizedBox(height: 40),

            Center(
              child: SizedBox(
                width: 160,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleDone,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB00000),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                        )
                      : const Text(
                          'Done',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}