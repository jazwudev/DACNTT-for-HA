import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zap/Api/AdminService.dart';

class NotificationMobileWidget extends StatefulWidget {
  final String userId;
  const NotificationMobileWidget({
    super.key,
    required this.userId,
  });

  @override
  NotificationMobileWidgetState createState() => NotificationMobileWidgetState();
}

class NotificationMobileWidgetState extends State<NotificationMobileWidget> {
  List<dynamic> _notifications = [];
  bool _isLoading = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _getNotifications();
  }

  Future<void> _getNotifications() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final notifications = await AdminService.getNotificationsByUserId(widget.userId);
      setState(() {
        _notifications = notifications;
      });

      if (notifications.isEmpty) {
        _showFeedback('Không có thông báo mới', isError: false);
      }
    } catch (error) {
      setState(() {
        _hasError = true;
      });
      _showFeedback('Lỗi: $error', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showFeedback(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 14),
        ),
        backgroundColor: isError ? Colors.red[400] : Colors.blue[400],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildNotificationItem(dynamic notification) {
    final formattedTime = DateFormat('dd/MM/yyyy HH:mm').format(
      DateTime.fromMillisecondsSinceEpoch(notification['timestamp']),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(169, 169, 169, 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {

          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        notification['title'] ?? 'Không có tiêu đề',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  formattedTime,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  notification['body'] ?? 'Không có nội dung',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleRefresh() async {
    await _getNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: Colors.white,
            title: const Text(
              'Thông Báo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.black),
                onPressed: _getNotifications,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: _isLoading
                ? Container(
                    height: 100,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1c49ff)),
                    ),
                  )
                : _hasError
                    ? Container(
                        height: 200,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 16),
                            Text(
                              'Chưa có Thông báo nào!',
                              style: TextStyle(
                                fontSize: 16,
                                color: const Color.fromARGB(255, 53, 129, 229),
                              ),
                            ),
                          ],
                        ),
                      )
                    : _notifications.isEmpty
                        ? Container(
                            height: 200,
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.notifications_none,
                                  size: 48,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Không có thông báo mới',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: _notifications
                                .map((notification) =>
                                    _buildNotificationItem(notification))
                                .toList(),
                          ),
          ),
        ],
      ),
    );
  }
}
