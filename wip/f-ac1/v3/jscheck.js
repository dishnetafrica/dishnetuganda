// Compile (never run) every inline <script> of a page, with PHP echo tags replaced by a string literal.
const fs = require('fs'), vm = require('vm');
for (const f of process.argv.slice(2)) {
  const src = fs.readFileSync(f, 'utf8').replace(/<\?php[\s\S]*?\?>/g, '');   // PHP blocks out first (a comment there names <script>)
  const re = /<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/g;
  let m, n = 0, bad = 0, skipped = 0;
  while ((m = re.exec(src))) {
    let js = m[1];
    if (/<\?(?!=)/.test(js)) { skipped++; continue; }
    js = js.replace(/<\?=[\s\S]*?\?>/g, '"X"');
    n++;
    try { new vm.Script(js, { filename: f + '#' + n }); } catch (e) { bad++; console.log('  ' + f.split('/').slice(-2).join('/') + ' script ' + n + ': ' + e.message); }
  }
  console.log(f.split('/').slice(-3).join('/') + ': ' + n + ' compiled, ' + bad + ' failed, ' + skipped + ' with PHP inside skipped');
}
