
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/bill.dart';

class BillProvider with ChangeNotifier {
  DateTime _selectedDate = DateTime.now();
  double _milkPrice = 0.0;
  List<DateTime> _selectedDates = [];
  List<Bill> _savedBills = [];
  String? _editingBillId;

  DateTime get selectedDate => _selectedDate;
  double get milkPrice => _milkPrice;
  List<DateTime> get selectedDates => _selectedDates;
  List<Bill> get savedBills => _savedBills;
  String? get editingBillId => _editingBillId;
  bool get isEditing => _editingBillId != null;

  int get daysInMonth => DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;
  double get totalAmount => _selectedDates.length * _milkPrice;

  void selectDate(DateTime date) {
    _selectedDate = date;
    _selectedDates = [];
    notifyListeners();
  }

  void setMilkPrice(double price) {
    _milkPrice = price;
    notifyListeners();
  }

  void toggleDateSelection(DateTime date) {
    if (_selectedDates.contains(date)) {
      _selectedDates.remove(date);
    } else {
      _selectedDates.add(date);
    }
    _selectedDates.sort();
    notifyListeners();
  }

  void loadBillForEditing(Bill bill) {
    _selectedDate = DateTime(bill.year, bill.month);
    _milkPrice = bill.milkPrice;
    _selectedDates = List.from(bill.selectedDates);
    _selectedDates.sort();
    _editingBillId = bill.id;
    notifyListeners();
  }

  void cancelEditing() {
    _editingBillId = null;
    _selectedDate = DateTime.now();
    _milkPrice = 0.0;
    _selectedDates = [];
    notifyListeners();
  }

  String saveOrUpdateBill() {
    _selectedDates.sort();
    if (isEditing) {
      final billIndex = _savedBills.indexWhere((b) => b.id == _editingBillId);
      if (billIndex != -1) {
        final updatedBill = Bill(
          id: _editingBillId!,
          month: _selectedDate.month,
          year: _selectedDate.year,
          milkPrice: _milkPrice,
          selectedDates: List.from(_selectedDates),
          totalAmount: totalAmount,
        );
        _savedBills[billIndex] = updatedBill;
        cancelEditing(); // Reset state after update
        return "Bill updated successfully.";
      }
      return "Error updating bill.";
    } else {
      final existingBillIndex = _savedBills.indexWhere(
          (bill) => bill.month == _selectedDate.month && bill.year == _selectedDate.year);

      if (existingBillIndex != -1) {
        return "A bill for this month already exists.";
      }

      final newBill = Bill(
        id: DateTime.now().toString(),
        month: _selectedDate.month,
        year: _selectedDate.year,
        milkPrice: _milkPrice,
        selectedDates: List.from(_selectedDates),
        totalAmount: totalAmount,
      );
      _savedBills.add(newBill);
      // After saving, reset fields to avoid accidental resubmission
      _selectedDate = DateTime.now();
      _milkPrice = 0.0;
      _selectedDates = [];
      notifyListeners();
      return "Bill saved successfully.";
    }
  }

  void deleteBill(String billId) {
    _savedBills.removeWhere((bill) => bill.id == billId);
    notifyListeners();
  }
}
