import 'dart:convert';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../models/order.dart';
import '../models/settings.dart';
import '../models/recipe.dart';

class PdfExportService {
  static Future<void> generateInvoice(AppOrder order, BakerySettings settings) async {
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: 'Rs.');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(settings.bakeryName, style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.brown800)),
                      pw.Text(settings.address, style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
                      if (settings.gstNumber.isNotEmpty)
                        pw.Text('GSTIN: ${settings.gstNumber}', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
                      pw.Text('Phone: ${settings.phoneNumber}', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
                    ],
                  ),
                  pw.Text('INVOICE', style: pw.TextStyle(fontSize: 36, fontWeight: pw.FontWeight.bold, color: PdfColors.pink200)),
                ],
              ),
              pw.SizedBox(height: 40),
              
              // Customer & Order Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Bill To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.grey600)),
                      pw.Text(order.customerName, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                      pw.Text(order.customerPhone),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Invoice #: ${order.id.isEmpty ? "INV-001" : order.id.substring(0, 6).toUpperCase()}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text('Date: ${DateFormat('dd MMM yyyy').format(order.orderDate)}'),
                      pw.Text('Status: ${order.paymentStatus}', style: pw.TextStyle(color: order.paymentStatus == 'Paid' ? PdfColors.green700 : PdfColors.orange700)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 30),
              
              // Items Table
              pw.TableHelper.fromTextArray(
                context: context,
                border: null,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.brown800),
                cellHeight: 30,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerRight,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                },
                headers: ['Description', 'Qty', 'Unit Price', 'Amount'],
                data: [
                  [
                    order.productName,
                    order.quantity.toString(),
                    currencyFormat.format(order.amount / order.quantity),
                    currencyFormat.format(order.amount)
                  ],
                ],
              ),
              pw.Divider(),
              pw.SizedBox(height: 10),
              
              // Totals
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Expanded(flex: 6, child: pw.SizedBox()),
                  pw.Expanded(
                    flex: 4,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Subtotal:'),
                            pw.Text(currencyFormat.format(order.amount)),
                          ]
                        ),
                        if (settings.gstNumber.isNotEmpty) ...[
                          pw.SizedBox(height: 5),
                          pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text('CGST (9%):'),
                              pw.Text(currencyFormat.format(order.amount * 0.09)),
                            ]
                          ),
                          pw.SizedBox(height: 5),
                          pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text('SGST (9%):'),
                              pw.Text(currencyFormat.format(order.amount * 0.09)),
                            ]
                          ),
                        ],
                        pw.Divider(),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Total:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                            pw.Text(
                              settings.gstNumber.isNotEmpty 
                                ? currencyFormat.format(order.amount * 1.18) 
                                : currencyFormat.format(order.amount),
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)
                            ),
                          ]
                        ),
                      ],
                    )
                  )
                ],
              ),
              pw.Spacer(),
              
              // Footer
              pw.Center(
                child: pw.Text('Thank you for choosing ${settings.bakeryName}!', style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 14)),
              ),
              pw.SizedBox(height: 20),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // NEW METHOD: PREMIUM RECIPE QUANTITY & COSTING REPORT EXPORT
  static Future<void> exportRecipeCosting({
    required Recipe recipe,
    required double targetWeight,
    required double finalPrice,
    required double totalCost,
    required double ingredientsCost,
    required double electricityCost,
    required double packagingCost,
    required double profitMargin,
    required double profitAmount,
    required BakerySettings settings,
  }) async {
    final pdf = pw.Document();
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: 'Rs.');
    final ratio = recipe.baseRecipeWeight > 0 ? targetWeight / recipe.baseRecipeWeight : 1.0;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header Section
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    if (settings.logoBase64.isNotEmpty)
                      pw.Container(
                        width: 50,
                        height: 50,
                        margin: const pw.EdgeInsets.only(right: 12),
                        child: pw.Image(pw.MemoryImage(base64Decode(settings.logoBase64))),
                      ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          settings.bakeryName,
                          style: pw.TextStyle(font: pw.Font.timesBold(), fontSize: 24, color: PdfColors.pink600),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(settings.address.isEmpty ? 'Bakery Headquarters' : settings.address, style: pw.TextStyle(font: pw.Font.times(), fontSize: 10, color: PdfColors.grey700)),
                        pw.Text('Phone: ${settings.phoneNumber.isEmpty ? "+91 XXXXXXXXXX" : settings.phoneNumber}', style: pw.TextStyle(font: pw.Font.times(), fontSize: 10, color: PdfColors.grey700)),
                      ],
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'RECIPE CALCULATION REPORT',
                      style: pw.TextStyle(font: pw.Font.timesBold(), fontSize: 16, color: PdfColors.grey800),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text('Date: ${DateFormat('dd MMM yyyy - HH:mm').format(DateTime.now())}', style: pw.TextStyle(font: pw.Font.times(), fontSize: 10, color: PdfColors.grey700)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Divider(color: PdfColors.pink400, thickness: 1.5),
            pw.SizedBox(height: 16),

            // Product Meta Information Card
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.pink50,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                border: pw.Border.all(color: PdfColors.pink200, width: 1),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('PRODUCT NAME', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.grey600)),
                      pw.SizedBox(height: 2),
                      pw.Text(recipe.name.isEmpty ? 'Untitled Custom Cake' : recipe.name, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.brown900)),
                    ],
                  ),
                  pw.Row(
                    children: [
                      _buildMetaBox('REFERENCE QTY', '${recipe.baseRecipeWeight.toStringAsFixed(0)}g'),
                      pw.SizedBox(width: 12),
                      _buildMetaBox('TARGET PRODUCTION', '${targetWeight.toStringAsFixed(0)}g'),
                      pw.SizedBox(width: 12),
                      _buildMetaBox('SCALE RATIO', '${ratio.toStringAsFixed(2)}x'),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),

            // Section 1: Ingredients Recalculation Table
            pw.Text(
              '1. INGREDIENTS RECALCULATION SHEET',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.brown800),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              context: context,
              border: const pw.TableBorder(
                horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
                bottom: pw.BorderSide(color: PdfColors.grey400, width: 1),
              ),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.pink500),
              cellHeight: 24,
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerLeft,
              },
              headers: ['Ingredient Name', 'Original Qty', 'Calculated Target Qty', 'Unit'],
              data: recipe.ingredients.map((ing) {
                return [
                  ing.name.isEmpty ? 'Unnamed Ingredient' : ing.name,
                  ing.quantity.toStringAsFixed(1),
                  (ing.quantity * ratio).toStringAsFixed(1),
                  ing.unit,
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 28),

            // Section 2: Bakery Costing Sheet
            pw.Text(
              '2. PRODUCTION COSTING BREAKDOWN',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.brown800),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              context: context,
              border: const pw.TableBorder(
                horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
                bottom: pw.BorderSide(color: PdfColors.grey400, width: 1),
              ),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.brown700),
              cellHeight: 24,
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
              },
              headers: ['Cost Element & Details', 'Qty / Spec', 'Purchase Basis', 'Calculated Cost'],
              data: [
                ...recipe.ingredients.map((ing) {
                  double reqQty = ing.quantity * ratio;
                  double pQty = ing.purchaseQuantity > 0 ? ing.purchaseQuantity : 1000.0;
                  double pPrice = ing.purchasePrice;
                  double cost = (reqQty / pQty) * pPrice;
                  return [
                    'Ingredient: ${ing.name}',
                    '${reqQty.toStringAsFixed(1)} ${ing.unit}',
                    '${pQty.toStringAsFixed(0)} ${ing.unit} @ ${currencyFormat.format(pPrice)}',
                    currencyFormat.format(cost),
                  ];
                }).toList(),
                [
                  'Oven Electricity Cost',
                  '${recipe.ovenWatts}W / ${recipe.electricityHours}h ${recipe.electricityMinutes}m',
                  '@ ${currencyFormat.format(recipe.electricityRate)}/unit',
                  currencyFormat.format(electricityCost),
                ],
                [
                  'Bakery Packaging Items',
                  'Box, Board, Ribbon, Stickers',
                  'Combined Package Cost',
                  currencyFormat.format(packagingCost),
                ],
                [
                  'Bakery Manual Labour',
                  'Direct production labor',
                  'Flat Cost Contribution',
                  currencyFormat.format(recipe.laborCost),
                ],
              ],
            ),
            pw.SizedBox(height: 24),

            // Cost Summary Card & Profit Margin Badge
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      children: [
                        pw.Text('Subtotal Ingredient Cost: ', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                        pw.Text(currencyFormat.format(ingredientsCost), style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ]
                    ),
                    pw.SizedBox(height: 4),
                    pw.Row(
                      children: [
                        pw.Text('Oven Power & Packaging: ', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                        pw.Text(currencyFormat.format(electricityCost + packagingCost), style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ]
                    ),
                    pw.SizedBox(height: 4),
                    pw.Row(
                      children: [
                        pw.Text('Labour + Indirect costs: ', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                        pw.Text(currencyFormat.format(recipe.laborCost), style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ]
                    ),
                    if (recipe.taxPercentage > 0) ...[
                      pw.SizedBox(height: 4),
                      pw.Row(
                        children: [
                          pw.Text('Applicable Tax (${recipe.taxPercentage}%): ', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                          pw.Text(currencyFormat.format(totalCost - (ingredientsCost + electricityCost + packagingCost + recipe.laborCost)), style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                        ]
                      ),
                    ],
                  ],
                ),

                // Suggestion pricing badge
                pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.pink600,
                    borderRadius: pw.BorderRadius.all(pw.Radius.circular(10)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'FINAL SUGGESTED PRICE',
                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.pink50),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        currencyFormat.format(finalPrice),
                        style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Cost: ${currencyFormat.format(totalCost)} | Profit Margin: ${profitMargin.toInt()}% (+${currencyFormat.format(profitAmount)})',
                        style: pw.TextStyle(fontSize: 8, color: PdfColors.pink100),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            pw.Spacer(),

            // Footer
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Divider(color: PdfColors.grey300),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'Bakery Costing & Quantity Report Generated via Antigravity ERP for ${settings.bakeryName}.',
                    style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
                  ),
                  pw.Text('Verify all pricing inputs regularly before production.', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey400)),
                ],
              ),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // Private helper to render small meta card blocks in the header
  static pw.Widget _buildMetaBox(String title, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: const pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 6, color: PdfColors.grey500, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 2),
          pw.Text(value, style: pw.TextStyle(fontSize: 10, color: PdfColors.pink700, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}
