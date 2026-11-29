import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/agenda_collection.dart';
import 'wallet_provider.dart';

class WalletPage extends ScreenPage {
  const WalletPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _WalletState();
}

class _WalletState extends ScreenState {
  @override
  Widget buildPage() {
    return collectionView(walletItems(group), tasks: false);
  }
}
