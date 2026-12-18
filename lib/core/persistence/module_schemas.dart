/// Default offline-first JSON schemas for each Azie AVC workspace module.
class ModuleSchemas {
  static const String simulationLab = 'simulation_lab';
  static const String textToPages = 'text_to_pages';
  static const String slideDeck = 'slide_deck';
  static const String interactiveCanvas = 'interactive_canvas';
  static const String avStage = 'av_stage';

  static Map<String, dynamic> defaultModules() {
    return {
      simulationLab: defaultSimulationLab(),
      textToPages: defaultTextToPages(),
      slideDeck: defaultSlideDeck(),
      interactiveCanvas: defaultInteractiveCanvas(),
      avStage: defaultAvStage(),
    };
  }

  static Map<String, dynamic> defaultSimulationLab() => {
    'preset': 'harmonic_oscillator',
    'amplitude': 20.0,
    'frequency': 1.5,
    'damping': 0.05,
    'timeScale': 1.0,
    'paused': false,
  };

  static Map<String, dynamic> defaultTextToPages() => {
    'sourceText': '',
    'currentPage': 0,
    'fontScale': 1.0,
    'includeDiagrams': true,
    'pages': <String>[],
  };

  static Map<String, dynamic> defaultSlideDeck() => {
    'currentSlide': 0,
    'theme': 'dark_board',
    'speakerNotesVisible': false,
    'slides': <Map<String, dynamic><Map<String, dynamic>[],
  };

  static Map<String, dynamic> defaultInteractiveCanvas() => {
    'activeTool': 'pen',
    'strokeWidth': 2.5,
    'strokeColorHex': '#00E5FF',
    'gridEnabled': true,
    'strokes': <Map<String, dynamic><Map<String, dynamic>[],
  };

  static Map<String, dynamic> defaultAvStage() => {
    'activeTrack': '',
    'isPlaying': false,
    'positionMs': 0,
    'subtitlesEnabled': true,
    'scriptLines': <String>[],
  };
}
