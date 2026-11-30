import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../models/order.dart';
import '../providers/settings_provider.dart';
import '../utils/order_exporter.dart';
import '../widgets/premium_page_background.dart';

class OrdersReportPreviewScreen extends StatelessWidget {
  final List<AppOrder> orders;

  const OrdersReportPreviewScreen({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context).settings;
    final dateFormatter = DateFormat('yyyy-MM-dd HH:mm');

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.download_rounded),
        label: const Text('Export Report'),
        onPressed: () async {
          await OrderExporter.exportOrdersToCsv(orders, settings);
        },
      ),
      body: PremiumPageBackground(
        title: 'Orders Preview',
        subtitle: '',
        heroImage: 'assets/images/sales_hero.png',
        gradient: AppGradients.premiumGold,
        floatingIcons: const [Icons.receipt_long, Icons.table_chart, Icons.analytics],
        slivers: [
          SliverFillRemaining(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16.0),
                  width: double.infinity,
                  color: Colors.white.withValues(alpha: 0.9),
                  child: Column(
                    children: [
                      const Text('ORDERS REPORT', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 8),
                      Text(settings.bakeryName.toUpperCase(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                      Text(settings.address.isEmpty ? 'BAKERY HEADQUARTERS' : settings.address.toUpperCase(), style: const TextStyle(fontSize: 14, color: Colors.black87)),
                      Text('PH: ${settings.phoneNumber.isEmpty ? "+91 XXXXXXXXXX" : settings.phoneNumber}', style: const TextStyle(fontSize: 14, color: Colors.black87)),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(AppColors.primaryAccent.withValues(alpha: 0.1)),
                        columns: const [
                          DataColumn(label: Text('Order No', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Customer Name', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Customer Phone', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Product Name', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Quantity', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Unit', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Order Date', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Delivery Date', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Order Status', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Payment Status', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: List.generate(orders.length, (index) {
                          final order = orders[index];
                          return DataRow(
                            cells: [
                              DataCell(Text('${index + 1}')),
                              DataCell(Text(order.customerName)),
                              DataCell(Text(order.customerPhone)),
                              DataCell(Text(order.productName)),
                              DataCell(Text(order.quantity.toString())),
                              DataCell(Text(order.unit)),
                              DataCell(Text(order.amount.toString())),
                              DataCell(Text(order.paymentMethod)),
                              DataCell(Text(dateFormatter.format(order.orderDate))),
                              DataCell(Text(dateFormatter.format(order.deliveryDate))),
                              DataCell(Text(order.orderStatus)),
                              DataCell(Text(order.paymentStatus)),
                            ],
                          );
                        }),
                      ),
                    ),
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
