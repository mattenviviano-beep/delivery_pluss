import 'list_model.dart';

class StoreModel {
  int? id;
  String? name;
  String? description;
  String? profitPercentage;
  int? userId;
  int? regionId;
  String? createdAt;
  String? updatedAt;
  String? imageUrl;
  List<CategoryModel>? categories;
  User? user;
List<ListModel>? labels;
  StoreModel(
      {this.id,
        this.name,
        this.description,
        this.userId,
        this.regionId,
        this.createdAt,
        this.updatedAt,
        this.imageUrl,
        this.categories,
        this.user});

  StoreModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    userId = json['user_id'];
    regionId = json['region_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    profitPercentage = json['profit_percentage'];
    imageUrl = json['image_url'];
    if (json['categories'] != null) {
      categories = <CategoryModel>[];
      json['categories'].forEach((v) {
        categories!.add(new CategoryModel.fromJson(v));
      });
    }if (json['labels'] != null) {
      labels = <ListModel>[];
      json['labels'].forEach((v) {
        labels!.add(new ListModel.fromJson(v));
      });
    }

    user = json['user'] != null ? new User.fromJson(json['user']) : null;
  }


}

class Categories {
  int? id;
  String? name;
  Pivot? pivot;

  Categories({this.id, this.name, this.pivot});

  Categories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    pivot = json['pivot'] != null ? new Pivot.fromJson(json['pivot']) : null;
  }


}

class Pivot {
  int? storeId;
  int? categoryId;

  Pivot({this.storeId, this.categoryId});

  Pivot.fromJson(Map<String, dynamic> json) {
    storeId = json['store_id'];
    categoryId = json['category_id'];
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
class CategoryModel {
  int? id;
  String? name;
  String? image;
  String? createdAt;
  String? updatedAt;
  String? imageUrl;

  CategoryModel(
      {this.id,
        this.name,
        this.image,
        this.createdAt,
        this.updatedAt,
        this.imageUrl});

  CategoryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    imageUrl = json['image_url'];
  }


}
