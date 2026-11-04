import 'api_client.dart';

Future<void> testApi() async {
  final api = ApiClient();

  try {
    final data = await api.get('/posts/1');

    print('API SUCCESS!');
    print(data);
    print('Title: ${data['title']}');
  } catch (e) {
    print(e);
  } finally {
    api.dispose();
  }
}