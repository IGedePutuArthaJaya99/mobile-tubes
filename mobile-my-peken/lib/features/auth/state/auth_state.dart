import 'package:flutter/foundation.dart';

class AuthState extends ChangeNotifier {
  bool isLoggedIn = false;
  bool isSellerMode = false;
  String userName = 'Budi Santoso';
  String userIdentifier = '';
  String selectedLocation = 'Denpasar, Bali';

  void login(String identifier) {
    isLoggedIn = true;
    userIdentifier = identifier.trim();
    if (userIdentifier.contains('@')) {
      userName = userIdentifier.split('@').first;
    }
    notifyListeners();
  }

  void logout() {
    isLoggedIn = false;
    isSellerMode = false;
    notifyListeners();
  }

  void setSellerMode(bool value) {
    isSellerMode = value;
    notifyListeners();
  }

  void setLocation(String location) {
    selectedLocation = location;
    notifyListeners();
  }
}
