// custom_header.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Các kiểu chữ dùng chung (có thể tách riêng nếu cần)
const TextStyle headerStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: Colors.black87,
);
const TextStyle subHeaderStyle = TextStyle(
  fontSize: 14,
  color: Colors.black54,
);

/// Dữ liệu cho các mục navigation
class MenuItemData {
  final IconData icon;
  final String title;

  MenuItemData(this.icon, this.title);
}

/// Widget CustomHeader nhận các tham số cần thiết từ file chính
class CustomHeader extends StatefulWidget {
  final List<MenuItemData> menuItems;
  final int selectedIndex;
  final Function(int) onNavItemTap;
  final Map<String, dynamic>? userInfo;
  final String? userRole;
  final VoidCallback onAdminPressed;

  const CustomHeader({
    super.key,
    required this.menuItems,
    required this.selectedIndex,
    required this.onNavItemTap,
    required this.userInfo,
    required this.userRole,
    required this.onAdminPressed,
  });

  @override
  State<CustomHeader> createState() => _CustomHeaderState();
}

class _CustomHeaderState extends State<CustomHeader> {
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return Padding(
      padding:
          const EdgeInsets.only(top: 20.0, right: 60, left: 60, bottom: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.1 * 255).toInt()),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Logo
            Image.asset(
              'assets/images/logo.png',
              width: 40,
              height: 40,
            ),
            // Phần giữa: Search + Nav Items
            Row(
              children: [
                // Thanh tìm kiếm có hiệu ứng AnimatedSwitcher
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SizeTransition(
                        sizeFactor: animation,
                        axis: Axis.horizontal,
                        child: child,
                      ),
                    );
                  },
                  child: _isSearchVisible
                      ? MouseRegion(
                          key: const ValueKey('textfield'),
                          onExit: (_) {
                            setState(() {
                              _isSearchVisible = false;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: GestureDetector(
                              onTap: () {
                                // Bạn có thể thêm xử lý mở dialog tìm kiếm ở đây
                              },
                              child: SizedBox(
                                height: 35,
                                width: 300,
                                child: TextField(
  autofillHints: null,
                                  controller: _searchController,
                                  cursorColor: Color(0xff1c49ff),
                                  decoration: InputDecoration(
                                    hintText: 'Tìm kiếm từ vựng...',
                                    hintStyle: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.grey,
                                    ),
                                    prefixIcon: const Icon(
                                      FontAwesomeIcons.magnifyingGlass,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey[100],
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      : MouseRegion(
                          key: const ValueKey('icon'),
                          onEnter: (_) {
                            setState(() {
                              _isSearchVisible = true;
                            });
                          },
                          child: IconButton(
                            icon: const Icon(
                              FontAwesomeIcons.magnifyingGlass,
                              color: Colors.black54,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _isSearchVisible = true;
                              });
                            },
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                // Hiển thị navigation items
                screenWidth < 800
                    ? PopupMenuButton<int>(
                        color: Colors.white,
                        icon: const Icon(
                          FontAwesomeIcons.bars,
                          color: Colors.black54,
                          size: 20,
                        ),
                        itemBuilder: (context) => List.generate(
                          widget.menuItems.length,
                          (index) => PopupMenuItem<int>(
                            value: index,
                            child: Row(
                              children: [
                                Text(
                                  widget.menuItems[index].title,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: widget.selectedIndex == index
                                        ? Color(0xFF1c49ff)
                                        : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        onSelected: (int index) {
                          widget.onNavItemTap(index);
                        },
                      )
                    : Row(
                        children: List.generate(
                          widget.menuItems.length,
                          (index) => _buildNavItem(
                            widget.menuItems[index].icon,
                            widget.menuItems[index].title,
                            index,
                          ),
                        ),
                      ),
                // Icon chọn ngôn ngữ
                IconButton(
                  icon: const Icon(
                    FontAwesomeIcons.language,
                    color: Colors.black54,
                    size: 20,
                  ),
                  onPressed: () {
                    // Xử lý khi nhấn chọn ngôn ngữ
                  },
                ),
              ],
            ),
            // Hiển thị icon admin nếu userRole là admin
            if (widget.userRole == 'admin')
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: IconButton(
                  icon: const Icon(
                    Icons.admin_panel_settings,
                    color: Colors.black54,
                  ),
                  onPressed: widget.onAdminPressed,
                  tooltip: 'Trang quản trị',
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String title, int index) {
    final bool isSelected = widget.selectedIndex == index;
    Color selectedColor = Color(0xFF1c49ff);

    if (title == 'Hồ sơ') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: InkWell(
          onTap: () {
            widget.onNavItemTap(index);
          },
          borderRadius: BorderRadius.circular(50),
          child: CircleAvatar(
            radius: 16,
            backgroundImage: (widget.userInfo != null &&
                    widget.userInfo!["photoUrl"] != null)
                ? NetworkImage(widget.userInfo!["photoUrl"])
                : null,
            backgroundColor: isSelected
                ? selectedColor.withAlpha((0.1 * 255).toInt())
                : Colors.transparent,
            child: (widget.userInfo == null ||
                    widget.userInfo!["photoUrl"] == null)
                ? const Icon(
                    FontAwesomeIcons.solidUser,
                    size: 16,
                    color: Colors.black54,
                  )
                : null,
          ),
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: InkWell(
          onTap: () {
            widget.onNavItemTap(index);
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: isSelected
                ? BoxDecoration(
                    color: selectedColor.withAlpha((0.1 * 255).toInt()),
                    borderRadius: BorderRadius.circular(8),
                  )
                : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? selectedColor : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }
}
