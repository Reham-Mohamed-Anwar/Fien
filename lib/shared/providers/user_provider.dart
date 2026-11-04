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
    state = newName;
  }
void toggleName() {
  state = state == 'Reham' ? 'F!en User' : 'Reham';
}
}