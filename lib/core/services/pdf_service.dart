import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../domain/entities/sale.dart';

class PdfService {
  static Future<pw.Document> buildReceipt(Sale sale, List<Map<String, dynamic>> items) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(80 * PdfPageFormat.mm, double.infinity),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text('KMStock POS', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.Text('Built by Kelvin Mwape', style: const pw.TextStyle(fontSize: 10)),
            pw.Text('+26077266225 | Kabwe, Zambia', style: const pw.TextStyle(fontSize: 10)),
            pw.Divider(),
            pw.Text('RECEIPT #${sale.id}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text('Date: ${sale.createdAt}'),
            pw.Text('Payment: ${sale.paymentMethod}'),
            pw.Divider(),
            ...items.map((it) => pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Expanded(child: pw.Text('${it['productName']} x${it['quantity']}')),
                pw.Text('K${(it['price'] * it['quantity']).toStringAsFixed(2)}'),
              ],
            )),
            pw.Divider(),
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
              pw.Text('TOTAL', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('K${sale.total.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ]),
            pw.SizedBox(height: 10),
            pw.Text('Thank you for shopping!', style: const pw.TextStyle(fontSize: 10)),
            pw.Text('KMStock POS - Works Offline', style: const pw.TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
    return pdf;
  }

  static Future<void> shareReceipt(Sale sale, List<Map<String, dynamic>> items) async {
    final pdf = await buildReceipt(sale, items);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/receipt_${sale.id}.pdf');
    await file.writeAsBytes(await pdf.save());
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Receipt #${sale.id} - KMStock POS',
      ),
    );
  }

  static Future<void> printReceipt(Sale sale, List<Map<String, dynamic>> items) async {
    final pdf = await buildReceipt(sale, items);
    await Printing.layoutPdf(onLayout: (_) async => pdf.save());
  }
}
