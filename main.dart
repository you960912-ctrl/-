import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const MyApp());
}

class BudgetItem {
  String name;
  int budget;
  int spent;
  IconData icon;
  Color color;
  String subtitle;

  BudgetItem({
    required this.name,
    required this.budget,
    required this.spent,
    required this.icon,
    required this.color,
    required this.subtitle,
  });
}

class RecordItem {
  String category;
  String note;
  int amount;
  String date;

  RecordItem({
    required this.category,
    required this.note,
    required this.amount,
    required this.date,
  });
}

class SplitItem {
  String person;
  int amount;

  SplitItem({
    required this.person,
    required this.amount,
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final Color bgBlue = const Color(0xFFECF6FF);
  final Color titleBlue = const Color(0xFF5A89B4);
  final Color foodAccent = const Color(0xFFE7C56E);
  final Color funAccent = const Color(0xFF7EA8CE);
  final Color otherAccent = const Color(0xFFC8A3D1);
  final Color greenAccent = const Color(0xFF57B89C);

  late List<BudgetItem> budgets;
  late List<RecordItem> records;
  late List<SplitItem> splitItems;

  int? editingRecordIndex;

  final TextEditingController totalBudgetController = TextEditingController();
  final TextEditingController foodBudgetController = TextEditingController();
  final TextEditingController funBudgetController = TextEditingController();
  final TextEditingController otherBudgetController = TextEditingController();

  final TextEditingController addAmountController = TextEditingController();
  final TextEditingController addCategoryController = TextEditingController();
  final TextEditingController addNoteController = TextEditingController();
  final TextEditingController addDateController = TextEditingController();

  final TextEditingController splitCategoryController = TextEditingController();
  final TextEditingController splitAmountController = TextEditingController();
  final TextEditingController splitPayerController = TextEditingController();
  final TextEditingController splitCountController = TextEditingController();
  final TextEditingController splitOthersController = TextEditingController();

  final Set<TextEditingController> clearedControllers = {};

  @override
  void initState() {
    super.initState();

    budgets = [
      BudgetItem(
        name: '飲食',
        budget: 2500,
        spent: 0,
        icon: Icons.restaurant,
        color: foodAccent,
        subtitle: '餐飲 外食 零食等等',
      ),
      BudgetItem(
        name: '娛樂',
        budget: 500,
        spent: 0,
        icon: Icons.sports_esports,
        color: funAccent,
        subtitle: '電影 遊戲 休閒等等',
      ),
      BudgetItem(
        name: '其他',
        budget: 0,
        spent: 0,
        icon: Icons.shopping_bag,
        color: otherAccent,
        subtitle: '交通 日用品 其他',
      ),
    ];

    records = [];
    splitItems = [];

    _syncControllersFromData();
    _resetAddRecordControllers();
    _resetAddSplitControllers();
  }

  @override
  void dispose() {
    totalBudgetController.dispose();
    foodBudgetController.dispose();
    funBudgetController.dispose();
    otherBudgetController.dispose();
    addAmountController.dispose();
    addCategoryController.dispose();
    addNoteController.dispose();
    addDateController.dispose();
    splitCategoryController.dispose();
    splitAmountController.dispose();
    splitPayerController.dispose();
    splitCountController.dispose();
    splitOthersController.dispose();
    super.dispose();
  }

  int get totalBudget => budgets.fold<int>(0, (sum, item) => sum + item.budget);

  int get totalUsed => budgets.fold<int>(0, (sum, item) => sum + item.spent);

  int get totalRemain => totalBudget - totalUsed;

  int get splitTotal => splitItems.fold<int>(0, (sum, item) => sum + item.amount);

  int get splitCount => splitItems.length;

  int get avgSplit => splitCount == 0 ? 0 : splitTotal ~/ splitCount;

  int _budgetValueByName(String name) {
    final match = budgets.where((e) => e.name == name);
    if (match.isEmpty) return 0;
    return match.first.budget;
  }

  void _syncControllersFromData() {
    totalBudgetController.text = totalBudget.toString();
    foodBudgetController.text = _budgetValueByName('飲食').toString();
    funBudgetController.text = _budgetValueByName('娛樂').toString();
    otherBudgetController.text = _budgetValueByName('其他').toString();
  }

  void _resetAddRecordControllers() {
    addAmountController.text = 'ex: 200';
    addCategoryController.text = 'ex: 飲食';
    addNoteController.text = 'ex: 早餐';
    addDateController.text = 'ex: 2026/4/12';
    clearedControllers.remove(addAmountController);
    clearedControllers.remove(addCategoryController);
    clearedControllers.remove(addNoteController);
    clearedControllers.remove(addDateController);
  }

  void _resetAddSplitControllers() {
    splitCategoryController.text = 'ex: 晚餐';
    splitAmountController.text = 'ex: 300';
    splitPayerController.text = 'ex: A';
    splitCountController.text = 'ex: 3';
    splitOthersController.text = 'ex: B,C';
    clearedControllers.remove(splitCategoryController);
    clearedControllers.remove(splitAmountController);
    clearedControllers.remove(splitPayerController);
    clearedControllers.remove(splitCountController);
    clearedControllers.remove(splitOthersController);
  }

  void _activateInput(TextEditingController controller) {
    if (!clearedControllers.contains(controller) &&
        controller.text.trim().startsWith('ex:')) {
      controller.clear();
      clearedControllers.add(controller);
      setState(() {});
    }
  }

  Future<void> _pickDate() async {
    DateTime initialDate = DateTime.now();
    final parsed = _parseDate(addDateController.text);
    if (parsed != null) {
      initialDate = parsed;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF5A89B4),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      addDateController.text = '${picked.year}/${picked.month}/${picked.day}';
      clearedControllers.add(addDateController);
      setState(() {});
    }
  }

  DateTime? _parseDate(String value) {
    try {
      final parts = value.split('/');
      if (parts.length != 3) return null;
      return DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    } catch (_) {
      return null;
    }
  }

  BudgetItem _findBudget(String category) {
    final trimmed = category.trim();
    try {
      return budgets.firstWhere((e) => e.name == trimmed);
    } catch (_) {
      final newItem = BudgetItem(
        name: trimmed,
        budget: 0,
        spent: 0,
        icon: Icons.category,
        color: Colors.grey,
        subtitle: '自訂分類',
      );
      budgets.add(newItem);
      return newItem;
    }
  }

  void _saveBudgetSetting() {
    setState(() {
      _findBudget('飲食').budget =
          int.tryParse(foodBudgetController.text.trim()) ?? _findBudget('飲食').budget;
      _findBudget('娛樂').budget =
          int.tryParse(funBudgetController.text.trim()) ?? _findBudget('娛樂').budget;
      _findBudget('其他').budget =
          int.tryParse(otherBudgetController.text.trim()) ?? _findBudget('其他').budget;
      totalBudgetController.text = totalBudget.toString();
    });
  }

  void _openEditRecord(int index) {
    final item = records[index];
    editingRecordIndex = index;

    addAmountController.text = item.amount.toString();
    addCategoryController.text = item.category;
    addNoteController.text = item.note;
    addDateController.text = item.date;

    clearedControllers.add(addAmountController);
    clearedControllers.add(addCategoryController);
    clearedControllers.add(addNoteController);
    clearedControllers.add(addDateController);

    navigatorKey.currentState?.pushNamed('/addRecord');
  }

  void _addOrUpdateRecord() {
    final amount = int.tryParse(addAmountController.text.trim()) ?? 0;
    final category = addCategoryController.text.trim().isEmpty ||
        addCategoryController.text.trim().startsWith('ex:')
        ? '其他'
        : addCategoryController.text.trim();
    final note = addNoteController.text.trim().isEmpty ||
        addNoteController.text.trim().startsWith('ex:')
        ? '未命名'
        : addNoteController.text.trim();
    final date = addDateController.text.trim().isEmpty ||
        addDateController.text.trim().startsWith('ex:')
        ? '${DateTime.now().year}/${DateTime.now().month}/${DateTime.now().day}'
        : addDateController.text.trim();

    setState(() {
      if (editingRecordIndex != null) {
        final old = records[editingRecordIndex!];
        final oldBudget = _findBudget(old.category);
        oldBudget.spent -= old.amount;
        if (oldBudget.spent < 0) oldBudget.spent = 0;

        records[editingRecordIndex!] = RecordItem(
          category: category,
          note: note,
          amount: amount,
          date: date,
        );
      } else {
        records.add(
          RecordItem(
            category: category,
            note: note,
            amount: amount,
            date: date,
          ),
        );
      }

      final item = _findBudget(category);
      item.spent += amount;

      records.sort((a, b) {
        final db = _parseDate(b.date) ?? DateTime(2000);
        final da = _parseDate(a.date) ?? DateTime(2000);
        return db.compareTo(da);
      });

      editingRecordIndex = null;
      _resetAddRecordControllers();
    });
  }

  void _deleteRecord() {
    if (editingRecordIndex == null) return;

    setState(() {
      final item = records[editingRecordIndex!];
      final budget = _findBudget(item.category);
      budget.spent -= item.amount;
      if (budget.spent < 0) budget.spent = 0;

      records.removeAt(editingRecordIndex!);
      editingRecordIndex = null;
      _resetAddRecordControllers();
    });

    navigatorKey.currentState?.pushNamedAndRemoveUntil('/record', (route) => false);
  }

  void _addSplitRecord() {
    final category = splitCategoryController.text.trim().isEmpty ||
        splitCategoryController.text.trim().startsWith('ex:')
        ? '未命名'
        : splitCategoryController.text.trim();

    final amount = int.tryParse(splitAmountController.text.trim()) ?? 0;

    final payer = splitPayerController.text.trim().isEmpty ||
        splitPayerController.text.trim().startsWith('ex:')
        ? 'A'
        : splitPayerController.text.trim();

    final count = int.tryParse(splitCountController.text.trim()) ?? 0;

    final othersRaw = splitOthersController.text.trim().startsWith('ex:')
        ? ''
        : splitOthersController.text.trim();

    final otherNames = othersRaw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    setState(() {
      final idx = splitItems.indexWhere((e) => e.person == payer);
      if (idx != -1) {
        splitItems[idx].amount += amount;
      } else {
        splitItems.add(SplitItem(person: payer, amount: amount));
      }

      for (final name in otherNames) {
        if (splitItems.indexWhere((e) => e.person == name) == -1) {
          splitItems.add(SplitItem(person: name, amount: 0));
        }
      }

      if (count > splitItems.length) {
        for (int i = splitItems.length; i < count; i++) {
          splitItems.add(
            SplitItem(
              person: '成員${i + 1}',
              amount: 0,
            ),
          );
        }
      }

      if (category.isNotEmpty) {}

      _resetAddSplitControllers();
    });
  }

  List<String> _calculateAllTransfers() {
    final givers = <SplitItem>[];
    final receivers = <SplitItem>[];

    for (final item in splitItems) {
      final diff = item.amount - avgSplit;
      if (diff < 0) {
        givers.add(SplitItem(person: item.person, amount: -diff));
      } else if (diff > 0) {
        receivers.add(SplitItem(person: item.person, amount: diff));
      }
    }

    final result = <String>[];
    int i = 0;
    int j = 0;

    while (i < givers.length && j < receivers.length) {
      final pay = givers[i].amount < receivers[j].amount
          ? givers[i].amount
          : receivers[j].amount;

      result.add('${givers[i].person} 給 ${receivers[j].person} $pay');

      givers[i].amount -= pay;
      receivers[j].amount -= pay;

      if (givers[i].amount == 0) i++;
      if (receivers[j].amount == 0) j++;
    }

    return result;
  }

  void _resetSplit() {
    setState(() {
      splitItems.clear();
    });
  }

  void _resetAll() {
    setState(() {
      for (final b in budgets) {
        b.spent = 0;
        b.budget = 0;
      }

      _findBudget('飲食').budget = 0;
      _findBudget('娛樂').budget = 0;
      _findBudget('其他').budget = 0;

      records.clear();
      splitItems.clear();
      editingRecordIndex = null;

      _syncControllersFromData();
      _resetAddRecordControllers();
      _resetAddSplitControllers();
    });
  }

  List<BudgetItem> get _homeBudgets =>
      budgets.where((e) => e.budget > 0 || e.spent > 0 || e.name == '其他').toList();

  Widget _topBar({
    required String title,
    bool showBack = false,
    bool showHome = true,
  }) {
    return SizedBox(
      height: 96,
      child: Stack(
        children: [
          if (showBack)
            Positioned(
              left: 18,
              top: 42,
              child: InkWell(
                onTap: () => navigatorKey.currentState?.maybePop(),
                child: const Icon(Icons.arrow_back, size: 34, color: Colors.black),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: 38,
            child: Center(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          if (showHome)
            Positioned(
              right: 18,
              top: 38,
              child: InkWell(
                onTap: () {
                  navigatorKey.currentState?.pushNamedAndRemoveUntil('/', (route) => false);
                },
                child: const Icon(Icons.home_outlined, size: 34, color: Colors.black),
              ),
            ),
        ],
      ),
    );
  }

  Widget _pageBg() {
    return Positioned(
      left: 0,
      top: 96,
      child: Container(
        width: 402,
        height: 779,
        color: bgBlue,
      ),
    );
  }

  Widget _menuBox({
    required double left,
    required double top,
    required String text,
    required Color bg,
    required String route,
    required Color textColor,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: InkWell(
        onTap: () => navigatorKey.currentState?.pushNamed(route),
        child: Container(
          width: 150,
          height: 100,
          decoration: ShapeDecoration(
            color: bg,
            shape: RoundedRectangleBorder(
              side: const BorderSide(width: 1),
              borderRadius: BorderRadius.circular(10),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x3F000000),
                blurRadius: 4,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: 25,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputBox({
    required double left,
    required double top,
    required String label,
    required TextEditingController controller,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    final bool showExStyle = controller.text.trim().startsWith('ex:');

    return Positioned(
      left: left,
      top: top,
      child: SizedBox(
        width: 354,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 10),
            Container(
              width: 354,
              height: 61,
              decoration: ShapeDecoration(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(width: 1, color: Color(0xFFA19B9B)),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: controller,
                readOnly: readOnly,
                onTap: () {
                  _activateInput(controller);
                  if (onTap != null) onTap();
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
                style: TextStyle(
                  color: showExStyle ? const Color(0xFFA19B9B) : Colors.black,
                  fontSize: 25,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons({
    required VoidCallback onCancel,
    required VoidCallback onDone,
    double top = 705,
  }) {
    return Positioned(
      left: 24,
      top: top,
      child: Row(
        children: [
          InkWell(
            onTap: onCancel,
            child: Container(
              width: 139,
              height: 52,
              decoration: ShapeDecoration(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(width: 1),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                '取消',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300),
              ),
            ),
          ),
          const SizedBox(width: 76),
          InkWell(
            onTap: onDone,
            child: Container(
              width: 139,
              height: 52,
              decoration: ShapeDecoration(
                color: const Color(0xAA5A89B4),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(width: 1),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                '完成',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _budgetCard(BudgetItem item, double top) {
    final remain = item.budget - item.spent;
    final barWidth =
    item.budget == 0 ? 0.0 : (305 * item.spent / item.budget).clamp(0, 305).toDouble();

    return Positioned(
      left: 26,
      top: top,
      child: Container(
        width: 350,
        height: 130,
        decoration: ShapeDecoration(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          shadows: const [
            BoxShadow(
              color: Color(0x3F000000),
              blurRadius: 4,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: 20,
              top: 34,
              child: CircleAvatar(
                radius: 20,
                backgroundColor: item.color.withOpacity(0.35),
                child: Icon(item.icon, color: Colors.white, size: 22),
              ),
            ),
            Positioned(
              left: 78,
              top: 24,
              child: Text(
                item.name,
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 78,
              top: 58,
              child: Text(
                item.subtitle,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w200),
              ),
            ),
            Positioned(
              right: 20,
              top: 28,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${item.spent}',
                      style: TextStyle(
                        color: item.color,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextSpan(
                      text: '/${item.budget}',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 20,
              top: 60,
              child: Text(
                '剩餘$remain',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w300),
              ),
            ),
            Positioned(
              left: 45,
              top: 94,
              child: Container(
                width: 305,
                height: 10,
                decoration: const BoxDecoration(color: Color(0xFFD9D9D9)),
              ),
            ),
            Positioned(
              left: 45,
              top: 94,
              child: Container(
                width: barWidth,
                height: 10,
                decoration: BoxDecoration(color: item.color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recordRow(RecordItem item, double top, int index) {
    final budget = _findBudget(item.category);

    return Positioned(
      left: 20,
      top: top,
      child: InkWell(
        onTap: () => _openEditRecord(index),
        child: SizedBox(
          width: 360,
          height: 62,
          child: Stack(
            children: [
              Positioned(
                left: 10,
                top: 10,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: budget.color.withOpacity(0.35),
                  child: Icon(budget.icon, size: 20, color: Colors.white),
                ),
              ),
              Positioned(
                left: 62,
                top: 6,
                child: Text(
                  item.note,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
                ),
              ),
              Positioned(
                left: 62,
                top: 28,
                child: Text(
                  item.date,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w200),
                ),
              ),
              Positioned(
                right: 0,
                top: 14,
                child: Text(
                  '-${item.amount}',
                  style: const TextStyle(
                    color: Color(0x87D84B4B),
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _homeCategoryRow(BudgetItem item, double top) {
    final width =
    item.budget == 0 ? 0.0 : (300 * item.spent / item.budget).clamp(0, 300).toDouble();

    return Positioned(
      left: 22,
      top: top,
      child: SizedBox(
        width: 360,
        child: Stack(
          children: [
            SizedBox(
              width: 360,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w100),
                    ),
                  ),
                  Text(
                    '${item.spent}/${item.budget}',
                    style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w100),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 17,
              top: 45,
              child: Container(
                width: 300,
                height: 10,
                color: const Color(0xFFD9D9D9),
              ),
            ),
            Positioned(
              left: 17,
              top: 45,
              child: Container(
                width: width,
                height: 10,
                color: greenAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _homePage() {
    final displayBudgets = _homeBudgets;

    return Scaffold(
      body: SizedBox(
        width: 402,
        height: 874,
        child: Stack(
          children: [
            Positioned(
              left: 72,
              top: 66,
              child: Text(
                '我的預算',
                style: TextStyle(
                  color: titleBlue,
                  fontSize: 45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 177,
              child: Container(
                width: 402,
                height: 697,
                decoration: ShapeDecoration(
                  color: bgBlue,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(width: 1, color: bgBlue),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 22,
              top: 198,
              child: Text(
                '總預算: $totalBudget',
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w100),
              ),
            ),
            Positioned(
              left: 22,
              top: 248,
              child: Text(
                '已花: $totalUsed',
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w100),
              ),
            ),
            Positioned(
              left: 22,
              top: 298,
              child: Row(
                children: [
                  const Text(
                    '剩餘:',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.w100),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$totalRemain',
                    style: const TextStyle(
                      color: Color(0xFF8ED0BC),
                      fontSize: 25,
                      fontWeight: FontWeight.w100,
                    ),
                  ),
                ],
              ),
            ),
            for (int i = 0; i < displayBudgets.length && i < 3; i++)
              _homeCategoryRow(displayBudgets[i], 365 + (i * 80).toDouble()),
            Positioned(
              left: 121,
              top: 540,
              child: InkWell(
                onTap: _resetAll,
                child: Container(
                  width: 160,
                  height: 44,
                  decoration: ShapeDecoration(
                    color: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '全部清零',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
            _menuBox(
              left: 47,
              top: 600,
              text: '預算設定',
              bg: const Color(0xFFE0F1FF),
              route: '/setting',
              textColor: const Color(0xFF5E7D95),
            ),
            _menuBox(
              left: 211,
              top: 600,
              text: '分類預算',
              bg: const Color(0xB5D5FFEE),
              route: '/budget',
              textColor: const Color(0xFF5D8E7A),
            ),
            _menuBox(
              left: 47,
              top: 720,
              text: '個人記帳',
              bg: const Color(0xFFFFF2E0),
              route: '/record',
              textColor: const Color(0xFFB49D7C),
            ),
            _menuBox(
              left: 211,
              top: 720,
              text: '團體分帳',
              bg: const Color(0xA0FEE5FF),
              route: '/split',
              textColor: const Color(0xFFC295C2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingPage() {
    return Scaffold(
      body: SizedBox(
        width: 402,
        height: 874,
        child: Stack(
          children: [
            _topBar(title: '預算設定', showBack: false, showHome: true),
            _pageBg(),
            _inputBox(
              left: 24,
              top: 135,
              label: '總預算',
              controller: totalBudgetController,
            ),
            _inputBox(
              left: 24,
              top: 261,
              label: '飲食',
              controller: foodBudgetController,
            ),
            _inputBox(
              left: 24,
              top: 387,
              label: '娛樂',
              controller: funBudgetController,
            ),
            _inputBox(
              left: 24,
              top: 513,
              label: '其他',
              controller: otherBudgetController,
            ),
            _actionButtons(
              onCancel: () => navigatorKey.currentState?.pop(),
              onDone: () {
                _saveBudgetSetting();
                navigatorKey.currentState?.pushReplacementNamed('/');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _budgetPage() {
    return Scaffold(
      body: SizedBox(
        width: 402,
        height: 874,
        child: Stack(
          children: [
            _topBar(title: '分類預算', showBack: true, showHome: true),
            _pageBg(),
            Positioned(
              left: 0,
              top: 115,
              child: SizedBox(
                width: 402,
                height: 500,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: budgets.length,
                  itemBuilder: (context, index) {
                    return SizedBox(
                      height: 160,
                      child: Stack(
                        children: [
                          _budgetCard(budgets[index], 0),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned(
              left: 26,
              top: 618,
              child: Container(
                width: 350,
                height: 95,
                decoration: ShapeDecoration(
                  color: const Color(0x338FD7BA),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _summaryItem('總預算', '$totalBudget'),
                    _summaryItem('已使用', '$totalUsed'),
                    _summaryItem('剩餘', '$totalRemain'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem(String label, String value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF5D8E7A),
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF5D8E7A),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _recordPage() {
    return Scaffold(
      body: SizedBox(
        width: 402,
        height: 874,
        child: Stack(
          children: [
            _topBar(title: '個人記帳', showBack: false, showHome: true),
            _pageBg(),
            Positioned(
              left: 0,
              top: 108,
              child: SizedBox(
                width: 402,
                height: 620,
                child: records.isEmpty
                    ? const Center(
                  child: Text(
                    '目前尚無記帳資料',
                    style: TextStyle(fontSize: 22, color: Colors.black54),
                  ),
                )
                    : SingleChildScrollView(
                  child: SizedBox(
                    width: 402,
                    height: (records.length * 68 + 20).toDouble(),
                    child: Stack(
                      children: [
                        for (int i = 0; i < records.length; i++)
                          _recordRow(records[i], (i * 68).toDouble(), i),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 34,
              top: 754,
              child: InkWell(
                onTap: () {
                  editingRecordIndex = null;
                  _resetAddRecordControllers();
                  navigatorKey.currentState?.pushNamed('/addRecord');
                },
                child: Container(
                  width: 334,
                  height: 50,
                  decoration: ShapeDecoration(
                    color: const Color(0xCCDAF7EF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '+ 新增記帳',
                    style: TextStyle(
                      color: Color(0xFF5D8E7A),
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addRecordPage() {
    return Scaffold(
      body: SizedBox(
        width: 402,
        height: 874,
        child: Stack(
          children: [
            _topBar(
              title: editingRecordIndex == null ? '新增記帳' : '修改記帳',
              showBack: true,
              showHome: true,
            ),
            _pageBg(),
            _inputBox(
              left: 24,
              top: 135,
              label: '金額',
              controller: addAmountController,
            ),
            _inputBox(
              left: 24,
              top: 261,
              label: '分類',
              controller: addCategoryController,
            ),
            _inputBox(
              left: 24,
              top: 387,
              label: '備註',
              controller: addNoteController,
            ),
            _inputBox(
              left: 24,
              top: 513,
              label: '日期',
              controller: addDateController,
              readOnly: false,
              onTap: _pickDate,
            ),
            if (editingRecordIndex != null)
              Positioned(
                left: 121,
                top: 640,
                child: InkWell(
                  onTap: _deleteRecord,
                  child: Container(
                    width: 160,
                    height: 46,
                    decoration: ShapeDecoration(
                      color: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      '刪除',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            _actionButtons(
              onCancel: () {
                editingRecordIndex = null;
                _resetAddRecordControllers();
                navigatorKey.currentState?.pop();
              },
              onDone: () {
                _addOrUpdateRecord();
                navigatorKey.currentState?.pushNamedAndRemoveUntil('/record', (route) => false);
              },
              top: editingRecordIndex != null ? 720 : 705,
            ),
          ],
        ),
      ),
    );
  }

  Widget _splitPage() {
    return Scaffold(
      body: SizedBox(
        width: 402,
        height: 874,
        child: Stack(
          children: [
            _topBar(title: '團體分帳', showBack: false, showHome: true),
            _pageBg(),
            Positioned(
              left: 33,
              top: 141,
              child: Container(
                width: 335,
                height: 110,
                decoration: ShapeDecoration(
                  color: const Color(0xFFFFF2E0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 40,
              top: 165,
              child: const Text(
                '參與人數：',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 262,
              top: 165,
              child: Text(
                '$splitCount',
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 41,
              top: 205,
              child: const Text(
                '總金額：',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 262,
              top: 205,
              child: Text(
                '$splitTotal',
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 51,
              top: 360,
              child: const Text('人員', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300)),
            ),
            Positioned(
              left: 238,
              top: 360,
              child: const Text('金額', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300)),
            ),
            Positioned(
              left: 0,
              top: 400,
              child: SizedBox(
                width: 402,
                height: 320,
                child: splitItems.isEmpty
                    ? const Center(
                  child: Text(
                    '目前尚無分帳資料',
                    style: TextStyle(fontSize: 22, color: Colors.black54),
                  ),
                )
                    : SingleChildScrollView(
                  child: Column(
                    children: [
                      for (int i = 0; i < splitItems.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Container(
                            width: 300,
                            height: 64,
                            decoration: ShapeDecoration(
                              color: const Color(0xFFD9D9D9),
                              shape: RoundedRectangleBorder(
                                side: const BorderSide(width: 1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              shadows: const [
                                BoxShadow(
                                  color: Color(0x3F000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(
                                  splitItems[i].person,
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  '${splitItems[i].amount}',
                                  style: const TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 21,
              top: 760,
              child: InkWell(
                onTap: () {
                  _resetAddSplitControllers();
                  navigatorKey.currentState?.pushNamed('/addSplit');
                },
                child: Container(
                  width: 139,
                  height: 52,
                  decoration: ShapeDecoration(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(width: 1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '+',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w400),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 236,
              top: 760,
              child: InkWell(
                onTap: () => navigatorKey.currentState?.pushNamed('/result'),
                child: Container(
                  width: 139,
                  height: 52,
                  decoration: ShapeDecoration(
                    color: const Color(0xAA5A89B4),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(width: 1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '結算',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addSplitPage() {
    return Scaffold(
      body: SizedBox(
        width: 402,
        height: 874,
        child: Stack(
          children: [
            _topBar(title: '新增分帳紀錄', showBack: true, showHome: true),
            _pageBg(),
            _inputBox(
              left: 24,
              top: 115,
              label: '類別',
              controller: splitCategoryController,
            ),
            _inputBox(
              left: 24,
              top: 221,
              label: '金額',
              controller: splitAmountController,
            ),
            _inputBox(
              left: 24,
              top: 327,
              label: '付款人',
              controller: splitPayerController,
            ),
            _inputBox(
              left: 24,
              top: 433,
              label: '總人數',
              controller: splitCountController,
            ),
            _inputBox(
              left: 24,
              top: 539,
              label: '其餘人員姓名(逗號分隔)',
              controller: splitOthersController,
            ),
            _actionButtons(
              onCancel: () {
                _resetAddSplitControllers();
                navigatorKey.currentState?.pop();
              },
              onDone: () {
                _addSplitRecord();
                navigatorKey.currentState?.pushNamedAndRemoveUntil('/split', (route) => false);
              },
              top: 705,
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultPage() {
    final transfers = _calculateAllTransfers();

    return Scaffold(
      body: SizedBox(
        width: 402,
        height: 874,
        child: Stack(
          children: [
            _topBar(title: '結算結果', showBack: true, showHome: true),
            _pageBg(),
            Positioned(
              left: 35,
              top: 143,
              child: Container(
                width: 335,
                height: 110,
                decoration: ShapeDecoration(
                  color: const Color(0xFFFFF2E0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 43,
              top: 167,
              child: const Text(
                '參與人數：',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 264,
              top: 167,
              child: Text(
                '$splitCount',
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 43,
              top: 207,
              child: const Text(
                '總金額：',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 264,
              top: 207,
              child: Text(
                '$splitTotal',
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 25,
              top: 280,
              child: Container(
                width: 345,
                height: 260,
                decoration: ShapeDecoration(
                  color: const Color(0x338FD7BA),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(width: 1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  shadows: const [
                    BoxShadow(
                      color: Color(0x3F000000),
                      blurRadius: 4,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 170,
              top: 300,
              child: const Text(
                '結果',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 40,
              top: 345,
              child: const Text(
                '結算明細',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300),
              ),
            ),
            Positioned(
              left: 40,
              top: 385,
              child: SizedBox(
                width: 300,
                height: 135,
                child: transfers.isEmpty
                    ? const Text(
                  '目前無需結算',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w400),
                )
                    : ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: transfers.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        transfers[index],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned(
              left: 25,
              top: 565,
              child: Container(
                width: 345,
                height: 135,
                decoration: ShapeDecoration(
                  color: const Color(0xFFE0F1FF),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(width: 1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  shadows: const [
                    BoxShadow(
                      color: Color(0x3F000000),
                      blurRadius: 4,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 155,
              top: 585,
              child: const Text(
                '操作',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 42,
              top: 635,
              child: InkWell(
                onTap: () => navigatorKey.currentState?.pushNamed('/detail'),
                child: Container(
                  width: 130,
                  height: 45,
                  decoration: ShapeDecoration(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(width: 1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '明細',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w300),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 220,
              top: 635,
              child: InkWell(
                onTap: _resetSplit,
                child: Container(
                  width: 130,
                  height: 45,
                  decoration: ShapeDecoration(
                    color: const Color(0xAA5A89B4),
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(width: 1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '歸零',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w300),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailPage() {
    return Scaffold(
      body: SizedBox(
        width: 402,
        height: 874,
        child: Stack(
          children: [
            _topBar(title: '明細', showBack: true, showHome: true),
            _pageBg(),
            Positioned(
              left: 24,
              top: 130,
              child: Container(
                width: 354,
                height: 620,
                decoration: ShapeDecoration(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  shadows: const [
                    BoxShadow(
                      color: Color(0x3F000000),
                      blurRadius: 4,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 162,
              top: 150,
              child: const Text(
                '付款明細',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
              ),
            ),
            Positioned(
              left: 55,
              top: 205,
              child: const Text(
                '人員',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300),
              ),
            ),
            Positioned(
              left: 220,
              top: 205,
              child: const Text(
                '總共付多少',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w300),
              ),
            ),
            Positioned(
              left: 35,
              top: 250,
              child: SizedBox(
                width: 330,
                height: 470,
                child: splitItems.isEmpty
                    ? const Center(
                  child: Text(
                    '目前尚無明細資料',
                    style: TextStyle(fontSize: 22, color: Colors.black54),
                  ),
                )
                    : ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: splitItems.length,
                  itemBuilder: (context, index) {
                    final item = splitItems[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.person,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${item.amount}',
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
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
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: '預算分類與團體分帳管理APP',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Arial',
        useMaterial3: false,
      ),
      routes: {
        '/': (_) => _homePage(),
        '/setting': (_) => _settingPage(),
        '/budget': (_) => _budgetPage(),
        '/record': (_) => _recordPage(),
        '/addRecord': (_) => _addRecordPage(),
        '/split': (_) => _splitPage(),
        '/addSplit': (_) => _addSplitPage(),
        '/result': (_) => _resultPage(),
        '/detail': (_) => _detailPage(),
      },
      initialRoute: '/',
    );
  }
}