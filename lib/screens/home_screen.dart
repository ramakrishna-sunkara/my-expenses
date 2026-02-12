
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/bill.dart';
import '../providers/bill_provider.dart';
import 'bill_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final billProvider = Provider.of<BillProvider>(context, listen: false);
    if (billProvider.isEditing) {
      _priceController.text = billProvider.milkPrice.toString();
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final billProvider = Provider.of<BillProvider>(context);

    // Update the controller when editing
    if (billProvider.isEditing && _priceController.text != billProvider.milkPrice.toString()) {
      _priceController.text = billProvider.milkPrice.toString();
    }


    return Scaffold(
      appBar: AppBar(
        title: Text(billProvider.isEditing ? 'Edit Milk Bill' : 'Milk Bill Calculator'),
        actions: [
          if (billProvider.isEditing)
            IconButton(
              icon: const Icon(Icons.cancel),
              onPressed: () {
                billProvider.cancelEditing();
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat.yMMMM().format(billProvider.selectedDate),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                ElevatedButton(
                  onPressed: billProvider.isEditing ? null : () => _selectDate(context, billProvider),
                  child: const Text('Select Month'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Milk Price per Liter',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                billProvider.setMilkPrice(double.tryParse(value) ?? 0.0);
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                ),
                itemCount: billProvider.daysInMonth,
                itemBuilder: (context, index) {
                  final date = DateTime(
                    billProvider.selectedDate.year,
                    billProvider.selectedDate.month,
                    index + 1,
                  );
                  final isSelected = billProvider.selectedDates.contains(date);

                  return GestureDetector(
                    onTap: () => billProvider.toggleDateSelection(date),
                    child: Card(
                      color: isSelected ? Colors.blue.shade100 : Colors.white,
                      child: Center(
                        child: Text('${index + 1}'),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Total Bill: ₹${billProvider.totalAmount.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    final message = billProvider.saveOrUpdateBill();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(message)),
                    );
                     if (message.contains("success")) {
                       _priceController.clear();
                    }
                  },
                  child: Text(billProvider.isEditing ? 'Update Bill' : 'Save Bill'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const BillHistoryScreen(),
                      ),
                    );
                  },
                  child: const Text('View Bills'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, BillProvider billProvider) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: billProvider.selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null && picked != billProvider.selectedDate) {
      billProvider.selectDate(picked);
    }
  }
}

class BillHistoryScreen extends StatelessWidget {
  const BillHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final billProvider = Provider.of<BillProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill History'),
      ),
      body: ListView.builder(
        itemCount: billProvider.savedBills.length,
        itemBuilder: (context, index) {
          final bill = billProvider.savedBills[index];
          return ListTile(
            title: Text(DateFormat.yMMMM().format(DateTime(bill.year, bill.month))),
            subtitle: Text('Total: ₹${bill.totalAmount.toStringAsFixed(2)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    billProvider.loadBillForEditing(bill);
                    Navigator.of(context).pop();
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _showDeleteConfirmation(context, billProvider, bill),
                ),
              ],
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => BillDetailsScreen(bill: bill),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showDeleteConfirmation(BuildContext context, BillProvider billProvider, Bill bill) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Bill'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to delete this bill?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Delete'),
              onPressed: () {
                billProvider.deleteBill(bill.id);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
