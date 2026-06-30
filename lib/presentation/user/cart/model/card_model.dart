class CardModel {
  int? id;
  int? userId;
  int? productId;
  int? quantity;
  String? createdAt;
  String? updatedAt;
  Product? product;

  CardModel(
      {this.id,
        this.userId,
        this.productId,
        this.quantity,
        this.createdAt,
        this.updatedAt,
        this.product});

  CardModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    productId = json['product_id'];
    quantity = json['quantity'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    product =
    json['product'] != null ? new Product.fromJson(json['product']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['product_id'] = this.productId;
    data['quantity'] = this.quantity;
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
  String? price;
  int? isAvailable;
  String? image;
  int? storeId;
  String? imageUrl;
  double? priceWithProfit;
  String? usedProfitPercentage;
  bool? hasActiveOffer;
  Store? store;
  Offer? offer;

  Product(
      {this.id,
        this.name,
        this.price,
        this.isAvailable,
        this.image,
        this.storeId,
        this.imageUrl,
        this.priceWithProfit,
        this.usedProfitPercentage,
        this.hasActiveOffer,
        this.store,
        this.offer});

  Product.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    price = json['price'];
    isAvailable = json['is_available'];
    image = json['image'];
    storeId = json['store_id'];
    imageUrl = json['image_url'];
    priceWithProfit = json['price_with_profit'].toDouble();
    usedProfitPercentage = json['used_profit_percentage'];
    hasActiveOffer = json['has_active_offer'];
    store = json['store'] != null ? new Store.fromJson(json['store']) : null;
    offer = json['offer'] != null ? new Offer.fromJson(json['offer']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['price'] = this.price;
    data['is_available'] = this.isAvailable;
    data['image'] = this.image;
    data['store_id'] = this.storeId;
    data['image_url'] = this.imageUrl;
    data['price_with_profit'] = this.priceWithProfit;
    data['used_profit_percentage'] = this.usedProfitPercentage;
    data['has_active_offer'] = this.hasActiveOffer;
    if (this.store != null) {
      data['store'] = this.store!.toJson();
    }
    if (this.offer != null) {
      data['offer'] = this.offer!.toJson();
    }
    return data;
  }
}

class Store {
  int? id;
  String? name;
  String? image;
  String? profitPercentage;
  String? imageUrl;

  Store({this.id, this.name, this.image, this.profitPercentage, this.imageUrl});

  Store.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    profitPercentage = json['profit_percentage'];
    imageUrl = json['image_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['image'] = this.image;
    data['profit_percentage'] = this.profitPercentage;
    data['image_url'] = this.imageUrl;
    return data;
  }
}

class Offer {
  int? id;
  int? productId;
  String? oldPrice;
  String? newPrice;
  String? profitPercentage;
  int? isActive;
  String? createdAt;
  String? updatedAt;

  Offer(
      {this.id,
        this.productId,
        this.oldPrice,
        this.newPrice,
        this.profitPercentage,
        this.isActive,
        this.createdAt,
        this.updatedAt});

  Offer.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    productId = json['product_id'];
    oldPrice = json['old_price'];
    newPrice = json['new_price'];
    profitPercentage = json['profit_percentage'];
    isActive = json['is_active'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['product_id'] = this.productId;
    data['old_price'] = this.oldPrice;
    data['new_price'] = this.newPrice;
    data['profit_percentage'] = this.profitPercentage;
    data['is_active'] = this.isActive;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
