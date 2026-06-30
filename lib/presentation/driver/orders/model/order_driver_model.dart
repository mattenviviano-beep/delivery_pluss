class OrderDriverModel {
  int? id;
  String? userName;
  String? address;
  String? addressLink;
  String? notes;
  String? phoneNumber;
  String? status;
  String? deliveryFee;
  int? userId;
  int? driverId;
  String? createdAt;
  String? updatedAt;
  int? orderItemsCount;
  int? productsTotalPrice;
  int? orderTotalPrice;
  User? user;
  List<OrderItems>? orderItems;

  OrderDriverModel(
      {this.id,
        this.userName,
        this.address,
        this.addressLink,
        this.notes,
        this.phoneNumber,
        this.status,
        this.deliveryFee,
        this.userId,
        this.driverId,
        this.createdAt,
        this.updatedAt,
        this.orderItemsCount,
        this.productsTotalPrice,
        this.orderTotalPrice,
        this.user,
        this.orderItems});

  OrderDriverModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userName = json['user_name'];
    address = json['address'];
    addressLink = json['address_link'];
    notes = json['notes'];
    phoneNumber = json['phone_number'];
    status = json['status'];
    deliveryFee = json['delivery_fee'];
    userId = json['user_id'];
    driverId = json['driver_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    orderItemsCount = json['order_items_count'];
    productsTotalPrice = json['products_total_price'];
    orderTotalPrice = json['order_total_price'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
    if (json['order_items'] != null) {
      orderItems = <OrderItems>[];
      json['order_items'].forEach((v) {
        orderItems!.add(new OrderItems.fromJson(v));
      });
    }
  }

}

class User {
  int? id;
  String? name;
  String? email;

  User({this.id, this.name, this.email});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
  }


}

class OrderItems {
  int? id;
  int? orderId;
  int? productId;
  int? quantity;
  String? price;
  int? productOfferId;
  int? isOffer;
  String? profitPercentage;
  String? createdAt;
  String? updatedAt;
  Product? product;

  OrderItems(
      {this.id,
        this.orderId,
        this.productId,
        this.quantity,
        this.price,
        this.productOfferId,
        this.isOffer,
        this.profitPercentage,
        this.createdAt,
        this.updatedAt,
        this.product});

  OrderItems.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderId = json['order_id'];
    productId = json['product_id'];
    quantity = json['quantity'];
    price = json['price'];
    productOfferId = json['product_offer_id'];
    isOffer = json['is_offer'];
    profitPercentage = json['profit_percentage'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    product =
    json['product'] != null ? new Product.fromJson(json['product']) : null;
  }

}

class Product {
  int? id;
  String? name;
  String? description;
  String? price;
  int? isAvailable;
  String? image;
  int? storeId;
  String? deletedAt;
  String? createdAt;
  String? updatedAt;
  String? imageUrl;
  int? priceWithProfit;
  String? usedProfitPercentage;
  bool? hasActiveOffer;
  Store? store;
  String? offer;

  Product(
      {this.id,
        this.name,
        this.description,
        this.price,
        this.isAvailable,
        this.image,
        this.storeId,
        this.deletedAt,
        this.createdAt,
        this.updatedAt,
        this.imageUrl,
        this.priceWithProfit,
        this.usedProfitPercentage,
        this.hasActiveOffer,
        this.store,
        this.offer});

  Product.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    price = json['price'];
    isAvailable = json['is_available'];
    image = json['image'];
    storeId = json['store_id'];
    deletedAt = json['deleted_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    imageUrl = json['image_url'];
    priceWithProfit = json['price_with_profit'];
    usedProfitPercentage = json['used_profit_percentage'];
    hasActiveOffer = json['has_active_offer'];
    store = json['store'] != null ? new Store.fromJson(json['store']) : null;
    // offer = json['offer'];
  }

}

class Store {
  int? id;
  String? name;
  String? description;
  String? image;
  String? profitPercentage;
  int? userId;
  String? createdAt;
  String? updatedAt;
  String? imageUrl;

  Store(
      {this.id,
        this.name,
        this.description,
        this.image,
        this.profitPercentage,
        this.userId,
        this.createdAt,
        this.updatedAt,
        this.imageUrl});

  Store.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    image = json['image'];
    profitPercentage = json['profit_percentage'];
    userId = json['user_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    imageUrl = json['image_url'];
  }

}
