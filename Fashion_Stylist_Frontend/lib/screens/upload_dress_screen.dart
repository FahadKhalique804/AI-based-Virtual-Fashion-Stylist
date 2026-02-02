import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../services/api.dart';

class UploadDressScreen extends StatefulWidget {
  const UploadDressScreen({super.key});

  @override
  State<UploadDressScreen> createState() => _UploadDressScreenState();
}

class _UploadDressScreenState extends State<UploadDressScreen> {
  File? _selectedImage;
  int? _selectedCategoryId;
  int? _selectedColorId;
  bool _isLoading = false;
  String? _errorMessage;

  final picker = ImagePicker();

  // Same static lists as in your original code
  final List<Map<String, dynamic>> _categories = [
    {'id': 1, 'name': 'Shirt'},
    {'id': 2, 'name': 'Pants'},
    // Add more when backend supports them
    // {'id': 3, 'name': 'Shalwar Kameez'},
    // {'id': 4, 'name': 'Hoodies'},
    // ...
  ];

  final List<Map<String, dynamic>> _colors = [
    {'id': 1, 'name': 'Black'},
    {'id': 2, 'name': 'White'},
    {'id': 3, 'name': 'Blue'},
    {'id': 4, 'name': 'Gray'},
    {'id': 5, 'name': 'Brown'},
    {'id': 6, 'name': 'Red'},
    {'id': 7, 'name': 'Pink'},
    {'id': 8, 'name': 'Orange'},
    {'id': 9, 'name': 'Yellow'},
    {'id': 10, 'name': 'Purple'},
  ];

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveOutfit() async {
    if (_selectedImage == null || _selectedCategoryId == null || _selectedColorId == null) {
      setState(() {
        _errorMessage = 'Please select category, color, and an image';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final wardrobeId = args?['wardrobe_id']?.toString();

    if (wardrobeId == null) {
      setState(() {
        _errorMessage = 'Wardrobe information is missing';
        _isLoading = false;
      });
      return;
    }

    try {
      var request = http.MultipartRequest('POST', Uri.parse(Api.addOutfit));

      // Add image file
      request.files.add(await http.MultipartFile.fromPath(
        'Outfit_image',
        _selectedImage!.path,
        filename: 'outfit_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ));

      // Add other fields
      request.fields['Wardrobe_id'] = wardrobeId;
      request.fields['Category_id'] = _selectedCategoryId.toString();
      request.fields['color_id'] = _selectedColorId.toString();

      final response = await request.send();

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Outfit successfully saved!'),
            backgroundColor: Colors.green,
          ),
        );

        // Clear selections
        setState(() {
          _selectedImage = null;
          _selectedCategoryId = null;
          _selectedColorId = null;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to upload outfit';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _goToWardrobeCollection() {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final wardrobeId = args?['wardrobe_id']?.toString();
    final wardrobeName = args?['wardrobe_name']?.toString();
    final user = args?['user'];

    if (wardrobeId != null) {
      Navigator.pushReplacementNamed(
        context,
        '/wardrobe-collection',
        arguments: {
          'wardrobe_id': wardrobeId,
          'wardrobe_name': wardrobeName,
          'user': user,
        },
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final wardrobeName = args?['wardrobe_name']?.toString() ?? 'My Wardrobe';

    return Scaffold(
      backgroundColor: const Color(0xFFD6D3D3),
      appBar: AppBar(
        title: const Text('Upload Outfit'),
        backgroundColor: Colors.grey.shade800,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'Wardrobe: $wardrobeName',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 32),

            const Text(
              'Select Category',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _categories.map((cat) {
                final isSelected = _selectedCategoryId == cat['id'];
                return ChoiceChip(
                  label: Text(cat['name']),
                  selected: isSelected,
                  selectedColor: const Color(0xFFF3A6A6),
                  backgroundColor: const Color(0xFF434242),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black87 : Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategoryId = selected ? cat['id'] : null;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            const Text(
              'Select Color',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade600),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButton<int?>(
                value: _selectedColorId,
                hint: const Text('Select Color'),
                isExpanded: true,
                underline: const SizedBox(),
                items: _colors.map((c) {
                  return DropdownMenuItem<int?>(
                    value: c['id'],
                    child: Text(c['name']),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedColorId = value);
                },
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'Upload Image',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),

            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFB00000), width: 2),
                ),
                child: _selectedImage == null
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate, size: 48, color: Color(0xFFB00000)),
                            SizedBox(height: 8),
                            Text('Choose from Gallery', style: TextStyle(color: Color(0xFFB00000))),
                          ],
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
              ),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Center(
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
              ),
            ],

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveOutfit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B3A3A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                      )
                    : const Text(
                        'Save Outfit',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: _goToWardrobeCollection,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF3B3A3A)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text(
                  'Go to Wardrobe Collection',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF3B3A3A)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}