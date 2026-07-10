class UserModel {
  String uid = "";
  String name = "";
  String email = "";
  String role = ""; // student / teacher / admin

  UserModel();

  // Getters
  String get getUid => uid;
  String get getName => name;
  String get getEmail => email;
  String get getRole => role;

  // Setters
  set setUid(String value) => uid = value;
  set setName(String value) => name = value;
  set setEmail(String value) => email = value;
  set setRole(String value) => role = value;
}