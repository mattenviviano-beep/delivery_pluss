
import 'package:delivery_plus/presentation/admin/store/model/list_model.dart';

class ProductModel {
  int? id;
  String? name;
  String? description;
  int? isAvailable;
  dynamic priceWithProfit; // تغيير إلى dynamic
  String? image;
  int? storeId;
  String? imageUrl;
  bool? inCart;
  Offer? offer;
  List<ListModel>? labels;

  ProductModel({
    this.id,
    this.name,
    this.description,
    this.isAvailable,
    this.image,
    this.storeId,
    this.inCart,
    this.imageUrl,
    this.labels,
    this.offer,
    this.priceWithProfit,
  });

  ProductModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    isAvailable = json['is_available'];
    image = json['image'];
    storeId = json['store_id'];
    priceWithProfit = json['price_with_profit']; // قبول int أو double
    inCart = json['in_cart'];
    imageUrl = json['image_url'];

    if (json['labels'] != null) {
      labels = <ListModel>[];
      json['labels'].forEach((v) {
        labels!.add(ListModel.fromJson(v));
      });
    }

    offer = json['offer'] != null ? Offer.fromJson(json['offer']) : null;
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
