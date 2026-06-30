class OrderStatsModel {
  double? total;
  double? pending;
  double? processing;
  double? onTheWay;
  double? completed;
  double? rejected;

  OrderStatsModel(
      {this.total,
        this.pending,
        this.processing,
        this.onTheWay,
        this.completed,
        this.rejected});

  OrderStatsModel.fromJson(Map<String, dynamic> json) {
    total = json['total'].toDouble();
    pending = json['pending'].toDouble();
    processing = json['processing'].toDouble();
    onTheWay = json['on_the_way'].toDouble();
    completed = json['completed'].toDouble();
    rejected = json['rejected'].toDouble();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total'] = this.total;
    data['pending'] = this.pending;
    data['processing'] = this.processing;
    data['on_the_way'] = this.onTheWay;
    data['completed'] = this.completed;
    data['rejected'] = this.rejected;
    return data;
  }
}
