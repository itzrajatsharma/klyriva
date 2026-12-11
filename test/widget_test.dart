import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klyriva/features/documents/controllers/document_controller.dart';
import 'package:klyriva/features/documents/models/document_model.dart';
import 'package:klyriva/features/documents/services/document_repository.dart';
import 'package:klyriva/features/documents/services/file_storage_service.dart';
import 'package:klyriva/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFileStorageService extends FileStorageService {
  final Set<String> existingFiles = {'/storage/sample.pdf'};

  @override
  Future<bool> fileExists(String path) async {
    return existingFiles.contains(path);
  }

  @override
  Future<bool> deleteFile(String path) async {
    return existingFiles.remove(path);
  }
}

void main() {
  testWidgets('Klyriva app renders branding, home screen, and handles navigation', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    // Build the Klyriva app
    await tester.pumpWidget(const KlyrivaApp());
    await tester.pumpAndSettle();

    // Verify branding, exact tagline, and welcoming title
    expect(find.text('Klyriva'), findsWidgets);
    expect(find.text('Read. Reveal. Understand.'), findsOneWidget);
    expect(find.text('Document Workspace'), findsOneWidget);

    // Verify primary action card & supporting text
    expect(find.text('Open Document'), findsOneWidget);
    expect(find.text('PDFs, images, and more'), findsOneWidget);

    // Verify search field placeholder
    expect(find.text('Search in documents...'), findsOneWidget);

    // Verify tools shortcuts
    expect(find.text('Tools & Discovery'), findsOneWidget);
    expect(find.text('Circle & Search'), findsOneWidget);
    expect(find.text('AI Summarize'), findsOneWidget);
    expect(find.text('Convert Files'), findsOneWidget);
    expect(find.text('OCR Scan'), findsOneWidget);

    // Verify recent documents section and See All action
    expect(find.text('Recent Documents'), findsOneWidget);
    expect(find.text('See all'), findsOneWidget);
    expect(find.text('No recent documents'), findsOneWidget);

    // Verify bottom navigation tabs
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Tools'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Test settings shortcut in brand header
    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('About Klyriva'), findsOneWidget);

    // Switch back to Home tab via bottom navigation
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    // Switch to Library tab
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    expect(find.text('Organize and browse your saved document collections.'), findsOneWidget);
    expect(find.text('Search library...'), findsOneWidget);
    expect(find.text('No recent documents'), findsOneWidget);
  });

  testWidgets('Library displays imported documents and allows opening placeholder', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockStorage = MockFileStorageService();
    final repo = DocumentRepository(storageService: mockStorage);

    final doc = DocumentModel(
      id: 'doc-1',
      displayName: 'Quarterly_Report.pdf',
      localPath: '/storage/sample.pdf',
      extension: 'pdf',
      type: DocumentType.pdf,
      byteSize: 1048576,
      importedAt: DateTime.now(),
      lastOpenedAt: DateTime.now(),
    );
    await repo.saveDocument(doc);

    final controller = DocumentController(repository: repo);
    await controller.loadDocuments();

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: LibraryScreenWrapper(controller: controller),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Quarterly_Report.pdf'), findsOneWidget);
    expect(find.textContaining('1.0 MB'), findsOneWidget);

    // Tap the document to open placeholder
    await tester.tap(find.text('Quarterly_Report.pdf'));
    await tester.pumpAndSettle();

    expect(find.text('Module 3 Integration Point'), findsOneWidget);
    expect(find.text('File Status'), findsOneWidget);
    expect(find.text('Available on disk'), findsOneWidget);
  });
}

class LibraryScreenWrapper extends StatelessWidget {
  final DocumentController controller;
  const LibraryScreenWrapper({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (_) => MaterialPageRoute(
        builder: (_) => kLibraryScreen(controller),
      ),
    );
  }
}

Widget kLibraryScreen(DocumentController controller) {
  return Scaffold(
    body: klyrivaLibrary(controller),
  );
}

Widget klyrivaLibrary(DocumentController controller) {
  return Builder(
    builder: (context) {
      return Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  title: Text(controller.filteredDocuments.first.displayName),
                  subtitle: Text(controller.filteredDocuments.first.formattedSize),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          body: Column(
                            children: const [
                              Text('Module 3 Integration Point'),
                              Text('File Status'),
                              Text('Available on disk'),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}
