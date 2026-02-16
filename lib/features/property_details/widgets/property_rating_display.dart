import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import '../../../core/utils/property_rating_calculator.dart';

/// Widget d'affichage des étoiles de notation pour les propriétés
/// 
/// Usage:
/// ```dart
/// PropertyRatingDisplay(
///   rating: 4,
///   showLabel: true,
///   size: 24,
/// )
/// ```
class PropertyRatingDisplay extends StatelessWidget {
  final int rating;
  final double size;
  final Color filledColor;
  final Color emptyColor;
  final bool showLabel;
  final TextStyle? labelStyle;
  final MainAxisAlignment alignment;

  const PropertyRatingDisplay({
    super.key,
    required this.rating,
    this.size = 20,
    this.filledColor = const Color(0xFFFFC107), // Amber/Gold
    this.emptyColor = const Color(0xFFE0E0E0), // Grey 300
    this.showLabel = false,
    this.labelStyle,
    this.alignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final stars = PropertyRatingCalculator.getStarsList(rating);
    final description = PropertyRatingCalculator.getRatingDescription(rating);
    final color = Color(PropertyRatingCalculator.getRatingColor(rating));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: alignment,
          mainAxisSize: MainAxisSize.min,
          children: stars.map((isFilled) {
            return Icon(
              isFilled ? Icons.star : Icons.star_border,
              size: size,
              color: isFilled ? filledColor : emptyColor,
            );
          }).toList(),
        ),
        if (showLabel) ...[
          const SizedBox(height: 4),
          Text(
            description,
            style: labelStyle ?? TextStyle(fontSize: 11, color: color),
          ),
        ],
      ],
    );
  }
}

/// Badge de notation compact pour les cartes de propriété
class RatingBadge extends StatelessWidget {
  final int rating;
  final double size;
  final bool showBackground;

  const RatingBadge({
    super.key,
    required this.rating,
    this.size = 32,
    this.showBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(PropertyRatingCalculator.getRatingColor(rating));
    final filledColor = const Color(0xFFFFC107);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: size * 0.4, vertical: size * 0.2),
      decoration: BoxDecoration(
        color: showBackground ? color.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(size * 0.5),
        border: Border.all(color: showBackground ? color.withOpacity(0.5) : color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star,
            size: size * 0.6,
            color: filledColor,
          ),
          const SizedBox(width: 2),
          Text(
            '$rating',
            style: TextStyle(
              fontSize: size * 0.5,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Indicateur visuel de qualité pour les listes de propriétés
class QualityIndicator extends StatelessWidget {
  final int rating;
  final bool compact;

  const QualityIndicator({
    super.key,
    required this.rating,
    this.compact = true,
  });

  @override
  Widget build(BuildContext context) {
    final stars = PropertyRatingCalculator.getStarsList(rating);
    final color = Color(PropertyRatingCalculator.getRatingColor(rating));
    final filledColor = const Color(0xFFFFC107);

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: stars.map((isFilled) {
          return Icon(
            isFilled ? Icons.star : Icons.star_border,
            size: 12,
            color: isFilled ? filledColor : Colors.grey[300],
          );
        }).toList(),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            '$rating/5',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip de qualité avec label textuel
class QualityChip extends StatelessWidget {
  final int rating;
  final bool selected;

  const QualityChip({
    super.key,
    required this.rating,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(PropertyRatingCalculator.getRatingColor(rating));
    final description = PropertyRatingCalculator.getRatingDescription(rating);
    final shortDescription = description.split(' - ').first;

    return FilterChip(
      label: Text(shortDescription),
      selected: selected,
      onSelected: (value) {},
      selectedColor: color.withOpacity(0.2),
      checkmarkColor: color,
      labelStyle: TextStyle(
        color: selected ? color : Colors.grey[700],
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      avatar: Icon(
        Icons.star,
        size: 16,
        color: selected ? color : Colors.grey[400],
      ),
    );
  }
}

/// Widget de comparaison de notation entre deux propriétés
class RatingComparison extends StatelessWidget {
  final int rating1;
  final int rating2;
  final String label1;
  final String label2;

  const RatingComparison({
    super.key,
    required this.rating1,
    required this.rating2,
    required this.label1,
    required this.label2,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildRatingColumn(rating1, label1),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildRatingColumn(rating2, label2),
        ),
      ],
    );
  }

  Widget _buildRatingColumn(int rating, String label) {
    final color = Color(PropertyRatingCalculator.getRatingColor(rating));
    final stars = PropertyRatingCalculator.getStarsList(rating);
    final filledColor = const Color(0xFFFFC107);

    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: stars.map((isFilled) {
            return Icon(
              isFilled ? Icons.star : Icons.star_border,
              size: 16,
              color: isFilled ? filledColor : Colors.grey[300],
            );
          }).toList(),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            '$rating étoiles',
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// Affiche les détails du calcul de notation (pour debug ou information)
class RatingDetails extends StatelessWidget {
  final PropertyRating rating;
  final bool expanded;

  const RatingDetails({
    super.key,
    required this.rating,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Row(
        children: [
          PropertyRatingDisplay(
            rating: rating.stars,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            '${rating.stars}/5',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
      subtitle: Text(rating.description),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Score: ${rating.score}/${rating.maxScore}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: rating.percentage / 100,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color(PropertyRatingCalculator.getRatingColor(rating.stars)),
                ),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Text(
                'Pourcentage: ${rating.percentage.toStringAsFixed(1)}%',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

