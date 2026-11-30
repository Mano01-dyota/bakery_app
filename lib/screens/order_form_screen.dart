import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../providers/sales_provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/recipe_provider.dart';
import 'package:intl/intl.dart';

class OrderFormScreen extends StatefulWidget {
  final AppOrder? existingOrder;
  const OrderFormScreen({super.key, this.existingOrder});

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String customerName = '';
  String customerPhone = '';
  String productName = '';
  double quantity = 1;
  String unit = 'pieces';
  double amount = 0;
  String paymentMethod = 'Cash';
  String orderStatus = 'Pending';
  String paymentStatus = 'Pending';
  DateTime deliveryDate = DateTime.now().add(const Duration(days: 1));
  String pickupType = 'Self';
  String? deliveryPersonName;
  double deliveryCharge = 0.0;
  
  final TextEditingController _qtyController = TextEditingController(text: '1');
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _deliveryPersonController = TextEditingController();
  final TextEditingController _deliveryChargeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.existingOrder != null) {
      final o = widget.existingOrder!;
      customerName = o.customerName;
      customerPhone = o.customerPhone;
      productName = o.productName;
      quantity = o.quantity;
      unit = o.unit;
      amount = o.amount;
      paymentMethod = o.paymentMethod;
      orderStatus = o.orderStatus;
      paymentStatus = o.paymentStatus;
      deliveryDate = o.deliveryDate;
      pickupType = o.pickupType;
      deliveryPersonName = o.deliveryPersonName;
      deliveryCharge = o.deliveryCharge;
      _qtyController.text = quantity.toString();
      _amountController.text = amount.toString();
      _deliveryPersonController.text = deliveryPersonName ?? '';
      _deliveryChargeController.text = deliveryCharge > 0 ? deliveryCharge.toString() : '';
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _amountController.dispose();
    _deliveryPersonController.dispose();
    _deliveryChargeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingOrder == null ? 'New Order' : 'Edit Order'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                _formKey.currentState!.save();
                
                final order = AppOrder(
                  id: widget.existingOrder?.id ?? '',
                  customerName: customerName,
                  customerPhone: customerPhone,
                  productName: productName,
                  quantity: quantity,
                  unit: unit,
                  amount: amount,
                  paymentMethod: paymentMethod,
                  orderDate: widget.existingOrder?.orderDate ?? DateTime.now(),
                  deliveryDate: deliveryDate,
                  orderStatus: orderStatus,
                  paymentStatus: paymentStatus,
                  pickupType: pickupType,
                  deliveryPersonName: pickupType == 'Delivery' ? deliveryPersonName : null,
                  deliveryCharge: pickupType == 'Delivery' ? deliveryCharge : 0.0,
                );
                
                if (widget.existingOrder != null) {
                  context.read<SalesProvider>().updateOrder(
                    order,
                    inventory: context.read<InventoryProvider>(),
                    recipe: context.read<RecipeProvider>(),
                  );
                } else {
                  context.read<SalesProvider>().addOrder(order);
                }
                Navigator.pop(context);
              }
            },
          )
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              initialValue: customerName,
              decoration: const InputDecoration(labelText: 'Customer Name'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
              onSaved: (v) => customerName = v!,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: customerPhone,
              decoration: const InputDecoration(labelText: 'Customer Phone'),
              keyboardType: TextInputType.phone,
              onSaved: (v) => customerPhone = v ?? '',
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: productName,
              decoration: const InputDecoration(labelText: 'Product Name'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
              onSaved: (v) => productName = v!,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _qtyController,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onSaved: (v) => quantity = double.tryParse(v ?? '1') ?? 1.0,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: ['g', 'kg', 'ml', 'L', 'pieces', 'boxes']
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) => setState(() => unit = v!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(labelText: 'Amount (₹)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                    onSaved: (v) => amount = double.tryParse(v!) ?? 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: paymentMethod,
                    decoration: const InputDecoration(labelText: 'Payment Method'),
                    items: ['Cash', 'UPI']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => paymentMethod = v!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: pickupType,
                    decoration: const InputDecoration(labelText: 'Pickup Type'),
                    items: ['Self', 'Delivery']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => pickupType = v!),
                  ),
                ),
              ],
            ),
            if (pickupType == 'Delivery') ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _deliveryPersonController,
                      decoration: const InputDecoration(labelText: 'Delivery Person Name'),
                      onSaved: (v) => deliveryPersonName = v,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _deliveryChargeController,
                      decoration: const InputDecoration(labelText: 'Delivery Charge (₹)'),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onSaved: (v) => deliveryCharge = double.tryParse(v ?? '0') ?? 0,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: paymentStatus,
                    decoration: const InputDecoration(labelText: 'Payment Status'),
                    items: ['Pending', 'Paid']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => paymentStatus = v!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: orderStatus,
                    decoration: const InputDecoration(labelText: 'Order Status'),
                    items: ['Pending', 'Preparing', 'Baking', 'Decorating', 'Ready', 'Delivered', 'Cancelled']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => orderStatus = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: deliveryDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (pickedDate != null) {
                  final TimeOfDay? pickedTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(deliveryDate),
                  );
                  if (pickedTime != null) {
                    setState(() {
                      deliveryDate = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );
                    });
                  } else {
                    setState(() {
                      deliveryDate = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        deliveryDate.hour,
                        deliveryDate.minute,
                      );
                    });
                  }
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Delivery Date & Time',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(DateFormat('MMM dd, yyyy - hh:mm a').format(deliveryDate)),
              ),
            ),
            if (widget.existingOrder != null) ...[
              const SizedBox(height: 40),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete Order', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      title: const Text('Delete Order?'),
                      content: const Text('Are you sure you want to delete this order? This action cannot be undone.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                        ),
                        TextButton(
                          onPressed: () {
                            context.read<SalesProvider>().deleteOrder(widget.existingOrder!.id);
                            Navigator.pop(context); // close dialog
                            Navigator.pop(context); // close form screen
                          },
                          child: const Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
