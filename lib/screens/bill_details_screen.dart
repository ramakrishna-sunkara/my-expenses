import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/bill.dart';

class BillDetailsScreen extends StatelessWidget {
  final Bill bill;

  const BillDetailsScreen({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat.yMMMM().format(DateTime(bill.year, bill.month))),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total Amount: ₹${bill.totalAmount.toStringAsFixed(2)}', style: Theme.of(context).textTheme.headlineSmall,),
            const SizedBox(height: 10),
            Text('Price per liter: ₹${bill.milkPrice.toStringAsFixed(2)}'),
            const SizedBox(height: 10),
            Text('Selected Dates (${bill.selectedDates.length}):'),
            const SizedBox(height: 10),
            Expanded(
              child: Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: bill.selectedDates.map((date) => Chip(label: Text(DateFormat.d().format(date)))).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
