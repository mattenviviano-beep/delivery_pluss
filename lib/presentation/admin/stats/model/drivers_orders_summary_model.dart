class DriversOrdersSummaryModel {
  int? id;
  String? name;
  String? email;
  String? phoneNumber;
  String? createdAt;
  double? ordersCount;
  double? totalProductsPrice;
  double? totalDeliveryFee;
  double? totalOrderAmount;

  DriversOrdersSummaryModel(
      {this.id,
        this.name,
        this.email,
        this.phoneNumber,
        this.createdAt,
        this.ordersCount,
        this.totalProductsPrice,
        this.totalDeliveryFee,
        this.totalOrderAmount});

  DriversOrdersSummaryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    phoneNumber = json['phone_number'];
    createdAt = json['created_at'];
    ordersCount = json['orders_count'].toDouble();
    totalProductsPrice = json['total_products_price'].toDouble();
    totalDeliveryFee = json['total_delivery_fee'].toDouble();
    totalOrderAmount = json['total_order_amount'].toDouble();
  }

}
