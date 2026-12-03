String formatDate(DateTime date) { const months = ['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember']; return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}'; }
String formatLongDate(DateTime date) { const days = ['Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu']; return '${days[date.weekday - 1]}, ${formatDate(date)}'; }
String formatTime(DateTime date) => '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
