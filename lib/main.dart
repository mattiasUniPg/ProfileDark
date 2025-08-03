import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:mailto/mailto.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
/*
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:permission_handler/permission_handler.dart';
*/

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Professional Profile: Matthias Cech',
theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          elevation: 4,
          titleTextStyle: TextStyle(
              fontFamily: 'Segoe UI',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white),
          iconTheme: IconThemeData(color: Colors.white70),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(16),
            ),
          ),
        ),
      ),
      home: ProfileScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  _ProfileScreenState();  
  File? _image;
  final picker = ImagePicker();
  String nome = "Math";
  String cognome = "Cecca";
  String descrizione =
      "Sviluppatore mobile & Web Cybersecurity Programmazione Android e IOS con esperienza in soluzioni moderne, orientate all\'utente e AI-integrated per applicazioni scalabili e sicure. Appassionato di tecnologia, innovazione e sicurezza informatica, con un occhio attento ai dettagli e alla qualità del codice.";

  // Aggiorna data/ora ogni secondo
  String _currentTime = DateFormat('dd/MM/yyyy – HH:mm').format(DateTime.now());

  // Appunta data ed orario di consulenza
  DateTime? pickedDate;
  TimeOfDay? pickedTime;

  // Pdf file path
  String localPath = "assets/sample.pdf";

  //Link cv
  String europassUrl =
      'https://europa.eu/europass/eportfolio/api/eprofile/shared-profile/matthias-ceccarelli/ecf0ba22-4b0e-4735-a2c0-a1479e8961a1?view=html';

  //Map colors
   String selectedTheme = 'light';

  void _launchURL() async {
    Uri url = Uri.parse(europassUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $europassUrl';
    }
  }

  @override
  void initState() {
    super.initState();
    preparePdf();
    _startTimer();
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(Duration(seconds: 1));
      if (!mounted) return false;
      setState(() {
        _currentTime = DateFormat('dd/MM/yyyy – HH:mm').format(DateTime.now());
      });
      return true;
    });
  }

  Future<void> preparePdf() async {
    final bytes = await DefaultAssetBundle.of(
      context,
    ).load('assets/sample.pdf');
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/sample.pdf');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    setState(() {
      localPath = file.path;
    });
  }

  Future<void> downloadPdf() async {
    if (await Permission.storage.request().isGranted) {
      final dir = await getExternalStorageDirectory();
      String newPath = "${dir?.path}/downloaded_sample.pdf";
      final file = File(localPath);

      await file.copy(newPath);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('PDF scaricato in $newPath')));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Permesso storage negato')));
    }
  }
  /*
Future<void> downloadPdf() async {
    // Chiedi permesso storage su Android (necessario)
    if (!await Permission.storage.request().isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permesso storage negato')),
      );
      return;
    }
    try {
      // Carica i byte dal file PDF negli assets
      final data = await rootBundle.load(assetPdfPath);
      final bytes = data.buffer.asUint8List();

      // Ottieni directory scrivibile esterna (Android) o documenti (iOS)
      final dir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();

      // Percorso dove salvare il PDF
      final file = File('${dir.path}/sample_downloaded.pdf');
       // Scrivi byte nel file
      await file.writeAsBytes(bytes, flush: true);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF scaricato in: ${file.path}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Errore nel download: $e')),
      );
    }
  }
*/

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;
    setState(() {
      pickedDate = date;
      pickedTime = time;
    });
  }

  Future<void> _sendMail() async {
    if (pickedDate == null || pickedTime == null) return;
    final dt = DateTime(
      pickedDate!.year,
      pickedDate!.month,
      pickedDate!.day,
      pickedTime!.hour,
      pickedTime!.minute,
    );
    final formattedDateTime = DateFormat('dd/MM/yyyy – HH:mm').format(dt);

    final mailtoLink = Mailto(
      to: ['risorsa73@gmail.com'],
      subject: 'Nuovo appuntamento',
      body: 'Appuntamento fissato il $formattedDateTime.',
    );
    await launch(mailtoLink.toString());
  }

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentTime +
              " - Profilo di $nome $cognome" +
              " - Matthias Cech" +
              " - Sviluppatore Flutter Web" +
              "Visualizzatore PDF",
        ),
        actions: [
          IconButton(
            onPressed: _pickDateTime,
            icon: Icon(Icons.calendar_today),
            tooltip: "Seleziona data e ora",
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: localPath.isNotEmpty ? downloadPdf : null,
            tooltip: "Scarica PDF",
          ),
          IconButton(
            icon: const Icon(Icons.link),
            tooltip: 'Apri Europass CV',
            onPressed: _launchURL,
          ),
        ],
        backgroundColor: Colors.blueGrey,
      ),
      /*PDF VIEWER */
      body : 
      /*
      : localPath.isNotEmpty
          ? PDFView(
              filePath: localPath,
              enableSwipe: true,
              swipeHorizontal: false,
              autoSpacing: true,
              pageFling: true,
            )
          :
          */ 
          Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  pickedDate != null && pickedTime != null
                      ? Text(
                          "Data scelta: ${DateFormat('dd/MM/yyyy').format(pickedDate!)}\nOrario scelto: ${pickedTime!.format(context)}",
                          style: TextStyle(fontSize: 20),
                          textAlign: TextAlign.center,
                        )
                      : Text("Seleziona data e orario dal calendario in alto"),
                  SizedBox(height: 30),
                  ElevatedButton.icon(
                    icon: Icon(Icons.email),
                    label: Text("Spedisci appuntamento via email"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                    ),
                    onPressed: (pickedDate != null && pickedTime != null)
                        ? _sendMail
                        : null,
                  ),
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage: _image != null
                          ? FileImage(_image!)
                          : AssetImage('assets/ico.jpg') as ImageProvider,
                      child: _image == null
                          ? Icon(Icons.add_a_photo, size: 30)
                          : null,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    "$nome $cognome",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(
                    descrizione,
                    style: TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profilo'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'Info'),
        ],
      ),
    );
  }
}
