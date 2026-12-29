const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const configHome = path.join(process.env.HOME || '/home/shui', '.config');
const configPath = path.join(__dirname, '../utils/utils.json');
const themeDir = (themeName) => path.join(configHome, 'themes', themeName);

// VS Code settings owned by the theme; everything else belongs to the user
const VSCODE_THEME_KEYS = [
	'workbench.colorTheme',
	'workbench.colorCustomizations',
	'editor.tokenColorCustomizations',
];

// ===== Pure helpers (covered by set-theme.test.js) =====
function parseColors(text) {
	const colors = {};
	for (const line of text.split('\n')) {
		const [key, value] = line.split(':').map(s => s.trim());
		if (key && value) colors[key] = value;
	}
	colors.accent = colors.accent || colors.fg;
	return colors;
}

function mergeVscodeSettings(currentText, themeText) {
	const current = JSON.parse(currentText); // throws on comments: better to skip than to lose settings
	const theme = JSON.parse(themeText);
	const before = JSON.stringify(current);
	for (const key of VSCODE_THEME_KEYS) {
		if (key in theme) current[key] = theme[key];
	}
	return JSON.stringify(current) === before ? currentText : JSON.stringify(current, null, 4) + '\n';
}

function applyAlacrittyTheme(text, themeName) {
	const importLine = `import = [\n  "~/.config/themes/${themeName}/alacritty.toml"\n]`;
	const pattern = /import\s*=\s*\[[\s\S]*?\]/;
	return pattern.test(text) ? text.replace(pattern, () => importLine) : text.trim() + '\n\n[general]\n' + importLine + '\n';
}

function applyDunstTheme(text, colors) {
	let section = '';
	return text.split('\n').map(line => {
		const header = line.match(/^\s*\[(.+)\]/);
		if (header) section = header[1];
		if (!section.startsWith('urgency_')) return line;

		const critical = section === 'urgency_critical';
		const values = {
			background: colors.bg,
			foreground: critical ? colors.red : colors.fg,
			frame_color: critical ? colors.red : colors.accent,
			highlight: critical ? colors.red : colors.accent,
		};
		return line.replace(/^(\s*)(\w+)(\s*=\s*).*$/, (all, indent, key, eq) =>
			values[key] ? `${indent}${key}${eq}"${values[key]}"` : all);
	}).join('\n');
}

// ===== Side effects =====
function step(name, fn) {
	try {
		return fn();
	} catch (err) {
		console.error(`Error setting theme (${name}):`, err.message);
	}
}

// Returns true when the file actually changed
function updateFile(file, transform) {
	const before = fs.readFileSync(file, 'utf8');
	const after = transform(before);
	if (after === before) return false;
	fs.writeFileSync(file, after);
	return true;
}

function setTheme(themeName) {
	const dir = themeDir(themeName);
	const colors = parseColors(fs.readFileSync(path.join(dir, 'colors.txt'), 'utf8'));

	step('state', () => updateFile(configPath, text =>
		JSON.stringify({ ...JSON.parse(text), theme: themeName }, null, 2)));

	step('wallpaper', () => {
		const image = ['wp.jpg', 'wp.png', 'wallpaper.jpg', 'wallpaper.png']
			.map(name => path.join(dir, name)).find(fs.existsSync);
		if (image) execFileSync('feh', ['--bg-fill', image], { stdio: 'ignore' });
	});

	step('alacritty', () => updateFile(
		path.join(configHome, 'alacritty', 'alacritty.toml'),
		text => applyAlacrittyTheme(text, themeName)));

	step('bspwm', () => {
		const borders = { focused: colors.accent, normal: colors.bg, active: colors.desactive };
		for (const [state, color] of Object.entries(borders)) {
			execFileSync('bspc', ['config', `${state}_border_color`, color], { stdio: 'ignore' });
		}
	});

	step('vscode', () => {
		const themeText = fs.readFileSync(path.join(dir, 'vscode_settings.json'), 'utf8');
		updateFile(path.join(configHome, 'Code', 'User', 'settings.json'),
			text => mergeVscodeSettings(text, themeText));
	});

	step('dunst', () => {
		if (updateFile(path.join(configHome, 'dunstrc'), text => applyDunstTheme(text, colors))) {
			execFileSync('dunstctl', ['reload'], { stdio: 'ignore' });
		}
	});

	return themeName;
}

if (require.main === module) {
	const themeArg = (process.argv[2] || '').trim();
	if (!themeArg) {
		console.error('Usage: node set-theme.js <themeName>');
		process.exit(1);
	}
	console.log(setTheme(themeArg));
}

module.exports = { setTheme, parseColors, mergeVscodeSettings, applyAlacrittyTheme, applyDunstTheme };
