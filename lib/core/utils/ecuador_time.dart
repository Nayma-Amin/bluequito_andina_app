/// The API sends its dates in UTC. Ecuador is 5 hours behind, all year.
DateTime inEcuador(String date) =>
    DateTime.parse(date).toUtc().subtract(const Duration(hours: 5));
