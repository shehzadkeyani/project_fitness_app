const sexLabels = {'female': 'Female', 'male': 'Male'};
const unitLabels = {'us': 'lb, ft and in', 'metric': 'kg and cm'};
const activityLabels = {
  'sitting': 'Mostly sitting',
  'some_standing': 'On your feet part of the day',
  'mostly_standing': 'On your feet most of the day',
  'physical_job': 'Physical job',
};
const styleLabels = {
  'gym': 'Gym',
  'yoga': 'Yoga',
  'tai_chi': 'Tai Chi or Qigong',
  'pilates': 'Pilates',
  'home': 'Home workouts',
  'cardio': 'Running or cardio',
  'other': 'Other',
};

/// 'auto' is stored as no program.
const gymProgramLabels = {
  'auto': 'Suggested for you',
  'double_body_part': 'Double Body Part',
  'push_pull_legs': 'Push, Pull, Legs',
};
const gymProgramDetails = {
  'auto': 'The app picks what fits your days, such as full body or upper and lower body.',
  'double_body_part': 'Two body parts in each workout: chest and triceps, back and biceps, legs and shoulders.',
  'push_pull_legs': 'Push is chest, shoulders and triceps. Pull is back and biceps. Then legs.',
};
const levelLabels = {
  'beginner': 'Beginner',
  'intermediate': 'Intermediate',
  'advanced': 'Advanced',
};
const equipmentLabels = {
  'full_gym': 'Full gym',
  'dumbbells': 'Dumbbells',
  'barbell': 'Barbell',
  'bands': 'Bands',
  'kettlebell': 'Kettlebell',
  'pull_up_bar': 'Pull-up bar',
  'mat': 'Mat',
  'none': 'No equipment',
};
const dietLabels = {
  'any': 'Anything',
  'vegetarian': 'Vegetarian',
  'vegan': 'Vegan',
  'halal': 'Halal',
  'other': 'Other',
};
const goalLabels = {
  'lose_fat': 'Lose fat',
  'build_muscle': 'Build muscle',
  'tone_up': 'Tone up',
  'get_stronger': 'Get stronger',
  'flexibility': 'Flexibility and mobility',
  'stay_fit': 'Stay fit',
};
const monthLabels = [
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

/// A stored date such as 2026-12-28, shown as Dec 28, 2026.
String showDate(String date) {
  final [year, month, day] = date.split('-').map(int.parse).toList();
  return '${monthLabels[month - 1].substring(0, 3)} $day, $year';
}

const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// The weekday of a stored date.
String dayName(String date) => _weekdayNames[DateTime.parse(date).weekday - 1];

/// Thursday, December 31, 2026.
String longDate(DateTime day) =>
    '${_weekdayNames[day.weekday - 1]}, ${monthLabels[day.month - 1]} ${day.day}, ${day.year}';

const disclaimer =
    'This app gives general fitness and nutrition information. It is not medical advice. '
    'Check with a doctor before starting a new exercise or diet plan, especially if you have a '
    'medical condition, an injury, or are pregnant. Stop exercising and get help if you feel '
    'chest pain, dizziness or severe shortness of breath. In an emergency, call 911.';
