part of 'screen.dart';

class LoomBrand extends StatelessWidget {
  const LoomBrand({super.key});
  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.all_inclusive_rounded, color: purple, size: 30),
      SizedBox(width: 6),
      Text(
        'Loommate',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 18,
          letterSpacing: -.8,
        ),
      ),
    ],
  );
}

class _PageBody extends StatelessWidget {
  const _PageBody({
    required this.eager,
    required this.padding,
    required this.children,
  });
  final bool eager;
  final EdgeInsets padding;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => eager
      ? SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        )
      : ListView(padding: padding, children: children);
}
