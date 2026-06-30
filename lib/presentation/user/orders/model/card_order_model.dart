class Offer {
  int? id;
  int? productId;
  String? oldPrice;
  String? newPrice;
  String? profitPercentage;
  int? isActive;
  String? createdAt;

  Offer.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    productId = json['product_id'];
    oldPrice = json['old_price'];
    newPrice = json['new_price'];
    profitPercentage = json['profit_percentage'];
    isActive = json['is_active'];
    createdAt = json['created_at'];
  }
}
class Store {
  String? name;
  String? imageUrl;

  Store.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    imageUrl = json['image_url'];
  }

}
class Product {
  String? name;
  String? price;
  String? image;
  String? imageUrl;
  double? priceWithProfit;
  double? usedProfitPercentage;
  bool? hasActiveOffer;
  Store? store;
  Offer? offer;

  Product({
    this.name,
    this.price,
    this.image,
    this.imageUrl,
    this.priceWithProfit,
    this.usedProfitPercentage,
    this.hasActiveOffer,
    this.store,
    this.offer,
  });

  Product.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    price = json['price'];
    image = json['image'];
    imageUrl = json['image_url'];
    priceWithProfit = (json['price_with_profit'] ?? 0).toDouble();
    usedProfitPercentage =
        double.tryParse(json['used_profit_percentage'].toString()) ?? 0.0;
    hasActiveOffer = json['has_active_offer'];
    store = json['store'] != null ? Store.fromJson(json['store']) : null;
    offer = json['offer'] != null ? Offer.fromJson(json['offer']) : null;
  }
}
class OrderItems {

  int? quantity;
  String? price;
  int? productOfferId;
  int? isOffer;
  String? profitPercentage;
  String? createdAt;
  Product? product;
  Offer? productOffer; // تمت إضافتها من JSON

  OrderItems.fromJson(Map<String, dynamic> json) {
    quantity = json['quantity'];
    price = json['price'];
    productOfferId = json['product_offer_id'];
    isOffer = json['is_offer'];
    profitPercentage = json['profit_percentage'];
    createdAt = json['created_at'];
    product =
    json['product'] != null ? Product.fromJson(json['product']) : null;
    productOffer =
    json['product_offer'] != null ? Offer.fromJson(json['product_offer']) : null;
  }
}
class CardOrderModel {
  int? id;
  String? userName;
  String? address;
  String? addressLink;
  String? notes;
  String? phoneNumber;
  String? status;
  String? deliveryFee;
  String? createdAt;
  int? orderItemsCount;
  double? productsTotalPrice;
  double? orderTotalPrice;
  List<OrderItems>? orderItems;


  CardOrderModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userName = json['user_name'];
    address = json['address'];
    addressLink = json['address_link'];
    notes = json['notes'];
    phoneNumber = json['phone_number'];
    status = json['status'];
    deliveryFee = json['delivery_fee'];
    createdAt = json['created_at'];
    orderItemsCount = json['order_items_count'];
    productsTotalPrice = json['products_total_price'].toDouble();
    orderTotalPrice = json['order_total_price'].toDouble();

    if (json['order_items'] != null) {
      orderItems = <OrderItems>[];
      json['order_items'].forEach((v) {
        orderItems!.add(OrderItems.fromJson(v));
      });
    }
  }
}
