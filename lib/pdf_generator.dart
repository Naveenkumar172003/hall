import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';



Future<void> generateHallSeatingPDF(Map<String, List<List<String?>>> hallSeatingMap) async {
  final pdf = pw.Document();

  hallSeatingMap.forEach((hallName, grid) {
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Hall: $hallName',
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(),
                defaultColumnWidth: const pw.FlexColumnWidth(),
                children: grid.map((row) {
                  return pw.TableRow(
                    children: row.map((student) {
                      return pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(student ?? 'Empty',
                            style: const pw.TextStyle(fontSize: 10)),
                      );
                    }).toList(),
                  );
                }).toList(),
              ),
              pw.SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  });

  await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
}
