/// The Cloudflare Worker in `worker/`. Another one can be given when building:
/// `--dart-define=CHAT_ENDPOINT=http://localhost:8787`.
final workerEndpoint = Uri.parse(
  const String.fromEnvironment('CHAT_ENDPOINT', defaultValue: 'https://solar-system-chat.belalsaqer.workers.dev'),
);
