import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../feature/services/recipe_service.dart';

class IngredientController {
  final TextEditingController name;
  final TextEditingController quantity;
  final TextEditingController weight;
  String unit;
  bool isVerified;

  IngredientController({
    required this.name,
    required this.quantity,
    required this.weight,
    this.unit = 'g',
    this.isVerified = false,
  });

  void dispose() {
    name.dispose();
    quantity.dispose();
    weight.dispose();
  }
}

class IngredientInputRow extends StatelessWidget {
  final int index;
  final IngredientController controller;
  final List<String> availableUnits;
  final VoidCallback onDelete;
  final VoidCallback onChanged;
  final ValueChanged<String?> onUnitChanged;

  static const Color primaryColor = Color(0xFF568C4C);
  static const Color errorColor = Color(0xFFFF5963);
  static const Color cardColor = Colors.white;
  static const Color borderColor = Color(0xFFE2E8F0);

  const IngredientInputRow({
    super.key,
    required this.index,
    required this.controller,
    required this.availableUnits,
    required this.onDelete,
    required this.onChanged,
    required this.onUnitChanged,
  });

  @override
  Widget build(BuildContext context) {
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
                    'Không tìm thấy nguyên liệu này!',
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
                final bool hasError = textController.text.isNotEmpty && !controller.isVerified;

                return TextField(
                  controller: textController,
                  focusNode: focusNode,
                  onChanged: (val) {
                    controller.isVerified = false;
                    onChanged();
                  },
                  decoration: InputDecoration(
                    labelText: 'Tên nguyên liệu',
                    hintText: 'VD: Thịt gà',
                    filled: true,
                    fillColor: hasError ? errorColor.withValues(alpha: 0.05) : cardColor,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                        ? const Icon(Icons.error_outline, color: errorColor, size: 20)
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
          Expanded(
            flex: 2,
            child: TextField(
              controller: controller.quantity,
              keyboardType: TextInputType.number,
              onChanged: (_) => onChanged(),
              decoration: InputDecoration(
                labelText: 'SL',
                hintText: '1',
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextField(
              controller: controller.weight,
              keyboardType: TextInputType.number,
              onChanged: (_) => onChanged(),
              decoration: InputDecoration(
                labelText: 'Khối lượng',
                hintText: '200',
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 85,
            child: DropdownButtonFormField<String>(
              initialValue: availableUnits.contains(controller.unit) ? controller.unit : availableUnits.first,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: availableUnits
                  .map((u) => DropdownMenuItem(
                        value: u,
                        child: Text(u, style: const TextStyle(fontSize: 13)),
                      ))
                  .toList(),
              onChanged: onUnitChanged,
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.remove_circle_outline, color: errorColor),
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
