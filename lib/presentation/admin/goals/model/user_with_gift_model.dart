class UserWithGiftModel {
  final int id;
  final int userId;
  final int giftId;
  final int goalId;
  final int cycleNumber;
  final DateTime createdAt;
  final User user;
  final Gift gift;
  final Goal goal;

  UserWithGiftModel({
    required this.id,
    required this.userId,
    required this.giftId,
    required this.goalId,
    required this.cycleNumber,
    required this.createdAt,
    required this.user,
    required this.gift,
    required this.goal,
  });

  factory UserWithGiftModel.fromJson(Map<String, dynamic> json) {
    return UserWithGiftModel(
      id: json['id'],
      userId: json['user_id'],
      giftId: json['gift_id'],
      goalId: json['goal_id'],
      cycleNumber: json['cycle_number'],
      createdAt: DateTime.parse(json['created_at']),
      user: User.fromJson(json['user']),
      gift: Gift.fromJson(json['gift']),
      goal: Goal.fromJson(json['goal']),
    );
  }
}

class User {
  final int id;
  final String name;
  final String email;
  final String phoneNumber;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
    );
  }
}

class Gift {
  final int id;
  final String name;
  final String imageUrl;
  final String price;

  Gift({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
  });

  factory Gift.fromJson(Map<String, dynamic> json) {
    return Gift(
      id: json['id'],
      name: json['name'] ?? '',
      imageUrl: json['image_url'] ?? '',
      price: json['price'] ?? '',
    );
  }
}

class Goal {
  final int id;
  final String name;
  final String targetAmount;

  Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
  });

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'],
      name: json['name'] ?? '',
      targetAmount: json['target_amount'] ?? '',
    );
  }
}
