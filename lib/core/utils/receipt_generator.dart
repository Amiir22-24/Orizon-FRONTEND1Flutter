// lib/core/utils/receipt_generator.dart
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/transaction.dart';
import '../models/property.dart';
import '../models/user.dart';

class ReceiptGenerator {
  /// Generate a PDF receipt for a transaction
  static Future<pw.Document> generateReceiptPdf({
    required Transaction transaction,
    required Property property,
    required User payer,
    required User payee,
    required String paymentMethod,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(40),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'ORIZON IMMO',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue700,
                          ),
                        ),
                        pw.Text(
                          'Gestion Immobilière',
                          style: pw.TextStyle(
                            fontSize: 12,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.all(12),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.blue700),
                        borderRadius: pw.BorderRadius.circular(8),
                      ),
                      child: pw.Text(
                        'REÇU DE PAIEMENT',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue700,
                        ),
                      ),
                    ),
                  ],
                ),
                
                pw.SizedBox(height: 30),
                
                // Receipt info
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Reçu N°:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('Date:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('Méthode:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(transaction.id.toString().padLeft(6, '0')),
                        pw.Text(_formatDate(transaction.createdAt ?? DateTime.now())),
                        pw.Text(paymentMethod.toUpperCase()),
                      ],
                    ),
                  ],
                ),
                
                pw.Divider(thickness: 2),
                
                // Property info
                pw.Text(
                  'PROPRIÉTÉ',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue700,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(property.title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                      pw.SizedBox(height: 5),
                      pw.Text('${property.address}, ${property.city}'),
                      pw.Text('Type: ${property.typeDisplay}'),
                      pw.Text('Opération: ${property.operationDisplay}'),
                    ],
                  ),
                ),
                
                pw.SizedBox(height: 20),
                
                // Transaction details
                pw.Text(
                  'DÉTAILS DU PAIEMENT',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue700,
                  ),
                ),
                pw.SizedBox(height: 10),
                
                // Amount table
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('Description', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('Montant', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        ),
                      ],
                    ),
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('Loyer/Paiement - ${property.title}'),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${transaction.amount.toStringAsFixed(0)} XOF'),
                        ),
                      ],
                    ),
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('Frais de transaction', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${(transaction.amount * 0.02).toStringAsFixed(0)} XOF (2%)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        ),
                      ],
                    ),
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('TOTAL', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text(
                            '${(transaction.amount * 1.02).toStringAsFixed(0)} XOF',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, color: PdfColors.blue700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                pw.SizedBox(height: 20),
                
                // Parties info
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    // Payee (Propriétaire)
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('PROPRIÉTAIRE (Bénéficiaire)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 5),
                          pw.Text(payee.name ?? 'Non spécifié'),
                          if (payee.phone != null) pw.Text(payee.phone!),
                        ],
                      ),
                    ),
                    // Payer (Client)
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('CLIENT (Payeur)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 5),
                          pw.Text(payer.name ?? 'Non spécifié'),
                          if (payer.phone != null) pw.Text(payer.phone!),
                        ],
                      ),
                    ),
                  ],
                ),
                
                pw.Spacer(),
                
                // Footer
                pw.Divider(),
                pw.Center(
                  child: pw.Text(
                    'Ce reçu a été généré automatiquement par Orizon Immo.\nMerci de votre confiance!',
                    style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                    textAlign: pw.TextAlign.center,
                  ),
                ),
                pw.Center(
                  child: pw.Text(
                    'Orizon Immo - Gestion Immobilière - ${DateTime.now().year}',
                    style: pw.TextStyle(fontSize: 9, color: PdfColors.grey500),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf;
  }

  /// Print the receipt
  static Future<void> printReceipt({
    required Transaction transaction,
    required Property property,
    required User payer,
    required User payee,
    required String paymentMethod,
  }) async {
    final pdf = await generateReceiptPdf(
      transaction: transaction,
      property: property,
      payer: payer,
      payee: payee,
      paymentMethod: paymentMethod,
    );
    
    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  /// Share the receipt
  static Future<void> shareReceipt({
    required Transaction transaction,
    required Property property,
    required User payer,
    required User payee,
    required String paymentMethod,
  }) async {
    final pdf = await generateReceiptPdf(
      transaction: transaction,
      property: property,
      payer: payer,
      payee: payee,
      paymentMethod: paymentMethod,
    );
    
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'recu_paiement_${transaction.id}.pdf',
    );
  }

  /// Save receipt to file
  static Future<File?> saveReceiptToFile({
    required Transaction transaction,
    required Property property,
    required User payer,
    required User payee,
    required String paymentMethod,
    required String directoryPath,
  }) async {
    try {
      final pdf = await generateReceiptPdf(
        transaction: transaction,
        property: property,
        payer: payer,
        payee: payee,
        paymentMethod: paymentMethod,
      );
      
      final directory = Directory(directoryPath);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      
      final filePath = '$directoryPath/reçu_${transaction.id}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());
      
      return file;
    } catch (e) {
      return null;
    }
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
