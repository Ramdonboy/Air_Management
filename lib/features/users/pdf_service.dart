import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> generateTicketPDF(dynamic trip) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      margin: const pw.EdgeInsets.all(20),
      build: (context) {
        return pw.Container(
          padding: const pw.EdgeInsets.all(20),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(width: 1),
            borderRadius: pw.BorderRadius.circular(15),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [

              /// ✈ HEADER
              pw.Center(
                child: pw.Text(
                  "✈ FLIGHT TICKET",
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 15),

              pw.Divider(),

              pw.SizedBox(height: 10),

              /// 🔥 ROUTE (BIG STYLE)
              pw.Center(
                child: pw.Text(
                  "${trip.from}  →  ${trip.to}",
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 15),

              pw.Divider(),

              pw.SizedBox(height: 10),

              /// 📋 DETAILS SECTION
              buildRow("Airline", trip.airline),
              buildRow("Date", trip.date),
              buildRow("Time", trip.time),
              buildRow("Seats", trip.selectedSeats.join(', ')),
              buildRow("Amount", "₹${trip.totalAmount}"),
              buildRow("Status", trip.status),

              pw.SizedBox(height: 20),

              pw.Divider(),

              pw.SizedBox(height: 10),

              /// 🎟 FOOTER
              pw.Center(
                child: pw.Text(
                  "Have a pleasant journey ✈",
                  style: pw.TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

await Printing.sharePdf(
  bytes: await pdf.save(),
  filename: 'flight_ticket.pdf',
);
}

/// 🔹 REUSABLE ROW (CLEAN UI)
pw.Widget buildRow(String title, String value) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 4),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(value),
      ],
    ),
  );
}