class OptimizationAlgorithm {
  final String name;
  final String description;
  final String? estimatedTime;
  final Map<String, dynamic>? parameters;
  final List<String> pros;
  final List<String> cons;
  final List<String> benefits;
  final Map<String, dynamic>? inputData;
  final Map<String, dynamic>? outputResults;

  OptimizationAlgorithm({
    required this.name,
    required this.description,
    this.estimatedTime,
    this.parameters,
    required this.pros,
    required this.cons,
    required this.benefits,
    this.inputData,
    this.outputResults,
  });

  factory OptimizationAlgorithm.fromJson(Map<String, dynamic> json) {
    return OptimizationAlgorithm(
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      estimatedTime: json['estimated_time']?.toString(),
      parameters: json['parameters'] as Map<String, dynamic>?,
      pros: (json['pros'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      cons: (json['cons'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      benefits: (json['benefits'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      inputData: json['input_data'] as Map<String, dynamic>?,
      outputResults: json['output_results'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'estimated_time': estimatedTime,
      'parameters': parameters,
      'pros': pros,
      'cons': cons,
      'benefits': benefits,
      'input_data': inputData,
      'output_results': outputResults,
    };
  }
}

class AlgorithmParameter {
  final String type;
  final double min;
  final double max;
  final double defaultValue;

  AlgorithmParameter({
    required this.type,
    required this.min,
    required this.max,
    required this.defaultValue,
  });

  factory AlgorithmParameter.fromJson(Map<String, dynamic> json) {
    return AlgorithmParameter(
      type: json['type']?.toString() ?? 'float',
      min: double.tryParse(json['min'].toString()) ?? 0.0,
      max: double.tryParse(json['max'].toString()) ?? 100.0,
      defaultValue: double.tryParse(json['default'].toString()) ?? 50.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'min': min,
      'max': max,
      'default': defaultValue,
    };
  }
}