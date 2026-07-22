    import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';



//==================== MODEL ====================//

class Expense {
  String title;
  double amount;
  String category;
  String date;

  Expense({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      "title": title,
      "amount": amount,
      "category": category,
      "date": date,
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      title: json["title"],
      amount: json["amount"],
      category: json["category"],
      date: json["date"],
    );
  }
}

//==================== STORAGE ====================//

class StorageService {
  static const String key = "expenses";

  static Future<void> saveExpenses(List<Expense> expenses) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> data =
        expenses.map((e) => jsonEncode(e.toJson())).toList();

    await prefs.setStringList(key, data);
  }

  static Future<List<Expense>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();

    List<String>? data = prefs.getStringList(key);

    if (data == null) return [];

    return data
        .map((e) => Expense.fromJson(jsonDecode(e)))
        .toList();
  }
}

//==================== HOME PAGE ====================//

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Expense> expenses = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    expenses = await StorageService.loadExpenses();
    setState(() {});
  }

  Future<void> saveData() async {
    await StorageService.saveExpenses(expenses);
    setState(() {});
  }

  double get totalExpense {
    return expenses.fold(
      0,
      (sum, item) => sum + item.amount,
    );
  }

  void deleteExpense(int index) {
    expenses.removeAt(index);
    saveData();
  }

  void openAddExpense() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditExpenseScreen(),
      ),
    );

    if (result != null && result is Expense) {
      expenses.add(result);
      saveData();
    }
  }

  void openEditExpense(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditExpenseScreen(
          expense: expenses[index],
        ),
      ),
    );

    if (result != null && result is Expense) {
      expenses[index] = result;
      saveData();
    }
  }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Expense Tracker"),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: openAddExpense,
        child: const Icon(Icons.add),
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [

            Card(
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [

                    const Text(
                      "Total Expense",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "Rs ${totalExpense.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 28,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      "Transactions : ${expenses.length}",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: expenses.isEmpty
                  ? const Center(
                      child: Text(
                        "No Expenses Added",
                        style: TextStyle(fontSize: 20),
                      ),
                    )
                  : ListView.builder(
                      itemCount: expenses.length,
                      itemBuilder: (context, index) {
                        final expense = expenses[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(
                              expense.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              "${expense.category}\n${expense.date}",
                            ),
                            isThreeLine: true,
                           trailing: SizedBox(
  width: 80,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        "Rs ${expense.amount}",
        style: const TextStyle(
          color: Colors.green,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
      const SizedBox(height: 5),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          InkWell(
            onTap: () => openEditExpense(index),
            child: const Icon(
              Icons.edit,
              color: Colors.blue,
              size: 18,
            ),
          ),
          InkWell(
            onTap: () => deleteExpense(index),
            child: const Icon(
              Icons.delete,
              color: Colors.red,
              size: 18,
            ),
          ),
        ],
      ),
    ],
  ),
),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
//==================== ADD / EDIT SCREEN ====================//

class AddEditExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddEditExpenseScreen({super.key, this.expense});

  @override
  State<AddEditExpenseScreen> createState() =>
      _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState
    extends State<AddEditExpenseScreen> {

  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final categoryController = TextEditingController();
  final dateController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.expense != null) {
      titleController.text = widget.expense!.title;
      amountController.text = widget.expense!.amount.toString();
      categoryController.text = widget.expense!.category;
      dateController.text = widget.expense!.date;
    }
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      dateController.text =
          "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  void saveExpense() {
    if (_formKey.currentState!.validate()) {

      Expense expense = Expense(
        title: titleController.text,
        amount: double.parse(amountController.text),
        category: categoryController.text,
        date: dateController.text,
      );

      Navigator.pop(context, expense);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.expense == null
              ? "Add Expense"
              : "Edit Expense",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Form(
          key: _formKey,

          child: ListView(
            children: [

              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Expense Title",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter title" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Amount",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter amount" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: "Category",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter category" : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: dateController,
                readOnly: true,
                onTap: pickDate,
                decoration: const InputDecoration(
                  labelText: "Date",
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) =>
                    value!.isEmpty ? "Select date" : null,
              ),

              const SizedBox(height: 25),

              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: saveExpense,
                  child: Text(
                    widget.expense == null
                        ? "Add Expense"
                        : "Update Expense",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    categoryController.dispose();
    dateController.dispose();
    super.dispose();
  }
}