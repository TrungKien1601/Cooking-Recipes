import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/services/scan_service.dart';
import 'qr_scanner_screen.dart';
import 'ingredient_scanner_screen.dart';
import '../../../recipe/presentation/screens/blog_screen.dart';
import '../../../recipe/presentation/screens/shopping_list_screen.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../widgets/pantry_helpers.dart';
import '../widgets/pantry_item_tile.dart';

class PantryScreen extends StatefulWidget {
  final bool isTab;
  const PantryScreen({super.key, this.isTab = false});

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  List<dynamic> _pantryItems = [];
  bool _isLoading = true;
  bool _isSuggesting = false;
  String _currentCategory = 'all'; // 'all', 'freezer', 'cooler', 'expiring'

  // Variables cho lịch sử
  List<dynamic> _historyList = [];
  Set<String> _selectedIds = {};
  bool _isSelectionMode = false;

  List<dynamic> get _filteredPantryItems {
    if (_currentCategory == 'all') return _pantryItems;

    return _pantryItems.where((item) {
      final storage = (item['storage'] ?? '').toString().toLowerCase();
      final isFrozen = storage.contains('đông') || storage.contains('frozen');

      if (_currentCategory == 'freezer') return isFrozen;
      if (_currentCategory == 'cooler') return !isFrozen;

      if (_currentCategory == 'expiring') {
        final expiryStr = item['expiryDate'];
        if (expiryStr == null) return false;
        final expiry = DateTime.tryParse(expiryStr);
        if (expiry == null) return false;
        final daysLeft = expiry.difference(DateTime.now()).inDays;
        return daysLeft <= 3;
      }
      return true;
    }).toList();
  }

  int get _freezerCount => _pantryItems.where((it) {
        final s = (it['storage'] ?? '').toString().toLowerCase();
        return s.contains('đông') || s.contains('frozen');
      }).length;

  int get _coolerCount => _pantryItems.where((it) {
        final s = (it['storage'] ?? '').toString().toLowerCase();
        return !s.contains('đông') && !s.contains('frozen');
      }).length;

  int get _expiringCount => _pantryItems.where((it) {
        final exp = it['expiryDate'];
        if (exp == null) return false;
        final d = DateTime.tryParse(exp);
        return d != null && d.difference(DateTime.now()).inDays <= 3;
      }).length;

  @override
  void initState() {
    super.initState();
    _loadPantryData();
  }

  Future<void> _loadPantryData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final result = await ScanService.getPantry();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _pantryItems = result['data'] ?? [];
      } else {
        _handleError(result['message']);
      }
    });
  }

  void _handleError(String? message) {
    final msg = (message ?? "Lỗi tải dữ liệu").toLowerCase();
    if (msg.contains("hết hạn") || msg.contains("401")) {
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false);
    } else {
      _showSnackBar(message ?? "Đã có lỗi xảy ra", isError: true);
    }
  }

  Future<void> _deleteItem(String id) async {
    final originalIndex = _pantryItems.indexWhere((it) => it['_id'] == id);
    if (originalIndex == -1) return;
    final deletedItem = _pantryItems[originalIndex];
    setState(() => _pantryItems.removeAt(originalIndex));

    final result = await ScanService.deleteItem(id);

    if (!mounted) return;
    if (result['success'] != true) {
      setState(() => _pantryItems.insert(originalIndex, deletedItem));
      _showSnackBar("Lỗi xóa món ăn: ${result['message']}", isError: true);
    } else {
      _showSnackBar("Đã xóa thành công");
    }
  }

  // --- SỬA MÓN ---
  void _showEditPantryItem(dynamic item) {

    final TextEditingController nameCtrl =
        TextEditingController(text: item['name']);
    final TextEditingController qtyCtrl =
        TextEditingController(text: item['quantity'].toString());
    final TextEditingController weightCtrl =
        TextEditingController(text: item['weight'].toString());

    DateTime selectedDate = PantryHelper.parseDate(item['expiryDate']);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (selectedDate.isBefore(today)) {
      selectedDate = today;
    }

    final TextEditingController dateCtrl = TextEditingController(
        text: DateFormat('dd/MM/yyyy').format(selectedDate));

    String currentStorage = item['storage']?.toString().toUpperCase() ?? "";
    bool isFrozen =
        currentStorage.contains("ĐÔNG") || currentStorage.contains("FREEZER");

    bool isSavingDialog = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setStateDialog) {
        void toggleFreezer(bool value) {
          setStateDialog(() {
            isFrozen = value;
          });
        }

        Future<void> pickDateDialog() async {
          final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: selectedDate,
            firstDate: today,
            lastDate: DateTime(2100),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: PantryColors.kPrimaryColor,
                    onPrimary: Colors.white,
                    onSurface: Colors.black,
                  ),
                ),
                child: child!,
              );
            },
          );

          if (picked != null) {
            setStateDialog(() {
              selectedDate = picked;
              dateCtrl.text = DateFormat('dd/MM/yyyy').format(selectedDate);
            });
          }
        }

        return AlertDialog(
          backgroundColor: PantryColors.kColorSecondaryText,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Chỉnh sửa thông tin",
              style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                      labelText: "Tên món",
                      labelStyle: TextStyle(color: Colors.grey),
                      enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white54))),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.greenAccent),
                        decoration: const InputDecoration(
                            labelText: "Số lượng",
                            labelStyle: TextStyle(color: Colors.grey),
                            border: OutlineInputBorder()),
                      ),
                    ),
                    const Padding(
                        padding: EdgeInsets.all(8.0),
                        child:
                            Text("x", style: TextStyle(color: Colors.white))),
                    Expanded(
                      child: TextField(
                        controller: weightCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                            labelText: "Trọng lượng quy đổi",
                            labelStyle: TextStyle(color: Colors.grey),
                            suffixText: "g/ml",
                            border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: Text(isFrozen ? "❄️ Ngăn đông" : "🌱 Ngăn mát",
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14)),
                  value: isFrozen,
                  activeThumbColor: Colors.blueAccent,
                  onChanged: toggleFreezer,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: dateCtrl,
                  readOnly: true,
                  style: const TextStyle(
                      color: Colors.orangeAccent, fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(
                    labelText: "Hạn sử dụng",
                    labelStyle: TextStyle(color: Colors.grey),
                    prefixIcon:
                        Icon(Icons.calendar_today, color: Colors.orange),
                    border: OutlineInputBorder(),
                    suffixIcon:
                        Icon(Icons.arrow_drop_down, color: Colors.white54),
                  ),
                  onTap: pickDateDialog,
                )
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child:
                    const Text("Hủy", style: TextStyle(color: Colors.white54))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: PantryColors.kPrimaryColor),
              onPressed: isSavingDialog
                  ? null
                  : () async {
                      setStateDialog(() => isSavingDialog = true);

                      // Fix: Parse double an toàn với dấu phẩy
                      double parseSafe(String txt) {
                        return double.tryParse(txt.replaceAll(',', '.')) ?? 0.0;
                      }

                      final updateData = {
                        "name": nameCtrl.text,
                        "quantity": parseSafe(qtyCtrl.text) == 0.0
                            ? 1.0
                            : parseSafe(qtyCtrl.text),
                        "weight": parseSafe(weightCtrl.text),
                        "expiryDate": selectedDate.toIso8601String(),
                        "storage": isFrozen ? "Ngăn đông" : "Ngăn mát"
                      };

                      final result =
                          await ScanService.updateItem(item['_id'], updateData);

                      if (!mounted) return;
                      Navigator.pop(context);

                      if (result['success'] == true) {
                        _loadPantryData();
                        _showSnackBar("Cập nhật thành công!");
                      } else {
                        _showSnackBar(result['message'], isError: true);
                      }
                    },
              child: isSavingDialog
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text("Lưu thay đổi",
                      style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      }),
    );
  }

  // --- GỢI Ý MÓN ---
  Future<void> _showRecipeSuggestions() async {
    if (_pantryItems.isEmpty) {
      _showSnackBar("Tủ lạnh trống trơn!", isError: true);
      return;
    }

    setState(() => _isSuggesting = true);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: const Color(0xFF151522),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        height: 300,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: PantryColors.kPrimaryColor),
            const SizedBox(height: 20),
            Text("Đầu bếp AI đang suy nghĩ...",
                style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Đang kết hợp các nguyên liệu trong tủ lạnh của bạn...",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: Colors.grey, fontSize: 14)),
          ],
        ),
      ),
    );

    // Gọi API (Không cần context nữa)
    final result = await ScanService.suggestChefRecipes(null, context: "");

    if (!mounted) return;
    setState(() => _isSuggesting = false);
    Navigator.pop(context); // Đóng Loading Sheet

    if (result['success'] == true) {
      _showSuggestionSheet(result['data']); // Hiện kết quả
    } else {
      _showSnackBar(result['message'] ?? "AI chưa nghĩ ra món nào...",
          isError: true);
    }
  }

  void _showSuggestionSheet(List<dynamic> recipes) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF151522),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder: (_, controller) => Column(
                  children: [
                    const SizedBox(height: 15),
                    Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                          color: Colors.grey[600],
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    const SizedBox(height: 15),
                    Text("Gợi ý cho bạn hôm nay",
                        style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                          controller: controller,
                          itemCount: recipes.length,
                          padding: const EdgeInsets.all(16),
                          itemBuilder: (ctx, index) =>
                              _buildRecipeTile(recipes[index], isCard: true)),
                    ),
                  ],
                )));
  }

  // --- LỊCH SỬ ---
  void _showHistorySheet() {
    _selectedIds.clear();
    _isSelectionMode = false;
    _historyList.clear();

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF57636C),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) => StatefulBuilder(
            builder: (context, setModalState) => DraggableScrollableSheet(
                initialChildSize: 0.7,
                minChildSize: 0.5,
                maxChildSize: 0.9,
                expand: false,
                builder: (_, controller) => Column(children: [
                      const SizedBox(height: 10),
                      Container(
                          width: 50,
                          height: 5,
                          decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10))),
                      Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 15),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _isSelectionMode
                                    ? TextButton(
                                        onPressed: () {
                                          setModalState(() {
                                            _isSelectionMode = false;
                                            _selectedIds.clear();
                                          });
                                        },
                                        child: const Text("Hủy",
                                            style:
                                                TextStyle(color: Colors.grey)))
                                    : Text("Lịch sử Gợi ý",
                                        style: GoogleFonts.inter(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white)),
                                _isSelectionMode
                                    ? TextButton.icon(
                                        onPressed: _selectedIds.isEmpty
                                            ? null
                                            : () async {
                                                final idsToDelete =
                                                    _selectedIds.toList();
                                                final result = await ScanService
                                                    .deleteHistoryItems(
                                                        idsToDelete);
                                                if (result['success'] == true) {
                                                  setModalState(() {
                                                    _historyList.removeWhere(
                                                        (item) => idsToDelete
                                                            .contains(
                                                                item['_id']));
                                                    _selectedIds.clear();
                                                    _isSelectionMode = false;
                                                  });
                                                  if (mounted)
                                                    _showSnackBar(
                                                        "Đã xóa ${idsToDelete.length} mục");
                                                } else {
                                                  if (mounted)
                                                    _showSnackBar(
                                                        result['message'],
                                                        isError: true);
                                                }
                                              },
                                        icon: const Icon(Icons.delete,
                                            color: Colors.redAccent),
                                        label: Text(
                                            "Xóa (${_selectedIds.length})",
                                            style: const TextStyle(
                                                color: Colors.redAccent)))
                                    : IconButton(
                                        icon: const Icon(Icons.checklist,
                                            color: Colors.white),
                                        tooltip: "Chọn để xóa",
                                        onPressed: () => setModalState(
                                            () => _isSelectionMode = true),
                                      )
                              ])),
                      Expanded(
                          child: FutureBuilder<Map<String, dynamic>>(
                              future: _historyList.isEmpty
                                  ? ScanService.getRecipeHistory()
                                  : Future.value(
                                      {'success': true, 'data': _historyList}),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                        ConnectionState.waiting &&
                                    _historyList.isEmpty) {
                                  return const Center(
                                      child: CircularProgressIndicator());
                                }
                                if (!snapshot.hasData ||
                                    snapshot.data!['success'] == false) {
                                  if (_historyList.isNotEmpty)
                                    return _buildHistoryList(
                                        setModalState, controller);
                                  return const Center(
                                      child: Text("Lỗi tải lịch sử",
                                          style:
                                              TextStyle(color: Colors.grey)));
                                }
                                if (_historyList.isEmpty)
                                  _historyList =
                                      snapshot.data!['data'] as List;
                                if (_historyList.isEmpty)
                                  return const Center(
                                      child: Text("Chưa có lịch sử nào",
                                          style:
                                              TextStyle(color: Colors.grey)));
                                return _buildHistoryList(
                                    setModalState, controller);
                              })),
                    ]))));
  }

  Widget _buildHistoryList(
      StateSetter setModalState, ScrollController controller) {
    return ListView.builder(
        controller: controller,
        itemCount: _historyList.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (ctx, index) {
          final session = _historyList[index];
          final String id = session['_id'];
          final DateTime date =
              DateTime.tryParse(session['createdAt'] ?? "") ?? DateTime.now();
          final bool isSelected = _selectedIds.contains(id);

          return GestureDetector(
            onLongPress: () => setModalState(() {
              _isSelectionMode = true;
              _selectedIds.add(id);
            }),
            onTap: _isSelectionMode
                ? () => setModalState(() =>
                    isSelected ? _selectedIds.remove(id) : _selectedIds.add(id))
                : null,
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                  color: _isSelectionMode && isSelected
                      ? Colors.red.withValues(alpha: 0.1)
                      : const Color(0xFF222232),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _isSelectionMode && isSelected
                          ? Colors.redAccent
                          : Colors.white10)),
              child: Row(children: [
                if (_isSelectionMode)
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Checkbox(
                      value: isSelected,
                      activeColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.grey),
                      onChanged: (val) => setModalState(() => val == true
                          ? _selectedIds.add(id)
                          : _selectedIds.remove(id)),
                    ),
                  ),
                Expanded(
                  child: ExpansionTile(
                    key: PageStorageKey(id),
                    enabled: !_isSelectionMode,
                    collapsedIconColor: Colors.white,
                    iconColor: Colors.orange,
                    title: Text(DateFormat('dd/MM/yyyy - HH:mm').format(date),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        "${(session['recipes'] as List).length} món được gợi ý",
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                    children: (session['recipes'] as List)
                        .map((recipe) => _buildRecipeTile(recipe))
                        .toList(),
                  ),
                ),
              ]),
            ),
          );
        });
  }

  // --- 🔥 ĐÃ FIX: BUILD RECIPE TILE (Xử lý hiển thị Steps đúng chuẩn) ---
  Widget _buildRecipeTile(dynamic recipe, {bool isCard = false}) {
    // Xử lý thời gian nấu
    String cookTimeDisplay = "30p";
    if (recipe['cookTimeMinutes'] != null) {
      cookTimeDisplay = "${recipe['cookTimeMinutes']}p";
    } else if (recipe['cooking_time'] != null) {
      cookTimeDisplay = recipe['cooking_time'].toString();
    }

    final tile = ListTile(
      leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: FutureBuilder<String>(
              future: ImageSearchHelper.findImage(recipe['name'] ?? "food"),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(strokeWidth: 2));
                return Image.network(snapshot.data!,
                    width: isCard ? 60 : 50,
                    height: isCard ? 60 : 50,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) =>
                        const Icon(Icons.restaurant, color: Colors.orange));
              })),
      title: Text(recipe['name'] ?? "Món ngon",
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: isCard
          ? Text(
              "${recipe['calories'] ?? 0} kcal • $cookTimeDisplay",
              style: const TextStyle(color: Colors.grey))
          : null,
      trailing:
          const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
      onTap: () {
        double safeNum(dynamic val) {
          if (val == null) return 0.0;
          return double.tryParse(val.toString()) ?? 0.0;
        }

        final macroData = recipe['macros'] ?? recipe['nutritionAnalysis'] ?? {};
        
        final Map<String, dynamic> detailData = {
          '_id': null, // ID null để BlogScreen biết đây là data truyền sang, không fetch lại
          'name': recipe['name'],
          'image': Uri.encodeFull(recipe['image_url'] ?? recipe['image'] ?? '')
              .toString(),
          'description': recipe['description'] ?? "Món ngon dinh dưỡng.",
          'difficulty': recipe['difficulty'] ?? "Trung bình",
          'chef_tips': recipe['chef_tips'] ?? "",
          'time': cookTimeDisplay,
          'calories': recipe['calories'] ?? 0,
          
          // Ingredients mapping
          'ingredients': (recipe['all_ingredients'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              (recipe['ingredients_used'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              ["Đang cập nhật..."],
          
          // 🔥 FIX QUAN TRỌNG: Xử lý Steps nếu là Object
          'instructions': (recipe['steps'] as List?)?.map((e) {
                if (e is Map) {
                  return e['description']?.toString() ?? "";
                }
                return e.toString();
              }).toList() ??
              (recipe['instructions'] as List?)?.map((e) {
                if (e is Map) {
                  return e['description']?.toString() ?? "";
                }
                return e.toString();
              }).toList() ??
              ["Đang cập nhật hướng dẫn..."],
              
          'nutritionAnalysis': {
            'calories': recipe['calories'] ?? 0,
            'protein': safeNum(macroData['protein']),
            'carbs': safeNum(macroData['carbs']),
            'fat': safeNum(macroData['fat']),
            'sugars': safeNum(macroData['sugars']),
            'sodium': safeNum(macroData['sodium']),
          },
        };

        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => BlogScreen(recipeData: detailData)));
      },
    );
    return isCard
        ? Card(
            color: PantryColors.kCardColor,
            margin: const EdgeInsets.only(bottom: 12),
            child: tile)
        : tile;
  }

  void _showAddMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text("Thêm nguyên liệu mới",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _buildMenuItem(Icons.qr_code_scanner, "Quét mã vạch", Colors.blue,
                  () async {
                Navigator.pop(ctx);
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const QrScannerScreen()));
                if (mounted) _loadPantryData();
              }),
              _buildMenuItem(
                  Icons.camera_enhance, "Quét nguyên liệu (AI)", Colors.orange,
                  () async {
                Navigator.pop(ctx);
                final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const IngredientScannerScreen()));
                if (result == true && mounted) _loadPantryData();
              }),
            ])),
      ),
    );
  }

  Widget _buildMenuItem(
      IconData icon, String text, Color color, VoidCallback onTap) {
    return ListTile(
        leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color)),
        title: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing:
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap);
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : PantryColors.kPrimaryColor));
  }

  Widget _buildCategorySelector() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            _buildCategoryChip(
              key: 'all',
              label: 'Tất cả',
              icon: Icons.kitchen_outlined,
              count: _pantryItems.length,
            ),
            const SizedBox(width: 8),
            _buildCategoryChip(
              key: 'freezer',
              label: 'Ngăn đông',
              icon: Icons.ac_unit,
              count: _freezerCount,
            ),
            const SizedBox(width: 8),
            _buildCategoryChip(
              key: 'cooler',
              label: 'Ngăn mát',
              icon: Icons.eco_outlined,
              count: _coolerCount,
            ),
            const SizedBox(width: 8),
            _buildCategoryChip(
              key: 'expiring',
              label: 'Sắp hết hạn',
              icon: Icons.warning_amber_rounded,
              count: _expiringCount,
              accentColor: Colors.deepOrange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip({
    required String key,
    required String label,
    required IconData icon,
    required int count,
    Color? accentColor,
  }) {
    final bool isSelected = _currentCategory == key;
    final color = accentColor ?? PantryColors.kPrimaryColor;

    return InkWell(
      onTap: () => setState(() => _currentCategory = key),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : const Color(0xFFF1F4F8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : Colors.grey.shade700,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.grey.shade800,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "$count",
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PantryColors.kBgColor,
      appBar: AppBar(
        title: const Text("Tủ lạnh của tôi",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: !widget.isTab,
        leading: widget.isTab
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
                onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
              tooltip: "Danh sách đi chợ",
              icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black),
              onPressed: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ShoppingListScreen()));
                _loadPantryData();
              }),
          IconButton(
              icon: const Icon(Icons.history, color: Colors.black),
              onPressed: _showHistorySheet),
          IconButton(
              icon: const Icon(Icons.refresh, color: Colors.black),
              onPressed: _loadPantryData)
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadPantryData,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: PantryColors.kBgColor,
              child: ElevatedButton.icon(
                onPressed: (_isSuggesting || _isLoading)
                    ? null
                    : _showRecipeSuggestions, // Gọi thẳng hàm, không qua dialog
                icon:
                    const Icon(Icons.lightbulb_outline, color: Colors.white),
                label:
                    Text(_isSuggesting ? "Đang suy nghĩ..." : "Gợi ý món ăn"),
                style: ElevatedButton.styleFrom(
                    backgroundColor: PantryColors.kPrimaryColor,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
              ),
            ),
            _buildCategorySelector(),
            Expanded(
              child: _isLoading
                  ? ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: 5,
                      itemBuilder: (_, __) => const PantryItemSkeleton(),
                    )
                  : _filteredPantryItems.isEmpty
                      ? (_pantryItems.isEmpty
                          ? AppEmptyState(
                              icon: Icons.kitchen_rounded,
                              title: "Tủ lạnh đang trống trơn!",
                              description:
                                  "Hãy quét mã vạch hoặc chụp ảnh các nguyên liệu bạn có để nhận gợi ý món ngon nhé.",
                              buttonText: "Thêm nguyên liệu",
                              onButtonPressed: () => _showAddMenu(context),
                            )
                          : AppEmptyState(
                              icon: _currentCategory == 'expiring'
                                  ? Icons.verified_rounded
                                  : (_currentCategory == 'freezer'
                                      ? Icons.ac_unit
                                      : Icons.eco_outlined),
                              title: _currentCategory == 'expiring'
                                  ? "Không có đồ sắp hết hạn"
                                  : (_currentCategory == 'freezer'
                                      ? "Ngăn đông đang trống"
                                      : "Ngăn mát đang trống"),
                              description: _currentCategory == 'expiring'
                                  ? "Tuyệt vời! Thực phẩm của bạn đều đang còn hạn sử dụng an toàn."
                                  : "Bạn chưa có thực phẩm nào trong danh mục này.",
                              buttonText: "Xem tất cả",
                              onButtonPressed: () =>
                                  setState(() => _currentCategory = 'all'),
                            ))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredPantryItems.length,
                          itemBuilder: (context, index) {
                            final item = _filteredPantryItems[index];
                            final itemKey = Key(item['_id'] ?? "$index");

                            // VUỐT ĐỂ XÓA (Dismissible)
                            return Dismissible(
                              key: itemKey,
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(Icons.delete,
                                    color: Colors.white, size: 30),
                              ),
                              confirmDismiss: (direction) async {
                                return await showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: PantryColors.kCardColor,
                                    title: const Text("Xác nhận xóa?",
                                        style:
                                            TextStyle(color: Colors.white)),
                                    content: Text(
                                        "Bạn có chắc muốn xóa '${item['name']}'?",
                                        style: const TextStyle(
                                            color: Colors.white70)),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, false),
                                          child: const Text("Hủy",
                                              style: TextStyle(
                                                  color: Colors.white54))),
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, true),
                                          child: const Text("Xóa",
                                              style: TextStyle(
                                                  color: Colors.redAccent))),
                                    ],
                                  ),
                                );
                              },
                              onDismissed: (direction) {
                                _deleteItem(item['_id']);
                              },
                              child: PantryItemTile(
                                item: item,
                                baseUrl: ScanService.baseUrl,
                                onDelete: () => _deleteItem(item['_id']),
                                onEdit: () => _showEditPantryItem(item),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMenu(context),
        backgroundColor: PantryColors.kPrimaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Thêm đồ",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
