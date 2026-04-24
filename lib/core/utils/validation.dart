sealed class Validator {
  static bool emailAndPassword({
    required String? email,
    String? name,

    required String? password,
  }) {
    bool _check = false;
    if (email == null ||
        name == null ||
        name.isEmpty ||
        email.length < 5 ||
        password == null ||
        password.length < 6) {
      _check = false;
    }
    if (email!.length >= 10 && password!.length >= 6) {
      _check = true;
    }

    return _check;
  }

  static bool cardValidator({
    required String? userName,
    required String? cardNumber,
    required String? mmYY,
  }) {
    bool _check = false;
    if (userName == null ||
        cardNumber == null ||
        mmYY == null ||
        userName.length < 2 ||
        cardNumber.length != 16 ||
        mmYY.length != 4) {
      return _check;
    } else {
      _check = true;
    }
    return _check;
  }
}
