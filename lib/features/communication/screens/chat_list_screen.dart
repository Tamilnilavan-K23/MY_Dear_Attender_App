import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_routes.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  // Mock chat conversations for hackathon demo
  final List<Map<String, dynamic>> _conversations = [
    {
      'id': 'chat_001',
      'attenderName': 'Priya Sharma',
      'attenderImage': 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150',
      'lastMessage': 'I\'ll be there in 15 minutes. Please wait at the main entrance.',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
      'unreadCount': 2,
      'isOnline': true,
      'service': 'Attender Service',
      'bookingId': 'BK001',
    },
    {
      'id': 'chat_002',
      'attenderName': 'Support Team',
      'attenderImage': null,
      'lastMessage': 'Thank you for your feedback. We\'ll improve our services.',
      'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
      'unreadCount': 0,
      'isOnline': true,
      'service': 'Customer Support',
      'bookingId': null,
    },
    {
      'id': 'chat_003',
      'attenderName': 'Meera Nair',
      'attenderImage': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
      'lastMessage': 'What hairstyle would you prefer for tomorrow?',
      'timestamp': DateTime.now().subtract(const Duration(hours: 4)),
      'unreadCount': 1,
      'isOnline': false,
      'service': 'Home Hairstyling',
      'bookingId': 'BK002',
    },
    {
      'id': 'chat_004',
      'attenderName': 'Rajesh Kumar',
      'attenderImage': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      'lastMessage': 'Thank you for the excellent rating! It was my pleasure to help.',
      'timestamp': DateTime.now().subtract(const Duration(days: 1)),
      'unreadCount': 0,
      'isOnline': false,
      'service': 'Attender Service',
      'bookingId': 'BK003',
    },
    {
      'id': 'chat_005',
      'attenderName': 'Lakshmi Devi',
      'attenderImage': 'https://images.unsplash.com/photo-1489424731084-a5d8b219a5bb?w=150',
      'lastMessage': 'Your clothes are ready for pickup. Please let me know when you\'re available.',
      'timestamp': DateTime.now().subtract(const Duration(days: 2)),
      'unreadCount': 0,
      'isOnline': false,
      'service': 'Laundry Service',
      'bookingId': 'BK004',
    },
    {
      'id': 'chat_006',
      'attenderName': 'Anita Reddy',
      'attenderImage': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
      'lastMessage': 'The kids had a wonderful time! They\'re asking when I\'ll visit again 😊',
      'timestamp': DateTime.now().subtract(const Duration(days: 3)),
      'unreadCount': 0,
      'isOnline': true,
      'service': 'Babysitting',
      'bookingId': 'BK005',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Messages',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Implement search functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Search functionality coming soon!')),
              );
            },
            icon: Icon(Icons.search, color: AppColors.textPrimary),
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick Actions
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildQuickActionCard(
                    icon: Icons.support_agent,
                    title: 'Support',
                    subtitle: 'Get help',
                    color: AppColors.primary,
                    onTap: () {
                      // Navigate to support chat
                      _openChat(_conversations.firstWhere((chat) => chat['attenderName'] == 'Support Team'));
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionCard(
                    icon: Icons.emergency,
                    title: 'SOS',
                    subtitle: 'Emergency',
                    color: Colors.red,
                    onTap: () {
                      _showSOSDialog();
                    },
                  ),
                ),
              ],
            ),
          ),

          // Chat List
          Expanded(
            child: _conversations.isEmpty ? _buildEmptyState() : _buildChatList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Start new conversation
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('New conversation feature coming soon!')),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_comment, color: Colors.white),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: AppColors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            'No conversations yet',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start booking services to chat with attenders',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChatList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _conversations.length,
      itemBuilder: (context, index) {
        final conversation = _conversations[index];
        return _buildChatTile(conversation);
      },
    );
  }

  Widget _buildChatTile(Map<String, dynamic> conversation) {
    final isUnread = conversation['unreadCount'] > 0;
    final timeAgo = _getTimeAgo(conversation['timestamp']);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: AppColors.greyLight,
              backgroundImage: conversation['attenderImage'] != null 
                ? NetworkImage(conversation['attenderImage']) 
                : null,
              child: conversation['attenderImage'] == null
                ? Icon(
                    conversation['attenderName'] == 'Support Team' 
                      ? Icons.support_agent 
                      : Icons.person,
                    color: AppColors.grey,
                  )
                : null,
            ),
            if (conversation['isOnline'])
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                conversation['attenderName'],
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: isUnread ? FontWeight.w600 : FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              timeAgo,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: isUnread ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isUnread ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              conversation['service'],
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    conversation['lastMessage'],
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: isUnread ? AppColors.textPrimary : AppColors.textSecondary,
                      fontWeight: isUnread ? FontWeight.w500 : FontWeight.normal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isUnread)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      conversation['unreadCount'].toString(),
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        onTap: () => _openChat(conversation),
      ),
    );
  }

  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else {
      return DateFormat('MMM dd').format(timestamp);
    }
  }

  void _openChat(Map<String, dynamic> conversation) {
    // Navigate to individual chat screen
    Navigator.pushNamed(
      context,
      '/chat', // You'll need to add this route
      arguments: conversation,
    );
  }

  void _showSOSDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.emergency, color: Colors.red),
            const SizedBox(width: 8),
            Text(
              'Emergency SOS',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          'This will immediately notify our support team and emergency contacts. Use only in case of real emergency.',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Emergency alert sent! Support team notified.'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(
              'Send SOS',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
