const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const path = require('path');
const t = require('./set-theme.js');

test('accent falls back to fg', () => {
	assert.equal(t.parseColors('fg: #111111').accent, '#111111');
	assert.equal(t.parseColors('fg: #111111\naccent: #222222').accent, '#222222');
});

test('vscode merge keeps user settings and swaps theme colors', () => {
	const out = JSON.parse(t.mergeVscodeSettings(
		'{"editor.fontSize": 20, "workbench.colorCustomizations": {"a": "1"}}',
		'{"editor.fontSize": 12, "workbench.colorCustomizations": {"b": "2"}}'));
	assert.deepEqual(out, { 'editor.fontSize': 20, 'workbench.colorCustomizations': { b: '2' } });
});

test('vscode merge leaves the text untouched when colors already match', () => {
	const text = '{ "x": 1,  "workbench.colorTheme": "T" }';
	assert.equal(t.mergeVscodeSettings(text, '{"workbench.colorTheme": "T"}'), text);
});

test('vscode merge refuses unparseable settings', () => {
	assert.throws(() => t.mergeVscodeSettings('{ // comment\n}', '{}'));
});

test('alacritty import is replaced, not duplicated', () => {
	const out = t.applyAlacrittyTheme('[general]\nimport = [\n  "old"\n]\n[font]\nsize = 1\n', 'moon');
	assert.equal(out.match(/import/g).length, 1);
	assert.match(out, /themes\/moon\/alacritty\.toml/);
	assert.match(out, /\[font\]\nsize = 1/);
});

test('dunst colors only change in urgency sections', () => {
	const out = t.applyDunstTheme(
		'[global]\nframe_color = "keep"\n[urgency_low]\n  foreground = "x"\n  frame_color = "x"\n  timeout = 10\n[urgency_critical]\n  foreground = "x"',
		{ fg: '#f', bg: '#b', red: '#r', accent: '#a' });
	assert.equal(out, '[global]\nframe_color = "keep"\n[urgency_low]\n  foreground = "#f"\n  frame_color = "#a"\n  timeout = 10\n[urgency_critical]\n  foreground = "#r"');
});

test('every theme has an accent and a valid vscode file', () => {
	const themes = path.join(__dirname, '../../themes');
	for (const name of fs.readdirSync(themes)) {
		assert.match(fs.readFileSync(path.join(themes, name, 'colors.txt'), 'utf8'), /^accent: #[0-9a-f]{6}$/m, name);
		JSON.parse(fs.readFileSync(path.join(themes, name, 'vscode_settings.json'), 'utf8'));
	}
});
