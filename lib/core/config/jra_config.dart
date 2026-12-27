/// Runtime endpoint for the hosted JRA AI service.
///
/// The public backend URL is safe to include in the app; provider credentials
/// remain exclusively in the Render environment.
const String jraApiBaseUrl = String.fromEnvironment(
  'JRA_API_BASE_URL',
  defaultValue: 'https://ia-jra-api.onrender.com',
);
