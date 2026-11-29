part of 'screen.dart';

extension ScreenLayout on ScreenState {
  Widget layout(
    String title,
    List<Widget> children, {
    String? caption,
    bool navigation = false,
    bool leading = true,
  }) {
    final index = roots.indexOf(page);
    final signed = db['signed'] == true;
    return Scaffold(
      backgroundColor: const Color(0xfff3f8f7),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-.84, -1),
            radius: 1,
            colors: [Color(0xfff1e4e2), Color(0xfff3f8f7)],
          ),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(.85, 1),
              radius: .85,
              colors: [Color(0xffb4bdf6), Color(0x00b4bdf6)],
            ),
          ),
          child: SafeArea(
            bottom: !navigation,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 596),
                child: Form(
                  key: formKey,
                  child: _PageBody(
                    eager:
                        page.endsWith("Form") ||
                        [
                          "transaction",
                          "signup",
                          "login",
                          "reset",
                          "profile",
                        ].contains(page),
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
                    children: [
                      Row(
                        children: [
                          if (leading && !navigation)
                            IconButton(
                              tooltip: 'Quay lại',
                              onPressed: back,
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                          const Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: LoomBrand(),
                              ),
                            ),
                          ),
                          if (signed)
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: const Color(0xffe3dcf3),
                              child: Text(
                                (db['profile']['name'] as String)
                                    .characters
                                    .first,
                                style: const TextStyle(
                                  color: purple,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      if (caption != null)
                        Text(
                          caption,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: muted,
                          ),
                        ),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -.8,
                          height: 1.24,
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (final child in children)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: child,
                        ),
                      if (error.isNotEmpty)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            error,
                            style: const TextStyle(color: loss),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: navigation
          ? NavigationBar(
              height: 70,
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xffe7dff6),
              selectedIndex: index < 0 ? 0 : index,
              onDestinationSelected: (i) => context.go('/${roots[i]}'),
              destinations: [
                for (int i = 0; i < 4; i++)
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible:
                          i == 2 &&
                          rows(db, 'notes').any((n) => n['read'] == false),
                      child: Icon(navIcons[i]),
                    ),
                    label: navLabels[i],
                  ),
              ],
            )
          : null,
    );
  }
}
