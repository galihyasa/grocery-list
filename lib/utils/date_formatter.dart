import 'package:intl/intl.dart';

String dateText(DateTime day, [String format = 'EEEE, d MMMM yyyy']) =>
    DateFormat(format, 'id_ID').format(day);
