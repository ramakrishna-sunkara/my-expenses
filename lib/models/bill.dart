class Bill {
  final String id;
  final int month;
  final int year;
  final double milkPrice;
  final List<DateTime> selectedDates;
  final double totalAmount;

  Bill({
    required this.id,
    required this.month,
    required this.year,
    required this.milkPrice,
    required this.selectedDates,
    required this.totalAmount,
  });
}
