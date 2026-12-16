FROM ghcr.io/gitroomhq/postiz-app:v2.26.4

# Expose the model selection only for the built-in chat and its adapter.
RUN node <<'JS'
const fs = require('node:fs');
const dist = '/app/apps/backend/dist/';
const model = "'gpt-6.2-sol'";
const originalAgent = `(0, openai_1.openai)(${model})`;
for (const [file, original, replacement, count] of [
  // The gateway supports tool calls through stateless Chat Completions.
  ['libraries/nestjs-libraries/src/chat/load.tools.service.js', originalAgent,
    `process.env.POSTIZ_AGENT_MODEL ? openai_1.openai.chat(process.env.POSTIZ_AGENT_MODEL) : ${originalAgent}`, 1],
  ['apps/backend/src/api/routes/copilot.controller.js', model,
    `(process.env.POSTIZ_AGENT_MODEL || ${model})`, 2],
]) {
  const path = dist + file;
  const code = fs.readFileSync(path, 'utf8');
  if (code.split(original).length !== count + 1) {
    throw new Error(`Unexpected model configuration in ${file}`);
  }
  fs.writeFileSync(path, code.replaceAll(original, replacement));
}
JS
