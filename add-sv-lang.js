const fs = require('fs');

const path = './src/i18n/translations.ts';
let content = fs.readFileSync(path, 'utf8');

// Replace the type
content = content.replace(
  "export type Language = 'az' | 'en' | 'ru' | 'tr';",
  "export type Language = 'az' | 'en' | 'ru' | 'tr' | 'sv';"
);

// Find the start and end of 'en' block
const enStartIndex = content.indexOf('en: {');
if (enStartIndex === -1) {
  console.error("Could not find 'en' block");
  process.exit(1);
}

let bracketCount = 0;
let enEndIndex = -1;
let started = false;

for (let i = enStartIndex; i < content.length; i++) {
  if (content[i] === '{') {
    bracketCount++;
    started = true;
  } else if (content[i] === '}') {
    bracketCount--;
  }

  if (started && bracketCount === 0) {
    enEndIndex = i;
    break;
  }
}

if (enEndIndex === -1) {
  console.error("Could not find end of 'en' block");
  process.exit(1);
}

const enBlock = content.substring(enStartIndex, enEndIndex + 1);

// Create sv block
const svBlock = enBlock.replace(/^en: \{/, 'sv: {');

// Insert sv block after tr block, or just before the final export
// Let's insert it before the last closing brace of translations object.
const lastBraceIndex = content.lastIndexOf('};');
if (lastBraceIndex !== -1) {
  const before = content.substring(0, lastBraceIndex);
  const after = content.substring(lastBraceIndex);
  
  // ensure there is a comma
  const newContent = before.trim() + ',\n  ' + svBlock + '\n' + after;
  fs.writeFileSync(path, newContent, 'utf8');
  console.log("Added 'sv' to translations");
} else {
  console.error("Could not find end of translations object");
}

