// lib/services/api.dart
class Api {
  // CHANGE THIS to your actual backend address
  // (localhost won't work on real device/emulator unless you use special tricks)
  static const String baseUrl = "http://192.168.1.2:5000";   // ← your LAN IP + port

  // Auth
  static String get login => "$baseUrl/user/login";
  static String get signup => "$baseUrl/user/Signup";

  // Wardrobe
  static String get addWardrobe => "$baseUrl/wardrobe/add";
  static String getWardrobes(String userId) => "$baseUrl/wardrobe/get/$userId";

  // Outfits / Items
  static String addOutfit => "$baseUrl/outfit/add";
  static String getOutfitsByWardrobeAndCategory(String wardrobeId, String category) =>
      "$baseUrl/outfit/api/outfits/wardrobe/$wardrobeId/category/$category";

  // Recommendation / Try-on
  static String get recommend => "$baseUrl/recommendation/recommend";


}