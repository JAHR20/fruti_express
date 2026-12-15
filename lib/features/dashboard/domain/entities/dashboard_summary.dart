class DashboardSummary {
  final int pendingOrders;
  final int confirmedOrders;
  final int preparingOrders;
  final int onTheWayOrders;
  final int todaysSales;
  final int todaysTotalOrders;

  DashboardSummary({
    required this.pendingOrders,
    required this.confirmedOrders,
    required this.preparingOrders,
    required this.onTheWayOrders,
    required this.todaysSales,
    required this.todaysTotalOrders,
  });
}