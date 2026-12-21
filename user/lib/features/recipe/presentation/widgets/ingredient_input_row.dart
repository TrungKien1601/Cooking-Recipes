import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/localization/l10n_helper.dart';
import '../../../../core/services/recipe_service.dart';

/// Standard ingredient unit keys stored in MongoDB and localized in UI via [DomainLocalizer.unit].
const List<String> kDefaultIngredientUnits = [
  'g',
  'ml',
  'kg',
  'l',
  'tbsp',
  'tsp',
  'cup',
  'quả',
  'củ',
];

/// Holds text controllers and verification/unit state for one recipe ingredient row.
class IngredientController {
  final TextEditingController name;
  final TextEditingController quantity;
  final TextEditingController weight;
  String unit;
  bool isVerified;

  IngredientController({
    String name = '',
    String quantity = '',
    String weight = '',
    this.unit = '',
    this.isVerified = false,
  })  : name = TextEditingController(text: name),
        quantity = TextEditingController(text: quantity),
        weight = TextEditingController(text: weight);

  /// Creates a pre-filled controller from an existing recipe ingredient map.
  factory IngredientController.fromMap(Map<String, dynamic> map) {
    final rawUnit = (map['unit'] ?? '').toString().trim();
    return IngredientController(
      name: (map['name'] ?? '').toString(),
      quantity: map['quantity']?.toString() ?? '',
      weight: map['weight']?.toString() ?? '',
      unit: rawUnit == 'gram' ? 'g' : rawUnit,
      isVerified: true,
    );
  }

  /// Registers [listener] across text controllers (e.g. to reset stale nutrition analysis).
  void addChangeListener(VoidCallback listener) {
    name.addListener(listener);
    quantity.addListener(listener);
    weight.addListener(listener);
  }

  /// Serializes row values for recipe save or AI nutrition analysis payloads.
  Map<String, dynamic> toRecipePayload({
    bool includeWeight = true,
    double defaultQuantity = 0,
    String defaultUnit = 'g',
  }) {
    final parsedQty = double.tryParse(quantity.text.trim().replaceAll(',', '.')) ??
        defaultQuantity;
    final parsedWeight =
        double.tryParse(weight.text.trim().replaceAll(',', '.')) ?? 0;
    final resolvedUnit = unit.trim().isEmpty ? defaultUnit : unit.trim();
    return {
      'name': name.text,
      'quantity': parsedQty,
      if (includeWeight) 'weight': parsedWeight,
      'unit': resolvedUnit,
    };
  }

  void dispose() {
    name.dispose();
    quantity.dispose();
    weight.dispose();
  }
}

/// Reusable ingredient input row with TypeAhead master-ingredient autocomplete,
/// optional weight field, localized unit selector, and delete action.
class IngredientInputRow extends StatelessWidget {
  final IngredientController controller;
  final List<String> availableUnits;
  final bool canDelete;
  final bool showWeightField;
  final bool showVerificationError;
  final bool validateRequiredFields;
  final bool validateNameRequired;
  final VoidCallback? onDelete;
  final VoidCallback onChanged;
  final ValueChanged<String?> onUnitChanged;

  static const Color primaryColor = Color(0xFF9A3412);
  static const Color errorColor = Color(0xFFDC2626);
  static const Color cardColor = Colors.white;
  static const Color borderColor = Color(0xFFE2E8F0);

  const IngredientInputRow({
    super.key,
    required this.controller,
    this.availableUnits = kDefaultIngredientUnits,
    this.canDelete = true,
    this.showWeightField = true,
    this.showVerificationError = true,
    this.validateRequiredFields = true,
    this.validateNameRequired = false,
    required this.onDelete,
    required this.onChanged,
    required this.onUnitChanged,
  });

  Widget _buildNumericField(
    BuildContext context, {
    required TextEditingController fieldController,
    required String label,
    required String hint,
  }) {
    return Expanded(
      flex: 2,
      child: TextFormField(
        controller: fieldController,
        keyboardType: TextInputType.number,
        onChanged: (_) => onChanged(),
        validator: validateRequiredFields
            ? (val) => (val == null || val.isEmpty)
                ? context.l10n.requiredFieldMsg
                : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: cardColor,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderColor),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUnit = controller.unit.trim();
    final dropdownUnits = <String>[
      if (currentUnit.isNotEmpty && !availableUnits.contains(currentUnit))
        currentUnit,
      ...availableUnits,
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: TypeAheadField<Map<String, dynamic>>(
              controller: controller.name,
              hideOnEmpty: false,
              emptyBuilder: (context) {
                return Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    context.l10n.ingredientNotFound,
                    style: GoogleFonts.inter(color: errorColor, fontSize: 13),
                  ),
                );
              },
              suggestionsCallback: (pattern) async {
                if (pattern.length < 2) return [];
                return await RecipeService.searchMasterIngredients(pattern);
              },
              itemBuilder: (context, suggestion) {
                return ListTile(
                  title: Text(
                    (suggestion['name'] ?? '').toString(),
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                  dense: true,
                );
              },
              onSelected: (suggestion) {
                controller.name.text = (suggestion['name'] ?? '').toString();
                controller.isVerified = true;
                onChanged();
              },
              builder: (context, textController, focusNode) {
                final bool hasError = showVerificationError &&
                    textController.text.isNotEmpty &&
                    !controller.isVerified;

                return TextFormField(
                  controller: textController,
                  focusNode: focusNode,
                  onChanged: (_) {
                    if (showVerificationError) {
                      controller.isVerified = false;
                    }
                    onChanged();
                  },
                  validator: validateNameRequired
                      ? (val) => (val == null || val.isEmpty)
                          ? context.l10n
                              .enterFieldMsg(context.l10n.ingredientShortLabel)
                          : null
                      : null,
                  decoration: InputDecoration(
                    labelText: showVerificationError
                        ? context.l10n.ingredientNameLabel
                        : context.l10n.ingredientShortLabel,
                    hintText: context.l10n.ingredientHint,
                    filled: true,
                    fillColor: hasError
                        ? errorColor.withValues(alpha: 0.05)
                        : cardColor,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: hasError ? errorColor : borderColor,
                        width: hasError ? 1.5 : 1,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: hasError ? errorColor : borderColor,
                        width: hasError ? 1.5 : 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: hasError ? errorColor : primaryColor,
                        width: 2,
                      ),
                    ),
                    suffixIcon: hasError
                        ? const Icon(Icons.error_outline,
                            color: errorColor, size: 20)
                        : null,
                  ),
                );
              },
              decorationBuilder: (context, child) {
                return Material(
                  type: MaterialType.card,
                  elevation: 4,
                  borderRadius: BorderRadius.circular(8),
                  child: child,
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          _buildNumericField(
            context,
            fieldController: controller.quantity,
            label: context.l10n.qtyShortLabel,
            hint: '1',
          ),
          if (showWeightField) ...[
            const SizedBox(width: 8),
            _buildNumericField(
              context,
              fieldController: controller.weight,
              label: context.l10n.weightLabel,
              hint: '200',
            ),
          ],
          const SizedBox(width: 8),
          SizedBox(
            width: 85,
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, size: 20),
              initialValue: dropdownUnits.contains(currentUnit)
                  ? currentUnit
                  : null,
              decoration: InputDecoration(
                labelText: context.l10n.unitLabel,
                filled: true,
                fillColor: cardColor,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: borderColor),
                ),
              ),
              items: dropdownUnits
                  .map((u) => DropdownMenuItem<String>(
                        value: u,
                        child: Text(
                          DomainLocalizer.unit(context, u),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ))
                  .toList(),
              selectedItemBuilder: (context) {
                return dropdownUnits
                    .map((u) => Text(
                          DomainLocalizer.unit(context, u),
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ))
                    .toList();
              },
              onChanged: onUnitChanged,
            ),
          ),
          if (canDelete)
            IconButton(
              onPressed: onDelete,
              icon: Icon(
                showVerificationError
                    ? Icons.remove_circle
                    : Icons.remove_circle_outline,
                color: errorColor,
              ),
            ),
        ],
      ),
    );
  }
}
