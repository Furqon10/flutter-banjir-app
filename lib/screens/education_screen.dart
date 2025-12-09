import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart'; 

class FloodEducationScreen extends StatefulWidget {
  const FloodEducationScreen({super.key});

  @override
  State<FloodEducationScreen> createState() => _FloodEducationScreenState();
}

class _FloodEducationScreenState extends State<FloodEducationScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // 👇 AMBIL KEY DARI .ENV (Pastikan file .env ada & isinya benar)
  String get apiKey => dotenv.env['GROQ_API_KEY'] ?? "";

  // 🚨 PERBAIKAN: Menggunakan Model Terbaru (Llama 3.1)
  // Model lama 'llama3-8b-8192' sudah dimatikan Groq.
  final String modelId = "llama-3.1-8b-instant"; 

  bool _isLoading = false;

  List<Map<String, dynamic>> messages = [
    {
      "text": "Halo! Saya Flood AI (Powered by Groq). \nTanya saya apa saja tentang mitigasi banjir!",
      "isUser": false
    }
  ];

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Cek apakah API Key terbaca
    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error: Key tidak ditemukan. Cek .env atau main.dart"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      messages.add({"text": text, "isUser": true});
      _isLoading = true;
    });

    _controller.clear();
    scrollToBottom();

    final url = Uri.parse("https://api.groq.com/openai/v1/chat/completions");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $apiKey", // Key dari .env
        },
        body: jsonEncode({
          "model": modelId, // Pakai ID model baru
          "messages": [
            {
              "role": "system",
              "content": "Kamu adalah asisten ahli banjir yang membantu masyarakat Indonesia. Jawab dengan singkat, jelas, dan dalam Bahasa Indonesia."
            },
            {
              "role": "user",
              "content": text
            }
          ],
          "temperature": 0.7,
        }),
      );

      // Debugging: Print respon ke terminal biar kelihatan kalau ada error lain
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String botReply = data["choices"][0]["message"]["content"];

        setState(() {
          messages.add({"text": botReply, "isUser": false});
        });
      } else {
        final errorData = jsonDecode(response.body);
        String errorMsg = errorData['error']['message'] ?? "Terjadi kesalahan";
        
        setState(() {
          messages.add({
            "text": "Gagal terhubung: $errorMsg (Code: ${response.statusCode})",
            "isUser": false
          });
        });
      }
    } catch (e) {
      setState(() {
        messages.add({
          "text": "Error koneksi: Pastikan internet aktif. ($e)",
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
        title: const Text("Flood AI Chat"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        elevation: 0,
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
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFF2563EB) : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                        bottomRight: isUser ? Radius.zero : const Radius.circular(16),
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
                        color: isUser ? Colors.white : Colors.black87,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("Sedang mengetik...", style: TextStyle(color: Colors.grey)),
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
                      hintText: "Tanya tentang banjir...",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => sendMessage(_controller.text),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.blueAccent,
                  radius: 24,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: () => sendMessage(_controller.text),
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