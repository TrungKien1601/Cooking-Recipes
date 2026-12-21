import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/localization/l10n_helper.dart';

class RecipeNutritionSection extends StatelessWidget {
  final Map<String, dynamic>? nutritionData;
  final bool isNutritionAnalyzed;
  final int servings;
  final VoidCallback onAnalyzePressed;

  static const Color primaryColor = Color(0xFF9A3412);
  static const Color secondaryColor = Color(0xFF475569);
  static const Color cardColor = Colors.white;
  static const Color borderColor = Color(0xFFE2E8F0);
  static const Color proteinColor = Color(0xFF059669);
  static const Color carbsColor = Color(0xFFFF9800);
  static const Color fatColor = Color(0xFFE91E63);

  const RecipeNutritionSection({
    super.key,
    required this.nutritionData,
    required this.isNutritionAnalyzed,
    required this.servings,
    required this.onAnalyzePressed,
  });

  @override
  Widget build(BuildContext context) {
    final int safeServings = servings < 1 ? 1 : servings;

    return Column(
      children: [
        OutlinedButton.icon(
          onPressed: onAnalyzePressed,
          icon: Icon(
            Icons.analytics_outlined,
            color: isNutritionAnalyzed ? primaryColor : secondaryColor,
          ),
          label: Text(
            isNutritionAnalyzed
                ? context.l10n.nutritionAnalyzedBtn
                : context.l10n.analyzeNutritionBtn,
            style: TextStyle(
              color: isNutritionAnalyzed ? primaryColor : secondaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            side: BorderSide(
              color: isNutritionAnalyzed ? primaryColor : secondaryColor,
              width: 2,
            ),
          ),
        ),
        if (nutritionData != null) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.analysisResultTitle,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        context.l10n.dividedByServings(safeServings),
                        style: const TextStyle(
                          fontSize: 12,
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 150,
                  child: _buildPieChart(),
                ),
                const SizedBox(height: 16),
                _buildPieChartLegend(),
                const Divider(height: 30),
                _buildHeaderRow(context),
                const SizedBox(height: 8),
                _buildNutritionRow(context.l10n.calories, nutritionData!['calories'], 'kcal', safeServings),
                _buildNutritionRow('Protein', nutritionData!['protein'], 'g', safeServings),
                _buildNutritionRow('Carbs', nutritionData!['carbs'], 'g', safeServings),
                _buildNutritionRow('Fat', nutritionData!['fat'], 'g', safeServings),
                const SizedBox(height: 8),
                Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      context.l10n.otherNutritionDetails,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    children: [
                      _buildNutritionRow(context.l10n.sugarLabel, nutritionData!['sugars'] ?? 0, 'g', safeServings),
                      _buildNutritionRow(context.l10n.sodiumLabel, nutritionData!['sodium'] ?? 0, 'mg', safeServings),
                    ],
                  ),
                ),
              ],
            ),
          )
        ],
      ],
    );
  }

  Widget _buildHeaderRow(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(flex: 4, child: Text('')),
          Expanded(
            flex: 3,
            child: Text(
              l10n.totalPotLabel,
              style: const TextStyle(color: secondaryColor, fontSize: 12),
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              l10n.oneServingLabel,
              style: const TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionRow(String label, dynamic totalValue, String unit, int servings) {
    final double total = (totalValue as num?)?.toDouble() ?? 0;
    final double perServing = total / servings;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: const TextStyle(color: secondaryColor)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '${total.toStringAsFixed(0)} $unit',
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '${perServing.toStringAsFixed(1)} $unit',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart() {
    double safeParse(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    final double protein = safeParse(nutritionData!['protein']);
    final double carbs = safeParse(nutritionData!['carbs']);
    final double fat = safeParse(nutritionData!['fat']);
    final double total = protein + carbs + fat;

    if (total <= 0) {
      return PieChart(
        PieChartData(
          sectionsSpace: 0,
          centerSpaceRadius: 40,
          sections: [
            PieChartSectionData(
              value: 100,
              color: Colors.grey.shade300,
              radius: 50,
              title: '',
              showTitle: false,
            ),
          ],
        ),
      );
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: [
          PieChartSectionData(
            value: protein,
            color: proteinColor,
            title: '${((protein / total) * 100).toStringAsFixed(0)}%',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          PieChartSectionData(
            value: carbs,
            color: carbsColor,
            title: '${((carbs / total) * 100).toStringAsFixed(0)}%',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          PieChartSectionData(
            value: fat,
            color: fatColor,
            title: '${((fat / total) * 100).toStringAsFixed(0)}%',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _legendItem(proteinColor, "Protein"),
        _legendItem(carbsColor, "Carbs"),
        _legendItem(fatColor, "Fat"),
      ],
    );
  }

  Widget _legendItem(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
