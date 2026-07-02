const List<String> kMonthNamesShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> kMonthNamesFull = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String formatTime12h(DateTime dateTime) {
  final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
  final minute = dateTime.minute.toString().padLeft(2, '0');
  final period = dateTime.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $period';
}

String formatDateShort(DateTime dateTime) {
  return '${dateTime.day} ${kMonthNamesShort[dateTime.month - 1]} ${dateTime.year}';
}

String formatDateFull(DateTime dateTime) {
  return '${dateTime.day} ${kMonthNamesFull[dateTime.month - 1]} ${dateTime.year}';
}

String formatDateWithDayLabel(DateTime dateTime, {DateTime? reference}) {
  final now = reference ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final diff = target.difference(today).inDays;

  if (diff == 0) {
    return 'Today, ${formatDateShort(dateTime)}';
  }
  if (diff == 1) {
    return 'Tomorrow, ${formatDateShort(dateTime)}';
  }
  if (diff == -1) {
    return 'Yesterday, ${formatDateShort(dateTime)}';
  }
  return formatDateShort(dateTime);
}

String formatDateTimeShort(DateTime dateTime) {
  return '${formatDateShort(dateTime)} · ${formatTime12h(dateTime)}';
}
