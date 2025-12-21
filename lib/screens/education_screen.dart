import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class FloodEducationScreen extends StatefulWidget {
  const FloodEducationScreen({super.key});

  @override
  State<FloodEducationScreen> createState() => _FloodEducationScreenState();
}

class _FloodEducationScreenState extends State<FloodEducationScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = false;

  List<Map<String, dynamic>> messages = [
    {
      "text": "Halo Lur! Aku Sigi 🤖\nAsisten Siaga Banjir Tegal.\nMau tanya info banjir, posko, atau lapor kejadian?",
      "isUser": false
    }
  ];

  // =========================
  // SEND MESSAGE (FLASK API)
  // =========================
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      messages.add({"text": text, "isUser": true});
      _isLoading = true;
    });

    _controller.clear();
    scrollToBottom();

    // ⚠️ PENTING: GANTI URL SESUAI DEVICE!
    // 1. Kalo pake Emulator Android: Gunakan 'http://10.0.2.2:5000/chat'
    // 2. Kalo pake HP Asli (Colok USB/Wifi):
    //    - Laptop & HP harus satu Wifi.
    //    - Cek IP Laptop (cmd -> ipconfig), misal dapet 192.168.1.15
    //    - Ganti jadi 'http://192.168.1.15:5000/chat'
    
    final url = Uri.parse("http://10.0.2.2:5000/chat"); 

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "message": text,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String botReply = data["response"];

        setState(() {
          messages.add({"text": botReply, "isUser": false});
        });
      } else {
        setState(() {
          messages.add({
            "text": "Server error (${response.statusCode}). Cek terminal Flask.",
            "isUser": false
          });
        });
      }
    } catch (e) {
      setState(() {
        messages.add({
          "text": "Gagal konek ke Sigi. Pastikan server Flask nyala & IP benar.",
          "isUser": false
        });
      });
    } finally {
      setState(() => _isLoading = false);
      scrollToBottom();
    }
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Sigi - Chatbot Banjir", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isUser = msg['isUser'];

                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    constraints: BoxConstraints(
                        maxWidth:
                            MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color:
                          isUser ? const Color(0xFF2563EB) : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft:
                            isUser ? const Radius.circular(16) : Radius.zero,
                        bottomRight:
                            isUser ? Radius.zero : const Radius.circular(16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Text(
                      msg['text'],
                      style: TextStyle(
                        color:
                            isUser ? Colors.white : Colors.black87,
                        fontSize: 15,
                        height: 1.4, // Biar enak dibaca
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                   SizedBox(
                    width: 15, 
                    height: 15, 
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blueAccent)
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "Sigi sedang mengetik...",
                    style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: "Ketik pesan...",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) =>
                        sendMessage(_controller.text),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.blueAccent,
                  radius: 24,
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 22),
                    onPressed: () =>
                        sendMessage(_controller.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}