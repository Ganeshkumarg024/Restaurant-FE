import 'dart:typed_data';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../data/models/order_model.dart';
import '../../data/models/bill_model.dart';
import 'package:printing/printing.dart' as printing;

class PrintingService {
  static const double paperWidth = 80.0; // 80mm thermal paper width
  static const double fontSize = 10.0;

  Future<void> printBill(BillModel bill) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(80 * PdfPageFormat.mm, double.infinity),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  'THE GOLDEN SPOON',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Center(
                child: pw.Text(
                  'Restaurant & Bar',
                  style: pw.TextStyle(fontSize: fontSize),
                ),
              ),
              pw.SizedBox(height: 10),

              // Bill details
              pw.Text('Bill No: ${bill.billNumber}', style: pw.TextStyle(fontSize: fontSize)),
              pw.Text('Date: ${bill.createdAt.toString().split(' ')[0]}', style: pw.TextStyle(fontSize: fontSize)),
              pw.SizedBox(height: 10),

              // Order details
              pw.Text('Order: ${bill.orderNumber}', style: pw.TextStyle(fontSize: fontSize)),
              if (bill.customerName != null)
                pw.Text('Customer: ${bill.customerName}', style: pw.TextStyle(fontSize: fontSize)),
              pw.SizedBox(height: 10),

              // Items header
              pw.Row(
                children: [
                  pw.Expanded(
                    flex: 3,
                    child: pw.Text('Item', style: pw.TextStyle(fontSize: fontSize, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text('Qty', style: pw.TextStyle(fontSize: fontSize, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text('Amount', style: pw.TextStyle(fontSize: fontSize, fontWeight: pw.FontWeight.bold)),
                  ),
                ],
              ),
              pw.Divider(),

              // Items
              ...bill.items.map((item) => pw.Column(
                children: [
                  pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 3,
                        child: pw.Text(item.itemName, style: pw.TextStyle(fontSize: fontSize)),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text('${item.quantity}', style: pw.TextStyle(fontSize: fontSize)),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text('₹${item.totalPrice.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: fontSize)),
                      ),
                    ],
                  ),
                  if (item.specialInstructions != null && item.specialInstructions!.isNotEmpty)
                    pw.Padding(
                      padding: pw.EdgeInsets.only(left: 10),
                      child: pw.Text(
                        'Note: ${item.specialInstructions}',
                        style: pw.TextStyle(fontSize: 8),
                      ),
                    ),
                ],
              )),

              pw.Divider(),

              // Totals
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Subtotal:', style: pw.TextStyle(fontSize: fontSize)),
                  pw.Text('₹${bill.subtotal.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: fontSize)),
                ],
              ),
              if (bill.taxAmount > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Tax:', style: pw.TextStyle(fontSize: fontSize)),
                    pw.Text('₹${bill.taxAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: fontSize)),
                  ],
                ),
              if (bill.serviceCharge > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Service:', style: pw.TextStyle(fontSize: fontSize)),
                    pw.Text('₹${bill.serviceCharge.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: fontSize)),
                  ],
                ),
              if (bill.discountAmount > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Discount:', style: pw.TextStyle(fontSize: fontSize)),
                    pw.Text('-₹${bill.discountAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: fontSize)),
                  ],
                ),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Total:', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text('₹${bill.totalAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                ],
              ),

              pw.SizedBox(height: 10),

              // Payment info
              if (bill.paymentMethod != null)
                pw.Text('Payment: ${bill.paymentMethod}', style: pw.TextStyle(fontSize: fontSize)),
              pw.Text('Status: ${bill.paymentStatus}', style: pw.TextStyle(fontSize: fontSize)),

              pw.SizedBox(height: 15),

              // Footer
              pw.Center(
                child: pw.Text(
                  'Thank you for dining with us!',
                  style: pw.TextStyle(fontSize: fontSize),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  'Visit again soon.',
                  style: pw.TextStyle(fontSize: fontSize),
                ),
              ),

              // Cut line
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text('--- CUT HERE ---', style: pw.TextStyle(fontSize: 8)),
              ),
            ],
          );
        },
      ),
    );

    // Print the document
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Bill_${bill.billNumber}',
    );
  }

  Future<void> printOrder(OrderModel order) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(80 * PdfPageFormat.mm, double.infinity),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  'ORDER RECEIPT',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),

              // Order details
              pw.Text('Order: ${order.orderNumber}', style: pw.TextStyle(fontSize: fontSize)),
              pw.Text('Type: ${order.orderType}', style: pw.TextStyle(fontSize: fontSize)),
              if (order.tableName != null)
                pw.Text('Table: ${order.tableName}', style: pw.TextStyle(fontSize: fontSize)),
              if (order.customerName != null)
                pw.Text('Customer: ${order.customerName}', style: pw.TextStyle(fontSize: fontSize)),
              pw.Text('Time: ${order.createdAt.toString().split('.')[0]}', style: pw.TextStyle(fontSize: fontSize)),
              pw.SizedBox(height: 10),

              // Items
              pw.Text('Items:', style: pw.TextStyle(fontSize: fontSize, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),

              ...order.items.map((item) => pw.Column(
                children: [
                  pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 2,
                        child: pw.Text(item.itemName, style: pw.TextStyle(fontSize: fontSize)),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text('x${item.quantity}', style: pw.TextStyle(fontSize: fontSize)),
                      ),
                    ],
                  ),
                  if (item.specialInstructions != null && item.specialInstructions!.isNotEmpty)
                    pw.Padding(
                      padding: pw.EdgeInsets.only(left: 10),
                      child: pw.Text(
                        'Note: ${item.specialInstructions}',
                        style: pw.TextStyle(fontSize: 8),
                      ),
                    ),
                ],
              )),

              pw.SizedBox(height: 10),

              // Status
              pw.Center(
                child: pw.Text(
                  'Status: ${order.orderStatus.toUpperCase()}',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 15),
              pw.Center(
                child: pw.Text('--- KITCHEN COPY ---', style: pw.TextStyle(fontSize: 8)),
              ),
            ],
          );
        },
      ),
    );

    // Print the document
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Order_${order.orderNumber}',
    );
  }

  Future<List<Printer>> getAvailablePrinters() async {
    return await Printing.listPrinters();
  }

  Future<void> printToSpecificPrinter(Uint8List documentBytes, String printerName) async {
    final printers = await Printing.listPrinters();
    final printer = printers.firstWhere(
      (p) => p.name == printerName,
      orElse: () => throw Exception('Printer not found'),
    );

    await Printing.directPrintPdf(
      printer: printer,
      onLayout: (PdfPageFormat format) async => documentBytes,
    );
  }

  // Convenience methods for invoice screen
  static Future<void> printInvoice(OrderModel order) async {
    final service = PrintingService();
    await service.printOrder(order);
  }

  static Future<void> shareInvoice(OrderModel order) async {
    final service = PrintingService();
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  'THE GOLDEN SPOON',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  'Restaurant & Bar',
                  style: pw.TextStyle(fontSize: 16),
                ),
              ),
              pw.SizedBox(height: 20),

              // Invoice details
              pw.Text('Invoice Number: ${order.orderNumber}', style: pw.TextStyle(fontSize: 14)),
              pw.Text('Date: ${order.createdAt.toString().split(' ')[0]}', style: pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 10),

              // Order details
              if (order.customerName != null)
                pw.Text('Customer: ${order.customerName}', style: pw.TextStyle(fontSize: 14)),
              if (order.tableName != null)
                pw.Text('Table: ${order.tableName}', style: pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 20),

              // Items table
              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text('Item', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text('Price', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                    ],
                  ),
                  ...order.items.map((item) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text(item.itemName),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text('${item.quantity}'),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text('₹${item.unitPrice.toStringAsFixed(2)}'),
                      ),
                      pw.Padding(
                        padding: pw.EdgeInsets.all(8),
                        child: pw.Text('₹${item.totalPrice.toStringAsFixed(2)}'),
                      ),
                    ],
                  )),
                ],
              ),

              pw.SizedBox(height: 20),

              // Totals
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Container(
                  width: 200,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Subtotal:'),
                          pw.Text('₹${order.subtotal.toStringAsFixed(2)}'),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Tax:'),
                          pw.Text('₹${order.taxAmount.toStringAsFixed(2)}'),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Service Charge:'),
                          pw.Text('₹${order.serviceCharge.toStringAsFixed(2)}'),
                        ],
                      ),
                      pw.Divider(),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Total:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          pw.Text('₹${order.totalAmount.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              pw.SizedBox(height: 30),
              pw.Center(
                child: pw.Text(
                  'Thank you for dining with us!',
                  style: pw.TextStyle(fontSize: 16),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(bytes: await doc.save(), filename: 'Invoice_${order.orderNumber}.pdf');
  }
}