import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/services/shopping_list_service.dart';
import '../../../../core/widgets/app_empty_state.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final ShoppingListService _shoppingService = ShoppingListService();
  final TextEditingController _addItemController = TextEditingController();
  final TextEditingController _addAmountController = TextEditingController();
  bool _isTransferring = false;

  static const Color primaryColor = Color(0xFF568C4C);

  @override
  void initState() {
    super.initState();
    _shoppingService.init();
    _shoppingService.addListener(_onServiceUpdate);
  }

  @override
  void dispose() {
    _shoppingService.removeListener(_onServiceUpdate);
    _addItemController.dispose();
    _addAmountController.dispose();
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  void _handleAddItem() {
    final text = _addItemController.text.trim();
    final amount = _addAmountController.text.trim();
    if (text.isEmpty) return;

    _shoppingService.addItem(text, amount: amount);
    _addItemController.clear();
    _addAmountController.clear();
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
  }

  Future<void> _handleTransferToPantry() async {
    final boughtCount = _shoppingService.boughtCount;
    if (boughtCount == 0) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Chuyển vào Tủ lạnh?"),
        content: Text(
          "Hệ thống sẽ thêm $boughtCount món đã mua vào Tủ lạnh với hạn sử dụng mặc định là 5 ngày tới.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
            child: const Text("Xác nhận", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isTransferring = true);
    final count = await _shoppingService.transferBoughtToPantry();
    if (!mounted) return;
    setState(() => _isTransferring = false);

    if (count > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("🎉 Đã chuyển $count nguyên liệu vào Tủ lạnh thành công!"),
          backgroundColor: primaryColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _shoppingService.items;
    final pendingItems = items.where((i) => !i.isBought).toList();
    final boughtItems = items.where((i) => i.isBought).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF15161E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Danh sách Đi chợ",
              style: GoogleFonts.interTight(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF15161E),
              ),
            ),
            Text(
              "${_shoppingService.pendingCount} món cần mua",
              style: GoogleFonts.inter(
                fontSize: 12,
                color: primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF15161E)),
            onSelected: (val) {
              if (val == 'clear_bought') {
                _shoppingService.clearBought();
              } else if (val == 'clear_all') {
                _shoppingService.clearAll();
              }
            },
            itemBuilder: (ctx) => [
              if (boughtItems.isNotEmpty)
                const PopupMenuItem(
                  value: 'clear_bought',
                  child: Text("Xóa các món đã mua"),
                ),
              if (items.isNotEmpty)
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Text("Xóa toàn bộ giỏ",
                      style: TextStyle(color: Colors.redAccent)),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Thêm nhanh nguyên liệu
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _addItemController,
                    decoration: InputDecoration(
                      hintText: "Tên nguyên liệu...",
                      hintStyle: GoogleFonts.inter(
                          color: Colors.grey.shade400, fontSize: 14),
                      filled: true,
                      fillColor: const Color(0xFFF1F4F8),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _handleAddItem(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _addAmountController,
                    decoration: InputDecoration(
                      hintText: "SL (vd: 500g)",
                      hintStyle: GoogleFonts.inter(
                          color: Colors.grey.shade400, fontSize: 13),
                      filled: true,
                      fillColor: const Color(0xFFF1F4F8),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _handleAddItem(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _handleAddItem,
                  icon: const Icon(Icons.add, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),

          // Danh sách
          Expanded(
            child: items.isEmpty
                ? const AppEmptyState(
                    icon: Icons.shopping_basket_outlined,
                    title: "Giỏ đi chợ đang trống",
                    description:
                        "Bạn có thể thêm nguyên liệu còn thiếu từ bất kỳ công thức nấu ăn nào hoặc gõ nhanh ở ô phía trên.",
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (pendingItems.isNotEmpty) ...[
                        _buildSectionHeader(
                            "CẦN MUA (${pendingItems.length})", primaryColor),
                        ...pendingItems.map((item) => _buildItemTile(item)),
                      ],
                      if (boughtItems.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildSectionHeader(
                            "ĐÃ MUA (${boughtItems.length})", Colors.grey),
                        ...boughtItems.map((item) => _buildItemTile(item)),
                      ],
                      const SizedBox(height: 80),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: boughtItems.isNotEmpty
          ? SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _isTransferring ? null : _handleTransferToPantry,
                  icon: _isTransferring
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.kitchen_rounded),
                  label: Text(
                    _isTransferring
                        ? "Đang lưu vào tủ lạnh..."
                        : "Chuyển ${boughtItems.length} món đã mua vào Tủ lạnh",
                    style: GoogleFonts.interTight(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildItemTile(ShoppingItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Checkbox(
          value: item.isBought,
          activeColor: primaryColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          onChanged: (_) => _shoppingService.toggleBought(item.id),
        ),
        title: Text(
          item.name,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            decoration:
                item.isBought ? TextDecoration.lineThrough : TextDecoration.none,
            color: item.isBought
                ? const Color(0xFF57636C).withValues(alpha: 0.6)
                : const Color(0xFF15161E),
          ),
        ),
        subtitle: item.recipeName.isNotEmpty
            ? Text(
                "Từ món: ${item.recipeName}",
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.amount.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F4F8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.amount,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF57636C),
                  ),
                ),
              ),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.grey, size: 20),
              onPressed: () => _shoppingService.removeItem(item.id),
            ),
          ],
        ),
        onTap: () => _shoppingService.toggleBought(item.id),
      ),
    );
  }
}

