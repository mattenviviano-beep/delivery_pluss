class OrderUserForStoreModel {
  int? id;
  String? userName;
  String? notes;
  String? status;
  int? userId;
  String? createdAt;
  String? updatedAt;
  List<OrderItems>? orderItems;

  OrderUserForStoreModel(
      {this.id,
        this.userName,
        this.notes,
        this.status,
        this.userId,
        this.createdAt,
        this.updatedAt,
        this.orderItems});

  OrderUserForStoreModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userName = json['user_name'];
    notes = json['notes'];
    status = json['status'];
    userId = json['user_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    if (json['order_items'] != null) {
      orderItems = <OrderItems>[];
      json['order_items'].forEach((v) {
        orderItems!.add(new OrderItems.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_name'] = this.userName;
    data['notes'] = this.notes;
    data['status'] = this.status;
    data['user_id'] = this.userId;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.orderItems != null) {
      data['order_items'] = this.orderItems!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class OrderItems {
  int? id;
  int? orderId;
  int? productId;
  int? quantity;
  String? price;
  String? productOfferId;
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

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['order_id'] = this.orderId;
    data['product_id'] = this.productId;
    data['quantity'] = this.quantity;
    data['price'] = this.price;
    data['product_offer_id'] = this.productOfferId;
    data['is_offer'] = this.isOffer;
    data['profit_percentage'] = this.profitPercentage;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.product != null) {
      data['product'] = this.product!.toJson();
    }
    return data;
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
  String? offer;
  Store? store;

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
        this.offer,
        this.store});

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
    offer = json['offer'];
    store = json['store'] != null ? new Store.fromJson(json['store']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['description'] = this.description;
    data['price'] = this.price;
    data['is_available'] = this.isAvailable;
    data['image'] = this.image;
    data['store_id'] = this.storeId;
    data['deleted_at'] = this.deletedAt;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['image_url'] = this.imageUrl;
    data['price_with_profit'] = this.priceWithProfit;
    data['used_profit_percentage'] = this.usedProfitPercentage;
    data['has_active_offer'] = this.hasActiveOffer;
    data['offer'] = this.offer;
    if (this.store != null) {
      data['store'] = this.store!.toJson();
    }
    return data;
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

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['description'] = this.description;
    data['image'] = this.image;
    data['profit_percentage'] = this.profitPercentage;
    data['user_id'] = this.userId;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['image_url'] = this.imageUrl;
    return data;
  }
}
