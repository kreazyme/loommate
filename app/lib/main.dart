import 'package:material_ui/material_ui.dart';
import 'loom/application.dart';
import 'loom/store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Loommate());
}

class Loommate extends StatefulWidget {
  const Loommate({super.key});
  @override
  State<Loommate> createState() => _LoommateState();
}

class _LoommateState extends State<Loommate> {
  late Future<LoomStore> loading = LoomStore.load();
  @override
  Widget build(BuildContext context) => FutureBuilder<LoomStore>(
    future: loading,
    builder: (context, snapshot) {
      final store = snapshot.data;
      if (store != null) return LoomApp(store: store);
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: snapshot.hasError
                ? TextButton(
                    onPressed: () => setState(() => loading = LoomStore.load()),
                    child: const Text('Không thể mở dữ liệu · Thử lại'),
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    },
  );
}
