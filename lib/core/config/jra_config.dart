/// Runtime endpoint for the hosted JRA AI service.
///
/// Set at Android build time with:
/// --dart-define=JRA_API_BASE_URL=https://YOUR-RENDER-SERVICE.onrender.com
const String jraApiBaseUrl = String.fromEnvironment(
  'JRA_API_BASE_URL',
  defaultValue: '',
);
