
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userNameProvider =
    NotifierProvider<UserNameNotifier, String>(
  UserNameNotifier.new,
);

class UserNameNotifier extends Notifier<String> {
  @override
  String build() {
    return 'F!en User';
  }

  void updateName(String newName) {
    final name = newName.trim();
    if (name.isNotEmpty) {
      state = name;
    }
  }

  void clearName() {
    state = 'F!en User';
  }
}
