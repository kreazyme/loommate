part of 'screen.dart';

extension ScreenControls on ScreenState {
  Future<bool> confirm(String title, String text, String label) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(label),
            ),
          ],
        ),
      ) ??
      false;
  Widget btn(
    String label,
    VoidCallback action, {
    bool primary = true,
    IconData? icon,
  }) {
    final child = Text(label, textAlign: TextAlign.center);
    return primary
        ? FilledButton.icon(
            onPressed: busy ? null : action,
            icon: icon == null ? null : Icon(icon, size: 18),
            label: child,
          )
        : OutlinedButton.icon(
            onPressed: busy ? null : action,
            icon: icon == null ? null : Icon(icon, size: 18),
            label: child,
          );
  }

  Widget card(Widget child, {Color color = glass}) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: line),
    ),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
  Widget section(String title) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
  Widget empty(String msg) =>
      card(Text(msg, style: const TextStyle(color: muted)));
  Widget tile(
    String title,
    String sub,
    IconData icon,
    VoidCallback? action, {
    String end = '',
    Color tone = purple,
  }) {
    return Material(
      color: glass,
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: line),
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: tone.withValues(alpha: .10),
          child: Icon(icon, size: 19, color: tone),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        subtitle: sub.isEmpty
            ? null
            : Text(sub, style: const TextStyle(fontSize: 12, color: muted)),
        trailing: end.isNotEmpty
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      MediaQuery.sizeOf(context).width.clamp(0, 560) * .29,
                ),
                child: Text(
                  end,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 12,
                    color: tone,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              )
            : action == null
            ? null
            : const Icon(Icons.chevron_right, size: 18, color: muted),
        onTap: action,
      ),
    );
  }

  Widget segments(
    List<String> labels,
    String selected,
    ValueChanged<String> onChange,
  ) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: const Color(0xffe8e6e4),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        for (final label in labels)
          Expanded(
            child: Semantics(
              selected: label == selected,
              child: Material(
                color: label == selected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
                elevation: label == selected ? 1 : 0,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => onChange(label),
                  child: Container(
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: label == selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
  Widget field(
    String key,
    String label, {
    String initial = '',
    bool required = true,
    bool email = false,
    bool password = false,
    bool number = false,
    int lines = 1,
    String? Function(String)? check,
  }) {
    val(key, initial);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        TextFormField(
          key: ValueKey(key),
          initialValue: draft[key],
          onChanged: (v) => draft[key] = v,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          obscureText: password && hidePassword,
          maxLines: lines,
          keyboardType: email
              ? TextInputType.emailAddress
              : number
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          decoration: InputDecoration(
            semanticCounterText: label,
            hintText: label,
            suffixIcon: password
                ? IconButton(
                    tooltip: hidePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => change(() => hidePassword = !hidePassword),
                  )
                : null,
          ),
          validator: (value) {
            final v = (value ?? '').trim();
            if (required && v.isEmpty) {
              return 'Vui lòng nhập ${label.toLowerCase()}.';
            }
            if (email && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
              return 'Email chưa hợp lệ.';
            }
            return check?.call(v);
          },
        ),
      ],
    );
  }

  String str(String k) => draft[k]?.toString().trim() ?? '';
  Widget pick(
    String key,
    String label,
    List<String> options, {
    String? initial,
  }) {
    final v = val(key, initial ?? options.first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey('$key:$v'),
          isExpanded: true,
          initialValue: v,
          items: [
            for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: (s) {
            if (s != null) select(key, s);
          },
        ),
      ],
    );
  }

  Widget dateField(
    String key,
    String label,
    String initial, {
    bool past = false,
  }) {
    final value = val(key, initial) as String;
    return tile(
      label,
      niceDate(value),
      Icons.calendar_today_outlined,
      () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.parse(value),
          firstDate: DateTime(1900),
          lastDate: past ? DateTime.now() : DateTime(2200),
        );
        if (date != null && mounted) select(key, day(date));
      },
    );
  }
}
