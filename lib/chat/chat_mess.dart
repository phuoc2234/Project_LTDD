import 'package:flutter/material.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final Map<String, List<String>> chatMessages = {
    'Tuan Tran': [
      "It's a beautiful place.",
      "I really enjoyed the scenery.",
      "Let's plan another trip!",
    ],
    'Emmy': [
      "We can start at 8am.",
      "Don't forget to bring your camera.",
      "It's going to be a great day!",
    ],
    'Khai Ho': [
      "See you tomorrow.",
      "What time should we meet?",
      "Can't wait to catch up!",
    ],
  };

  String? selectedChatName;
  List<String>? selectedChatMessages;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: selectedChatName == null ? _buildChatList() : _buildChatInterface(),
    );
  }

  Widget _buildChatList() {
    return ListView(
      children: [
        _buildHeader(),
        const SizedBox(height: 10),
        _buildSearchField(),
        const SizedBox(height: 10),
        _buildChatItem(
          'Tuan Tran',
          "It's a beautiful place",
          '10:30 AM',
          'assets/images/tuan.png',
        ),
        const Divider(),
        _buildChatItem(
          'Emmy',
          'We can start at 8am',
          '10:30 AM',
          'assets/images/emmy.png',
          unreadMessages: 2,
        ),
        const Divider(),
        _buildChatItem(
          'Khai Ho',
          'See you tomorrow',
          '11:30 AM',
          'assets/images/khaiho.png',
        ),
        const Divider(),
      ],
    );
  }

  Widget _buildChatInterface() {
    return Column(
      children: [
        AppBar(
          title: Text(selectedChatName ?? ''),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              setState(() {
                selectedChatName = null;
                selectedChatMessages = null;
              });
            },
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: selectedChatMessages!.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(selectedChatMessages![index]),
              );
            },
          ),
        ),
        _buildMessageInput(),
      ],
    );
  }

  Widget _buildMessageInput() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildBackgroundImage('assets/images/Mask Group.png', 200),
        const Positioned(
          top: 20,
          left: 16,
          child: Text(
            'Chats',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Positioned(
          top: 20,
          right: 16,
          child: _buildWeatherInfo(),
        ),
      ],
    );
  }

  Widget _buildBackgroundImage(String imageUrl, double height) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildWeatherInfo() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'Da Nang',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        SizedBox(height: 5),
        Row(
          children: [
            Icon(Icons.cloud, color: Colors.white, size: 20),
            SizedBox(width: 5),
            Text('26C', style: TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          hintText: 'Search Chat <3',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  Widget _buildChatItem(
    String name,
    String message,
    String time,
    String avatarUrl, {
    int unreadMessages = 0,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: AssetImage(avatarUrl),
        radius: 25,
      ),
      title: Text(
        name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(message),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            time,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          if (unreadMessages > 0)
            Container(
              margin: const EdgeInsets.only(top: 5),
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$unreadMessages',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
        ],
      ),
      onTap: () {
        setState(() {
          selectedChatName = name;
          selectedChatMessages = chatMessages[name];
        });
      },
    );
  }
}
