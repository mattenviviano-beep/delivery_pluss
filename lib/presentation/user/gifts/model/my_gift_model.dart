class MyGiftModel {
  bool? eligible;
  String? message;
  List<Gifts>? gifts;
  CurrentGoal? currentGoal;
  CurrentGoal? nextGoal;
  int? currentPurchase;

  MyGiftModel(
      {this.eligible,
        this.message,
        this.gifts,
        this.currentGoal,
        this.nextGoal,
        this.currentPurchase});

  MyGiftModel.fromJson(Map<String, dynamic> json) {
    eligible = json['eligible'];
    message = json['message'];
    if (json['gifts'] != null) {
      gifts = <Gifts>[];
      json['gifts'].forEach((v) {
        gifts!.add(new Gifts.fromJson(v));
      });
    }
    currentGoal = json['current_goal'] != null
        ? new CurrentGoal.fromJson(json['current_goal'])
        : null;
    nextGoal = json['next_goal'] != null
        ? new CurrentGoal.fromJson(json['next_goal'])
        : null;
    currentPurchase = json['current_purchase'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['eligible'] = this.eligible;
    data['message'] = this.message;
    if (this.gifts != null) {
      data['gifts'] = this.gifts!.map((v) => v.toJson()).toList();
    }
    if (this.currentGoal != null) {
      data['current_goal'] = this.currentGoal!.toJson();
    }
    if (this.nextGoal != null) {
      data['next_goal'] = this.nextGoal!.toJson();
    }
    data['current_purchase'] = this.currentPurchase;
    return data;
  }
}

class Gifts {
  int? id;
  String? name;
  String? imageUrl;
  String? price;

  Gifts({this.id, this.name, this.imageUrl, this.price});

  Gifts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    imageUrl = json['image_url'];
    price = json['price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['image_url'] = this.imageUrl;
    data['price'] = this.price;
    return data;
  }
}

class CurrentGoal {
  int? id;
  String? name;
  String? targetAmount;

  CurrentGoal({this.id, this.name, this.targetAmount});

  CurrentGoal.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    targetAmount = json['target_amount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['target_amount'] = this.targetAmount;
    return data;
  }
}
