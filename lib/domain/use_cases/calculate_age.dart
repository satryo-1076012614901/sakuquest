/// Age in full years on [today], derived from a birth date.
class CalculateAge {
  const CalculateAge();

  int call({required DateTime birthDate, required DateTime today}) {
    var age = today.year - birthDate.year;
    final hadBirthdayThisYear = today.month > birthDate.month ||
        (today.month == birthDate.month && today.day >= birthDate.day);
    if (!hadBirthdayThisYear) age--;
    return age;
  }
}
