import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_project/Admin/tab_admin/models/TransactionModel.dart';
import 'package:my_project/Desktop/tab_screen/Payment/PaymentScreen.dart';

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
  
  // Mẫu dữ liệu giao dịch
  final List<Transaction> _transactions = [
    Transaction(
      id: 'TRX001',
      amount: 1500000,
      status: 'Completed',
      date: DateTime.now(),
      user: 'John Doe',
      type: 'Payment',
    ),
    Transaction(
      id: 'TRX002',
      amount: 2000000,
      status: 'Pending',
      date: DateTime.now().subtract(const Duration(hours: 2)),
      user: 'Jane Smith',
      type: 'Transfer',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Management'),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildFilters(),
          _buildTransactionTable(),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by ID or User',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              DropdownButton<String>(
                value: _selectedStatus,
                items: ['All', 'Completed', 'Pending', 'Failed']
                    .map((status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_startDate == null
                      ? 'Start Date'
                      : _dateFormat.format(_startDate!)),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() {
                        _startDate = date;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_endDate == null
                      ? 'End Date'
                      : _dateFormat.format(_endDate!)),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() {
                        _endDate = date;
                      });
                    }
                  },
                ),
              ),

              // Test Payment
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('Test Payment'),
                  onPressed: () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => const PaymentScreen())
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTable() {
    return Expanded(
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DataTable(
                columns: const [
                  DataColumn(label: Text('ID')),
                  DataColumn(label: Text('User')),
                  DataColumn(label: Text('Amount')),
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: _transactions.map((transaction) {
                  return DataRow(
                    cells: [
                      DataCell(Text(transaction.id)),
                      DataCell(Text(transaction.user)),
                      DataCell(Text(
                        NumberFormat.currency(locale: 'vi_VN', symbol: '₫')
                            .format(transaction.amount),
                      )),
                      DataCell(Text(transaction.type)),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(transaction.status),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            transaction.status,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      DataCell(Text(_dateFormat.format(transaction.date))),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.visibility),
                              onPressed: () => _showTransactionDetails(transaction),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _editTransaction(transaction),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ],
          ),
        ),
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

  void _showTransactionDetails(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Transaction ${transaction.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow('User', transaction.user),
            _detailRow('Amount', NumberFormat.currency(
              locale: 'vi_VN',
              symbol: '₫',
            ).format(transaction.amount)),
            _detailRow('Type', transaction.type),
            _detailRow('Status', transaction.status),
            _detailRow('Date', _dateFormat.format(transaction.date)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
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
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(value),
        ],
      ),
    );
  }

  void _editTransaction(Transaction transaction) {
    // Implement edit functionality
  }
}