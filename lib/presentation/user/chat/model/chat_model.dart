class ChatModel {
  int? id;
  int? conversationId;
  String? senderType;
  int? senderId;
  String? message;
  String? createdAt;
  String? updatedAt;

  ChatModel(
      {this.id,
        this.conversationId,
        this.senderType,
        this.senderId,
        this.message,
        this.createdAt,
        this.updatedAt});

  ChatModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    conversationId = json['conversation_id'];
    senderType = json['sender_type'];
    senderId = json['sender_id'];
    message = json['message'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }


}
