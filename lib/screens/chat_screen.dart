import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../controllers/chat_controller.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChatController controller = Get.put(ChatController());

    return Scaffold(
      appBar: AppBar(
        // elevation: 1,
        backgroundColor: Colors.green.shade100,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/everton_chatbot_logo.png',
                width: 40,
                height: 40,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Everton',
              style: GoogleFonts.poppins(
                color: Colors.green.shade900,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      backgroundColor: Colors.green.shade50,
      body: Container(
        color: Colors.green.shade50,
        child: Column(
          children: [
            Expanded(
              child: Obx(
                () {
                  if (controller.chatList.isEmpty &&
                      controller.chatStatus.value != ChatStatus.loading) {
                    return Center(
                      child: Text(
                        'Chat with Everton about your waste management queries.',
                        style: TextStyle(
                          color: Colors.green.shade900,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  } else {
                    return ListView.builder(
                      reverse: true,
                      itemCount: controller.chatList.length +
                          (controller.chatStatus.value == ChatStatus.loading
                              ? 1
                              : 0),
                      itemBuilder: (context, index) {
                        if (controller.chatStatus.value == ChatStatus.loading &&
                            index == 0) {
                          // Show the loading animation on the left side
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  top: 5.0, right: 20.0, left: 10.0),
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.75,
                                ),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      spreadRadius: 2,
                                      blurRadius: 5,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                      color: Colors.green.shade900,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Everton is typing...',
                                      style: GoogleFonts.poppins(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }

                        final messageIndex = index -
                            (controller.chatStatus.value == ChatStatus.loading
                                ? 1
                                : 0);
                        final message = controller.chatList[messageIndex];
                        final isNewDay =
                            messageIndex == controller.chatList.length - 1 ||
                                message.timestamp.day !=
                                    controller.chatList[messageIndex + 1]
                                        .timestamp.day;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isNewDay)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8.0),
                                child: Center(
                                  child: Text(
                                    DateFormat('EEEE, MMM d')
                                        .format(message.timestamp),
                                    style: const TextStyle(
                                      color: Color.fromARGB(255, 7, 52, 2),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            Align(
                              alignment: message.isMe
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.75,
                                ),
                                padding: const EdgeInsets.all(10),
                                margin: EdgeInsets.symmetric(
                                  vertical: 5,
                                  horizontal: message.isMe ? 20 : 10,
                                ),
                                decoration: BoxDecoration(
                                  color: message.isMe
                                      ? Colors.green.shade200
                                      : Colors.white,
                                  borderRadius: BorderRadius.only(
                                    topLeft:
                                        Radius.circular(message.isMe ? 10 : 0),
                                    topRight:
                                        Radius.circular(message.isMe ? 0 : 10),
                                    bottomLeft: const Radius.circular(10),
                                    bottomRight: const Radius.circular(10),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color.fromARGB(255, 1, 52, 3)
                                          .withOpacity(0.2),
                                      spreadRadius: 2,
                                      blurRadius: 5,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      message.message,
                                      style: GoogleFonts.poppins(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      DateFormat('hh:mm a')
                                          .format(message.timestamp),
                                      style: const TextStyle(
                                          color: Color.fromARGB(255, 3, 68, 18),
                                          fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  }
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 25.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            spreadRadius: 1,
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: controller.messageController,
                        decoration: const InputDecoration(
                          hintText: 'Type a message',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Obx(() => Container(
                        decoration: BoxDecoration(
                          color: controller.isSendButtonEnabled.value
                              ? Colors.green // Enabled state color
                              : Colors.grey
                                  .withOpacity(0.5), // Disabled state color
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(
                                  0.3), // Softer shadow for both states
                              spreadRadius: 1,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white),
                          onPressed: controller.isSendButtonEnabled.value
                              ? () {
                                  controller.onSendMessage();
                                }
                              : null, // Disabled when no text is entered
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
