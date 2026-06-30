class GoalsModel {
  int? id;
  String? name;
  String? targetAmount;
  int? cycleSize;
  int? isActive;
  int? autoRenew;
  List<Gifts>? gifts;

  GoalsModel(
      {this.id,
        this.name,
        this.targetAmount,
        this.cycleSize,
        this.isActive,
        this.autoRenew,
        this.gifts});

  GoalsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    targetAmount = json['target_amount'];
    cycleSize = json['cycle_size'];
    isActive = json['is_active'];
    autoRenew = json['auto_renew'];
    if (json['gifts'] != null) {
      gifts = <Gifts>[];
      json['gifts'].forEach((v) {
        gifts!.add(new Gifts.fromJson(v));
      });
    }
  }

}

class Gifts {
  int? id;
  int? goalId;
  String? name;
  String? price;
  int? chancePercentage;

  String? imageUrl;

  Gifts(
      {this.id,
        this.goalId,
        this.name,
        this.price,
        this.chancePercentage,

        this.imageUrl});

  Gifts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    goalId = json['goal_id'];
    name = json['name'];
    price = json['price'];
    chancePercentage = json['chance_percentage'];
    imageUrl = json['image_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['goal_id'] = this.goalId;
    data['name'] = this.name;
    data['price'] = this.price;
    data['chance_percentage'] = this.chancePercentage;
    data['image_url'] = this.imageUrl;
    return data;
  }
}
