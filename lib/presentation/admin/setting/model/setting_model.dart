class SettingModel {
  int? id;
  String? key;
  String? value;
  bool? isPublic;
  String? createdAt;
  String? updatedAt;

  SettingModel(
      {this.id,
        this.key,
        this.value,
        this.isPublic,
        this.createdAt,
        this.updatedAt});

  SettingModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    key = json['key'];
    value = json['value'];
    isPublic = json['is_public']==0?false:true;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['key'] = this.key;
    data['value'] = this.value;
    data['is_public'] = this.isPublic;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
