import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'features/scrape/data/bright_data_client.dart';
import 'features/scrape/data/product_repository_impl.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = ProductRepositoryImpl(
    client: BrightDataClient(),
    loadSnapshotJson: () => rootBundle.loadString('assets/sample_run.json'),
  );
  runApp(ScrapeIntelligenceApp(repository: repository));
}
