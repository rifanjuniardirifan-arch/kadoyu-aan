
class AccountStorage {
  static final Map<String, String> accounts = {};

  static bool register(String email, String password) {
    final normalizedEmail = email.trim().toLowerCase();

    if (accounts.containsKey(normalizedEmail)) {
      return false;
    }

    accounts[normalizedEmail] = password;
    return true;
  }

  static bool login(String email, String password) {
    final normalizedEmail = email.trim().toLowerCase();

    return accounts.containsKey(normalizedEmail) &&
        accounts[normalizedEmail] == password;
  }
}
