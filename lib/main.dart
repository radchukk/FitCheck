import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';

import 'package:intl/date_symbol_data_local.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('uk', null);

  runApp(const FitCheckApp());
}