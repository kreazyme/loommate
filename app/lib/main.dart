import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'application.dart';
import 'data/repositories/demo_loom_repository.dart';
import 'data/repositories/loom_repository.dart';
import 'data/repositories/preferences_loom_repository.dart';
import 'providers/loom_data_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    Loommate(
      repository: PreferencesLoomRepository(
        preferences: SharedPreferences.getInstance,
        fallback: DemoLoomRepository(),
      ),
    ),
  );
}

class Loommate extends StatefulWidget {
  const Loommate({super.key, required this.repository});
  final LoomRepository repository;

  @override
  State<Loommate> createState() => _LoommateState();
}

class _LoommateState extends State<Loommate> {
  LoomDataProvider? _provider;
  Object? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(Loommate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _provider?.dispose();
      _provider = null;
      _load();
    }
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() => _error = null);
    try {
      final provider = await LoomDataProvider.load(widget.repository);
      if (!mounted || request != _request) {
        provider.dispose();
        return;
      }
      setState(() => _provider = provider);
    } catch (error) {
      if (mounted && request == _request) setState(() => _error = error);
    }
  }

  @override
  void dispose() {
    _provider?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = _provider;
    if (provider != null) return LoomApp(dataProvider: provider);
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: _error != null
              ? TextButton(
                  onPressed: _load,
                  child: const Text('Không thể mở dữ liệu · Thử lại'),
                )
              : const CircularProgressIndicator(),
        ),
      ),
    );
  }
}
