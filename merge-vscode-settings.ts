import { parse, modify, applyEdits } from 'jsonc-parser'

const settingsPath = '/home/codespace/.vscode-remote/data/Machine/settings.json'
const dotfilePath = new URL('./vscode.jsonc', import.meta.url).pathname

const settingsFile = Bun.file(settingsPath)
const dotfileFile = Bun.file(dotfilePath)

let content = (await settingsFile.exists()) ? await settingsFile.text() : '{}'
const dotfileContent = await dotfileFile.text()
const dotfileSettings = parse(dotfileContent)

for (const [key, value] of Object.entries(dotfileSettings)) {
  const edits = modify(content, [key], value, {
    formattingOptions: { insertSpaces: true, tabSize: 2 },
  })
  content = applyEdits(content, edits)
}

await Bun.write(settingsPath, content)
console.log('VS Code settings merged from vscode.jsonc')
