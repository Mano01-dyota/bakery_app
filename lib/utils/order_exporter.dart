import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/order.dart';
import '../models/settings.dart';

class OrderExporter {
  static Future<void> exportOrdersToCsv(List<AppOrder> orders, BakerySettings settings) async {
    List<List<dynamic>> rows = [];

    // Header info (single element rows will bleed across in Excel, simulating merged cells)
    rows.add(["ORDERS REPORT"]);
    rows.add([settings.bakeryName.toUpperCase()]);
    String addressStr = settings.address.isEmpty ? 'BAKERY HEADQUARTERS' : settings.address.toUpperCase();
    String phoneStr = settings.phoneNumber.isEmpty ? "+91 XXXXXXXXXX" : settings.phoneNumber;
    rows.add(["$addressStr PH: $phoneStr"]);
    rows.add([]);

    // Add headers
    rows.add([
      "Order No",
      "Customer Name",
      "Customer Phone",
      "Product Name",
      "Quantity",
      "Unit",
      "Amount",
      "Payment Method",
      "Order Date",
      "Delivery Date",
      "Order Status",
      "Payment Status",
    ]);

    final dateFormatter = DateFormat('yyyy-MM-dd HH:mm');

    // Add data
    int orderNo = 1;
    for (var order in orders) {
      rows.add([
        orderNo++,
        order.customerName,
        order.customerPhone,
        order.productName,
        order.quantity,
        order.unit,
        order.amount,
        order.paymentMethod,
        dateFormatter.format(order.orderDate),
        dateFormatter.format(order.deliveryDate),
        order.orderStatus,
        order.paymentStatus,
      ]);
    }

    String csvData = rows.map((row) => row.map((item) => '"${item.toString().replaceAll('"', '""')}"').join(',')).join('\n');

    final directory = await getTemporaryDirectory();
    final path = "${directory.path}/orders_export_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv";
    final file = File(path);
    await file.writeAsString(csvData);

    await Share.shareXFiles([XFile(path)], text: 'Bakery Orders Export');
  }
}
