// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zap/Admin/tab_admin/models/TransactionModel.dart';
import 'package:zap/Api/PaymentService.dart';

class TransactionTab extends StatefulWidget {
  const TransactionTab({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _TransactionTabState createState() => _TransactionTabState();
}

class _TransactionTabState extends State<TransactionTab> {
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy HH:mm');
  String _selectedStatus = 'All';
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _searchController = TextEditingController();
  List<Transaction> _transactions = [];
  bool isLoading = false;
  final PaymentService _paymentService = PaymentService();

  @override
  void initState() {
    super.initState();
    _fetchTransactions();
  }

  Future<void> _fetchTransactions() async {
    setState(() => isLoading = true);
    try {
      List<Map<String, dynamic>> results = [];
      switch (_selectedStatus.toLowerCase()) {
        case 'all':
          final completed = await _paymentService.getCompletedTransactions();
          final pending = await _paymentService.getPendingTransactions();
          results = [...completed, ...pending];
          break;
        case 'completed':
          results = await _paymentService.getCompletedTransactions();
          break;
        case 'pending':
          results = await _paymentService.getPendingTransactions();
          break;
        case 'failed':
          results = [];
          break;
      }

      setState(() {
        _transactions = results.map((json) {
          DateTime date = json['completedAt'] != null
              ? DateTime.fromMillisecondsSinceEpoch(json['completedAt'])
              : json['createdAt'] != null
                  ? DateTime.fromMillisecondsSinceEpoch(json['createdAt'])
                  : DateTime.now();

          String status = json['status']?.toString() ?? '';
          if (status.isNotEmpty) {
            status = status[0].toUpperCase() + status.substring(1);
          }

          return Transaction(
            id: json['id'] ?? '',
            amount: json['amount'] ?? 0,
            status: status,
            date: date,
            user: json['userId'] ?? '',
            type: json['type'] ?? '',
          );
        }).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi tải giao dịch: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.medium(
            title: Text('Transaction Management'),
            centerTitle: true,
            floating: true,
            snap: true,
            stretch: true,
          ),

          SliverToBoxAdapter(
            child: Card(
              margin: const EdgeInsets.all(16),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color:
                      theme.colorScheme.outline.withAlpha((0.2 * 255).toInt()),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: SearchBar(
                            controller: _searchController,
                            hintText: 'Search by ID or User',
                            leading: const Icon(Icons.search),
                            padding: const MaterialStatePropertyAll(
                              EdgeInsets.symmetric(horizontal: 16),
                            ),
                            onChanged: (value) {
                              // Implement search functionality
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'All', label: Text('All')),
                              ButtonSegment(
                                  value: 'Completed', label: Text('✓')),
                              ButtonSegment(value: 'Pending', label: Text('⏳')),
                            ],
                            selected: {_selectedStatus},
                            onSelectionChanged: (Set<String> selection) {
                              setState(() => _selectedStatus = selection.first);
                              _fetchTransactions();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Date Range Filters
                    Row(
                      children: [
                        Expanded(
                          child: _buildDateButton(
                            label: _startDate == null
                                ? 'Start Date'
                                : _dateFormat.format(_startDate!),
                            icon: Icons.calendar_today,
                            onPressed: () => _selectDate(true),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDateButton(
                            label: _endDate == null
                                ? 'End Date'
                                : _dateFormat.format(_endDate!),
                            icon: Icons.calendar_today,
                            onPressed: () => _selectDate(false),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Transactions Table
          if (isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_transactions.isEmpty)
            const SliverFillRemaining(
              child: Center(child: Text('No transactions found')),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final transaction = _transactions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Row(
                          children: [
                            Text(
                              transaction.id,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(width: 8),
                            _buildStatusChip(transaction.status),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('User: ${transaction.user}'),
                            Text(
                              'Amount: ${NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(transaction.amount)}',
                            ),
                            Text(
                                'Date: ${_dateFormat.format(transaction.date)}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.visibility_outlined),
                              onPressed: () =>
                                  _showTransactionDetails(transaction),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _editTransaction(transaction),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: _transactions.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _fetchTransactions,
        label: const Text('Refresh'),
        icon: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildDateButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _selectDate(bool isStartDate) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        if (isStartDate) {
          _startDate = date;
        } else {
          _endDate = date;
        }
      });
    }
  }

  void _showTransactionDetails(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Transaction ${transaction.id}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('User', transaction.user),
              _detailRow(
                'Amount',
                NumberFormat.currency(locale: 'vi_VN', symbol: '₫')
                    .format(transaction.amount),
              ),
              _detailRow('Type', transaction.type),
              _detailRow('Status', transaction.status),
              _detailRow('Date', _dateFormat.format(transaction.date)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _editTransaction(Transaction transaction) {
    // Implement edit functionality
  }
}
