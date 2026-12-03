import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';

/// White rounded surface used across every screen.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = surfaceLift,
    this.borderColor = hairline,
    this.radius = 16,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final decorated = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
    if (onTap == null) return decorated;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: decorated),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.only(bottom: 10),
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  Text(
                    actionLabel!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: clay,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right_rounded,
                      size: 17, color: clay),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class PageHead extends StatelessWidget {
  const PageHead({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.trailing,
    this.showBack = true,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? trailing;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showBack)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Tooltip(
                    message: 'Quay lại',
                    child: Material(
                      color: surfaceLift,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                        side: BorderSide(color: ink.withValues(alpha: 0.12)),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: () => Navigator.maybePop(context),
                        child: const SizedBox(
                          width: 42,
                          height: 42,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (eyebrow != null)
                      Text(
                        eyebrow!.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10.5,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w700,
                          color: muted,
                        ),
                      ),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: ink,
                        letterSpacing: -0.3,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: const TextStyle(fontSize: 13, color: muted),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ],
      ),
    );
  }
}

class SoftPill extends StatelessWidget {
  const SoftPill(
      {super.key, required this.label, this.icon, this.color = clay});

  final String label;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: sandTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class PillTabs extends StatelessWidget {
  const PillTabs({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
  });

  final List<String> tabs;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  decoration: BoxDecoration(
                    color: index == i ? clayDeep : surfaceLift,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: index == i ? clayDeep : hairline,
                    ),
                  ),
                  child: Text(
                    tabs[i],
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: index == i ? surfaceLift : ink,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class StatLine extends StatelessWidget {
  const StatLine({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = ink,
    this.bold = false,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool bold;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                color: bold ? ink : muted,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: bold ? 14.5 : 13.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class FormLabel extends StatelessWidget {
  const FormLabel(this.text, {super.key, this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: ink,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: hint == null
          ? Text(text, style: labelStyle)
          : Row(
              children: [
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: labelStyle,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hint!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: graphite),
                  ),
                ),
              ],
            ),
    );
  }
}

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.keyboardType,
    this.readOnly = false,
    this.maxLines = 1,
    this.suffix,
    this.onChanged,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final bool readOnly;
  final int maxLines;
  final String? suffix;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel(label),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          maxLines: maxLines,
          autocorrect: false,
          smartDashesType: SmartDashesType.disabled,
          smartQuotesType: SmartQuotesType.disabled,
          onChanged: onChanged,
          inputFormatters: inputFormatters,
          style: TextStyle(
            fontSize: 15,
            color: readOnly ? muted : ink,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            suffixText: suffix,
            suffixStyle: const TextStyle(fontSize: 13, color: muted),
          ),
        ),
      ],
    );
  }
}

class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  Future<void> _open(BuildContext context) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: surfaceLift,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _OptionSheet(
        title: label,
        options: options,
        selected: value,
      ),
    );
    if (result != null && result != value) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel(label),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _open(context),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: surfaceLift,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: hairline),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14.5, color: ink),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    size: 20, color: muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionSheet extends StatelessWidget {
  const _OptionSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<String> options;
  final String selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final option in options)
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                    title: Text(
                      option,
                      style: TextStyle(
                        fontSize: 15,
                        color: ink,
                        fontWeight: option == selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                    trailing: option == selected
                        ? const Icon(Icons.check_rounded, size: 18, color: clay)
                        : null,
                    onTap: () => Navigator.pop(context, option),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;

  Future<void> _open(BuildContext context) async {
    final first = firstDate ?? DateTime(2018);
    final last = lastDate ?? DateTime(2030);
    final initial = value.isBefore(first)
        ? first
        : value.isAfter(last)
            ? last
            : value;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      helpText: 'Chọn ngày',
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel(label),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _open(context),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: surfaceLift,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: hairline),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 17, color: muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    formatDate(value),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: ink),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    size: 20, color: muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: clayDeep,
          foregroundColor: surfaceLift,
          disabledBackgroundColor: graphite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class GhostAction extends StatelessWidget {
  const GhostAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 19),
        label: Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: clayDeep,
          side: const BorderSide(color: hairline),
          backgroundColor: surfaceLift,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class InlineNote extends StatelessWidget {
  const InlineNote(
      {super.key, required this.text, this.icon = Icons.info_outline_rounded});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: claySoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: clay),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 10.5, color: clay, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class TrendChip extends StatelessWidget {
  const TrendChip({super.key, required this.value, this.suffix = '%'});

  final double value;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final isFlat = value.abs() < 0.005;
    final positive = value > 0;
    final color = isFlat ? clay : (positive ? olive : statusRed);
    final bgColor = isFlat
        ? sandTint
        : (positive ? softGreen : const Color(0xFFF7E9E8));
    final icon = isFlat
        ? Icons.remove_rounded
        : (positive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 2),
          Text(
            '${formatDecimal(value.abs())}$suffix',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sparkline nhỏ gọn (36x14) vẽ đường xu hướng giá trực quan bằng CustomPainter.
class PriceSparkline extends StatelessWidget {
  const PriceSparkline({
    super.key,
    required this.changePercent,
    this.points,
    this.width = 36,
    this.height = 14,
    this.color,
  });

  final double changePercent;
  final List<double>? points;
  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final strokeColor = color ?? (changePercent >= 0 ? olive : statusRed);
    return CustomPaint(
      size: Size(width, height),
      painter: PriceSparklinePainter(
        changePercent: changePercent,
        points: points,
        color: strokeColor,
      ),
    );
  }
}

class PriceSparklinePainter extends CustomPainter {
  const PriceSparklinePainter({
    required this.changePercent,
    this.points,
    required this.color,
  });

  final double changePercent;
  final List<double>? points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final path = Path();
    final w = size.width;
    final h = size.height;

    if (points != null && points!.length >= 2) {
      final pts = points!;
      final minVal = pts.reduce((a, b) => a < b ? a : b);
      final maxVal = pts.reduce((a, b) => a > b ? a : b);
      final range = (maxVal - minVal).abs() < 1e-4 ? 1.0 : maxVal - minVal;
      final dx = w / (pts.length - 1);

      path.moveTo(0, h - ((pts[0] - minVal) / range * (h - 4) + 2));
      for (var i = 1; i < pts.length; i++) {
        final x = i * dx;
        final y = h - ((pts[i] - minVal) / range * (h - 4) + 2);
        path.lineTo(x, y);
      }
      canvas.drawPath(path, paint);
      final lastY = h - ((pts.last - minVal) / range * (h - 4) + 2);
      final dotPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;
      canvas.drawCircle(Offset(w, lastY), 1.8, dotPaint);
      return;
    }

    final upward = changePercent >= 0;
    final startY = upward ? h * 0.8 : h * 0.2;
    final midY1 = upward ? h * 0.65 : h * 0.35;
    final midY2 = upward ? h * 0.45 : h * 0.55;
    final endY = upward ? h * 0.15 : h * 0.85;

    path.moveTo(0, startY);
    path.cubicTo(w * 0.3, midY1, w * 0.6, midY2, w, endY);

    canvas.drawPath(path, paint);

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(Offset(w, endY), 1.8, dotPaint);
  }

  @override
  bool shouldRepaint(covariant PriceSparklinePainter oldDelegate) =>
      oldDelegate.changePercent != changePercent ||
      oldDelegate.color != color ||
      oldDelegate.points != points;
}

class MeterBar extends StatelessWidget {
  const MeterBar({
    super.key,
    required this.value,
    this.color = clay,
    this.height = 5,
    this.background = sandTint,
  });

  final double value;
  final Color color;
  final double height;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final ratio = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: background,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: ratio,
          child: Container(color: color),
        ),
      ),
    );
  }
}

class MiniBars extends StatelessWidget {
  const MiniBars({
    super.key,
    required this.values,
    required this.labels,
    this.height = 74,
    this.highlight = -1,
  });

  final List<double> values;
  final List<String> labels;
  final double height;
  final int highlight;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold<double>(0, (max, v) => v > max ? v : max);
    return SizedBox(
      height: height + 20,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: maxValue == 0
                              ? 0.04
                              : (values[i] / maxValue).clamp(0.04, 1),
                          child: Container(
                            decoration: BoxDecoration(
                              color: i == highlight ? clayDeep : claySoft,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      labels[i],
                      style: const TextStyle(fontSize: 9, color: graphite),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<String?> showSeasonSheet(
  BuildContext context,
  AppStore store, {
  String? selected,
  String? excludeId,
}) {
  final current = selected ?? store.seasonId;
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: surfaceLift,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
            child: Text(
              'Chọn mùa vụ',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
          for (final season in store.seasons.where((s) => s.id != excludeId))
            ListTile(
              dense: true,
              title: Text(
                season.ten,
                style: TextStyle(
                  fontSize: 13,
                  color: ink,
                  fontWeight:
                      season.id == current ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              subtitle: Text(
                '${formatDate(season.batDau)} – ${formatDate(season.ketThuc)} · ${season.trangThai}',
                style: const TextStyle(fontSize: 10, color: muted),
              ),
              trailing: season.id == current
                  ? const Icon(Icons.check_rounded, size: 18, color: clay)
                  : null,
              onTap: () => Navigator.pop(context, season.id),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

class CompactSelect extends StatelessWidget {
  const CompactSelect({
    super.key,
    required this.icon,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: surfaceLift,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: hairline),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: clay),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: 15, color: muted),
          ],
        ),
      ),
    );
  }
}

class SeasonSwitcher extends StatelessWidget {
  const SeasonSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return GestureDetector(
      onTap: () => _open(context, store),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: surfaceLift,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_month_outlined, size: 13, color: clay),
            const SizedBox(width: 6),
            Text(
              store.season.ten,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: 15, color: muted),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, AppStore store) async {
    final selected = await showSeasonSheet(context, store);
    if (selected != null) store.selectSeason(selected);
  }
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(
      {super.key, required this.text, this.icon = Icons.inbox_rounded});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Column(
        children: [
          Icon(icon, size: 26, color: graphite),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: muted),
          ),
        ],
      ),
    );
  }
}

/// Standard "page list" padding used by tab roots and pushed screens.
EdgeInsets pagePadding() => const EdgeInsets.fromLTRB(16, 8, 16, 28);

/// Compact pill-shaped toast/notification using [ScaffoldMessengerState].
void showMessengerToast(
  ScaffoldMessengerState messenger,
  String message, {
  bool isError = false,
}) {
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(milliseconds: 1800),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      backgroundColor: isError ? statusRed : null,
      content: Text(
        message,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      ),
    ),
  );
}

/// Shows a compact, non-intrusive toast that clears any previous notification.
void showAppToast(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  showMessengerToast(
    ScaffoldMessenger.of(context),
    message,
    isError: isError,
  );
}
