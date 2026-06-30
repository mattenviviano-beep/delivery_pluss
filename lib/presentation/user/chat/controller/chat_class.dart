import 'dart:convert';

import 'package:delivery_plus/main.dart';
import 'package:http/http.dart' as http;
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart' show PusherChannelsFlutter;

class PusherConfig{
  late PusherChannelsFlutter _pusher;
  String app_id='2044976';
  String api_key='e8e703868ff383f1cfeb';
  String secret='37a30bf675a19d0a0736';
  String api='us2';

  initPusher( onEvent, {String channelName = 'private-chat', String? roomId}) async {
    _pusher = PusherChannelsFlutter.getInstance();
    try {
      await _pusher.init(
        apiKey: api_key,
        cluster: api,
        onEvent: onEvent,
        // authEndpoint: 'https://deliveryplus1.com/api/broadcasting/auth',
        //   authParams: {
        //     'headers': { 'Content-Type': 'application/x-www-form-urlencoded', // جرب هذا
        //       'Authorization': 'Bearer 62|4LXdRrqBAVaczvrZo9IE5zrRK3pGh6wLl0qDvFPk416548f2',
        //       'Accept': 'application/json', }
        //   },
        onAuthorizer: (channelName, socketId, options) async {

          final response = await http.post(
            Uri.parse('https://deliveryplus1.com/api/broadcasting/auth'),
            headers: {
              'Content-Type': 'application/x-www-form-urlencoded', // جرب هذا
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
            body: {
              'socket_id': socketId,
              'channel_name': channelName,
            },
          );



          if (response.statusCode == 200) {
            return json.decode(response.body);
          } else {
            throw Exception('Authorization failed: ${response.statusCode}');
          }
        },
      );

      await _pusher.connect();

      // إذا كان roomId غير null، نضيفه إلى channelName
      String fullChannelName = roomId != null ? '$channelName.$roomId' : channelName;
      await _pusher.subscribe(channelName: fullChannelName);

    } catch (e) {
    }
  }
}