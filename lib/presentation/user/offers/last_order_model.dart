class LastOrderModel {
  int? id;
  String? name;
  String? description;
  String? price;
  int? isAvailable;
  int? storeId;
  String? createdAt;
  String? updatedAt;
  bool? inCart;
  String? imageUrl;
  double? priceWithProfit;
  String? usedProfitPercentage;
  bool? hasActiveOffer;
  Offer? offer;
  Store? store;

  LastOrderModel(
      {this.id,
        this.name,
        this.description,
        this.price,
        this.isAvailable,
        this.storeId,
        this.createdAt,
        this.updatedAt,
        this.inCart,
        this.imageUrl,
        this.priceWithProfit,
        this.usedProfitPercentage,
        this.hasActiveOffer,
        this.offer,
        this.store});

  LastOrderModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    price = json['price'];
    isAvailable = json['is_available'];
    storeId = json['store_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    inCart = json['in_cart'];
    imageUrl = json['image_url'];
    priceWithProfit = json['price_with_profit'];
    usedProfitPercentage = json['used_profit_percentage'];
    hasActiveOffer = json['has_active_offer'];
    offer = json['offer'] != null ? new Offer.fromJson(json['offer']) : null;
    store = json['store'] != null ? new Store.fromJson(json['store']) : null;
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
