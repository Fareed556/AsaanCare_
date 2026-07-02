import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../models/chat_message.dart';
import '../../models/appointment.dart';
import '../../models/doctor.dart';
import '../../repositories/chat_repository.dart';
import '../../repositories/local_chat_repository.dart';
import '../../theme/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/doctor_avatar.dart';
import 'pre_call_screen.dart';

class ChatScreen extends StatefulWidget {
  ChatScreen({
    super.key,
    required this.doctor,
    ChatRepository? repository,
  }) : repository = repository ?? LocalChatRepository();

  final Doctor doctor;
  final ChatRepository repository;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _listKey = GlobalKey<AnimatedListState>();
  final List<ChatMessage> _messages = [];
  bool _loading = true;
  bool _doctorTyping = false;
  Timer? _typingTimer;
  Timer? _replyTimer;

  LocalChatRepository? get _localRepo =>
      widget.repository is LocalChatRepository
          ? widget.repository as LocalChatRepository
          : null;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    _replyTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    final messages = await widget.repository.getMessages(widget.doctor.id);
    if (!mounted) return;
    setState(() {
      _messages
        ..clear()
        ..addAll(messages);
      _loading = false;
    });
    _scrollToBottom(animated: false);
  }

  void _insertMessage(ChatMessage message) {
    final index = _messages.length;
    _messages.add(message);
    _listKey.currentState?.insertItem(
      index,
      duration: const Duration(milliseconds: 300),
    );
    _scrollToBottom();
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      if (animated) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();
    final message = ChatMessage(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'patient',
      text: text,
      timestamp: DateTime.now(),
      isFromDoctor: false,
      status: ChatMessageStatus.sent,
    );

    await widget.repository.sendMessage(widget.doctor.id, message);
    if (!mounted) return;
    _insertMessage(message);

    _typingTimer?.cancel();
    _replyTimer?.cancel();
    setState(() => _doctorTyping = true);
    _scrollToBottom();

    _replyTimer = Timer(const Duration(seconds: 2), () async {
      if (!mounted) return;
      setState(() => _doctorTyping = false);
      final reply = await _localRepo?.addDoctorReply(
            doctorId: widget.doctor.id,
            text:
                'Thanks for your message, I\'ll review and respond shortly.',
          ) ??
          ChatMessage(
            id: 'doc-${DateTime.now().millisecondsSinceEpoch}',
            senderId: 'doctor',
            text:
                'Thanks for your message, I\'ll review and respond shortly.',
            timestamp: DateTime.now(),
            isFromDoctor: true,
            status: ChatMessageStatus.delivered,
          );
      if (!mounted) return;
      _insertMessage(reply);
    });
  }

  void _openPreCall({required bool video}) {
    final appointment = Appointment(
      id: 'chat-${widget.doctor.id}',
      doctorId: widget.doctor.id,
      scheduledDateTime: DateTime.now(),
      consultationType: video
          ? AppointmentConsultationType.video
          : AppointmentConsultationType.audio,
      status: AppointmentStatus.confirmed,
      hospitalName: widget.doctor.hospitalName,
      doctor: widget.doctor,
    );
    final session = ConsultationSessionArgs(
      appointment: appointment,
      isVideo: video,
    );
    Navigator.push(
      context,
      PageTransitions.smooth(
        PreCallScreen(session: session),
        const RouteSettings(name: AppRoutes.preCall),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.dark,
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            DoctorAvatar(imageUrl: doctor.imageUrl, size: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.name,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dark,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Online • Typically replies in 5 min',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _openPreCall(video: false),
            icon: const Icon(Iconsax.call, color: AppColors.dark),
          ),
          IconButton(
            onPressed: () => _openPreCall(video: true),
            icon: const Icon(Iconsax.video, color: AppColors.dark),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? AppLoading.fullScreen()
                : Column(
                    children: [
                      Expanded(
                        child: AnimatedList(
                          key: _listKey,
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          initialItemCount: _messages.length,
                          itemBuilder: _buildAnimatedMessage,
                        ),
                      ),
                      if (_doctorTyping)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: _TypingIndicator(doctorName: doctor.name),
                        ),
                    ],
                  ),
          ),
          Container(
            color: AppColors.white,
            padding: EdgeInsets.fromLTRB(
              12,
              10,
              12,
              10 + MediaQuery.of(context).padding.bottom,
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Attachments coming soon',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Iconsax.paperclip, color: AppColors.grey),
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.grey,
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Iconsax.send_1, color: AppColors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedMessage(
    BuildContext context,
    int index,
    Animation<double> animation,
  ) {
    return SizeTransition(
      sizeFactor: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: FadeTransition(
        opacity: animation,
        child: _MessageBubble(message: _messages[index]),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = !message.isFromDoctor;
    final t = message.timestamp;
    final hour = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
    final period = t.hour >= 12 ? 'PM' : 'AM';
    final minute = t.minute.toString().padLeft(2, '0');
    final time = '$hour:$minute $period';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.72,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isUser ? AppColors.primary : const Color(0xFFF0F2F5),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
            ),
            child: Text(
              message.text,
              style: GoogleFonts.poppins(
                fontSize: 14,
                height: 1.4,
                color: isUser ? AppColors.white : AppColors.dark,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                time,
                style: GoogleFonts.poppins(fontSize: 10, color: AppColors.grey),
              ),
              if (isUser) ...[
                const SizedBox(width: 4),
                Icon(
                  message.status == ChatMessageStatus.read
                      ? Iconsax.tick_circle5
                      : Iconsax.tick_circle,
                  size: 14,
                  color: message.status == ChatMessageStatus.read
                      ? AppColors.primary
                      : AppColors.grey,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator({required this.doctorName});

  final String doctorName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F2F5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '$doctorName is typing...',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontStyle: FontStyle.italic,
              color: AppColors.grey,
            ),
          ),
        ),
      ),
    );
  }
}
