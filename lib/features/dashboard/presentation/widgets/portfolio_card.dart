import 'package:flutter/material.dart';

import '../../../../core/constants/project_status.dart';
import '../../../../core/extensions/project_status_style.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shapes.dart';
import '../../../../core/theme/app_spacing.dart';
import 'portfolio_donut_chart.dart';

/// Kartu portofolio: donut chart proporsi status + legend yang bisa di-tap.
///
/// [expanded] dipakai pada layout desktop/tablet lebar: donut, tipografi, dan
/// jarak antar legend diperbesar, lalu konten diletakkan di tengah tinggi kartu
/// agar tidak menyisakan ruang kosong. Layout HP tetap memakai ukuran lama.
class PortfolioCard extends StatefulWidget {
  const PortfolioCard({
    super.key,
    required this.data,
    required this.totalProjects,
    required this.width,
    this.expanded = false,
  });

  final Map<ProjectStatus, int> data;
  final int totalProjects;

  /// Lebar kartu yang tersedia dari parent (dipakai menghitung ukuran donut).
  final double width;

  final bool expanded;

  @override
  State<PortfolioCard> createState() => _PortfolioCardState();
}

class _PortfolioCardState extends State<PortfolioCard> {
  ProjectStatus? _selected;

  void _select(ProjectStatus status) {
    setState(() => _selected = _selected == status ? null : status);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expanded = widget.expanded;
    final padding = expanded ? AppSpacing.lg : AppSpacing.md;
    final innerWidth = (widget.width - padding * 2).clamp(0.0, double.infinity);
    final stacked = innerWidth < 280;
    final secondaryText = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    final dimension = expanded
        ? (innerWidth * 0.48).clamp(160.0, 320.0).toDouble()
        : (innerWidth * 0.42).clamp(112.0, 152.0).toDouble();

    final legend = Column(
      spacing: expanded ? AppSpacing.xs : 0,
      children: [
        for (final entry in widget.data.entries)
          _LegendRow(
            status: entry.key,
            count: entry.value,
            total: widget.totalProjects,
            isSelected: _selected == entry.key,
            expanded: expanded,
            onTap: () => _select(entry.key),
          ),
      ],
    );

    final chart = PortfolioDonutChart(
      data: widget.data,
      selectedStatus: _selected,
      onStatusSelected: _select,
      dimension: dimension,
      expanded: expanded,
    );

    final body = stacked
        ? Column(
            children: [
              Center(child: chart),
              const SizedBox(height: AppSpacing.sm),
              legend,
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              chart,
              SizedBox(width: expanded ? AppSpacing.xl : AppSpacing.lg),
              Expanded(child: legend),
            ],
          );

    return Card(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(expanded ? 10 : AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    Icons.donut_large_rounded,
                    size: expanded ? 22 : 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Portofolio Proyek',
                        style: expanded
                            ? theme.textTheme.titleLarge
                            : theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.totalProjects} proyek terpantau',
                        style:
                            (expanded
                                    ? theme.textTheme.bodyMedium
                                    : theme.textTheme.bodySmall)
                                ?.copyWith(color: secondaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: expanded ? AppSpacing.lg : AppSpacing.md),
            // Pada desktop, kartu ikut tinggi kolom kanan (lewat IntrinsicHeight
            // di dashboard) sehingga sisa ruang dipakai untuk memusatkan isi.
            if (expanded)
              Expanded(child: Center(child: body))
            else
              body,
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.status,
    required this.count,
    required this.total,
    required this.isSelected,
    required this.expanded,
    required this.onTap,
  });

  final ProjectStatus status;
  final int count;
  final int total;
  final bool isSelected;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryText = theme.colorScheme.onSurface.withValues(alpha: 0.55);
    final percentage = total == 0 ? 0 : ((count / total) * 100).round();
    final dotSize = expanded ? 10.0 : 8.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: expanded ? AppSpacing.md : AppSpacing.sm,
          vertical: expanded ? 10 : 6,
        ),
        decoration: BoxDecoration(
          color: isSelected ? status.softColor : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: status.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                status.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (expanded
                            ? theme.textTheme.bodyMedium
                            : theme.textTheme.bodySmall)
                        ?.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
              ),
            ),
            Text(
              '$count',
              style:
                  (expanded
                          ? theme.textTheme.titleSmall
                          : theme.textTheme.labelLarge)
                      ?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(
              width: expanded ? 48 : 38,
              child: Text(
                '$percentage%',
                textAlign: TextAlign.right,
                style:
                    (expanded
                            ? theme.textTheme.bodyMedium
                            : theme.textTheme.bodySmall)
                        ?.copyWith(color: secondaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
