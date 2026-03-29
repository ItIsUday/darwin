import 'package:darwin_mobile_app/app/theme/app_colors.dart';
import 'package:darwin_mobile_app/app/theme/app_spacing.dart';
import 'package:darwin_mobile_app/features/reports/presentation/widgets/reference_range_rail_scale.dart';
import 'package:flutter/material.dart';

class ReferenceRangeRail extends StatelessWidget {
  const ReferenceRangeRail({
    required this.value,
    required this.lowerBound,
    required this.upperBound,
    super.key,
  });

  final double value;
  final double lowerBound;
  final double upperBound;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ReferenceRangeRailScale scale = buildReferenceRangeRailScale(
      value: value,
      lowerBound: lowerBound,
      upperBound: upperBound,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Low',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.mutedInk,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  'Normal',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.mutedInk,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'High',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.mutedInk,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            const double dotSize = 14;
            final double maxLeft = constraints.maxWidth - dotSize;
            final double markerLeft = maxLeft * scale.markerPosition;

            return SizedBox(
              height: 24,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned(
                    top: 8,
                    left: 0,
                    right: 0,
                    child: Row(
                      children: const <Widget>[
                        Expanded(
                          child: _RailSegment(
                            color: Color(0xFFF0D1CB),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(999),
                              bottomLeft: Radius.circular(999),
                            ),
                          ),
                        ),
                        SizedBox(width: AppSpacing.xxs),
                        Expanded(
                          child: _RailSegment(
                            color: Color(0xFFCAE0CF),
                          ),
                        ),
                        SizedBox(width: AppSpacing.xxs),
                        Expanded(
                          child: _RailSegment(
                            color: Color(0xFFF0D1CB),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(999),
                              bottomRight: Radius.circular(999),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 3,
                    left: markerLeft,
                    child: Container(
                      width: dotSize,
                      height: dotSize,
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surface,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _RailSegment extends StatelessWidget {
  const _RailSegment({
    required this.color,
    this.borderRadius,
  });

  final Color color;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,
      ),
    );
  }
}
