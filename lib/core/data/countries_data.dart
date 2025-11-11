class CountriesData {
  static const Map<String, Map<String, List<String>>> data = {
    'Colombia': {
      'Antioquia': ['Medellín', 'Envigado', 'Itagüí', 'Bello'],
      'Cundinamarca': ['Bogotá', 'Soacha', 'Chía', 'Facatativá'],
      'Valle del Cauca': ['Cali', 'Palmira', 'Buenaventura', 'Tuluá'],
      'Atlántico': ['Barranquilla', 'Soledad', 'Malambo', 'Sabanalarga'],
    },
    'United States': {
      'California': ['Los Angeles', 'San Francisco', 'San Diego', 'San Jose'],
      'Texas': ['Houston', 'Dallas', 'Austin', 'San Antonio'],
      'Florida': ['Miami', 'Orlando', 'Tampa', 'Jacksonville'],
      'New York': ['New York City', 'Buffalo', 'Rochester', 'Albany'],
    },
    'Mexico': {
      'Jalisco': ['Guadalajara', 'Zapopan', 'Tlaquepaque', 'Tonalá'],
      'Ciudad de México': ['Ciudad de México'],
      'Nuevo León': ['Monterrey', 'San Pedro Garza García', 'Guadalupe'],
      'Puebla': ['Puebla', 'Cholula', 'Tehuacán', 'Atlixco'],
    },
  };

  static List<String> getCountries() {
    return data.keys.toList()..sort();
  }

  static List<String> getDepartments(String country) {
    return data[country]?.keys.toList() ?? [];
  }

  static List<String> getCities(String country, String department) {
    return data[country]?[department] ?? [];
  }
}
