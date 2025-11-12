import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../constants/api_key.dart';
import '../models/chat_message_model.dart';

enum ChatStatus { idle, loading, error, success }

class ChatController extends GetxController {
  var chatList = <ChatMessage>[].obs; // Observable list for chat messages
  final TextEditingController messageController = TextEditingController();
  var chatStatus = ChatStatus
      .idle.obs; // Observable status to manage loading, error, success states
  var errorMessage = ''.obs; // Observable to store error messages
  var isSendButtonEnabled = false.obs;

  @override
  void onInit() {
    super.onInit();

    // Add a listener to the message controller to check if the input is empty
    messageController.addListener(() {
      isSendButtonEnabled.value = messageController.text.trim().isNotEmpty;
    });
  }

  void onSendMessage() async {
    ChatMessage message = ChatMessage(
      isMe: true,
      message: messageController.text,
      timestamp: DateTime.now(), // Add the timestamp here
    );

    // Insert the user's message into the chat list
    chatList.insert(0, message);
    messageController.clear(); // Clear the message input field
    chatStatus.value = ChatStatus.loading; // Set the status to loading
    update(); // Notify the UI to update

    // Send the user's message to the AI for a response
    final geminiMessage = await sendRequestToGemini(message);

    if (geminiMessage.isMe == false) {
      // Check if the response is from the AI
      chatList.insert(
          0, geminiMessage); // Insert the AI's response into the chat list
      chatStatus.value = ChatStatus.success; // Set the status to success
    } else {
      chatStatus.value = ChatStatus.error; // Set the status to error
      errorMessage.value =
          "Failed to get a response from the server."; // Set the error message
    }
    update(); // Notify the UI to update
  }

  Future<ChatMessage> sendRequestToGemini(ChatMessage message) async {
    String url =
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=${GeminiApi.gemini_api_key}";

    // Construct the request body for the AI API
    Map<String, dynamic> body = {
      "contents": [
        {
          "parts": [
            {
              "text":
                  "you are an assistant focused on providing tips on waste management and awareness assistant. When a user asks a question, respond with bullet points on tips, precautions, sustainable methods, and recycling usage with the following userquery:${message.message}"
            },
          ],
        },
      ],
    };

    Uri uri = Uri.parse(url);

    // Make the POST request to the AI API
    final result = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: json.encode(body),
    );

    if (result.statusCode == 200) {
      // If the response is successful
      final decodedJson = json.decode(result.body);
      String replyMessage = decodedJson['candidates'][0]['content']['parts'][0]
              ['text']
          .replaceAll('**', '')
          .trim(); // Extract the AI's response text
      return ChatMessage(
          isMe: false, message: replyMessage, timestamp: DateTime.now());
    } else {
      // If there is an error, log the response body
      print("Error: ${result.body}");
      return ChatMessage(
        isMe: false,
        message: "Failed to get a response from the server.",
        timestamp: DateTime.now(),
      );
    }
  }

  @override
  void dispose() {
    messageController.dispose(); // Dispose of the message controller
    super.dispose();
  }
}
