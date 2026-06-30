class SalesProfitStatsModel {
  double? totalSalesWithProfitAndDelivery;
  double? totalSalesWithoutProfitAndDelivery;
  double? totalProfitFromProductsOnly;
  double? totalDeliveryFeesCollected;
  double? netTotalProfit;
  double? completedOrdersCount;

  SalesProfitStatsModel(
      {this.totalSalesWithProfitAndDelivery,
        this.totalSalesWithoutProfitAndDelivery,
        this.totalProfitFromProductsOnly,
        this.totalDeliveryFeesCollected,
        this.netTotalProfit,
        this.completedOrdersCount});

  SalesProfitStatsModel.fromJson(Map<String, dynamic> json) {
    totalSalesWithProfitAndDelivery =
    json['total_sales_with_profit_and_delivery'].toDouble();;
    totalSalesWithoutProfitAndDelivery =
    json['total_sales_without_profit_and_delivery'].toDouble();;
    totalProfitFromProductsOnly = json['total_profit_from_products_only'].toDouble();;
    totalDeliveryFeesCollected = json['total_delivery_fees_collected'].toDouble();;
    netTotalProfit = json['net_total_profit'].toDouble();;
    completedOrdersCount = json['completed_orders_count'].toDouble();;
  }

}
