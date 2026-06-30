class UserModel {
  int? id;
  String? name;
  String? email;
  String? emailVerifiedAt;
  String? googleId;
  String? phoneNumber;
  String? address;
  String? addressLink;
  String? createdAt;
  String? updatedAt;

  UserModel(
      {this.id,
        this.name,
        this.email,
        this.emailVerifiedAt,
        this.googleId,
        this.phoneNumber,
        this.address,
        this.addressLink,
        this.createdAt,
        this.updatedAt});

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    emailVerifiedAt = json['email_verified_at'];
    googleId = json['google_id'];
    phoneNumber = json['phone_number'];
    address = json['address'];
    addressLink = json['address_link'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['google_id'] = this.googleId;
    data['phone_number'] = this.phoneNumber;
    data['address'] = this.address;
    data['address_link'] = this.addressLink;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
